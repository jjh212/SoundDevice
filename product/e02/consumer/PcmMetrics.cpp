// Independent SDK example. Reads PCM locally and prints aggregate diagnostics.
#include "SoundDevicePcm.h"
#include <iomanip>
#include <iostream>
#include <string_view>

namespace {
volatile LONG stopRequested = 0;

BOOL WINAPI consoleControl(DWORD event) {
    if (event != CTRL_C_EVENT && event != CTRL_BREAK_EVENT) return FALSE;
    InterlockedExchange(&stopRequested, 1);
    return TRUE;
}

void printDistribution(const char* name, const dsdpcm::sdk::Distribution& stats) {
    std::cout << name << " samples=" << stats.count;
    if (stats.count)
        std::cout << " min_ms=" << stats.minimumMs << " mean_ms=" << stats.meanMs
                  << " max_ms=" << stats.maximumMs;
    std::cout << '\n';
}

void printBoundary(const char* name, const dsdpcm::sdk::BoundaryStatistics& stats,
                   bool clockValid) {
    std::cout << name << " gaps_over_2T=" << stats.gapsOverTwoPeriods;
    if (stats.interval.count && clockValid)
        std::cout << " rate_error_ppm=" << stats.rateErrorPpm;
    else
        std::cout << " rate_error_ppm=UNAVAILABLE";
    std::cout << '\n';
    printDistribution("  interval", stats.interval);
    printDistribution("  absolute_jitter", stats.absoluteJitter);
}
}

int wmain(int argc, wchar_t** argv) {
    if (argc != 2 || std::wstring_view(argv[1]) != L"--discard") {
        std::cerr << "Usage: PcmMetrics.exe --discard\n"
                     "Records timing statistics without saving or rendering PCM.\n";
        return argc == 2 && std::wstring_view(argv[1]) == L"--help" ? 0 : 2;
    }

    try {
        if (!SetConsoleCtrlHandler(consoleControl, TRUE)) sdclient::fail("SetConsoleCtrlHandler");
        dsdpcm::sdk::Client client;
        dsdpcm::sdk::StreamStatistics metrics;
        dsdpcm::sdk::Record first{};
        const dsdpcm::sdk::PacketHandler consume = [&](const dsdpcm::sdk::Record& packet,
                                                        std::uint64_t p2Qpc, const std::uint8_t*) {
            if (packet.frame_count && !first.frame_count) first = packet;
            metrics.observe(packet, p2Qpc);
        };

        client.prepare();
        client.arm();
        std::cout << "ARMED; start an authorized Sound Device source. "
                     "Stop the source or press Ctrl+C to finish.\n" << std::flush;
        std::uint64_t previousAborted = 0;
        while (!InterlockedCompareExchange(&stopRequested, 0, 0)) {
            if (!client.pump(100, consume) || client.eosSeen() || client.aborted() != previousAborted) {
                previousAborted = client.aborted();
                if (client.status().state >= sdpcm::StateDraining) break;
            }
        }
        const auto status = client.stopAndDrain(consume);
        std::cout << std::fixed << std::setprecision(6)
                  << "state=" << status.state << " reason=" << status.reason
                  << " accepted_records=" << status.accepted_records
                  << " published_records=" << status.published_records
                  << " accepted_frames=" << status.accepted_frames
                  << " published_frames=" << status.published_frames;
        if (status.missing_frames == sdpcm::Unknown) std::cout << " missing_frames=UNKNOWN\n";
        else std::cout << " missing_frames=" << status.missing_frames << '\n';
        if (first.frame_count)
            std::cout << "rate_hz=" << first.sample_rate_hz << " channels=" << first.channels
                      << " container_bits=" << first.container_bits << '\n';
        printDistribution("P1_to_P2", metrics.delivery());
        printBoundary("P1", metrics.p1(), true);
        printBoundary("P2", metrics.p2(), metrics.reorderedP2Intervals() == 0);
        std::cout << "nonmonotonic_p2_intervals=" << metrics.reorderedP2Intervals() << '\n';
        return dsdpcm::sdk::exactNormal(status) && client.frames() != 0 ? 0 : 1;
    } catch (const std::exception& e) {
        std::cerr << "HOLD/FAIL: " << e.what() << '\n';
        return 2;
    }
}
