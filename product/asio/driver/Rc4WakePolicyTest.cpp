#include "Rc4WakePolicy.h"
#include "AdaptiveWake.h"
#include "Rc3RepaymentPolicy.h"
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <type_traits>
using namespace sd::asio_rc4;
using sd::asio_wake::AdaptiveWake;
void req(bool v){if(!v)std::abort();}
int main(){
 constexpr U rates[]{44100,48000,88200,96000,176400,192000,352800,384000};
 constexpr U families[]{32,64,128,256};
 constexpr U frequency=10000000;
 static_assert(std::has_unique_object_representations_v<sd::asio_wake::Stats>);
 unsigned cases=0,targets=0; U identical=0;
 for(U rate:rates)for(U family:families){
   const U h=(rate*family+24000)/48000,period=h*frequency/rate;
   const auto p=policy(rate,h);const bool t=target(rate,h);
   req(t==(family==32&&(rate==44100||rate==384000)));
   req((p==Policy::preventive)==(rate==44100&&h==29));
   req((p!=Policy::baseline)==(t||sd::asio_wake::recoveryTarget(rate,h)));
   req(sd::asio_rc3::cap(period,sd::asio_rc3::quarterTarget(rate,h))==period/(rate==44100&&h==29?4:8));
   AdaptiveWake w,ref;req(w.init(period,frequency)&&ref.init(period,frequency));
   const U base=std::min(period/2,frequency/2000),hi=std::min(period,frequency/2000);
   for(unsigned i=0;i<20000;++i){
     const bool debt=(i/127)%2!=0;
     if(p!=Policy::baseline)w.selectRecoveryCap(expand(p,debt),period,frequency);
     if(sd::asio_wake::recoveryTarget(rate,h))ref.selectRecoveryCap(debt,period,frequency);
     req(w.stats().cap==(expand(p,debt)?hi:base));
     req(w.lead()<=w.stats().cap&&w.stats().estimate<=w.stats().cap);
     const U due=100000,actual=due+((i*7919ull+37)%17000);
     const U rem=1+(i*13ull)%(period+100),selected=200000+rem,budget=w.lead();
     if(budget&&rem<=budget)req(rem<=frequency/2000);
     else {req(budget<rem&&budget<=frequency/2000);req(selected-budget>200000&&selected-budget<=selected);}
     w.firstArm(w.lead());ref.firstArm(ref.lead());w.observe(due,actual);ref.observe(due,actual);
     if(!t){req(std::memcmp(&w.stats(),&ref.stats(),sizeof(w.stats()))==0);++identical;}
   }
   w.selectRecoveryCap(false,period,frequency);req(w.stats().cap==base&&w.lead()<=base&&w.stats().estimate<=base);
   req(w.init(period,frequency)&&w.lead()==0&&w.stats().samples==0&&w.stats().cap==base);
   ++cases;if(t)++targets;
 }
 req(cases==32&&targets==2&&identical==600000);
 for(U rate:rates)for(U h=1;h<=4096;++h){
   const bool expected=(rate==44100&&h==29)||(rate==384000&&h==256);
   req(target(rate,h)==expected);
   const auto adopted=(rate==44100&&h==29)?Policy::preventive:((rate==192000&&h==128)||(rate==384000&&h==256))?Policy::debtOnly:Policy::baseline;
   req(policy(rate,h)==adopted);
 }
 std::cout<<"PASS 32 pairs, 2 rc.4/30 reference pairs, 600000 identical non-target observations, 32768 pair selector checks; cap/clamp/reset/deadline arithmetic\n";
}
