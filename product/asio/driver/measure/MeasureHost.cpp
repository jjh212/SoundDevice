#define NOMINMAX
#include "DriverIdentity.h"
#include "CaptureCore.h"
#include "WinTransport.h"
#include "Measure.h"
#include "R3Schedule.h"
#include "AdaptiveWake.h"
#include "Rc3RepaymentPolicy.h"
#include "Rc4WakePolicy.h"
#include <iostream>
#include <iomanip>
#include <memory>
#include <string>
#include <atomic>
#include <charconv>
#include <string_view>
using namespace sd::asio_capture;
namespace {
IASIO* driver{}; ASIOBufferInfo buffers[2]{}; unsigned H{},rate{}; uint64_t generation=1;
Encoding encoding=Encoding::pcm32le;
size_t blockBytes{};
bool inspectEncoding{};
struct P0 {uint64_t qpc{},callbackQpc{},position{},systemNs{};unsigned half{};};
struct P1 {Ticket ticket{};Proof proof{};uint64_t first{},qpc{};uint32_t rate{},frames{};};
std::vector<P0> p0;std::vector<P1> p1;std::vector<std::byte> bytes;size_t used=0;std::atomic<bool> fault{};
uint64_t join(ASIOSamples p){return (uint64_t(p.hi)<<32)|p.lo;}
uint64_t joinStamp(ASIOTimeStamp p){return (uint64_t(p.hi)<<32)|p.lo;}
void fill(unsigned half,uint64_t gen,uint64_t cq,uint64_t pos,uint64_t stamp){
 for(unsigned c=0;c<2;++c){
   auto p=static_cast<unsigned char*>(buffers[c].buffers[half]);
   if(encoding==Encoding::dsdLsb1){
     for(unsigned i=0;i<H/8;++i)p[i]=packedDsdToken(gen*(H/8)+i,c);
   }else{
     for(unsigned i=0;i<H;++i){auto x=token(gen*H+i,c);std::memcpy(p+i*4,&x,4);}
   }
 }
 p0[gen]={tick(),cq,pos,stamp,half};
}
void switchBlock(ASIOInt32 half,ASIOBool direct){auto cq=tick();ASIOSamples p{};ASIOTimeStamp t{};if(!direct||half<0||half>1||generation>=p0.size()||generation>=bytes.size()/blockBytes||driver->getSamplePosition(&p,&t)!=ASE_OK||join(p)!=(generation-1)*H){fault=true;return;}fill(unsigned(half),generation++,cq,join(p),joinStamp(t));if(driver->outputReady()!=ASE_OK)fault=true;}
ASIOTime* timeSwitch(ASIOTime* t,ASIOInt32 h,ASIOBool d){if(!t||!(t->timeInfo.flags&kSamplePositionValid)||join(t->timeInfo.samplePosition)!=(generation-1)*H||!(t->timeInfo.flags&kSampleRateValid)||t->timeInfo.sampleRate!=rate)fault=true;switchBlock(h,d);return t;}
void rateChanged(ASIOSampleRate){fault=true;}
ASIOInt32 message(ASIOInt32 sel,ASIOInt32,void*,double*){return sel==kAsioSupportsTimeInfo?1:0;}
BOOL WINAPI observe(const Block* b,void*){if(used>=p1.size()||b->frames!=H||(inspectEncoding&&b->encoding!=encoding)||b->firstFrame!=uint64_t(used)*H||used>=bytes.size()/blockBytes)return FALSE;std::memcpy(bytes.data()+used*blockBytes,b->pcm.data(),blockBytes);p1[used++]={b->ticket,b->proof,b->firstFrame,b->qpc,b->rate,b->frames};return TRUE;}
struct Com{HRESULT hr=CoInitializeEx(nullptr,COINIT_MULTITHREADED);~Com(){if(SUCCEEDED(hr))CoUninitialize();}};
struct Release{void operator()(IASIO* p)const{if(p)p->Release();}};
bool readCaptureStart(uint64_t& firstFrame) {
 std::ifstream meta("ConsumerMeta.txt");
 constexpr std::string_view key="first_frame=";
 for(std::string line; std::getline(meta,line);) {
   if(!line.starts_with(key))continue;
   const auto end=line.data()+line.size();
   const auto result=std::from_chars(line.data()+key.size(),end,firstFrame);
   return result.ec==std::errc{}&&result.ptr==end;
 }
 return false;
}
}
static int trial(IASIO* raw, HMODULE module, const wchar_t* consumerPath, const wchar_t* trialRate, unsigned trialH, unsigned sec, uint64_t expectedEpoch){
 const std::wstring_view rateArg(trialRate);
 const bool dsd=rateArg.starts_with(L"dsd:");
 encoding=dsd?Encoding::dsdLsb1:Encoding::pcm32le;
 rate=unsigned(std::stoul(std::wstring(rateArg.substr(dsd?4:0))));
 H=trialH;generation=1;used=0;fault=false;buffers[0]={};buffers[1]={};driver=raw;auto* d=raw;
 if(!validHostFrames(rate,H,encoding)||(sec!=2&&sec!=30&&sec!=35&&sec!=180))return 2;
 blockBytes=channelBytes(encoding,H)*2;
 std::ofstream meta("HostMeta.txt");if(!meta)return 1;meta<<"requested_rate="<<rate<<"\nrequested_H="<<H<<"\nrequested_seconds="<<sec<<"\nexpected_epoch="<<expectedEpoch<<'\n';meta.flush();
 auto frameCap=uint64_t(rate)*(sec+10)+8192;auto cap=frameCap/H+8;p0.assign(size_t(cap),{});p1.assign(size_t(cap),{});bytes.resize(size_t(cap*blockBytes));
 std::vector<Usage> metrics;metrics.reserve(2*(sec+15));
 using Observe=BOOL(WINAPI*)(IASIO*,BOOL(WINAPI*)(const Block*,void*),void*);using Failed=BOOL(WINAPI*)(IASIO*);
 auto obs=reinterpret_cast<Observe>(GetProcAddress(module,"SdA03Observe"));auto failed=reinterpret_cast<Failed>(GetProcAddress(module,"SdA03Failed"));if(!obs||!failed)return 1;
 ASIOInt32 mn{},mx{},pref{},gran{},ni{},no{},il{},ol{};ASIOSampleRate actual{};ASIOChannelInfo ch0{},ch1{};ch1.channel=1;LARGE_INTEGER freq{};
 ASIOIoFormat format{};
 const auto mode=dsd?kASIODSDFormat:kASIOPCMFormat;
 format.FormatType=mode;
 const auto canFormat=d->future(kAsioCanDoIoFormat,&format);
 const auto setFormat=d->future(kAsioSetIoFormat,&format);
 const auto getFormat=d->future(kAsioGetIoFormat,&format);
 meta<<"encoding="<<(dsd?"dsd-lsb1":"pcm32le")<<"\ncan_io_format="<<canFormat<<"\nset_io_format="<<setFormat<<"\nget_io_format="<<getFormat<<'\n';meta.flush();
 const bool oldPcm=!dsd&&canFormat==ASE_NotPresent&&setFormat==ASE_NotPresent&&getFormat==ASE_NotPresent;
 inspectEncoding=!oldPcm;
 if(!oldPcm&&(canFormat!=ASE_SUCCESS||setFormat!=ASE_SUCCESS||getFormat!=ASE_SUCCESS||format.FormatType!=mode))return 1;
 const ASIOInt32 expectedMin=ASIOInt32(minimumHostFrames(rate,encoding));
 ASIOInt32 expectedPreferred=std::max<ASIOInt32>(expectedMin,128);
#ifdef SDPCM_A0603_PREFERRED32
 if(rate==48000)expectedPreferred=expectedMin;
#endif
 const auto rateSupport=d->canSampleRate(rate);const auto rateSet=rateSupport==ASE_OK?d->setSampleRate(rate):rateSupport;
 const auto rateGet=d->getSampleRate(&actual);const auto sizeGet=d->getBufferSize(&mn,&mx,&pref,&gran);
 meta<<"rate_support_return="<<rateSupport<<"\nrate_set_return="<<rateSet<<"\nrate_get_return="<<rateGet<<"\nqueried_rate="<<actual<<"\nbuffer_size_return="<<sizeGet<<"\nqueried_min="<<mn<<"\nqueried_max="<<mx<<"\nqueried_preferred="<<pref<<"\nqueried_granularity="<<gran<<'\n';meta.flush();
 const auto sampleType=dsd?ASIOSTDSDInt8LSB1:ASIOSTInt32LSB;
 if(!QueryPerformanceFrequency(&freq)||d->getChannels(&ni,&no)!=ASE_OK||ni!=0||no!=2||rateSupport!=ASE_OK||rateSet!=ASE_OK||rateGet!=ASE_OK||actual!=rate||sizeGet!=ASE_OK||mn!=expectedMin||mx!=ASIOInt32(maxHostFrames(encoding))||pref!=expectedPreferred||gran!=ASIOInt32(hostGranularity(encoding))||H<unsigned(mn)||H>unsigned(mx)||d->getChannelInfo(&ch0)!=ASE_OK||d->getChannelInfo(&ch1)!=ASE_OK||ch0.type!=sampleType||ch1.type!=sampleType||!obs(raw,observe,nullptr))return 1;
 buffers[1].channelNum=1;ASIOCallbacks cb{};cb.bufferSwitch=switchBlock;cb.bufferSwitchTimeInfo=timeSwitch;cb.sampleRateDidChange=rateChanged;cb.asioMessage=message;
 if(H==unsigned(mn)){
 // Actual SDK negotiation, not a synthetic getter. Do not start these short allocation-only probes.
 const auto below=d->createBuffers(buffers,2,mn-1,&cb);
 meta<<"probe_below_min_return="<<below<<'\n';meta.flush();
 if(below==ASE_OK){d->disposeBuffers();return 1;}if(below!=ASE_InvalidParameter)return 1;
 const auto above=d->createBuffers(buffers,2,mx+1,&cb);
 meta<<"probe_above_max_return="<<above<<'\n';meta.flush();
 if(above==ASE_OK){d->disposeBuffers();return 1;}if(above!=ASE_InvalidParameter)return 1;
 for(const auto f:{mn,mn+gran,mx}){
     auto e=d->createBuffers(buffers,2,f,&cb);meta<<"probe_H="<<f<<",create="<<e<<'\n';meta.flush();
     if(e!=ASE_OK)return 1;
     auto latency=d->getLatencies(&il,&ol);auto blocked=d->setSampleRate(rate==48000?44100:48000);
     format.FormatType=dsd?kASIOPCMFormat:kASIODSDFormat;
     const auto modeBlocked=d->future(kAsioSetIoFormat,&format);
     auto disposed=d->disposeBuffers();
     meta<<"probe_latency="<<ol<<",rate_change_while_prepared="<<blocked<<",mode_change_while_prepared="<<modeBlocked<<",dispose="<<disposed<<'\n';meta.flush();
     if(latency!=ASE_OK||il!=0||ol!=f||blocked!=ASE_InvalidMode||modeBlocked!=(oldPcm?ASE_NotPresent:ASE_InvalidMode)||disposed!=ASE_OK)return 1;
 }
 meta<<"negotiation_probes_pass=1\n";meta.flush();
 }else{meta<<"negotiation_probes_pass=NOT_REQUIRED\n";meta.flush();}
 auto create=d->createBuffers(buffers,2,H,&cb);meta<<"create_buffers_return="<<create<<'\n';meta.flush();
 if(create!=ASE_OK||d->getLatencies(&il,&ol)!=ASE_OK||il!=0||ol!=ASIOInt32(H))return 1;
 meta<<"rate="<<rate<<"\nH="<<H<<"\nS="<<H<<"\nmin="<<mn<<"\nmax="<<mx<<"\npreferred="<<pref<<"\ngranularity="<<gran<<"\nchannels=2\nsample_type="<<int(ch0.type)<<"\nlogical_latency="<<ol<<"\nfrequency="<<freq.QuadPart<<"\nevidence_pcm_capacity_bytes="<<bytes.size()<<"\nevidence_block_capacity="<<p1.size()<<"\nlogical_processors="<<GetActiveProcessorCount(ALL_PROCESSOR_GROUPS)<<"\nhost_pid="<<GetCurrentProcessId()<<'\n';meta.flush();
 std::wstring cmd=L"\""+std::wstring(consumerPath)+L"\" "+std::to_wstring(uint32_t(actual))+
   L" "+std::to_wstring(H)+L" "+std::to_wstring(sec)+L" "+std::to_wstring(expectedEpoch)+
   L" "+std::to_wstring(GetCurrentProcessId())+(dsd?L" dsd":L"");
 STARTUPINFOW si{};si.cb=sizeof si;PROCESS_INFORMATION pi{};
 sd::asio_win::Handle job(CreateJobObjectW(nullptr,nullptr));JOBOBJECT_EXTENDED_LIMIT_INFORMATION limits{};limits.BasicLimitInformation.LimitFlags=JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
 if(!job||!SetInformationJobObject(job.get(),JobObjectExtendedLimitInformation,&limits,sizeof limits)){meta<<"job_setup_failed=1\n";return 1;}
 if(!CreateProcessW(consumerPath,cmd.data(),nullptr,nullptr,FALSE,CREATE_SUSPENDED,nullptr,nullptr,&si,&pi))return 1;
 sd::asio_win::Handle child(pi.hProcess),thread(pi.hThread);if(!AssignProcessToJobObject(job.get(),child.get())||ResumeThread(thread.get())==DWORD(-1)){TerminateProcess(child.get(),2);WaitForSingleObject(child.get(),2000);meta<<"child_job_failed=1\n";return 1;}meta<<"consumer_pid="<<pi.dwProcessId<<'\n';meta.flush();
 fill(1,0,0,0,0);
 const auto readyResult=d->outputReady();
 const auto startResult=readyResult==ASE_OK?d->start():ASE_HWMalfunction;
 const bool started=startResult==ASE_OK;
 meta<<"prefill_ready_return="<<readyResult<<"\nstart_return="<<startResult<<'\n';meta.flush();
 const auto begin=tick();uint64_t next=begin;const auto duration=uint64_t(freq.QuadPart)*sec;
 if(started){while(!fault&&!failed(raw)&&WaitForSingleObject(child.get(),0)==WAIT_TIMEOUT){auto now=tick();if(now>=next){metrics.push_back(usage(GetCurrentProcess()));metrics.push_back(usage(child.get()));next+=uint64_t(freq.QuadPart);}if(now-begin>=duration)break;Sleep(1);}}
 auto end=tick();metrics.push_back(usage(GetCurrentProcess()));metrics.push_back(usage(child.get()));auto stopResult=started?d->stop():ASE_HWMalfunction;
 DWORD childExit=1;if(WaitForSingleObject(child.get(),20000)==WAIT_OBJECT_0)GetExitCodeProcess(child.get(),&childExit);else{TerminateProcess(child.get(),2);WaitForSingleObject(child.get(),2000);}
 std::ofstream res("Resources.csv");res<<usageHeader;for(auto& u:metrics)writeUsage(res,u);
 std::ofstream csv("P1.csv"),pcm(dsd?"P1.dsd":"P1.pcm",std::ios::binary),src("P0.csv");csv<<"cycle,generation,half,proof,first_frame,frames,p0_qpc,p1_qpc,frequency,exact,epoch\n";src<<"generation,half,callback_qpc,position,asio_system_ns,p0_qpc\n";
 for(uint64_t i=0;i<generation&&i<p0.size();++i){auto& x=p0[i];src<<i<<','<<x.half<<','<<x.callbackQpc<<','<<x.position<<','<<x.systemNs<<','<<x.qpc<<'\n';}
 uint64_t firstFrame{};
 std::ifstream p2(dsd?"P2.dsd":"P2.pcm",std::ios::binary);
 std::vector<std::byte> compare(blockBytes);
 const bool hasCapture=readCaptureStart(firstFrame)&&firstFrame%H==0&&firstFrame/H<used;
 bool exact=bool(p2)&&hasCapture,ref=true;
 for(size_t k=0;k<used;++k){auto& b=p1[k];bool bx=b.ticket.epoch==expectedEpoch&&b.ticket.generation==k&&b.ticket.half==unsigned(1-k%2)&&b.first==uint64_t(k)*H&&b.rate==rate&&b.frames==H&&b.qpc>=p0[k].qpc;const auto* data=bytes.data()+k*blockBytes;
 if(dsd){
   for(unsigned i=0;i<H/8;++i)for(unsigned c=0;c<2;++c)
     if(data[i*2+c]!=std::byte(packedDsdToken(b.first/8+i,c)))bx=false;
 } else {
   for(unsigned i=0;i<H;++i)for(unsigned c=0;c<2;++c){uint32_t v{};std::memcpy(&v,data+i*8+c*4,4);if(v!=token(b.first+i,c))bx=false;}
 }
 ref=ref&&bx;
 if(exact&&b.first>=firstFrame&&
    (!p2.read(reinterpret_cast<char*>(compare.data()),std::streamsize(compare.size()))||
     std::memcmp(compare.data(),data,compare.size())))exact=false;
 csv<<0<<','<<b.ticket.generation<<','<<b.ticket.half<<','<<int(b.proof)<<','<<b.first<<','<<b.frames<<','<<p0[k].qpc<<','<<b.qpc<<','<<freq.QuadPart<<','<<bx<<','<<b.ticket.epoch<<'\n';}
 pcm.write(reinterpret_cast<const char*>(bytes.data()),std::streamsize(used*blockBytes));if(p2.peek()!=std::char_traits<char>::eof())exact=false;csv.close();pcm.close();src.close();res.close();
 using StatsFn=BOOL(WINAPI*)(IASIO*,sd::asio_r3::Stats*);auto getStats=reinterpret_cast<StatsFn>(GetProcAddress(module,"SdA04R3Stats"));sd::asio_r3::Stats st{};
 if(getStats&&getStats(raw,&st)){std::ofstream r3("R3Stats.txt");r3<<"planned="<<st.planned<<"\nentries="<<st.entries<<"\noverdue="<<st.overdue<<"\nextensions="<<st.extensions<<"\nrepayments="<<st.repayments<<"\nrepaid_ticks="<<st.repaid<<"\npeak_debt_ticks="<<st.peakDebt<<"\nend_debt_ticks="<<st.debt<<"\nmax_wake_late_ticks="<<st.maxWakeLate<<"\nfrequency="<<freq.QuadPart<<'\n';}
 using WakeFn=BOOL(WINAPI*)(IASIO*,sd::asio_wake::Stats*);auto getWake=reinterpret_cast<WakeFn>(GetProcAddress(module,"SdA04WakeStats"));sd::asio_wake::Stats ws{};
 if(getWake&&getWake(raw,&ws)){std::ofstream out("WakeStats.txt");out<<"cap="<<ws.cap<<"\n"<<"onThreshold="<<ws.onThreshold<<"\n"<<"offThreshold="<<ws.offThreshold<<"\n"<<"estimate="<<ws.estimate<<"\n"<<"peakEstimate="<<ws.peakEstimate<<"\n"<<"lead="<<ws.lead<<"\n"<<"peakLead="<<ws.peakLead<<"\n"<<"firstArms="<<ws.firstArms<<"\n"<<"compensatedArms="<<ws.compensatedArms<<"\n"<<"samples="<<ws.samples<<"\n"<<"clipped="<<ws.clipped<<"\n"<<"earlySignals="<<ws.earlySignals<<"\n"<<"maxExcess="<<ws.maxExcess<<"\n"<<"guardRearms="<<ws.guardRearms<<"\n"<<"tailWaits="<<ws.tailWaits<<"\n"<<"tailTicks="<<ws.tailTicks<<"\n"<<"maxTailTicks="<<ws.maxTailTicks<<"\n"<<"frequency="<<freq.QuadPart<<'\n';}
 using RecoveryFn=BOOL(WINAPI*)(IASIO*,sd::asio_wake::RecoveryStats*);auto getRecovery=reinterpret_cast<RecoveryFn>(GetProcAddress(module,"SdA04RecoveryStats"));sd::asio_wake::RecoveryStats rs{};
 if(getRecovery&&getRecovery(raw,&rs)){std::ofstream out("RecoveryStats.txt");out<<"target="<<rs.target<<"\n"<<"debtPlans="<<rs.debtPlans<<"\n"<<"expandedPlans="<<rs.expandedPlans<<"\n"<<"recoveryArms="<<rs.recoveryArms<<"\n"<<"appliedLeadTicks="<<rs.appliedLeadTicks<<"\n"<<"maxAppliedLead="<<rs.maxAppliedLead<<"\n"<<"recoverySamples="<<rs.recoverySamples<<"\n"<<"recoveryClipped="<<rs.recoveryClipped<<"\n"<<"repaymentPlans="<<rs.repaymentPlans<<"\n"<<"repaymentAtCap="<<rs.repaymentAtCap<<"\n"<<"entries="<<rs.entries<<"\n"<<"lateEntries="<<rs.lateEntries<<"\n"<<"maxEntryLate="<<rs.maxEntryLate<<"\n"<<"added="<<rs.added<<"\n"<<"repaid="<<rs.repaid<<"\n"<<"finalDebt="<<rs.finalDebt<<"\n"<<"baseCap="<<rs.baseCap<<"\n"<<"expandedCap="<<rs.expandedCap<<"\n"<<"frequency="<<freq.QuadPart<<'\n';}
 using RepaymentFn=BOOL(WINAPI*)(IASIO*,sd::asio_rc3::RepaymentStats*);auto getRepayment=reinterpret_cast<RepaymentFn>(GetProcAddress(module,"SdA04Rc3RepaymentStats"));sd::asio_rc3::RepaymentStats rp{};
 if(getRepayment&&getRepayment(raw,&rp)){std::ofstream out("RepaymentStats.txt");out<<"repaymentCap="<<rp.repaymentCap<<"\n"<<"aboveCapSlackPlans="<<rp.aboveCapSlackPlans<<"\n"<<"aboveCapSlackTicks="<<rp.aboveCapSlackTicks<<"\n"<<"maxAboveCapSlack="<<rp.maxAboveCapSlack<<"\n"<<"aboveOldCapPlans="<<rp.aboveOldCapPlans<<"\n"<<"aboveOldCapTicks="<<rp.aboveOldCapTicks<<"\n"<<"frequency="<<freq.QuadPart<<'\n';}
 using StabilityFn=BOOL(WINAPI*)(IASIO*,sd::asio_rc4::Stats*);auto getStability=reinterpret_cast<StabilityFn>(GetProcAddress(module,"SdA04Rc4StabilityStats"));sd::asio_rc4::Stats ss{};
 if(getStability&&getStability(raw,&ss)){std::ofstream o("StabilityStats.txt");o<<"target="<<ss.target<<"\npolicy="<<ss.policy<<"\nbaseCap="<<ss.baseCap<<"\nexpandedCap="<<ss.expandedCap<<"\nfrequency="<<freq.QuadPart<<'\n';
   auto bucket=[&](const char* prefix,const sd::asio_rc4::Bucket& b){
     o<<prefix<<"plans="<<b.plans<<'\n';
     o<<prefix<<"expandedPlans="<<b.expandedPlans<<'\n';
     o<<prefix<<"firstArms="<<b.firstArms<<'\n';
     o<<prefix<<"appliedLeadTicks="<<b.appliedLeadTicks<<'\n';
     o<<prefix<<"maxAppliedLead="<<b.maxAppliedLead<<'\n';
     o<<prefix<<"samples="<<b.samples<<'\n';
     o<<prefix<<"clipped="<<b.clipped<<'\n';
     o<<prefix<<"entries="<<b.entries<<'\n';
     o<<prefix<<"lateEntries="<<b.lateEntries<<'\n';
     o<<prefix<<"maxEntryLate="<<b.maxEntryLate<<'\n';
     o<<prefix<<"entryLateTicks="<<b.entryLateTicks<<'\n';
   };bucket("zero_",ss.zeroDebt);bucket("debt_",ss.positiveDebt);}

 const bool productFault=failed(raw);auto dispose=d->disposeBuffers();bool ok=started&&end-begin>=duration&&stopResult==ASE_OK&&!fault&&!productFault&&childExit==0&&used==generation&&used>1&&ref&&exact&&csv&&pcm&&src&&res&&dispose==ASE_OK;
 const double observed=used>2&&p1[used-1].qpc>p1[1].qpc?double(used-2)*H*double(freq.QuadPart)/double(p1[used-1].qpc-p1[1].qpc):0.0;
 meta<<"steady_p1_rate_hz="<<std::setprecision(12)<<observed<<"\nsteady_p1_nominal_ratio="<<observed/rate<<"\nrealtime_verdict=REVIEW_REQUIRED\n";
 meta<<"observed_epoch="<<(used?p1[0].ticket.epoch:0)<<"\nbegin_qpc="<<begin<<"\nend_qpc="<<end<<"\nstarted="<<started<<"\nstop="<<stopResult<<"\ndispose_return="<<dispose<<"\nchild_exit="<<childExit<<"\ncallback_fault="<<fault.load()<<"\nproduct_fault="<<productFault<<"\ngenerated_blocks="<<generation<<"\np1_blocks="<<used<<"\np1_reference_exact="<<ref<<"\np1_p2_exact="<<exact<<"\n";
 if(hasCapture)meta<<"frames_before_capture="<<firstFrame<<'\n';
 meta<<"result="<<ok<<'\n';meta.close();
 driver=nullptr;std::cout<<"H="<<H<<" rate="<<rate<<" P1="<<used*H<<" frames generated="<<generation*H<<" stop="<<stopResult<<" consumer="<<childExit<<" PCM_EXACT_NORMAL_TERMINAL="<<(ok?"PASS":"FAIL")<<" steady_P1_Hz="<<std::setprecision(12)<<observed<<" realtime=REVIEW_REQUIRED"<<'\n';return ok?0:1;
}

int wmain(int argc,wchar_t** argv){
 if(argc!=6&&argc!=9)return 2;
 Com com;if(FAILED(com.hr))return 1;
 HMODULE module=LoadLibraryW(argv[1]);if(!module)return 1;
 // Instantiate from the same module that supplies the P1 observer.
 using GetFactory=HRESULT(WINAPI*)(REFCLSID,REFIID,void**);
 const auto getFactory=reinterpret_cast<GetFactory>(GetProcAddress(module,"DllGetClassObject"));
 IClassFactory* factory{};
 if(!getFactory||FAILED(getFactory(SDClsid,IID_IClassFactory,reinterpret_cast<void**>(&factory)))){FreeLibrary(module);return 1;}
 IASIO* raw{};
 const auto created=factory->CreateInstance(nullptr,SDClsid,reinterpret_cast<void**>(&raw));
 factory->Release();
 if(FAILED(created)||!raw){FreeLibrary(module);return 1;}
 std::unique_ptr<IASIO,Release> d(raw);if(!d->init(nullptr)){d.reset();FreeLibrary(module);return 1;}
 const auto sec=unsigned(std::stoul(argv[5]));
 const auto first=trial(raw,module,argv[2],argv[3],unsigned(std::stoul(argv[4])),sec,1);
 int result=first;
 if(argc==9&&first==0){
   // The first trial has stopped, drained its independent consumer, and disposed all buffers.
   // Keep the identical Driver/COM object; the second trial must observe epoch 2, not epoch 1.
   if(!SetCurrentDirectoryW(argv[8]))result=1;
   else result=trial(raw,module,argv[2],argv[6],unsigned(std::stoul(argv[7])),sec,2);
 }
 d.reset();FreeLibrary(module);return result;
}
