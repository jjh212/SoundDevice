// DSDPCM Sound Device public v1 consumer example; Windows SDK only.
#pragma once
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include "../audio/Acx/Samples/Shared/PcmContract.h"
#include <algorithm>
#include <chrono>
#include <cstring>
#include <functional>
#include <exception>
#include <map>
#include <stdexcept>
#include <string>
#include <vector>

namespace sdclient {
using namespace sdpcm;
inline void fail(const char* op, DWORD code = GetLastError()) {
    throw std::runtime_error(std::string(op) + " Win32=" + std::to_string(code));
}
inline uint64_t qpc() {
    LARGE_INTEGER t{};
    if (!QueryPerformanceCounter(&t)) fail("QueryPerformanceCounter");
    return static_cast<uint64_t>(t.QuadPart);
}
class Handle {
    HANDLE value_ = nullptr;
public:
    Handle() = default;
    explicit Handle(HANDLE h) : value_(h) {}
    ~Handle() { reset(); }
    Handle(const Handle&) = delete;
    Handle& operator=(const Handle&) = delete;
    HANDLE get() const { return value_; }
    void reset(HANDLE h = nullptr) {
        if (value_ && value_ != INVALID_HANDLE_VALUE) CloseHandle(value_);
        value_ = h;
    }
};
struct Slot {
    OVERLAPPED ov{};
    std::vector<uint8_t> buffer;
    Record record{};
    uint64_t observed = 0;
    bool pending = false;
};
using Consumer = std::function<void(const Record&, uint64_t, const uint8_t*)>;

class Client {
    Handle device_, port_;
    Caps caps_{};
    Input input_{};
    std::vector<Slot> slots_;
    std::map<uint64_t, Slot*> ready_;
    size_t outstanding_ = 0;
    uint64_t nextSeq_ = 0, nextFrame_ = 0;
    uint32_t previousPacket_ = 0;
    Record first_{};
    bool eos_ = false, stopping_ = false, armed_ = false;
    uint64_t aborted_ = 0;
    DWORD firstIoError_ = ERROR_SUCCESS;

    DWORD control(uint32_t code, const Input& input, void* output, DWORD outputBytes) {
        Handle event(CreateEventW(nullptr, TRUE, FALSE, nullptr));
        if (!event.get()) fail("CreateEvent");
        OVERLAPPED ov{};
        // The low bit suppresses IOCP packets for control requests.
        ov.hEvent = reinterpret_cast<HANDLE>(reinterpret_cast<ULONG_PTR>(event.get()) | 1);
        DWORD bytes = 0;
        BOOL ok = DeviceIoControl(device_.get(), code, const_cast<Input*>(&input), sizeof(input),
                                  output, outputBytes, &bytes, &ov);
        if (!ok && GetLastError() != ERROR_IO_PENDING) fail("control");
        if (!GetOverlappedResult(device_.get(), &ov, &bytes, TRUE)) fail("control completion");
        return bytes;
    }
    bool post(Slot& s, bool initial) {
        if (s.pending) throw std::runtime_error("duplicate request ownership");
        s.ov = {};
        DWORD bytes = 0;
        s.pending = true;
        ++outstanding_;
        BOOL ok = DeviceIoControl(device_.get(), Receive, &input_, sizeof(input_),
                                  s.buffer.data(), static_cast<DWORD>(s.buffer.size()),
                                  &bytes, &s.ov);
        if (ok || GetLastError() == ERROR_IO_PENDING) return true;
        DWORD err = GetLastError();
        s.pending = false;
        --outstanding_;
        if (!initial && status().state >= StateDraining) return false;
        fail("RECEIVE submission", err);
        return false;
    }
    static bool sameFormat(const Record& a, const Record& b) {
        return a.sample_rate_hz == b.sample_rate_hz && a.channels == b.channels &&
            a.container_bits == b.container_bits && a.valid_bits == b.valid_bits &&
            a.block_align == b.block_align && a.encoding == b.encoding &&
            a.channel_mask == b.channel_mask && a.avg_bytes_per_sec == b.avg_bytes_per_sec;
    }
    void validate(Slot& s, DWORD bytes) {
        if (bytes < sizeof(Record) || bytes > s.buffer.size())
            throw std::runtime_error("invalid RECEIVE length");
        std::memcpy(&s.record, s.buffer.data(), sizeof(Record));
        const auto& h = s.record;
        if (h.version != Version || h.header_bytes != sizeof(Record) ||
            h.session_id != input_.session_id || h.qpc_frequency != caps_.qpc_frequency ||
            !h.p1_qpc || h.p1_qpc > s.observed || (h.flags & ~Eos) ||
            h.reserved0 || h.reserved1 || h.payload_bytes > caps_.max_payload_bytes ||
            uint64_t(sizeof(Record)) + h.payload_bytes != bytes ||
            !h.sample_rate_hz || !h.channels || !h.container_bits ||
            h.container_bits % 8 || !h.valid_bits || h.valid_bits > h.container_bits ||
            !h.block_align || uint64_t(h.channels) * h.container_bits / 8 != h.block_align ||
            uint64_t(h.sample_rate_hz) * h.block_align != h.avg_bytes_per_sec ||
            uint64_t(h.frame_count) * h.block_align != h.payload_bytes ||
            (!h.payload_bytes && !(h.flags & Eos)) ||
            (h.encoding != 1 && h.encoding != 3) ||
            (h.encoding == 3 && (h.valid_bits != h.container_bits ||
                 (h.container_bits != 32 && h.container_bits != 64))) ||
            h.record_seq < nextSeq_ || h.record_seq - nextSeq_ >= slots_.size())
            throw std::runtime_error("invalid RECEIVE header/format/sequence");
    }
    void deliver(const Consumer& consume) {
        for (;;) {
            auto it = ready_.find(nextSeq_);
            if (it == ready_.end()) break;
            Slot& slot = *it->second;
            const auto& h = slot.record;
            if (eos_ || h.first_frame != nextFrame_ ||
                nextSeq_ == sdpcm::Unknown || nextFrame_ > sdpcm::Unknown - h.frame_count ||
                (nextSeq_ && (h.acx_packet != uint32_t(previousPacket_ + 1) ||
                              !sameFormat(first_, h))))
                throw std::runtime_error("PCM discontinuity, format change or record after EOS");
            if (!nextSeq_) first_ = h;
            // Consumer sees actual MDL bytes in logical sequence, not completion order.
            consume(h, slot.observed, slot.buffer.data() + sizeof(Record));
            previousPacket_ = h.acx_packet;
            nextFrame_ += h.frame_count;
            ++nextSeq_;
            eos_ = (h.flags & Eos) != 0;
            ready_.erase(it);
            if (!stopping_ && !eos_) post(slot, false);
        }
    }
public:
    Client() {
        device_.reset(CreateFileW(DevicePath, GENERIC_READ | GENERIC_WRITE, 0, nullptr,
                                  OPEN_EXISTING, FILE_FLAG_OVERLAPPED, nullptr));
        if (device_.get() == INVALID_HANDLE_VALUE) fail("CreateFile Sound Device");
        port_.reset(CreateIoCompletionPort(device_.get(), nullptr, 1, 1));
        if (!port_.get()) fail("CreateIoCompletionPort");
        Input query{Version, sizeof(Input), 0};
        if (control(GetCaps, query, &caps_, sizeof(caps_)) != sizeof(caps_))
            throw std::runtime_error("GET_CAPS size");
        LARGE_INTEGER freq{};
        if (!QueryPerformanceFrequency(&freq) || caps_.qpc_frequency != uint64_t(freq.QuadPart) ||
            caps_.version != Version || caps_.struct_bytes != sizeof(Caps) || !caps_.session_id ||
            !caps_.max_payload_bytes || caps_.max_payload_bytes > 1024 * 1024 ||
            caps_.max_pending_requests < 2 || caps_.min_arm_credits != 2 || caps_.reserved ||
            caps_.max_retained_output_bytes < 2ull * (sizeof(Record) + caps_.max_payload_bytes))
            throw std::runtime_error("GET_CAPS ABI/QPC/resource limits");
        input_ = {Version, sizeof(Input), caps_.session_id};
    }
    Client(const Client&) = delete;
    Client& operator=(const Client&) = delete;
    ~Client() {
        // Never free OVERLAPPED storage while the I/O manager can still access it.
        if (outstanding_) {
            CancelIoEx(device_.get(), nullptr);
            while (outstanding_) {
                DWORD bytes = 0; ULONG_PTR key = 0; OVERLAPPED* ov = nullptr;
                GetQueuedCompletionStatus(port_.get(), &bytes, &key, &ov, INFINITE);
                if (!ov) std::terminate();
                auto it = std::find_if(slots_.begin(), slots_.end(), [&](const Slot& s){return &s.ov == ov;});
                if (it == slots_.end() || !it->pending) std::terminate();
                it->pending = false;
                --outstanding_;
            }
        }
    }
    const Caps& caps() const { return caps_; }
    uint64_t records() const { return nextSeq_; }
    uint64_t frames() const { return nextFrame_; }
    uint64_t aborted() const { return aborted_; }
    bool eosSeen() const { return eos_; }
    Status status() {
        Status s{};
        if (control(GetStatus, input_, &s, sizeof(s)) != sizeof(s) ||
            s.version != Version || s.struct_bytes != sizeof(s) || s.session_id != input_.session_id ||
            s.state > StateFault || s.reason > ReasonClientCancel ||
            s.status_flags || s.reserved || s.published_frames > s.accepted_frames ||
            s.published_records > s.accepted_records)
            throw std::runtime_error("GET_STATUS ABI");
        return s;
    }
    void prepare(unsigned requestedCredits = 6) {
        if (!slots_.empty()) throw std::runtime_error("already prepared");
        size_t bytes = sizeof(Record) + caps_.max_payload_bytes;
        uint64_t cap = std::min<uint64_t>(caps_.max_pending_requests,
                                         caps_.max_retained_output_bytes / bytes);
        // Keep one slot of headroom if available: a completion can become observable
        // before its driver-side in-flight accounting has retired.
        if (cap > 2) --cap;
        unsigned count = static_cast<unsigned>(std::min<uint64_t>(requestedCredits, cap));
        if (count < caps_.min_arm_credits) throw std::runtime_error("insufficient credits");
        slots_.resize(count);
        for (auto& s : slots_) s.buffer.resize(bytes);
        for (auto& s : slots_) post(s, true);
    }
    void arm() {
        if (armed_ || slots_.empty()) throw std::runtime_error("ARM order");
        auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(2);
        for (;;) {
            auto s = status();
            if (s.state != StateOpen) throw std::runtime_error("pre-ARM state");
            if (s.pending_requests >= slots_.size()) break;
            if (std::chrono::steady_clock::now() >= deadline)
                throw std::runtime_error("preposted credits not queued");
            Sleep(1); // startup only; no data-path polling
        }
        if (control(Arm, input_, nullptr, 0) != 0) throw std::runtime_error("ARM length");
        armed_ = true;
    }
    bool pump(DWORD timeoutMs, const Consumer& consume) {
        DWORD bytes = 0; ULONG_PTR key = 0; OVERLAPPED* ov = nullptr;
        BOOL ok = GetQueuedCompletionStatus(port_.get(), &bytes, &key, &ov, timeoutMs);
        DWORD err = ok ? ERROR_SUCCESS : GetLastError();
        uint64_t observed = ok && ov ? qpc() : 0; // actual successful P2 observation
        if (!ov) {
            if (!ok && err == WAIT_TIMEOUT) return false;
            fail("IOCP wait", err);
        }
        if (key != 1) throw std::runtime_error("unexpected IOCP key");
        auto it = std::find_if(slots_.begin(), slots_.end(), [&](const Slot& s){return &s.ov == ov;});
        if (it == slots_.end() || !it->pending) throw std::runtime_error("unexpected completion");
        it->pending = false;
        --outstanding_;
        if (!ok) {
            if (bytes) throw std::runtime_error("failure completion returned payload");
            if (err == ERROR_OPERATION_ABORTED ||
                (err == ERROR_INVALID_STATE && status().state >= StateDraining)) ++aborted_;
            else if (firstIoError_ == ERROR_SUCCESS) firstIoError_ = err;
            return true;
        }
        it->observed = observed;
        validate(*it, bytes);
        if (!ready_.emplace(it->record.record_seq, &*it).second)
            throw std::runtime_error("duplicate record");
        deliver(consume);
        return true;
    }
    Status stopAndDrain(const Consumer& consume) {
        stopping_ = true;
        if (control(Stop, input_, nullptr, 0) != 0) throw std::runtime_error("STOP length");
        while (outstanding_) {
            if (!pump(5000, consume)) throw std::runtime_error("terminal completion timeout");
        }
        auto s = status();
        if (firstIoError_ != ERROR_SUCCESS) fail("RECEIVE completion", firstIoError_);
        if (!ready_.empty() || s.state < StateEnded || s.pending_requests || s.in_flight_requests ||
            s.published_records != nextSeq_ || s.published_frames != nextFrame_ ||
            (s.state == StateEnded && (!eos_ || s.reason != ReasonEos)) ||
            (s.state != StateEnded && eos_))
            throw std::runtime_error("terminal state/prefix mismatch");
        return s; // caller must reject StateFault and check expected record/frame totals
    }
};
inline bool exactNormal(const Status& s) {
    return (s.state == StateEnded || s.state == StateStopped) &&
           s.accepted_records == s.published_records &&
           s.accepted_frames == s.published_frames &&
           s.first_missing_frame == sdpcm::Unknown && s.missing_frames == 0;
}
}
