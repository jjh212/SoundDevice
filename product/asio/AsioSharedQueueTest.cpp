#include "AsioSharedQueue.h"
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>
#include <chrono>
#include <thread>
#include <iostream>
#include <cstdlib>
#include <new>
using namespace sd::asio_supply;
#define CHECK(x) do {if(!(x)){std::cerr<<"FAIL "<<__LINE__<<'\n';std::exit(1);}}while(false)
static std::byte token(std::uint64_t n){return std::byte((n*131+(n>>8)*17)&255);}
template<class T>T* map(){auto p=mmap(nullptr,sizeof(T),PROT_READ|PROT_WRITE,MAP_SHARED|MAP_ANONYMOUS,-1,0);CHECK(p!=MAP_FAILED);return new(p) T{};}
int main(){for(unsigned h:{32u,64u,128u,256u,1024u,4096u}){auto d=map<DataPage>();auto c=map<CreditPage>();Writer w(*d,*c,456,1);auto pid=fork();CHECK(pid>=0);if(!pid){CHECK(mprotect(d,sizeof(*d),PROT_READ)==0);Reader r(*d,*c,456,1);Record x{};std::uint64_t n=0;auto deadline=std::chrono::steady_clock::now()+std::chrono::seconds(10);while(std::chrono::steady_clock::now()<deadline){auto v=r.pop(x);if(v==QueueResult::empty){std::this_thread::yield();continue;}if(v==QueueResult::terminal){CHECK(n==1000&&r.normalEnd());_exit(0);}CHECK(v==QueueResult::ok&&x.seq==n&&x.frames==h);for(std::size_t i=0;i<h*8;++i)CHECK(x.pcm[i]==token(n*h*8+i));++n;}_exit(2);}DirectSupply s;CHECK(s.start(1,48000,h,10000000));auto emit=[&](const Record& x){auto deadline=std::chrono::steady_clock::now()+std::chrono::seconds(5);do{auto v=w.push(x);if(v==QueueResult::ok)return true;if(v!=QueueResult::full)return false;std::this_thread::yield();}while(std::chrono::steady_clock::now()<deadline);return false;};for(std::uint64_t g=0;g<1000;++g){Block b{};b.ticket={1,g,unsigned(g%2)};b.rate=48000;b.frames=h;b.firstFrame=g*h;b.qpc=g+1;for(std::size_t i=0;i<h*8;++i)b.pcm[i]=token(g*h*8+i);CHECK(s.push(b,emit));}CHECK(s.finish(true,emit)&&w.finish(s.received(),s.records(),Fault::none));int status=0;CHECK(waitpid(pid,&status,0)==pid&&WIFEXITED(status)&&WEXITSTATUS(status)==0);CHECK(load(c->read)==1000);munmap(d,sizeof(*d));munmap(c,sizeof(*c));std::cout<<"PASS independent read-only process H=S="<<h<<" frames="<<1000*h<<'\n';}}
