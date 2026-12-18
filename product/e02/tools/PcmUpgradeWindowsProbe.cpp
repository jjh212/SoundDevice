// STEP 05/06 WASAPI negotiation preflight. No stream is started.
#define wmain ExclusiveMatrixMain
#include "PcmA06ExclusiveMatrixTest.cpp"
#undef wmain

namespace {
struct AudioFormatDeleter {
    void operator()(WAVEFORMATEX* format) const { CoTaskMemFree(format); }
};
using AudioFormat = std::unique_ptr<WAVEFORMATEX, AudioFormatDeleter>;

void writeFormat(std::ostream& out, const char* name, const WAVEFORMATEX& format) {
    out << name << "_rate=" << format.nSamplesPerSec
        << '\n' << name << "_channels=" << format.nChannels
        << '\n' << name << "_container_bits=" << format.wBitsPerSample
        << '\n' << name << "_block_align=" << format.nBlockAlign
        << '\n' << name << "_tag=" << format.wFormatTag << '\n';
    if (format.wFormatTag == WAVE_FORMAT_EXTENSIBLE &&
        format.cbSize >= sizeof(WAVEFORMATEXTENSIBLE) - sizeof(WAVEFORMATEX)) {
        const auto& native = reinterpret_cast<const WAVEFORMATEXTENSIBLE&>(format);
        out << name << "_valid_bits=" << native.Samples.wValidBitsPerSample
            << '\n' << name << "_channel_mask=" << native.dwChannelMask
            << '\n' << name << "_subformat_data1=" << native.SubFormat.Data1 << '\n';
    }
}

ComPtr<IMMDevice> useDefault(IMMDevice* expected) {
    ComPtr<IMMDeviceEnumerator> enumerator;
    hr(CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL,
                        IID_PPV_ARGS(enumerator.GetAddressOf())), "MMDeviceEnumerator");
    ComPtr<IMMDevice> selected;
    hr(enumerator->GetDefaultAudioEndpoint(eRender, eMultimedia, selected.GetAddressOf()),
       "GetDefaultAudioEndpoint multimedia");
    using DeviceId = std::unique_ptr<wchar_t, decltype(&CoTaskMemFree)>;
    wchar_t* raw{};
    hr(expected->GetId(&raw), "explicit endpoint ID");
    const DeviceId expectedId(raw, CoTaskMemFree);
    raw = nullptr;
    hr(selected->GetId(&raw), "default endpoint ID");
    const DeviceId actualId(raw, CoTaskMemFree);
    if (_wcsicmp(expectedId.get(), actualId.get()))
        throw std::runtime_error("default multimedia endpoint is not the matched adapter");
    return selected;
}

int shared(IMMDevice* device, std::ostream& out) {
    const auto audio = activate(device);
    WAVEFORMATEX* allocated{};
    hr(audio->GetMixFormat(&allocated), "GetMixFormat");
    const AudioFormat mix(allocated);
    writeFormat(out, "mix", *mix);

    auto requested = fmt();
    writeFormat(out, "requested", requested.Format);
    allocated = nullptr;
    const auto support = audio->IsFormatSupported(AUDCLNT_SHAREMODE_SHARED, &requested.Format,
                                                  &allocated);
    const AudioFormat closest(allocated);
    api("IsFormatSupported_shared_requested", support);
    if (closest) writeFormat(out, "closest", *closest);

    ComPtr<IAudioClient3> client3;
    if (SUCCEEDED(audio.As(&client3))) {
        UINT32 normal{}, fundamental{}, minimum{}, maximum{};
        const auto period = client3->GetSharedModeEnginePeriod(mix.get(), &normal,
                                                               &fundamental, &minimum, &maximum);
        api("GetSharedModeEnginePeriod_mix", period, normal);
        if (SUCCEEDED(period)) {
            out << "mix_fundamental_frames=" << fundamental << "\nmix_minimum_frames=" << minimum
                << "\nmix_maximum_frames=" << maximum << '\n';
        }
    }
    const auto* use = support == S_OK ? &requested.Format : mix.get();
    const auto initialized = audio->Initialize(AUDCLNT_SHAREMODE_SHARED,
        AUDCLNT_STREAMFLAGS_EVENTCALLBACK, 0, 0, use, nullptr);
    api("Initialize_shared_event", initialized);
    hr(initialized, "Initialize shared/event");
    writeFormat(out, "initialized_app", *use);

    UINT32 frames{};
    hr(audio->GetBufferSize(&frames), "GetBufferSize");
    out << "app_buffer_frames=" << frames << '\n';
    UINT32 currentFrames{};
    if (client3) {
        allocated = nullptr;
        const auto current = client3->GetCurrentSharedModeEnginePeriod(&allocated, &currentFrames);
        const AudioFormat currentMix(allocated);
        api("GetCurrentSharedModeEnginePeriod", current, currentFrames);
        if (SUCCEEDED(current) && currentMix) writeFormat(out, "current_engine", *currentMix);
    }
    const bool highRate = support == S_OK && mix->nSamplesPerSec == FS;
    out << "requested_high_rate_preflight=" << (highRate ? "MATCH" : "UNCONFIRMED")
        << "\nindependent_receive=NOT_RUN\n";
    return highRate ? 0 : 1;
}
}

int wmain(int argc, wchar_t** argv) {
    if (argc != 5) {
        std::cerr << "Usage: PcmUpgradeWindowsProbe NEW_DIRECTORY exclusive|app-shared|default-shared ADAPTER_INSTANCE RATE\n";
        return 2;
    }
    const std::wstring route = argv[2];
    if (route != L"exclusive" && route != L"app-shared" && route != L"default-shared") return 2;
    try {
        FS = parseUInt(argv[4]);
        if (FS != 705600 && FS != 768000) return 2;
        const HRESULT co = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
        hr(co, "CoInitializeEx");
        struct ComLifetime { ~ComLifetime() { CoUninitialize(); } } com;
        const fs::path dir = argv[1];
        if (!fs::create_directories(dir)) throw std::runtime_error("new output directory required");
        std::ofstream log(dir / L"Negotiation.txt");
        if (!log) throw std::runtime_error("could not write negotiation evidence");
        negotiation = &log;
        try {
            const auto endpoint = selectEndpoint(argv[3], dir);
            const auto target = route == L"default-shared" ? useDefault(endpoint.Get()) : endpoint;
            log << "route=" << (route == L"exclusive" ? "exclusive" :
                route == L"app-shared" ? "app-shared" : "default-shared-multimedia") << '\n';
            ContainerBits = ValidBits = 32;
            Encoding = 1;
            ALIGN = 8;
            if (route != L"exclusive") return shared(target.Get(), log);

            const auto requested = fmt();
            writeFormat(log, "requested", requested.Format);
            const auto frames = (68ull * FS + 24000) / 48000;
            const auto duration = static_cast<REFERENCE_TIME>((frames * 10000000 + FS / 2) / FS);
            log << "requested_frames=" << frames << '\n';
            const auto stream = open(target.Get(), duration);
            log << "initialized_rate=" << FS << "\nnegotiated_frames=" << stream.n
                << "\nindependent_receive=NOT_RUN\n";
            return 0;
        } catch (const std::exception& error) {
            log << "error=" << error.what() << '\n';
            throw;
        }
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 2;
    }
}

