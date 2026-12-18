// Independent example consumer. Does not persist or output audio.
#include "PcmClient.h"
#include <iostream>

static volatile LONG stopRequested = 0;
static BOOL WINAPI consoleControl(DWORD event) {
    if (event != CTRL_C_EVENT && event != CTRL_BREAK_EVENT) return FALSE;
    InterlockedExchange(&stopRequested, 1);
    return TRUE;
}

int wmain(int argc, wchar_t** argv) {
    if (argc != 2 || std::wstring(argv[1]) != L"--discard") {
        std::cerr << "Usage: PcmReceiver.exe --discard\n"
                     "Prepare the Sound Device render stream (not RUN) before ARM.\n"
                     "Only authorized local, non-protected PCM may be supplied.\n";
        return 2;
    }
    try {
        if (!SetConsoleCtrlHandler(consoleControl, TRUE)) sdclient::fail("SetConsoleCtrlHandler");
        sdclient::Client client;
        client.prepare();
        client.arm();
        std::cout << "ARMED; start the authorized source. Stop source or press Ctrl+C to exit." << std::endl;
        uint64_t bytes = 0;
        // The reference consumer actually reads native PCM bytes; no transformation or output.
        volatile uint8_t observedByte = 0;
        sdclient::Consumer consume = [&](const sdpcm::Record& r, uint64_t, const uint8_t* pcm) {
            for (uint32_t i = 0; i < r.payload_bytes; ++i) observedByte = pcm[i];
            bytes += r.payload_bytes;
        };
        uint64_t previousAborted = 0;
        while (!InterlockedCompareExchange(&stopRequested, 0, 0)) {
            bool progress = client.pump(100, consume);
            if (!progress || client.eosSeen() || client.aborted() != previousAborted) {
                previousAborted = client.aborted();
                if (client.status().state >= sdpcm::StateDraining) break;
            }
        }
        auto s = client.stopAndDrain(consume);
        std::cout << "state=" << s.state << " reason=" << s.reason
                  << " records=" << client.records() << " frames=" << client.frames()
                  << " bytes=" << bytes << " observed=" << unsigned(observedByte) << '\n';
        return sdclient::exactNormal(s) && client.records() != 0 ? 0 : 1;
    } catch (const std::exception& e) {
        std::cerr << "HOLD/FAIL: " << e.what() << '\n';
        return 2;
    }
}
