#include "D3Ownership.h"
#include <cassert>
#include <mutex>
#include <thread>
#include <iostream>
int main(){
    sd_d3::Ownership x;
    assert(x.admitWasapi()); assert(!x.acquireAsio(false,0)); assert(!x.acquireAsio(true,1));
    auto a=x.acquireAsio(true,0); assert(a && !x.admitWasapi()); assert(!x.acquireAsio(true,0));
    assert(!x.release(a+1)); assert(x.revoke() && !x.revoke()); assert(!x.admitWasapi());
    assert(!x.acquireAsio(true,0)); assert(x.release(a)); assert(x.admitWasapi());
    auto b=x.acquireAsio(true,0); assert(b>a && !x.release(a)); assert(x.release(b));
    x.last=~sd_d3::Token(0); assert(!x.acquireAsio(true,0));
    for(int i=0;i<1000;++i){sd_d3::Ownership g;unsigned running=0;sd_d3::Token t=0;std::mutex lock;
      std::thread w([&]{std::lock_guard<std::mutex> l(lock);if(g.admitWasapi())++running;});
      std::thread s([&]{std::lock_guard<std::mutex> l(lock);t=g.acquireAsio(true,running);});
      w.join();s.join();assert(bool(t)!=bool(running));if(t)assert(g.release(t));else --running;assert(g.admitWasapi());
    }
    std::cout<<"D3 policy: lifecycle/stale token/revoke/offline/exhaustion + 1000 serialized two-thread races PASS\n";
}
