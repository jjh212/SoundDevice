// POSIX test only: actual separate consumer process; not Windows control plane.
#include "AsioSharedQueue.h"
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>
#include <cerrno>
#include <chrono>
#include <thread>
#include <cstdlib>
#include <iostream>
#include <new>
using namespace sd::asio_supply;
#define CHECK(x) do{if(!(x)){std::cerr<<"FAIL "<<__LINE__<<": "<<#x<<'\n';std::exit(1);}}while(false)
static constexpr std::uint64_t nonce=0x14a030001ull, epoch=1, blocks=1000;
static constexpr std::uint32_t h=127, s=sd::asio_capture::supplyFrames(48000);
static constexpr std::uint64_t frames=blocks*h;
static_assert(s==64 && frames%s!=0);
static std::byte token(std::uint64_t b){return std::byte((b*131+(b>>8)*17)&255);}
static Block input(std::uint64_t gen){
    Block b{};b.ticket={epoch,gen,unsigned(1-gen%2)};b.proof=sd::asio_capture::Proof::explicitCompletion;
    b.rate=48000;b.frames=h;b.firstFrame=gen*h;b.qpc=1000+gen*100;
    for(std::size_t i=0;i<h*8;++i)b.pcm[i]=token(b.firstFrame*8+i);
    return b;
}
template<class T> T* map(){void* p=mmap(nullptr,sizeof(T),PROT_READ|PROT_WRITE,MAP_SHARED|MAP_ANONYMOUS,-1,0);CHECK(p!=MAP_FAILED);return new(p) T{};}
static int childRead(DataPage* d,CreditPage* c){
    CHECK(mprotect(d,sizeof(*d),PROT_READ)==0);Reader r(*d,*c,nonce,epoch);
    Record rec;std::uint64_t total=0,n=0;bool tail=false;
    const auto deadline=std::chrono::steady_clock::now()+std::chrono::seconds(15);
    while(std::chrono::steady_clock::now()<deadline){
        auto result=r.pop(rec);
        if(result==QueueResult::empty){std::this_thread::yield();continue;}
        if(result==QueueResult::terminal){CHECK(r.normalEnd());CHECK(total==frames&&n==(frames+s-1)/s&&tail);return 0;}
        CHECK(result==QueueResult::ok&&!tail&&rec.firstFrame==total);
        for(std::size_t i=0;i<rec.frames*8;++i)CHECK(rec.pcm[i]==token(total*8+i));
        total+=rec.frames;++n;tail=rec.flags==shortTail;
    }return 2;
}
int main(){
    auto* d=map<DataPage>();auto* c=map<CreditPage>();Writer w(*d,*c,nonce,epoch);
    pid_t pid=fork();CHECK(pid>=0);if(pid==0){int rc=childRead(d,c);_exit(rc);}
    Reblock rb;CHECK(rb.start(epoch,48000,h,10000000));
    auto emit=[&](const Record& rec){const auto deadline=std::chrono::steady_clock::now()+std::chrono::seconds(2);
        do{auto x=w.push(rec);if(x==QueueResult::ok)return true;if(x!=QueueResult::full)return false;std::this_thread::yield();}while(std::chrono::steady_clock::now()<deadline);return false;};
    for(std::uint64_t g=0;g<blocks;++g)CHECK(rb.push(input(g),emit));
    CHECK(rb.finish(true,emit)&&w.finish(rb.received(),rb.records(),Fault::none));
    int status=0;CHECK(waitpid(pid,&status,0)==pid&&WIFEXITED(status)&&WEXITSTATUS(status)==0);
    CHECK(w.frames()==frames&&w.published()==(frames+s-1)/s&&load(c->read)==w.published());
    std::cout<<"PASS separate POSIX consumer, read-only data mapping, "<<frames<<" frames, "<<frames*8<<" exact bytes, "<<w.published()<<" records including tail\n";
    // New mappings per session; old nonce rejected. Simulate absent/crashed consumer.
    auto* d2=map<DataPage>();auto* c2=map<CreditPage>();Writer w2(*d2,*c2,nonce+1,epoch);
    Reader stale(*d2,*c2,nonce,epoch);Record rec;CHECK(stale.pop(rec)==QueueResult::invalid);
    Reblock r2;CHECK(r2.start(epoch,48000,h,10000000));auto bounded=[&](const Record& x){return w2.push(x)==QueueResult::ok;};
    bool full=false;for(std::uint64_t g=0;g<100;++g)if(!r2.push(input(g),bounded)){full=true;break;}
    CHECK(full&&r2.fault()==Fault::backpressure&&w2.published()==sharedSlots);
    CHECK(!r2.finish(true,bounded));CHECK(w2.finish(r2.received(),r2.records(),r2.fault()));
    Reader fault(*d2,*c2,nonce+1,epoch);for(std::size_t i=0;i<sharedSlots;++i){CHECK(fault.pop(rec)==QueueResult::ok);CHECK(rec.seq==i);for(std::size_t j=0;j<rec.frames*8;++j)CHECK(rec.pcm[j]==token(rec.firstFrame*8+j));}
    CHECK(fault.pop(rec)==QueueResult::terminal&&!fault.normalEnd());
    auto* d3=map<DataPage>();auto* c3=map<CreditPage>();Writer w3(*d3,*c3,nonce+2,epoch);store(c3->read,1);rec.epoch=epoch;rec.seq=0;rec.firstFrame=0;CHECK(w3.push(rec)==QueueResult::invalid);
    munmap(d,sizeof(*d));munmap(c,sizeof(*c));munmap(d2,sizeof(*d2));munmap(c2,sizeof(*c2));munmap(d3,sizeof(*d3));munmap(c3,sizeof(*c3));
    std::cout<<"PASS stale nonce, bounded full, accepted prefix byte preservation, abnormal terminal, invalid credit\n";
}
