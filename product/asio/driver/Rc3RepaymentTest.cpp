#include "Rc3RepaymentPolicy.h"
#include "AdaptiveWake.h"
#ifndef RC3_POLICY_ONLY
#include "R3Schedule.h"
#endif
#include <cstdlib>
#include <iostream>
void req(bool v){if(!v)std::abort();}
using namespace sd::asio_rc3;
int main(){
 constexpr U rates[]{44100,48000,88200,96000,176400,192000,352800,384000};
 constexpr U fams[]{32,64,128,256};
 unsigned pairs=0,targets=0; U cases=0;
 for(U r:rates)for(U f:fams){
   const U h=(r*f+24000)/48000,T=h*10000000/r;
   const bool q=quarterTarget(r,h); ++pairs;if(q)++targets;
   req(q==(r==44100&&f==32));req(cap(T,q)==(q?T/4:T/8));
   req(sd::asio_wake::recoveryTarget(r,h)==((r==44100||r==192000)&&f==32));
   if(q){for(U d: {U(0),U(1),T/8,T/4,T/2,T,T*4})for(U s:{U(0),U(1),T/8,T/4,T/2,T,T*4}){
     U above=0;const U x=limit(T,d,s,&above), avail=std::min(d,s);
     req(x==std::min({T/4,d,s})&&x<=d&&x<=s&&above==avail-x);
     req(x>=std::min({T/8,d,s}));++cases;
   }}
#ifndef RC3_POLICY_ONLY
   // Exercise the actual patched scheduler, using identical observations for the default and explicit T/8 branches.
   sd::asio_r3::Schedule a,b,c; const U half=(h*10000000+2*r-1)/(2*r);
   req(a.init(T,half,0)&&b.init(T,half,0)&&c.init(T,half,0));
   U sa=100000,sb=sa,sc=sa;
   req(a.entered(sa,sa)&&b.entered(sb,sb)&&c.entered(sc,sc));
   const U late=100000+2*T, nominal=100000+T;
   U above=0;
   req(a.plan(nominal,late,late,sa)&&b.plan(nominal,late,late,sb,false,nullptr)&&c.plan(nominal,late,late,sc,q,q?&above:nullptr));
   req(sa==sb&&sa==sc&&a.stats().debt==b.stats().debt&&a.stats().debt==c.stats().debt&&above==0);
   req(a.entered(sa,sa)&&b.entered(sb,sb)&&c.entered(sc,sc));
   const U oldDebt=a.stats().debt; const U oldRepaid=a.stats().repaid;
   const U at=sa; above=0;
   req(a.plan(nominal+T,at,at,sa)&&b.plan(nominal+T,at,at,sb,false,nullptr)&&c.plan(nominal+T,at,at,sc,q,q?&above:nullptr));
   req(sa==sb&&a.stats().debt==b.stats().debt&&a.stats().repaid==b.stats().repaid);
   req(sa>=at+half&&sc>=at+half);
   const U r8=a.stats().repaid-oldRepaid,rq=c.stats().repaid-oldRepaid;
   req(r8<=T/8&&rq<=cap(T,q)&&rq<=oldDebt&&c.stats().debt+rq==oldDebt);
   if(q)req(rq>r8&&rq==T/4);else req(sc==sa&&rq==r8&&c.stats().debt==a.stats().debt&&above==0);
#endif
 }
 req(pairs==32&&targets==1&&cases==49&&!quarterTarget(44100,30)&&!quarterTarget(192000,128));
#ifdef RC3_POLICY_ONLY
 std::cout<<"PASS policy only: 32 pairs, 1 target, 49 debt/slack cases\n";
#else
 std::cout<<"PASS actual R3 schedule: 32 pairs, 1 T/4 target, 49 debt/slack cases; overdue, safety and T/8 equivalence\n";
#endif
}
