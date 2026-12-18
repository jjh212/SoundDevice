#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <evntrace.h>
#include <evntcons.h>
#include <evntprov.h>
#include <array>
#include <bit>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cwchar>

namespace {
constexpr GUID provider{0x6c29ae5c, 0x903f, 0x40ca, {0x98,0x75,0x46,0xf5,0x38,0x14,0x19,0xd3}};
constexpr std::array names{"INIT_RESULT", "CAN_RATE_RESULT", "SET_RATE_RESULT", "BUFFER_LIMITS",
                           "CREATE_BUFFERS_RESULT", "START_ENTER", "D3_ACQUIRE_RESULT", "START_RESULT",
                           "CAPTURE_ATTACH", "EXIT_DEBT", "ACTIVE_STOP", "IDLE_STOP", "CLEANUP_STOP"};
using Payload = std::array<uint32_t, 18>;

struct Reader {
    DWORD pid = 0;
    unsigned accepted = 0;
    unsigned malformed = 0;
    unsigned otherPid = 0;
    bool print = true;
};

uint64_t join(uint32_t low, uint32_t high) {
    return (uint64_t{high} << 32) | low;
}

void WINAPI readEvent(PEVENT_RECORD record) {
    if (!IsEqualGUID(record->EventHeader.ProviderId, provider) ||
        record->EventHeader.EventDescriptor.Id != 2) return;

    auto& reader = *static_cast<Reader*>(record->UserContext);
    if (record->EventHeader.ProcessId != reader.pid) {
        ++reader.otherPid;
        return;
    }

    Payload p{};
    if (!record->UserData || record->UserDataLength != sizeof(p)) {
        ++reader.malformed;
        return;
    }
    std::memcpy(p.data(), record->UserData, sizeof(p));
    if (p[0] != 1 || p[1] == 0 || p[1] > names.size() || p[3] != reader.pid ||
        join(p[4], p[5]) == 0 || join(p[6], p[7]) == 0) {
        ++reader.malformed;
        return;
    }

    ++reader.accepted;
    if (reader.print) {
        std::printf("%llu,%lu,%llu,%s,%u,%llu,%llu,%.17g,%u,%u,%u,%u\n",
                    static_cast<unsigned long long>(join(p[4], p[5])), reader.pid,
                    static_cast<unsigned long long>(join(p[6], p[7])), names[p[1] - 1], p[2],
                    static_cast<unsigned long long>(join(p[8], p[9])),
                    static_cast<unsigned long long>(join(p[10], p[11])),
                    std::bit_cast<double>(join(p[12], p[13])), p[14], p[15], p[16], p[17]);
    }
}

bool selfTest() {
    Reader reader{.pid = 55, .print = false};
    EVENT_RECORD record{};
    record.EventHeader.ProviderId = provider;
    record.EventHeader.EventDescriptor.Id = 2;
    record.EventHeader.ProcessId = 55;
    record.UserContext = &reader;
    Payload words{};
    words[0] = 1;
    words[1] = 1;
    words[3] = 55;
    words[4] = words[6] = 1;
    record.UserData = words.data();
    record.UserDataLength = sizeof(words);
    readEvent(&record);
    record.EventHeader.ProcessId = 56;
    readEvent(&record);
    record.EventHeader.ProcessId = 55;
    --record.UserDataLength;
    readEvent(&record);
    ++record.UserDataLength;
    words[0] = 2;
    readEvent(&record);
    words[0] = 1;
    record.EventHeader.EventDescriptor.Id = 1;
    readEvent(&record);
    return reader.accepted == 1 && reader.otherPid == 1 && reader.malformed == 2;
}

int emitFixture() {
    REGHANDLE registration = 0;
    const EVENT_DESCRIPTOR desc{2,0,0,4,0,0,0};
    if (EventRegister(&provider, nullptr, nullptr, &registration) != ERROR_SUCCESS) return 2;
    if (!EventEnabled(registration, &desc)) {
        EventUnregister(registration);
        return 2;
    }
    LARGE_INTEGER qpc{};
    if (!QueryPerformanceCounter(&qpc)) {
        EventUnregister(registration);
        return 2;
    }
    const auto pid = GetCurrentProcessId();
    auto q = static_cast<uint64_t>(qpc.QuadPart);
    auto rate = std::bit_cast<uint64_t>(48000.0);
    const Payload words{1, 5, 0, pid, uint32_t(q), uint32_t(q >> 32), uint32_t(q), uint32_t(q >> 32),
                        0, 0, 0, 0, uint32_t(rate), uint32_t(rate >> 32), 32, 2, 0, 0};
    EVENT_DATA_DESCRIPTOR data{};
    EventDataDescCreate(&data, words.data(), sizeof(words));
    auto result = EventWrite(registration, &desc, 1, &data);
    EventUnregister(registration);
    if (result != ERROR_SUCCESS) return 2;
    std::printf("%lu\n", pid);
    return 0;
}
}

int wmain(int argc, wchar_t** argv) {
    if (argc == 2 && std::wcscmp(argv[1], L"--self-test") == 0) {
        const bool ok = selfTest();
        std::puts(ok ? "PASS: startup event layout and PID filter" : "FAIL: startup event fixture");
        return ok ? 0 : 1;
    }
    if (argc == 2 && std::wcscmp(argv[1], L"--emit-fixture") == 0) return emitFixture();
    if (argc != 3) {
        std::fputs("Usage: Read_A0603StartupTrace <ETL> <verified-player-PID>\n", stderr);
        return 2;
    }
    wchar_t* end = nullptr;
    Reader reader{.pid = std::wcstoul(argv[2], &end, 10)};
    if (!reader.pid || !end || *end || argv[2][0] < L'0' || argv[2][0] > L'9') return 2;
    EVENT_TRACE_LOGFILEW log{};
    log.LogFileName = argv[1];
    log.ProcessTraceMode = PROCESS_TRACE_MODE_EVENT_RECORD;
    log.EventRecordCallback = readEvent;
    log.Context = &reader;
    auto trace = OpenTraceW(&log);
    if (trace == INVALID_PROCESSTRACE_HANDLE) {
        std::fprintf(stderr, "OpenTraceW=%lu\n", GetLastError());
        return 2;
    }
    std::puts("qpc,pid,instance,stage,status_u32,generation,epoch,rate,arg0,arg1,arg2,arg3");
    auto result = ProcessTrace(&trace, 1, nullptr, nullptr);
    CloseTrace(trace);
    const auto eventsLost = log.LogfileHeader.EventsLost;
    const auto buffersLost = log.LogfileHeader.BuffersLost;
    std::fprintf(stderr, "process_trace=%lu rows=%u malformed=%u other_pid=%u events_lost=%lu buffers_lost=%lu qpc_hz=%lld\n",
                 result, reader.accepted, reader.malformed, reader.otherPid, eventsLost, buffersLost,
                 static_cast<long long>(log.LogfileHeader.PerfFreq.QuadPart));
    if (result != ERROR_SUCCESS || reader.malformed || eventsLost || buffersLost || std::fflush(stdout) != 0) return 2;
    return reader.accepted ? 0 : 3;
}
