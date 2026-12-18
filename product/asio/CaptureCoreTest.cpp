#include "CaptureCore.h"
#include <cstdlib>
#include <iostream>
#include <memory>
using namespace sd::asio_capture;
#define CHECK(x) do { if (!(x)) { std::cerr << "FAIL line " << __LINE__ << '\n'; std::exit(1); } } while (false)
int main() {
    auto c = std::make_unique<Core>();
    Block b; Ticket t, u;
    std::array<std::byte, 128 * 4> l{}, r{};
    for (std::size_t i=0;i<l.size();++i) { l[i]=std::byte(i&255); r[i]=std::byte((i*7+9)&255); }
    CHECK(c->start(1,48000,128));
    CHECK(c->begin(1,t)); CHECK(!c->pop(b));
    CHECK(c->complete(t,Proof::prefill,100,l,r));
    CHECK(c->begin(0,u)); CHECK(c->pop(b));
    CHECK(b.ticket.generation==0 && b.firstFrame==0 && b.qpc==100 && b.frames==128);
    for(std::size_t i=0;i<128;++i) {
        CHECK(std::memcmp(b.pcm.data()+8*i,l.data()+4*i,4)==0);
        CHECK(std::memcmp(b.pcm.data()+8*i+4,r.data()+4*i,4)==0);
    }
    CHECK(!c->pop(b));
    CHECK(c->complete(u,Proof::terminalRelease,101,l,r));
    CHECK(c->finish()); CHECK(!c->start(2,48000,128));
    CHECK(c->pop(b) && b.firstFrame==128 && b.ticket.generation==1); CHECK(!c->pop(b));
    CHECK(c->start(2,48000,128)); CHECK(c->begin(0,u));
    CHECK(!c->complete(t,Proof::explicitCompletion,1,l,r)); CHECK(c->fault()==Fault::ownership);
    CHECK(!c->finish());
    CHECK(c->start(3,48000,128)); CHECK(c->begin(0,t)); CHECK(c->begin(1,u));
    CHECK(!c->complete(u,Proof::explicitCompletion,1,l,r)); CHECK(c->fault()==Fault::order); CHECK(!c->finish());
    CHECK(c->start(4,48000,128)); CHECK(c->begin(0,t));
    CHECK(!c->complete(t,Proof::explicitCompletion,1,{l.data(),l.size()-1},r)); CHECK(c->fault()==Fault::size); CHECK(!c->finish());
    CHECK(c->start(5,48000,128)); CHECK(c->begin(0,t)); CHECK(!c->finish()); CHECK(c->fault()==Fault::incomplete);
    CHECK(c->start(6,48000,128));
    for(std::size_t i=0;i<slots;++i) { CHECK(c->begin(unsigned(i%2),t)); CHECK(c->complete(t,Proof::explicitCompletion,i+1,l,r)); }
    CHECK(c->begin(0,t)); CHECK(!c->complete(t,Proof::explicitCompletion,slots+1,l,r)); CHECK(c->fault()==Fault::full); CHECK(!c->finish());
    for(std::size_t i=0;i<slots;++i) { CHECK(c->pop(b)); CHECK(b.ticket.generation==i && b.firstFrame==i*128); }
    CHECK(!c->pop(b)); CHECK(c->start(7,48000,128)); CHECK(c->begin(0,t));
    CHECK(c->complete(t,Proof::explicitCompletion,100,l,r)); CHECK(c->begin(1,u));
    CHECK(!c->complete(u,Proof::explicitCompletion,99,l,r)); CHECK(c->fault()==Fault::clock); CHECK(!c->finish()); CHECK(c->pop(b));
    CHECK(c->start(8,48000,128));
    for(std::uint64_t i=0;i<10000;++i) {
        CHECK(c->begin(unsigned(i%2),t)); CHECK(c->complete(t,Proof::priorHalfReleased,i+1,l,r));
        CHECK(c->pop(b)); CHECK(b.firstFrame==i*128 && b.ticket.generation==i && b.qpc==i+1);
    }
    CHECK(c->finish());
    CHECK(c->start(9,48000,128)); CHECK(c->begin(0,t));
    CHECK(!c->begin(0,u)); CHECK(c->fault()==Fault::ownership); CHECK(!c->finish());
    CHECK(c->start(10,48000,128)); CHECK(c->begin(0,t));
    CHECK(c->complete(t,Proof::explicitCompletion,1,l,r));
    CHECK(!c->complete(t,Proof::explicitCompletion,2,l,r)); CHECK(c->fault()==Fault::ownership); CHECK(!c->finish()); CHECK(c->pop(b));
    std::uint64_t epoch=11;
    for (auto frames : {32u,64u,68u,72u,128u}) {
        CHECK(c->start(epoch++,48000,frames)); CHECK(c->begin(0,t));
        CHECK(c->complete(t,Proof::explicitCompletion,1,{l.data(),frames*4},{r.data(),frames*4}));
        CHECK(c->finish()); CHECK(c->pop(b) && b.frames==frames);
    }
    constexpr std::uint32_t rates[]={44100,48000,88200,96000,176400,192000,352800,384000};
    constexpr std::uint32_t expected[]={59,64,118,128,235,256,470,512};
    for(unsigned i=0;i<8;++i) { CHECK(rateCandidate(rates[i])); CHECK(representativeFrames(rates[i])==expected[i]); }
    std::uint64_t tick{};
    CHECK(ticksForFrames(48000ull*180,48000,10000000,tick)&&tick==1800000000ull);
    CHECK(ticksForFrames(64,48000,10000000,tick)&&tick==13333);
    CHECK(ticksForFrames(68,48000,10000000,tick)&&tick==14166); // negotiated H need not equal S
    CHECK(!ticksForFrames(UINT64_MAX,48000,UINT64_MAX,tick));
    CHECK(!ticksForFrames(1,0,10000000,tick));
    std::cout << "PASS SDK-independent acquisition core: exact bytes, ownership, order, size, incomplete tail, bounded overflow, clock regression, restart, 10000-block ring reuse, mapping and rational ticks\n";
}
