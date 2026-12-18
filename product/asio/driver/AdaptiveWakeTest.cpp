#include "AdaptiveWake.h"
#include "R3Schedule.h"
#include <cstdlib>
#include <iostream>
using sd::asio_wake::AdaptiveWake;using U=std::uint64_t;
void req(bool v){if(!v)std::abort();}
int main(){
 AdaptiveWake w;req(w.init(6666,10000000));req(w.lead()==0&&w.stats().cap==3333&&w.stats().onThreshold==833);for(int i=0;i<64;++i){w.firstArm(w.lead());w.observe(10000,12000);}req(w.lead()>1900&&w.lead()<=2000);auto before=w.stats().estimate;w.rearm();w.tail(100);req(w.stats().estimate==before);w.observe(10000,9999);req(w.stats().earlySignals==1);w.observe(1,UINT64_MAX);req(w.stats().clipped==1&&w.lead()<=3333);for(int i=0;i<64;++i)w.observe(10000,10000);req(w.lead()==0);req(w.init(53333,10000000));for(int i=0;i<100;++i)w.observe(1,100000);req(w.lead()==0&&w.stats().cap==5000);req(!w.init(7,10000000));
 // Model first timer wake followed by a bounded final wait; no early entry or change to R3 target.
 unsigned cases=0;for(U rate:{44100,48000,88200,96000,176400,192000,352800,384000}){for(U h:{32,64,128,256,4096}){const U f=10000000,p=h*f/rate,half=(h*f+2*rate-1)/(2*rate),floor=p>=10000?6500:0;AdaptiveWake a;sd::asio_r3::Schedule r;req(a.init(p,f)&&r.init(p,half,floor));U origin=1000000,actual=origin,target=0;
  for(U i=1;i<=4000;++i){U completion=actual+10,nominal=origin+i*h*f/rate;req(r.plan(nominal,completion,completion,target));req(target>=completion+std::max(half,floor)&&target>=nominal);U rem=target-completion,lead=a.lead();req(lead<=a.stats().cap);if(lead&&rem<=lead){a.tail(rem);actual=target;}else{U due=target-lead;a.firstArm(lead);U wake=due+(i%127==0?p*2:std::min<U>(p/3,2000));a.observe(due,wake);if(wake<target){req(target-wake<=lead);a.tail(target-wake);}actual=std::max(wake,target);}req(r.entered(actual,target));}++cases;
 }}
 std::cout<<"PASS adaptive EWMA, clipping, hysteresis, exclusions, reset and "<<cases<<" rate/H synthetic deadline cases\n";
}
