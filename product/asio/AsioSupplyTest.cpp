#include "AsioSupply.h"
#include <cstdlib>
#include <iostream>
#include <vector>
using namespace sd::asio_supply;
#define CHECK(x) do{if(!(x)){std::cerr<<"FAIL "<<__LINE__<<": "<<#x<<'\n';std::exit(1);}}while(false)
static std::byte token(std::uint64_t b){return std::byte((b*131+(b>>8)*17)&255);}
static Block input(std::uint64_t epoch,std::uint32_t rate,std::uint32_t h,std::uint64_t gen){
    Block b{};b.ticket={epoch,gen,unsigned(1-gen%2)};b.proof=sd::asio_capture::Proof::explicitCompletion;
    b.rate=rate;b.frames=h;b.firstFrame=gen*h;b.qpc=1000+gen*100;
    for(std::size_t i=0;i<h*8;++i)b.pcm[i]=token(b.firstFrame*8+i);
    return b;
}
int main(){
    Reblock rb;std::uint64_t total=0,records=0,epoch=0;
    for(auto rate:{44100u,48000u,88200u,96000u,176400u,192000u,352800u,384000u})for(auto h:{32u,64u,68u,72u,128u,4096u}){
        Validator v;std::uint64_t observed=0,nrec=0;bool sawTail=false;
        CHECK(rb.start(++epoch,rate,h,10000000));
        auto emit=[&](const Record& r){CHECK(v.accept(r));CHECK(r.firstFrame==observed);CHECK(!sawTail);
            for(std::size_t i=0;i<r.frames*8;++i)CHECK(r.pcm[i]==token(observed*8+i));
            observed+=r.frames;++nrec;sawTail=r.flags==shortTail;return true;};
        for(std::uint64_t g=0;g<101;++g)CHECK(rb.push(input(epoch,rate,h,g),emit));
        CHECK(rb.finish(true,emit));CHECK(v.finish(101ull*h,nrec));CHECK(observed==101ull*h&&rb.published()==observed);
        CHECK(sawTail==(observed%sd::asio_capture::supplyFrames(rate)!=0));total+=observed;records+=nrec;
    }
    // Representative H=S: no residual or cross-generation span, at all eight rates.
    for(auto rate:{44100u,48000u,88200u,96000u,176400u,192000u,352800u,384000u}){
        const auto h=sd::asio_capture::supplyFrames(rate); Validator v;std::uint64_t n=0;
        CHECK(rb.start(++epoch,rate,h,10000000));
        auto emit=[&](const Record& r){CHECK(v.accept(r));CHECK(r.frames==h&&r.spanCount==1&&r.flags==0);
            CHECK(r.spans[0].generation==n&&r.spans[0].hostOffset==0&&r.spans[0].frames==h);
            for(std::size_t i=0;i<r.frames*8;++i)CHECK(r.pcm[i]==token(n*h*8+i));
            ++n;return true;};
        for(std::uint64_t g=0;g<101;++g)CHECK(rb.push(input(epoch,rate,h,g),emit));
        CHECK(rb.finish(true,emit));CHECK(n==101&&v.finish(101ull*h,n));
        total+=101ull*h;records+=n;
    }
    CHECK(rb.start(++epoch,48000,128,10000000));std::vector<Record> prefix;auto cap=[&](const Record& r){if(prefix.size()==2)return false;prefix.push_back(r);return true;};
    CHECK(rb.push(input(epoch,48000,128,0),cap));CHECK(!rb.push(input(epoch,48000,128,1),cap));CHECK(rb.fault()==Fault::backpressure&&rb.published()==128&&rb.received()==256);CHECK(!rb.finish(true,cap));
    CHECK(rb.start(++epoch,48000,128,10000000));auto ok=[](const Record&){return true;};CHECK(!rb.push(input(epoch,48000,128,1),ok));CHECK(rb.fault()==Fault::sequence);CHECK(!rb.finish(true,ok));
    CHECK(rb.start(++epoch,48000,100,10000000));CHECK(rb.push(input(epoch,48000,100,0),ok));CHECK(!rb.finish(false,ok));CHECK(rb.published()==64&&rb.fault()==Fault::aborted);
    CHECK(rb.start(++epoch,48000,100,10000000));std::vector<Record> r;auto collect=[&](const Record& x){r.push_back(x);return true;};CHECK(rb.push(input(epoch,48000,100,0),collect));CHECK(rb.finish(true,collect));CHECK(r.size()==2&&r[1].frames==36&&r[1].flags==shortTail);
    Validator v;CHECK(!v.accept(r[1]));CHECK(v.accept(r[0]));auto damaged=r[1];damaged.spans[0].p1Qpc++;CHECK(!v.accept(damaged));CHECK(v.accept(r[1]));CHECK(v.finish(100,2));CHECK(!v.accept(r[1]));
    std::cout<<"PASS 48 synthetic rate/H combinations plus 8 H=S cases; "<<total<<" frames, "<<total*8<<" exact bytes, "<<records<<" records; tail, provenance, sequence, backpressure, abort and restart\n";
}
