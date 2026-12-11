// Read selected PerfInfo records from the existing R6.4 ETL. Keep output private:
// UserData may contain kernel object or routine addresses.
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <evntrace.h>
#include <evntcons.h>

#include <cstdio>
#include <cstring>
#include <cwchar>
#include <vector>

namespace {
constexpr GUID perfInfo = {
    0xce1dbfb4, 0x137e, 0x4da6, {0x87, 0xb0, 0x3f, 0x59, 0xaa, 0x10, 0x2c, 0xbc}
};
constexpr LONGLONG qpcOrigin = 53810469451LL;
constexpr UCHAR firstTimerOpcode = 0x4f;
constexpr UCHAR lastTimerOpcode = 0x6c;

struct Window {
    unsigned sequence;
    LONGLONG firstUs;
    LONGLONG lastUs;
    unsigned records;
};

struct Export {
    FILE* file;
    Window windows[2];
};

void WINAPI WritePerfInfo(PEVENT_RECORD event) {
    const auto& header = event->EventHeader;
    if (!IsEqualGUID(header.ProviderId, perfInfo) ||
        !(header.Flags & EVENT_HEADER_FLAG_CLASSIC_HEADER)) {
        return;
    }
    const UCHAR opcode = header.EventDescriptor.Opcode;
    if (opcode < firstTimerOpcode || opcode > lastTimerOpcode) {
        return;
    }
    const auto qpc = header.TimeStamp.QuadPart;
    auto& output = *static_cast<Export*>(event->UserContext);
    for (auto& window : output.windows) {
        if (qpc < qpcOrigin + 10 * window.firstUs ||
            qpc >= qpcOrigin + 10 * window.lastUs) {
            continue;
        }
        const auto cpu = (header.Flags & EVENT_HEADER_FLAG_PROCESSOR_INDEX)
            ? event->BufferContext.ProcessorIndex : event->BufferContext.ProcessorNumber;
        std::fprintf(output.file, "%u,%lld,%u,0x%02x,%u,%u,",
                     window.sequence, static_cast<long long>(qpc),
                     static_cast<unsigned>(cpu), static_cast<unsigned>(opcode),
                     static_cast<unsigned>(header.EventDescriptor.Version),
                     static_cast<unsigned>(event->UserDataLength));
        const auto* data = static_cast<const unsigned char*>(event->UserData);
        if (data) {
            for (USHORT i = 0; i < event->UserDataLength; ++i) {
                std::fprintf(output.file, "%02x", static_cast<unsigned>(data[i]));
            }
        }
        std::fputc('\n', output.file);
        ++window.records;
        return;
    }
}

struct TimerEvent {
    LONGLONG qpc;
    ULONGLONG key;
    ULONGLONG callback;
    ULONGLONG context;
    ULONGLONG due;
    ULONGLONG latest;
    ULONGLONG expirationQpc;
    unsigned cpu;
    UCHAR opcode;
};

struct Census {
    std::vector<TimerEvent> rows;
    TimerEvent anchor{};
    bool anchorFound = false;
    bool invalid = false;
};

ULONGLONG ReadU64(const unsigned char* data) {
    ULONGLONG value;
    std::memcpy(&value, data, sizeof(value));
    return value;
}

void WINAPI CollectTimerCensus(PEVENT_RECORD event) {
    const auto& header = event->EventHeader;
    if (!IsEqualGUID(header.ProviderId, perfInfo) ||
        !(header.Flags & EVENT_HEADER_FLAG_CLASSIC_HEADER) ||
        header.EventDescriptor.Version != 2) {
        return;
    }
    const auto qpc = header.TimeStamp.QuadPart;
    constexpr LONGLONG traceEndUs = 11000000;
    if (qpc < qpcOrigin || qpc >= qpcOrigin + 10 * traceEndUs) {
        return;
    }

    const auto opcode = header.EventDescriptor.Opcode;
    const auto* data = static_cast<const unsigned char*>(event->UserData);
    if (!data) {
        return;
    }
    const auto cpu = (header.Flags & EVENT_HEADER_FLAG_PROCESSOR_INDEX)
        ? event->BufferContext.ProcessorIndex : event->BufferContext.ProcessorNumber;
    TimerEvent row{};
    row.qpc = qpc;
    row.cpu = cpu;
    row.opcode = opcode;
    if (opcode == 0x6a && event->UserDataLength == 8) {
        row.key = ReadU64(data);
    } else {
        const size_t shift = opcode == 0x69 ? 8 : 0;
        if ((opcode != 0x68 && opcode != 0x69) ||
            event->UserDataLength != 56 + shift) {
            return;
        }
        const auto* fields = data + shift;
        // R6.4 version-2 x64 layout verified in both exported windows.
        if (fields[48] != 0x09 || ReadU64(fields + 16) != 0) {
            return;
        }
        row.due = ReadU64(fields);
        row.latest = ReadU64(fields + 8);
        row.key = ReadU64(fields + 24);
        row.callback = ReadU64(fields + 32);
        row.context = ReadU64(fields + 40);
        row.expirationQpc = shift ? ReadU64(data) : 0;
    }

    auto& census = *static_cast<Census*>(event->UserContext);
    if (census.invalid) {
        return;
    }
    constexpr LONGLONG verifiedSetQpc = 53831351704LL;
    if (qpc == verifiedSetQpc && cpu == 2 && opcode == 0x68) {
        if (census.anchorFound || !row.key || !row.callback) {
            census.invalid = true;
            return;
        }
        census.anchor = row;
        census.anchorFound = true;
    }
    constexpr size_t maxRows = 100000;
    if (census.rows.size() == maxRows) {
        census.invalid = true;
        return;
    }
    try {
        census.rows.push_back(row);
    } catch (...) {
        census.invalid = true;
    }
}

int ExportTimerCensus(wchar_t* etl, wchar_t* destination) {
    Census census;
    EVENT_TRACE_LOGFILEW log{};
    log.LogFileName = etl;
    log.ProcessTraceMode = PROCESS_TRACE_MODE_EVENT_RECORD | PROCESS_TRACE_MODE_RAW_TIMESTAMP;
    log.EventRecordCallback = CollectTimerCensus;
    log.Context = &census;
    TRACEHANDLE trace = OpenTraceW(&log);
    if (trace == INVALID_PROCESSTRACE_HANDLE) {
        std::fprintf(stderr, "OpenTraceW failed: %lu\n", GetLastError());
        return 1;
    }
    const ULONG status = ProcessTrace(&trace, 1, nullptr, nullptr);
    const ULONG closeTrace = CloseTrace(trace);
    if (status != ERROR_SUCCESS || closeTrace != ERROR_SUCCESS ||
        census.invalid || !census.anchorFound) {
        std::fprintf(stderr, "Timer census unavailable: ProcessTrace=%lu CloseTrace=%lu anchor=%d invalid=%d\n",
                     status, closeTrace, census.anchorFound, census.invalid);
        return 1;
    }

    FILE* output = nullptr;
    if (_wfopen_s(&output, destination, L"wb") != 0) {
        std::fputs("Cannot create census CSV.\n", stderr);
        return 1;
    }
    std::fputs("event,event_qpc,cpu,due_interrupt_hns,latest_due_interrupt_hns,expiration_qpc\n", output);
    unsigned armed = 0, expired = 0, canceled = 0;
    for (const auto& row : census.rows) {
        if (row.key != census.anchor.key ||
            (row.opcode != 0x6a &&
             (row.callback != census.anchor.callback || row.context != census.anchor.context))) {
            continue;
        }
        if (row.opcode == 0x6a) {
            std::fprintf(output, "cancel,%lld,%u,,,\n", static_cast<long long>(row.qpc), row.cpu);
            ++canceled;
        } else {
            std::fprintf(output, "%s,%lld,%u,%llu,%llu,",
                         row.opcode == 0x68 ? "set" : "expire",
                         static_cast<long long>(row.qpc), row.cpu,
                         static_cast<unsigned long long>(row.due),
                         static_cast<unsigned long long>(row.latest));
            if (row.opcode == 0x69) {
                std::fprintf(output, "%llu", static_cast<unsigned long long>(row.expirationQpc));
                ++expired;
            } else {
                ++armed;
            }
            std::fputc('\n', output);
        }
    }
    const int writeError = std::ferror(output);
    const int closeFile = std::fclose(output);
    if (writeError || closeFile || !armed || !expired) {
        std::fputs("Incomplete timer census CSV.\n", stderr);
        return 1;
    }
    std::printf("Stream timer census: set=%u expire=%u cancel=%u\n", armed, expired, canceled);
    return 0;
}
} // namespace

int wmain(int argc, wchar_t** argv) {
    if (argc == 4 && std::wcscmp(argv[1], L"--census") == 0) {
        return ExportTimerCensus(argv[2], argv[3]);
    }
    if (argc != 3) {
        std::fputs("Usage: Export_R64_PerfInfoPayload.exe [--census] input.etl output.csv\n", stderr);
        return 2;
    }

    EVENT_TRACE_LOGFILEW log{};
    log.LogFileName = argv[1];
    log.ProcessTraceMode = PROCESS_TRACE_MODE_EVENT_RECORD | PROCESS_TRACE_MODE_RAW_TIMESTAMP;
    log.EventRecordCallback = WritePerfInfo;
    Export output{nullptr, {{1617, 2083214, 2095262, 0}, {1872, 2360295, 2371380, 0}}};
    log.Context = &output;
    TRACEHANDLE trace = OpenTraceW(&log);
    if (trace == INVALID_PROCESSTRACE_HANDLE) {
        std::fprintf(stderr, "OpenTraceW failed: %lu\n", GetLastError());
        return 1;
    }

    if (_wfopen_s(&output.file, argv[2], L"wb") != 0) {
        CloseTrace(trace);
        std::fputs("Cannot create output CSV.\n", stderr);
        return 1;
    }
    std::fputs("window,event_qpc,cpu,opcode,version,bytes,userdata_hex\n", output.file);
    const ULONG status = ProcessTrace(&trace, 1, nullptr, nullptr);
    const int writeError = std::ferror(output.file);
    const int closeFile = std::fclose(output.file);
    const ULONG closeTrace = CloseTrace(trace);
    if (status != ERROR_SUCCESS || closeTrace != ERROR_SUCCESS ||
        writeError || closeFile || !output.windows[0].records || !output.windows[1].records) {
        std::fprintf(stderr, "Incomplete export: ProcessTrace=%lu CloseTrace=%lu "
                             "write=%d close=%d rows=%u,%u\n",
                     status, closeTrace, writeError, closeFile,
                     output.windows[0].records, output.windows[1].records);
        return 1;
    }
    std::printf("PerfInfo payload rows: %u, %u\n",
                output.windows[0].records, output.windows[1].records);
    return 0;
}
