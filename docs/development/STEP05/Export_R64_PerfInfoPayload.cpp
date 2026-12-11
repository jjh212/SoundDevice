// Read selected PerfInfo records from the existing R6.4 ETL. Keep output private:
// UserData may contain kernel object or routine addresses.
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <evntrace.h>
#include <evntcons.h>

#include <cstdio>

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
} // namespace

int wmain(int argc, wchar_t** argv) {
    if (argc != 3) {
        std::fputs("Usage: Export_R64_PerfInfoPayload.exe input.etl output.csv\n", stderr);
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
