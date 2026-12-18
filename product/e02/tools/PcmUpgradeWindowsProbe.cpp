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


// Capture one isolated synthetic route. Native P1 trace is enabled only in
// the test package, while P2 uses the unchanged public PCM client.
int capture(const Opened& stream, bool sharedMode, unsigned mixRate,
            const fs::path& dir, std::ostream& log, unsigned requestedRate) {
    LARGE_INTEGER frequency{};
    if (!QueryPerformanceFrequency(&frequency) || frequency.QuadPart <= 0)
        throw std::runtime_error("QPC frequency unavailable");
    freq = frequency.QuadPart;
    const uint64_t duration = uint64_t(freq) * 32;
    const uint64_t capacity = uint64_t(FS) * 45 + stream.n * 4ull;
    const uint32_t seed = 0xa5a5a5a5u ^ 0x01020305u;

    Handle ready;
    ready.h = CreateEventW(nullptr, FALSE, FALSE, nullptr);
    if (!ready.h) win(GetLastError(), "CreateEvent render");
    hr(stream.c->SetEventHandle(ready.h), "SetEventHandle");
    ComPtr<IAudioRenderClient> render;
    hr(stream.c->GetService(IID_PPV_ARGS(render.GetAddressOf())), "IAudioRenderClient");
    Trace trace(G2, dir / L"P1.etl");
    sdclient::Client receiver;
    receiver.prepare(7);
    receiver.arm();

    std::vector<uint8_t> p0, p2;
    p0.reserve(size_t(capacity) * ALIGN);
    const uint64_t expectedRate = sharedMode ? mixRate : FS;
    // Reserve for native stereo samples and regular PCM contract record headers.
    p2.reserve(size_t(expectedRate * 45 * 9));
    std::atomic<uint64_t> first{}, last{};
    std::atomic<bool> done{}, cancel{};
    std::exception_ptr producerError, receiverError;
    uint32_t submitted = 0, signal = 0;
    HRESULT startResult = E_PENDING, stopResult = E_PENDING;
    std::thread producer([&] {
        const auto com = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
        bool playing = false;
        HANDLE mmcss{};
        try {
            hr(com, "producer COM");
            DWORD task{};
            mmcss = AvSetMmThreadCharacteristicsW(L"Pro Audio", &task);
            if (!mmcss) win(GetLastError(), "producer MMCSS");
            auto send = [&](bool silence) {
                UINT32 n = stream.n;
                if (sharedMode) {
                    UINT32 padding{};
                    hr(stream.c->GetCurrentPadding(&padding), "GetCurrentPadding");
                    if (padding > n) throw std::runtime_error("invalid render padding");
                    n -= padding;
                }
                if (!n) return;
                if (submitted + n > capacity) throw std::runtime_error("render capacity exceeded");
                BYTE* data{};
                hr(render->GetBuffer(n, &data), "render GetBuffer");
                if (silence) std::memset(data, 0, size_t(n) * ALIGN);
                else for (UINT32 i = 0; i < n; ++i) sampleFrame(data + size_t(i) * ALIGN, submitted + i, seed);
                const auto size = p0.size();
                append(p0, data, size_t(n) * ALIGN);
                const auto result = render->ReleaseBuffer(n, 0);
                if (FAILED(result)) {
                    p0.resize(size);
                    hr(result, "render ReleaseBuffer");
                }
                submitted += n;
                if (!silence) signal += n;
            };
            auto wait = [&] {
                if (WaitForSingleObject(ready.h, 3000) != WAIT_OBJECT_0 || cancel.load())
                    throw std::runtime_error("render event timed out or receiver stopped");
            };
            send(false);
            startResult = stream.c->Start();
            hr(startResult, "Start");
            playing = true;
            while (!first.load() || last.load() - first.load() < duration) {
                wait();
                send(false);
            }
            for (int i = 0; i < 2; ++i) {
                wait();
                send(true);
            }
            wait();
            stopResult = stream.c->Stop();
            playing = false;
            hr(stopResult, "Stop");
        } catch (...) {
            producerError = std::current_exception();
            if (playing) stream.c->Stop();
        }
        if (mmcss) AvRevertMmThreadCharacteristics(mmcss);
        if (SUCCEEDED(com)) CoUninitialize();
        done = true;
    });

    sdclient::Consumer receive = [&](const sdpcm::Record& record, uint64_t time, const uint8_t* data) {
        if (p2.size() + sizeof(time) + sizeof(record) + record.payload_bytes > expectedRate * 45 * 12)
            throw std::runtime_error("receive capacity exceeded");
        append(p2, &time, sizeof(time));
        append(p2, &record, sizeof(record));
        append(p2, data, record.payload_bytes);
        if (record.frame_count) {
            last = time;
            uint64_t zero{};
            first.compare_exchange_strong(zero, time);
        }
    };
    sdpcm::Status terminal{};
    bool validTerminal = false;
    try {
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(45);
        while (!done.load()) {
            receiver.pump(100, receive);
            if (std::chrono::steady_clock::now() > deadline)
                throw std::runtime_error("capture deadline exceeded");
        }
        terminal = receiver.stopAndDrain(receive);
        validTerminal = true;
    } catch (...) {
        receiverError = std::current_exception();
        cancel = true;
    }
    producer.join();
    trace.stop();
    save(dir / L"P0.bin", p0.data(), p0.size());
    save(dir / L"P2.bin", p2.data(), p2.size());
    if (validTerminal) save(dir / L"TerminalStatus.bin", &terminal, sizeof(terminal));
    log << "start_hresult=0x" << std::hex << uint32_t(startResult)
        << "\nstop_hresult=0x" << uint32_t(stopResult) << std::dec
        << "\nsubmitted_frames=" << submitted << "\nsignal_frames=" << signal << "\n";
    const auto observed = last.load() - first.load();
    const bool ran = !producerError && !receiverError && first && observed >= 30 * uint64_t(freq);
    const auto p1 = loadP1(dir / L"P1.etl", receiver.caps().session_id);
    std::ofstream verdict(dir / L"CaptureVerdict.txt");
    verdict << "first_p2_qpc=" << first << "\nlast_p2_qpc=" << last << "\nqpc_frequency=" << freq
            << "\nreceive_window_pass=" << ran << "\n";
    if (!sharedMode) {
        ActualH = stream.n;
        const bool exact = compare(p1, p2, terminal, trace.lost, signal, seed,
                                   submitted, dir, ran, validTerminal, p0);
        verdict << "requested_rate=" << FS << "\nnative_rate=" << FS
                << "\nP1_P2=" << (exact ? "PASS" : "HOLD_OR_FAIL") << '\n';
        return exact ? 0 : 1;
    }

    // The shared mixer may alter the application PCM. Use the independently
    // observed ACX packet bytes and native P1 payload as the device-input boundary.
    uint32_t nativeH = 0;
    bool packetConflict = false;
    for (const auto& boundary : p1.boundary) {
        const auto bytes = boundary[17], align = boundary[18];
        if (!boundary[25] || !bytes || !align || bytes % align) continue;
        const auto h = bytes / align;
        if (nativeH && h != nativeH) packetConflict = true;
        nativeH = h;
    }
    uint32_t nativeRate = 0;
    uint64_t seq = 0, frames = 0, missing = 0, duplicate = 0, invalid = 0;
    uint64_t mismatches[2]{};
    std::ofstream timeline(dir / L"P2_observations.csv");
    timeline << "record_seq,first_frame,frames,rate,packet_frames,p1_qpc,p2_qpc,flags\n";
    for (size_t offset = 0; offset < p2.size();) {
        uint64_t qpc{};
        sdpcm::Record record{};
        if (p2.size() - offset < sizeof(qpc) + sizeof(record)) {
            ++invalid;
            break;
        }
        std::memcpy(&qpc, p2.data() + offset, sizeof(qpc));
        offset += sizeof(qpc);
        std::memcpy(&record, p2.data() + offset, sizeof(record));
        offset += sizeof(record);
        if (record.payload_bytes > p2.size() - offset) {
            ++invalid;
            break;
        }
        if (record.first_frame > frames) missing += record.first_frame - frames;
        if (record.first_frame < frames) duplicate += frames - record.first_frame;
        if (!nativeRate) nativeRate = record.sample_rate_hz;
        const auto match = p1.records.find(record.record_seq);
        if (match == p1.records.end() || record.record_seq != seq || record.sample_rate_hz != nativeRate ||
            record.channels != 2 || !record.block_align || record.block_align % 2 ||
            record.block_align / 2 != record.container_bits / 8 ||
            record.frame_count * uint64_t(record.block_align) != record.payload_bytes ||
            (record.frame_count ? record.frame_count != nativeH : !(record.flags & sdpcm::Eos)) ||
            record.p1_qpc > qpc) {
            ++invalid;
        } else {
            const auto& native = match->second;
            if (std::memcmp(&record, &native.header, sizeof(record)) ||
                native.payload.size() != record.payload_bytes) {
                ++invalid;
            } else {
                const auto width = record.block_align / 2;
                for (uint32_t frame = 0; frame < record.frame_count; ++frame) {
                    for (uint32_t channel = 0; channel < 2; ++channel) {
                        const auto index = size_t(frame) * record.block_align + channel * width;
                        if (std::memcmp(native.payload.data() + index, p2.data() + offset + index, width))
                            ++mismatches[channel];
                    }
                }
            }
        }
        timeline << record.record_seq << ',' << record.first_frame << ',' << record.frame_count
                 << ',' << record.sample_rate_hz << ',' << nativeH << ',' << record.p1_qpc << ','
                 << qpc << ',' << record.flags << '\n';
        frames += record.frame_count;
        offset += record.payload_bytes;
        ++seq;
    }
    timeline.close();
    const bool exact = ran && nativeRate && frames >= uint64_t(nativeRate) * 30 && nativeH &&
        !packetConflict && !missing && !duplicate && !invalid && !mismatches[0] && !mismatches[1] &&
        !trace.lost && !p1.malformed && !p1.boundaryMalformed && validTerminal &&
        sdclient::exactNormal(terminal) && frames == terminal.accepted_frames &&
        seq == terminal.accepted_records && seq == p1.records.size() && timeline;
    const bool high = exact && mixRate == requestedRate && nativeRate == requestedRate;
    verdict << "requested_rate=" << requestedRate << "\nmix_rate=" << mixRate << "\nnative_rate=" << nativeRate
            << "\nH=" << nativeH << "\nreceived_frames=" << frames
            << "\nleft_mismatches=" << mismatches[0] << "\nright_mismatches=" << mismatches[1]
            << "\nmissing_frames=" << missing << "\nduplicate_frames=" << duplicate
            << "\ninvalid_or_unmatched_records=" << invalid << "\netw_lost=" << trace.lost
            << "\nterminal_status_valid=" << validTerminal
            << "\nterminal_normal=" << (validTerminal && sdclient::exactNormal(terminal))
            << "\nP1_P2=" << (exact ? "PASS" : "HOLD_OR_FAIL")
            << "\nrequested_high_rate=" << (high ? "PASS" : "HOLD_OR_FAIL") << '\n';
    return high ? 0 : 1;
}

int shared(IMMDevice* device, std::ostream& out, const fs::path& dir, bool runCapture) {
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
    if (runCapture) {
        const bool extensible = use->wFormatTag == WAVE_FORMAT_EXTENSIBLE &&
            use->cbSize >= sizeof(WAVEFORMATEXTENSIBLE) - sizeof(WAVEFORMATEX);
        const auto* native = extensible ? reinterpret_cast<const WAVEFORMATEXTENSIBLE*>(use) : nullptr;
        const auto supported = native ? IsEqualGUID(native->SubFormat, PCM_GUID) ||
            IsEqualGUID(native->SubFormat, FLOAT_GUID) :
            use->wFormatTag == WAVE_FORMAT_PCM || use->wFormatTag == WAVE_FORMAT_IEEE_FLOAT;
        if (!supported || use->nChannels != 2 ||
            !(use->wBitsPerSample == 16 || use->wBitsPerSample == 24 || use->wBitsPerSample == 32) ||
            use->nBlockAlign != use->wBitsPerSample / 4)
            throw std::runtime_error("initialized shared app format unsupported by the stimulus");
        ContainerBits = use->wBitsPerSample;
        ValidBits = native ? native->Samples.wValidBitsPerSample : ContainerBits;
        ALIGN = use->nBlockAlign;
        Encoding = (native ? IsEqualGUID(native->SubFormat, FLOAT_GUID) :
            use->wFormatTag == WAVE_FORMAT_IEEE_FLOAT) ? 3 : 1;
        const auto requestRate = FS;
        FS = use->nSamplesPerSec;
        out << "shared_requested_trial_rate=" << requestRate << '\n';
        return capture({audio, frames, 0}, true, mix->nSamplesPerSec, dir, out, requestRate);
    }
    const bool highRate = support == S_OK && mix->nSamplesPerSec == FS;
    out << "requested_high_rate_preflight=" << (highRate ? "MATCH" : "UNCONFIRMED")
        << "\nindependent_receive=NOT_RUN\n";
    return highRate ? 0 : 1;
}
int snapshot(const fs::path& dir, const wchar_t* instance) {
    if (!fs::create_directories(dir)) throw std::runtime_error("new snapshot directory required");
    const auto target = selectEndpoint(instance, dir);
    std::ofstream out(dir / L"AudioSettings.txt");
    if (!out) throw std::runtime_error("could not record audio settings");
    auto describe = [&](IMMDevice* device, const char* label) {
        wchar_t* rawId{};
        hr(device->GetId(&rawId), "endpoint ID");
        const std::unique_ptr<wchar_t, decltype(&CoTaskMemFree)> id(rawId, CoTaskMemFree);
        const int size = WideCharToMultiByte(CP_UTF8, 0, rawId, -1, nullptr, 0, nullptr, nullptr);
        if (size <= 0) throw std::runtime_error("endpoint ID encoding");
        std::string value(size, '\0');
        if (!WideCharToMultiByte(CP_UTF8, 0, rawId, -1, value.data(), size, nullptr, nullptr))
            throw std::runtime_error("endpoint ID encoding");
        value.pop_back();
        out << label << "_id=" << value << '\n';
        const auto client = activate(device);
        WAVEFORMATEX* rawFormat{};
        hr(client->GetMixFormat(&rawFormat), "GetMixFormat for snapshot");
        const AudioFormat mix(rawFormat);
        writeFormat(out, label, *mix);
        ComPtr<IPropertyStore> properties;
        hr(device->OpenPropertyStore(STGM_READ, properties.GetAddressOf()), "audio properties");
        PROPVARIANT valueProp{};
        PropVariantInit(&valueProp);
        constexpr PROPERTYKEY deviceFormatKey{{0xf19f064d,0x082c,0x4e27,{0xbc,0x73,0x68,0x82,0xa1,0xbb,0x8e,0x4c}},0};
        const auto propStatus = properties->GetValue(deviceFormatKey, &valueProp);
        out << label << "_device_format_status=" << uint32_t(propStatus) << '\n';
        if (SUCCEEDED(propStatus) && valueProp.vt == VT_BLOB && valueProp.blob.pBlobData) {
            out << label << "_device_format_hex=" << std::hex << std::setfill('0');
            for (ULONG i = 0; i < valueProp.blob.cbSize; ++i)
                out << std::setw(2) << unsigned(valueProp.blob.pBlobData[i]);
            out << std::dec << '\n';
        }
        PropVariantClear(&valueProp);
    };
    describe(target.Get(), "sound_device");
    ComPtr<IMMDeviceEnumerator> enumerator;
    hr(CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL,
                        IID_PPV_ARGS(enumerator.GetAddressOf())), "MMDeviceEnumerator");
    const char* names[]{"default_console", "default_multimedia", "default_communications"};
    for (int role = 0; role < 3; ++role) {
        ComPtr<IMMDevice> device;
        const auto result = enumerator->GetDefaultAudioEndpoint(eRender, ERole(role), device.GetAddressOf());
        out << names[role] << "_status=" << uint32_t(result) << '\n';
        if (SUCCEEDED(result)) describe(device.Get(), names[role]);
    }
    return out ? 0 : 2;
}

}

int wmain(int argc, wchar_t** argv) {
    if (argc == 4 && std::wstring(argv[2]) == L"--snapshot") {
        const auto initialized = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
        if (FAILED(initialized)) return 2;
        int result = 2;
        try { result = snapshot(argv[1], argv[3]); }
        catch (const std::exception& error) { std::cerr << error.what() << '\n'; }
        CoUninitialize();
        return result;
    }
    const bool runCapture = argc == 7 && std::wstring(argv[6]) == L"--capture-synthetic";
    if (argc != 6 && !runCapture) {
        std::cerr << "Usage: PcmUpgradeWindowsProbe NEW_DIRECTORY exclusive|app-shared|default-shared ADAPTER_INSTANCE RATE BITS [--capture-synthetic]\n";
        return 2;
    }
    const std::wstring route = argv[2];
    if (route != L"exclusive") return 2;
    try {
        FS = parseUInt(argv[4]);
        if (FS != 705600 && FS != 768000) return 2;
        const auto bits = parseUInt(argv[5]);
        if (bits != 16 && bits != 24 && bits != 32) return 2;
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
            ContainerBits = ValidBits = static_cast<USHORT>(bits);
            Encoding = 1;
            ALIGN = bits / 4;
            if (route != L"exclusive") return shared(target.Get(), log, dir, runCapture);

            const auto requested = fmt();
            writeFormat(log, "requested", requested.Format);
            const auto frames = (68ull * FS + 24000) / 48000;
            const auto duration = static_cast<REFERENCE_TIME>((frames * 10000000 + FS / 2) / FS);
            log << "requested_frames=" << frames << '\n';
            const auto stream = open(target.Get(), duration);
            if (runCapture) return capture(stream, false, FS, dir, log, FS);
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


