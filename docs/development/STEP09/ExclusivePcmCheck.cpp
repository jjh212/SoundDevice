#include <SoundDevicePcm.h>
#include <audioclient.h>
#include <mmdeviceapi.h>
#include <wrl/client.h>
#include <algorithm>
#include <array>
#include <cstring>
#include <iostream>
#include <stdexcept>
#include <vector>

using Microsoft::WRL::ComPtr;
using Frame = std::array<std::int16_t, 2>;

void check(HRESULT result, const char* operation) {
    if (FAILED(result)) {
        std::cerr << operation << " HRESULT=0x" << std::hex << result << '\n';
        throw std::runtime_error(operation);
    }
}

int wmain(int argc, wchar_t** argv) {
    if (argc != 3) return 2;
    const DWORD rate = std::wcstoul(argv[2], nullptr, 10);
    if (rate != 44100 && rate != 48000) return 2;
    try {
        check(CoInitializeEx(nullptr, COINIT_MULTITHREADED), "CoInitializeEx");
        struct ComScope { ~ComScope() { CoUninitialize(); } } com;
        ComPtr<IMMDeviceEnumerator> enumerator;
        check(CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL,
                               IID_PPV_ARGS(&enumerator)), "Create enumerator");
        ComPtr<IMMDevice> endpoint;
        check(enumerator->GetDevice(argv[1], &endpoint), "GetDevice");
        ComPtr<IAudioClient> audio;
        check(endpoint->Activate(__uuidof(IAudioClient), CLSCTX_ALL, nullptr,
                                 &audio), "Activate IAudioClient");
        WAVEFORMATEX format{WAVE_FORMAT_PCM, 2, rate, rate * sizeof(Frame), sizeof(Frame), 16, 0};
        check(audio->IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE, &format, nullptr), "Exclusive format");
        REFERENCE_TIME period = 100000;
        HRESULT result = audio->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,
                                           AUDCLNT_STREAMFLAGS_EVENTCALLBACK, period, period,
                                           &format, nullptr);
        if (result == AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED) {
            UINT32 aligned = 0;
            check(audio->GetBufferSize(&aligned), "Alignment");
            period = (10000000LL * aligned + rate / 2) / rate;
            audio.Reset();
            check(endpoint->Activate(__uuidof(IAudioClient), CLSCTX_ALL, nullptr,
                                     &audio), "Realign IAudioClient");
            result = audio->Initialize(AUDCLNT_SHAREMODE_EXCLUSIVE,
                                       AUDCLNT_STREAMFLAGS_EVENTCALLBACK, period, period,
                                       &format, nullptr);
        }
        check(result, "Initialize exclusive event stream");
        UINT32 bufferFrames = 0;
        check(audio->GetBufferSize(&bufferFrames), "GetBufferSize");
        if (!bufferFrames || bufferFrames > rate) throw std::runtime_error("Unexpected buffer size");
        sdclient::Handle renderEvent(CreateEventW(nullptr, FALSE, FALSE, nullptr));
        if (!renderEvent.get()) sdclient::fail("CreateEventW");
        check(audio->SetEventHandle(renderEvent.get()), "SetEventHandle");
        ComPtr<IAudioRenderClient> render;
        check(audio->GetService(IID_PPV_ARGS(&render)), "GetService");

        std::vector<Frame> reference(rate * 3);
        std::uint32_t prng = 0x03ae791d;
        for (auto& frame : reference) {
            for (auto& sample : frame) {
                prng = prng * 1664525u + 1013904223u;
                sample = static_cast<std::int16_t>((prng >> 20) - 2048);
            }
        }
        std::vector<Frame> received;
        received.reserve(rate * 5);
        std::size_t written = 0;
        auto write = [&] {
            BYTE* buffer = nullptr;
            check(render->GetBuffer(bufferFrames, &buffer), "GetBuffer");
            const auto count = std::min<std::size_t>(bufferFrames, reference.size() - written);
            std::memset(buffer, 0, bufferFrames * sizeof(Frame));
            std::memcpy(buffer, reference.data() + written, count * sizeof(Frame));
            written += count;
            check(render->ReleaseBuffer(bufferFrames, 0), "ReleaseBuffer");
        };
        const dsdpcm::sdk::PacketHandler receive = [&](const auto& record, std::uint64_t, const std::uint8_t* pcm) {
            if (!record.frame_count) return;
            if (record.sample_rate_hz != rate || record.channels != 2 ||
                record.container_bits != 16 || record.block_align != sizeof(Frame)) {
                throw std::runtime_error("Received format differs");
            }
            const auto offset = received.size();
            received.resize(offset + record.frame_count);
            std::memcpy(received.data() + offset, pcm, record.frame_count * sizeof(Frame));
        };
        write();
        dsdpcm::sdk::Client client;
        client.prepare();
        client.arm();
        check(audio->Start(), "Start");
        const auto until = GetTickCount64() + 3900;
        while (GetTickCount64() < until) {
            if (WaitForSingleObject(renderEvent.get(), 0) == WAIT_OBJECT_0) write();
            client.pump(1, receive);
        }
        check(audio->Stop(), "Stop");
        const auto status = client.stopAndDrain(receive);
        const auto first = std::search(received.begin(), received.end(), reference.begin(), reference.begin() + 32);
        const auto prefix = static_cast<std::size_t>(first - received.begin());
        const auto compared = std::min(reference.size(), received.size() - prefix);
        std::size_t differing = 0;
        for (std::size_t n = 0; n < compared; ++n)
            if (received[prefix + n] != reference[n]) ++differing;
        std::cout << "rate=" << rate << " buffer_frames=" << bufferFrames
                  << " sent_reference_frames=" << written << " received_frames=" << received.size()
                  << " alignment_prefix_frames=" << prefix << " compared_frames=" << compared
                  << " differing_frames=" << differing << " missing_frames=" << status.missing_frames
                  << " normal=" << dsdpcm::sdk::exactNormal(status) << '\n';
        return compared == reference.size() && differing == 0 && dsdpcm::sdk::exactNormal(status) ? 0 : 1;
    } catch (const std::exception& e) {
        std::cerr << e.what() << '\n';
        return 2;
    }
}
