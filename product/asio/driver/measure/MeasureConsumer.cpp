#define NOMINMAX
#include "WinTransport.h"
#include "Measure.h"
#include <iostream>
#include <string>
#include <string_view>

using namespace sd::asio_supply;

struct Row {
    uint64_t epoch{}, seq{}, first{}, frequency{}, qpc{};
    uint32_t rate{}, frames{}, flags{};
    Span span{};
    bool exact{};
};

int wmain(int argc, wchar_t** argv) {
    const bool dsd = argc == 7 && std::wstring_view(argv[6]) == L"dsd";
    if (argc != 4 && argc != 6 && !dsd) return 2;
    const auto encoding = dsd ? Encoding::dsdLsb1 : Encoding::pcm32le;
    const auto rate = unsigned(std::stoul(argv[1]));
    const auto h = unsigned(std::stoul(argv[2]));
    const auto sec = unsigned(std::stoul(argv[3]));
    const auto expectedEpoch = argc >= 6 ? std::stoull(argv[4]) : 0;
    const auto hostPid = argc >= 6 ? std::stoul(argv[5]) : 0;
    if (!sd::asio_capture::validHostFrames(rate, h, encoding) ||
        (sec != 2 && sec != 30 && sec != 35 && sec != 180)) return 2;

    const auto capacity = uint64_t(rate) * (sec + 10) + 8192;
    std::vector<Row> rows((capacity + h - 1) / h);
    const auto byteCount = [dsd](uint64_t units) {return dsd ? units/4 : units*8;};
    std::vector<std::byte> bytes(byteCount(capacity));
    LARGE_INTEGER frequency{};
    if (!QueryPerformanceFrequency(&frequency)) return 2;
    std::ofstream meta("ConsumerMeta.txt");
    if (!meta) return 1;
    meta << "consumer_pid=" << GetCurrentProcessId() << "\nfrequency=" << frequency.QuadPart
         << "\nexpected_rate=" << rate << "\nencoding=" << (dsd?"dsd-lsb1":"pcm32le") << "\nevidence_pcm_capacity_bytes=" << bytes.size()
         << "\nevidence_record_capacity=" << rows.size()
         << "\nevidence_span_capacity=" << rows.size() << '\n';
    meta.flush();

    sd::asio_win::Consumer consumer;
    if (!consumer.open(30000, hostPid, false, encoding)) {
        meta << "open_failed=1\nformat_refused=" << consumer.refused() << '\n';
        return 1;
    }
    meta << "data_write_mapping_denied=1\n";
    meta.flush();

    Record record;
    uint64_t frames = 0, records = 0, firstFrame = 0, firstSequence = 0, epoch = 0;
    uint32_t actualRate = 0;
    bool terminal = false, normal = false, valid = true;
    auto last = GetTickCount64();
    for (;;) {
        const auto result = consumer.pop(record);
        const auto qpc = tick();
        if (result == QueueResult::empty) {
            if (consumer.peerExited() || GetTickCount64() - last > 5000) {
                meta << "receive_timeout_or_peer_exit=1\n";
                break;
            }
            consumer.wait(20);
            continue;
        }
        if (result == QueueResult::terminal) {
            terminal = true;
            normal = consumer.normalEnd();
            break;
        }
        if (result != QueueResult::ok || records >= rows.size() || record.frames > capacity - frames) {
            meta << "invalid_record_or_capacity_exceeded=1\n";
            break;
        }
        last = GetTickCount64();
        if (records == 0) {
            firstFrame = record.firstFrame;
            firstSequence = record.seq;
            epoch = record.epoch;
            actualRate = record.rate;
        }
        const auto& span = record.spans[0];
        const bool exact = record.rate == rate && record.hostFrames == h && record.frames == h &&
            record.frequency == uint64_t(frequency.QuadPart) && record.epoch == epoch &&
            (!expectedEpoch || epoch == expectedEpoch) && firstFrame % h == 0 &&
            firstFrame / h == firstSequence && record.firstFrame - firstFrame == frames &&
            record.seq - firstSequence == records && span.p1Qpc <= qpc;
        rows[records++] = {record.epoch, record.seq, record.firstFrame, record.frequency,
                           qpc, record.rate, record.frames, record.flags, span, exact};
        std::memcpy(bytes.data() + byteCount(frames), record.pcm.data(), byteCount(record.frames));
        frames += record.frames;
        valid = valid && exact;
    }
    // Write the capture after acquisition. Use a local payload offset and the
    // absolute stream position for the independent pattern comparison.
    std::ofstream csv("P2.csv"), spans("P2_spans.csv"), pcm(dsd?"P2.dsd":"P2.pcm", std::ios::binary);
    csv << "epoch,seq,first_frame,frames,frequency,p2_qpc,flags,exact,rate\n";
    spans << "seq,generation,host_offset,frames,host_frames,p1_qpc,proof\n";
    uint64_t offset = 0, mismatches[2]{};
    for (uint64_t index = 0; index < records; ++index) {
        auto& row = rows[index];
        for (uint32_t i = 0; i < (dsd ? row.frames/8 : row.frames); ++i) {
            for (unsigned channel = 0; channel < 2; ++channel) {
                const auto* data = bytes.data() + byteCount(offset);
                uint32_t value{}, expected{};
                if(dsd){
                    value=std::to_integer<uint8_t>(data[i*2+channel]);
                    expected=packedDsdToken(row.first/8+i,channel);
                }else{
                    std::memcpy(&value,data+i*8+channel*4,4);
                    expected=token(row.first+i,channel);
                }
                if (value != expected) {
                    ++mismatches[channel];
                    row.exact = false;
                }
            }
        }
        offset += row.frames;
        const auto& span = row.span;
        spans << row.seq << ',' << span.generation << ',' << span.hostOffset << ',' << span.frames
              << ',' << span.hostFrames << ',' << span.p1Qpc << ',' << span.proof << '\n';
        csv << row.epoch << ',' << row.seq << ',' << row.first << ',' << row.frames << ','
            << row.frequency << ',' << row.qpc << ',' << row.flags << ',' << row.exact << ','
            << row.rate << '\n';
    }
    pcm.write(reinterpret_cast<const char*>(bytes.data()), std::streamsize(byteCount(frames)));
    csv.close();
    spans.close();
    pcm.close();

    const bool ok = terminal && normal && valid && !mismatches[0] && !mismatches[1] &&
        frames > 0 && (sec != 35 || frames >= uint64_t(actualRate) * 30) && csv && spans && pcm;
    meta << "first_frame=" << firstFrame << "\nfirst_sequence=" << firstSequence << "\nepoch=" << epoch
         << "\nactual_rate=" << actualRate << "\nframes=" << frames << "\nrecords=" << records
         << "\nspans=" << records << "\nleft_mismatches=" << mismatches[0]
         << "\nright_mismatches=" << mismatches[1] << "\nterminal=" << terminal
         << "\nnormal=" << normal << "\nresult=" << ok << '\n';
    meta.close();
    std::cout << "P2 rate=" << actualRate << " frames=" << frames << " records=" << records
              << " first_frame=" << firstFrame << " result=" << (ok && meta ? "PASS" : "FAIL") << '\n';
    return ok && meta ? 0 : 1;
}
