#pragma once
// Caller serializes all operations (kernel gLock). No allocation/wait.
namespace sd_d3 {
using Token = unsigned long long;
struct Ownership {
    Token last = 0, active = 0;
    bool revoked = false;
    bool admitWasapi() const noexcept { return active == 0; }
    Token acquireAsio(bool online, unsigned running) noexcept {
        if (!online || running || active || last == ~Token(0)) return 0;
        revoked = false; return active = ++last;
    }
    bool revoke() noexcept { if (!active || revoked) return false; revoked = true; return true; }
    bool release(Token token) noexcept {
        if (!token || token != active) return false;
        active = 0; revoked = false; return true;
    }
};
}
