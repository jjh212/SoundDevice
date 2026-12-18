#include "AsioSharedQueue.h"
#include <cstdlib>
#include <iostream>
#include <memory>
using namespace sd::asio_supply;
#define CHECK(x) do {if(!(x)){std::cerr<<"FAIL "<<__LINE__<<": "<<#x<<'\n';std::exit(1);}}while(false)
static std::byte token(std::uint64_t b){return std::byte((b*131+(b>>8)*17)&255);}
static Block input(std::uint64_t e,std::uint32_t rate,std::uint32_t h,std::uint64_t g){Block b{};b.ticket={e,g,unsigned(1-g%2)};b.proof=sd::asio_capture::Proof::explicitCompletion;b.rate=rate;b.frames=h;b.firstFrame=g*h;b.qpc=1000+g*100;for(std::size_t i=0;i<h*8;++i)b.pcm[i]=token(b.firstFrame*8+i);return b;}
int main(){
 auto d=std::make_unique<DataPage>();auto c=std::make_unique<CreditPage>();DirectSupply supply;std::uint64_t epoch=0,total=0,records=0,unsupported=0;
 for(auto rate:{44100u,48000u,88200u,96000u,176400u,192000u,352800u,384000u})for(auto h:{32u,59u,64u,127u,128u,256u,544u,545u,1024u,4096u}){
  ++epoch;
  if(h<(rate*32+24000)/48000){CHECK(!supply.start(epoch,rate,h,10000000));++unsupported;continue;}
  Writer w(*d,*c,123,epoch);Reader r(*d,*c,123,epoch);CHECK(supply.start(epoch,rate,h,10000000));Record out{};std::uint64_t n=0;
  auto emit=[&](const Record& x){CHECK(x.frames==h&&x.hostFrames==h&&x.spanCount==1&&x.flags==0&&x.spans[0].hostOffset==0&&x.spans[0].generation==n);CHECK(w.push(x)==QueueResult::ok);CHECK(r.pop(out)==QueueResult::ok);CHECK(out.frames==h&&out.seq==n);for(std::size_t i=0;i<h*8;++i)CHECK(out.pcm[i]==token(n*h*8+i));++n;return true;};
  for(std::uint64_t g=0;g<101;++g){CHECK(supply.push(input(epoch,rate,h,g),emit));}CHECK(supply.finish(true,emit));CHECK(n==101);CHECK(w.finish(supply.received(),supply.records(),Fault::none));CHECK(r.pop(out)==QueueResult::terminal&&r.normalEnd());total+=n*h;records+=n;
 }
 // Full queue preserves exact accepted prefix; no split, fabricated tail or overwrite.
 ++epoch;Writer w(*d,*c,321,epoch);Reader r(*d,*c,321,epoch);CHECK(supply.start(epoch,48000,4096,10000000));auto emit=[&](const Record& x){return w.push(x)==QueueResult::ok;};for(std::uint64_t g=0;g<sharedSlots;++g)CHECK(supply.push(input(epoch,48000,4096,g),emit));CHECK(!supply.push(input(epoch,48000,4096,sharedSlots),emit));CHECK(supply.fault()==Fault::backpressure);CHECK(!supply.finish(true,emit));CHECK(w.finish(supply.received(),supply.records(),supply.fault()));Record out{};for(std::uint64_t g=0;g<sharedSlots;++g){CHECK(r.pop(out)==QueueResult::ok&&out.seq==g&&out.frames==4096);for(std::size_t i=0;i<4096*8;++i)CHECK(out.pcm[i]==token(g*4096*8+i));}CHECK(r.pop(out)==QueueResult::terminal&&!r.normalEnd());
 ++epoch;Writer w2(*d,*c,555,epoch);Reader stale(*d,*c,554,epoch);CHECK(stale.pop(out)==QueueResult::invalid);d->magic=0x315053414d435044ull;Reader old(*d,*c,555,epoch);CHECK(old.pop(out)==QueueResult::invalid);d->magic=queueMagic;d->layoutBytes=5024;Reader badLayout(*d,*c,555,epoch);CHECK(badLayout.pop(out)==QueueResult::invalid);d->layoutBytes=sizeof(DataPage);CHECK(!supply.start(epoch,48000,31,10000000));CHECK(!supply.start(epoch,48000,4097,10000000));CHECK(supply.start(epoch,48000,64,10000000));auto reject=[&](const Record& x){auto a=x;a.schema=1;CHECK(w2.push(a)==QueueResult::invalid);a=x;a.frames=32;CHECK(w2.push(a)==QueueResult::invalid);a=x;a.flags=1;CHECK(w2.push(a)==QueueResult::invalid);a=x;a.spans[0].hostOffset=1;CHECK(w2.push(a)==QueueResult::invalid);return w2.push(x)==QueueResult::ok;};CHECK(supply.push(input(epoch,48000,64,0),reject));CHECK(!supply.push(input(epoch,48000,64,2),reject));CHECK(supply.fault()==Fault::sequence);CHECK(!supply.finish(true,reject));CHECK(w2.finish(supply.received(),supply.records(),supply.fault()));Reader r2(*d,*c,555,epoch);CHECK(r2.pop(out)==QueueResult::ok);CHECK(r2.pop(out)==QueueResult::terminal&&!r2.normalEnd());
 ++epoch;CHECK(supply.start(epoch,48000,64,10000000));auto ok=[](const Record&){return true;};CHECK(supply.push(input(epoch,48000,64,0),ok));CHECK(!supply.finish(false,ok));CHECK(supply.fault()==Fault::aborted);
 CHECK(records==60*101&&unsupported==20);
 std::cout<<"PASS 60 supported and 20 below-minimum rate/H combinations, "<<total<<" frames, "<<records<<" single records; full, invalid schema/layout/shape, stale nonce, sequence, abort and recovery; Record="<<sizeof(Record)<<" DataPage="<<sizeof(DataPage)<<'\n';
}
