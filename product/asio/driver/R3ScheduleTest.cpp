#include "R3Schedule.h"
#include <cstdlib>
#include <iostream>
using namespace sd::asio_r3;
void req(bool a){if(!a)std::abort();}
int main(){
 Schedule s;U t{};req(s.init(14166,7084,6500));
 req(s.plan(114166,100010,100000,t)&&t==114166);req(s.entered(t,t));
 req(s.plan(128333,130000,129900,t)&&t==136984);req(s.stats().debt==8651);
 U nominal=142500;U now=t+10;U maxdebt=s.stats().debt;for(int i=0;i<100;++i){req(s.plan(nominal,now,now,t));req(t>=now+7084&&t>=nominal);req(s.stats().debt<=maxdebt);req(s.entered(t,t));nominal+=14167;now=t+10;}
 req(s.stats().debt==0&&s.stats().overdue==1&&s.stats().repayments>0&&s.stats().repaid==8651);
 Schedule edge;req(edge.init(14166,7084,6500));
 req(edge.plan(100000,110000,100000,t)&&t==110001&&edge.stats().debt==10001);
 req(edge.entered(t,t));
 // Completion anchor equals now in NativeDriver; old rebase would add a full period.
 Schedule g;req(g.init(14166,7084,6500));req(g.plan(110000,109000,109000,t)&&t==116084);req(g.stats().extensions==1&&g.stats().debt==0);req(!g.entered(t-1,t));req(!g.plan(UINT64_MAX-2,UINT64_MAX-1,UINT64_MAX-1,t));
 // 8 rates, four H plus representative matching S. Synthetic 180s cadence with sparse late wake, no early or burst entries.
 for(U rate:{44100,48000,88200,96000,176400,192000,352800,384000})for(U H:{U(32),U(64),U(68),U(72),(rate*68+24000)/48000}){
  const U freq=10000000,period=H*freq/rate,half=(H*freq+2*rate-1)/(2*rate);Schedule a;req(a.init(period,half,period>=10000?6500:0));
  U origin=1000000,actual=origin;for(U i=1;i<=rate*180/H;++i){U nom=origin+i*H*freq/rate;U completion=actual+10;req(a.plan(nom,completion,completion,t));req(t>=completion+half&&t>=nom);actual=t+(i%8191==0?period*3:0);req(a.entered(actual,t));}
  req(a.stats().debt<=a.stats().peakDebt);
 }
 std::cout<<"PASS nominal/minimum-safe overdue rebase/T/8 debt recovery/guard/early wake/overflow; 40 synthetic rate-H schedules\n";
}
