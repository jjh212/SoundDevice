#include "AdaptiveWake.h"
#include <cstdlib>
#include <iostream>
using namespace sd::asio_wake;
void req(bool v){if(!v)std::abort();}
int main(){
 constexpr U rates[]{44100,48000,88200,96000,176400,192000,352800,384000};
 constexpr U families[]{32,64,128,256};
 constexpr U frequency=10000000;
 unsigned cases=0,targets=0;
 for(U rate:rates)for(U family:families){
   const U h=(rate*family+24000)/48000,period=h*frequency/rate;
   const bool target=recoveryTarget(rate,h);
   req(target==((rate==44100||rate==192000)&&family==32));
   AdaptiveWake wake;req(wake.init(period,frequency));
   const U base=std::min(period/2,frequency/2000);
   const U expanded=std::min(period,frequency/2000);
   for(unsigned i=0;i<128;++i)wake.observe(10000,20000);
   req(wake.stats().cap==base&&wake.stats().estimate<=base);
   const auto before=wake.stats();
   if(target){
     ++targets;wake.selectRecoveryCap(true,period,frequency);
     req(wake.stats().cap==expanded&&wake.stats().estimate==before.estimate);
     for(unsigned i=0;i<128;++i)wake.observe(10000,20000);
     req(wake.lead()>base&&wake.lead()<=expanded&&wake.stats().estimate<=expanded);
     req(wake.stats().samples==before.samples+128&&wake.stats().clipped==before.clipped+128);
     for(U rem=1;rem<period+100;++rem){
       const U budget=wake.lead(), selected=100000+rem;
       if(budget&&rem<=budget){req(rem<=frequency/2000&&selected==100000+rem);}
       else{const U applied=budget;req(applied<rem&&applied<=frequency/2000);const U due=selected-applied;req(due>100000&&due<=selected);}
     }
     wake.selectRecoveryCap(false,period,frequency);
     req(wake.stats().cap==base&&wake.stats().estimate<=base&&wake.lead()<=base);
     const U resetEstimate=wake.stats().estimate;
     wake.selectRecoveryCap(false,period,frequency);req(wake.stats().estimate==resetEstimate);
     for(unsigned i=0;i<128;++i)wake.observe(10000,10000);
     req(wake.lead()==0);
     req(wake.init(period,frequency)&&wake.lead()==0&&wake.stats().cap==base);
   } else {
     req(!recoveryTarget(rate,h)&&wake.stats().cap==base);
     req(wake.stats().estimate==before.estimate&&wake.stats().lead==before.lead);
   }
   ++cases;
 }
 req(cases==32&&targets==2);
 req(!recoveryTarget(44100,30)&&!recoveryTarget(192000,129));
 std::cout<<"PASS 32 negotiated pairs: 2 recovery targets; cap/lead clamp, reset, bounded arm/tail arithmetic\n";
}
