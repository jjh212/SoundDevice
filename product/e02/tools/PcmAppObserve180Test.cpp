// STEP08 external app observer: reuse frozen P1 decoder, topology, trace and P2 ABI.
// No render Initialize, source generation, loopback, resampling or protection override.
#define wmain FrozenSyntheticMain
#include "PcmFinal68f180Test.cpp"
#undef wmain
#include <audiopolicy.h>

static std::wstring endpointId(IMMDevice* d) {
    LPWSTR p=nullptr; hr(d->GetId(&p),"GetId");
    std::wstring id(p); CoTaskMemFree(p); return id;
}
static bool defaultEvidence(IMMDevice* d,const fs::path& file) {
    ComPtr<IMMDeviceEnumerator> en;
    hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(en.GetAddressOf())),"enumerator");
    std::ofstream out(file); bool match=true;
    for(int i=0;i<3;++i){
        ComPtr<IMMDevice> ep; HRESULT h=en->GetDefaultAudioEndpoint(eRender,ERole(i),ep.GetAddressOf());
        bool same=SUCCEEDED(h)&&endpointId(ep.Get())==endpointId(d);
        out<<"role_"<<i<<"_matches_target="<<same<<"\nrole_"<<i<<"_hr="<<std::hex<<uint32_t(h)<<std::dec<<'\n';
        if(i<2&&!same)match=false;
    }
    if(!out)throw std::runtime_error("default evidence write");
    return match;
}
static unsigned sessionsEvidence(IMMDevice* d,const fs::path& path) {
    ComPtr<IAudioSessionManager2> mgr;
    hr(d->Activate(__uuidof(IAudioSessionManager2),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(mgr.GetAddressOf())),"session manager");
    ComPtr<IAudioSessionEnumerator> list; hr(mgr->GetSessionEnumerator(list.GetAddressOf()),"session list");
    int n=0;hr(list->GetCount(&n),"session count");
    std::ofstream out(path);out<<"pid,is_chrome,state,process_name_known\n";
    unsigned activeChrome=0,activeOther=0;
    for(int i=0;i<n;++i){
        ComPtr<IAudioSessionControl> control;hr(list->GetSession(i,control.GetAddressOf()),"session item");
        ComPtr<IAudioSessionControl2> c;hr(control.As(&c),"session control2");
        DWORD pid=0;HRESULT ph=c->GetProcessId(&pid);AudioSessionState state;hr(c->GetState(&state),"session state");
        bool chrome=false,known=false;
        Handle p;if(SUCCEEDED(ph)&&pid)p.h=OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION,FALSE,pid);
        if(p.h){wchar_t name[32768];DWORD len=32768;if(QueryFullProcessImageNameW(p.h,0,name,&len)){
            std::wstring full(name,len);auto pos=full.find_last_of(L"\\/");
            chrome=_wcsicmp(full.substr(pos==std::wstring::npos?0:pos+1).c_str(),L"chrome.exe")==0;known=true;
        }}
        out<<pid<<','<<chrome<<','<<int(state)<<','<<known<<'\n';
        if(state==AudioSessionStateActive){if(chrome)++activeChrome;else ++activeOther;}
    }
    if(!out)throw std::runtime_error("session evidence write");
    return activeOther?0:activeChrome; // isolate the intended Chrome session; CSV preserves other active sessions
}
static void mixEvidence(IMMDevice* d,const fs::path& path){
    auto c=activate(d);WAVEFORMATEX* w=nullptr;hr(c->GetMixFormat(&w),"GetMixFormat");
    std::ofstream out(path);out<<"source=GetMixFormat_read_only\nrate="<<w->nSamplesPerSec
        <<"\nchannels="<<w->nChannels<<"\ncontainer_bits="<<w->wBitsPerSample
        <<"\nblock_align="<<w->nBlockAlign<<"\nformat_tag="<<w->wFormatTag<<'\n';
    if(w->wFormatTag==WAVE_FORMAT_EXTENSIBLE&&w->cbSize>=22){
        auto x=reinterpret_cast<WAVEFORMATEXTENSIBLE*>(w);
        out<<"valid_bits="<<x->Samples.wValidBitsPerSample<<"\nchannel_mask="<<x->dwChannelMask
           <<"\nsubformat_data1="<<x->SubFormat.Data1<<'\n';
    }
    REFERENCE_TIME def=0,min=0;auto h=c->GetDevicePeriod(&def,&min);
    out<<"period_hr="<<std::hex<<uint32_t(h)<<std::dec<<"\ndefault_hns="<<def<<"\nminimum_hns="<<min<<'\n';
    CoTaskMemFree(w);if(!out)throw std::runtime_error("mix evidence write");
}
struct AppObservation {sdpcm::Record h;uint64_t observed;size_t offset;};
struct AppResource {uint64_t q,cpu,idle,kernel,user,ws,priv,peak;};
static uint64_t fileTime(FILETIME x){return uint64_t(x.dwLowDateTime)|(uint64_t(x.dwHighDateTime)<<32);}
static AppResource appResource(){
    FILETIME a{},b{},k{},u{},i{},sk{},su{};PROCESS_MEMORY_COUNTERS_EX m{};m.cb=sizeof(m);
    if(!GetProcessTimes(GetCurrentProcess(),&a,&b,&k,&u)||!GetSystemTimes(&i,&sk,&su)||
       !GetProcessMemoryInfo(GetCurrentProcess(),reinterpret_cast<PROCESS_MEMORY_COUNTERS*>(&m),sizeof(m)))
        win(GetLastError(),"resource counters");
    return {uint64_t(qpc()),fileTime(k)+fileTime(u),fileTime(i),fileTime(sk),fileTime(su),m.WorkingSetSize,m.PrivateUsage,m.PeakWorkingSetSize};
}
static void appTiming(const std::vector<AppObservation>& rows,const fs::path& dir){
    std::ofstream timing(dir/L"P2_observations.csv");
    timing<<"record_seq,first_frame,frames,p1_qpc,p2_qpc,qpc_frequency,acx_packet,flags\n";
    for(auto& r:rows)timing<<r.h.record_seq<<','<<r.h.first_frame<<','<<r.h.frame_count<<','<<r.h.p1_qpc<<','<<r.observed<<','<<r.h.qpc_frequency<<','<<r.h.acx_packet<<','<<r.h.flags<<'\n';
    if(!timing)throw std::runtime_error("timing write");
    std::ofstream out(dir/L"Clock.csv"),g(dir/L"GapEvents.csv"),delay(dir/L"DelayMetrics.csv");
    out<<"boundary,intervals,span_frames,elapsed_ms,effective_rate_hz,rate_error_ppm,drift_ms,phase_pp_ms,min_gap_ms,max_gap_ms,mean_gap_ms,jitter_p99_ms,jitter_max_ms,gaps_over_2T,total_excess_ms,max_excess_ms,unrecovered_at_end\n";
    g<<"boundary,frame,gap_ms,expected_ms,excess_over_2T_ms,pre_phase_ms,post_phase_ms,recovered,recovery_ms\n";
    out<<std::setprecision(12);g<<std::setprecision(12);delay<<std::setprecision(12);
    if(rows.size()>1){
        for(int edge=0;edge<2;++edge){
            const char* name=edge?"P2":"P1";
            auto tick=[&](size_t i){return edge?rows[i].observed:rows[i].h.p1_qpc;};
            const auto rate=rows.front().h.sample_rate_hz;
            std::vector<double> jitter;
            struct Gap{uint64_t frame,q;double gap,expected,excess,pre,post,recovery;bool recovered;};
            std::vector<Gap> gaps;std::vector<size_t> pending;
            double minGap=0,maxGap=0,sum=0,lo=0,hi=0,prevPhase=0,excess=0,maxExcess=0;
            bool valid=true;
            for(size_t i=1;i<rows.size();++i){
                if(tick(i)<=tick(i-1)||rows[i].h.first_frame!=rows[i-1].h.first_frame+rows[i-1].h.frame_count||!rows[i-1].h.frame_count){valid=false;break;}
                double dt=ms(tick(i)-tick(i-1)),nom=1000.0*rows[i-1].h.frame_count/rate;
                double phase=ms(tick(i)-tick(0))-1000.0*(rows[i].h.first_frame-rows.front().h.first_frame)/rate;
                if(i==1||dt<minGap)minGap=dt;maxGap=std::max(maxGap,dt);sum+=dt;
                lo=std::min(lo,phase);hi=std::max(hi,phase);jitter.push_back(std::abs(dt-nom));
                for(size_t j=pending.size();j>0;--j){auto& x=gaps[pending[j-1]];if(phase<=x.pre){x.recovered=true;x.recovery=ms(tick(i)-x.q);pending.erase(pending.begin()+j-1);}}
                if(dt>2*nom){double over=dt-2*nom;excess+=over;maxExcess=std::max(maxExcess,over);pending.push_back(gaps.size());gaps.push_back({rows[i].h.first_frame,tick(i),dt,nom,over,prevPhase,phase,0,false});}
                prevPhase=phase;
            }
            // P2 completion observation may be nonmonotonic despite logical sequence;
            // never invent a clock metric in that case.
            if(!valid||jitter.empty())continue;
            std::sort(jitter.begin(),jitter.end());double elapsed=ms(tick(rows.size()-1)-tick(0));
            uint64_t span=rows.back().h.first_frame-rows.front().h.first_frame;
            double effective=1000.0*span/elapsed,drift=elapsed-1000.0*span/rate;
            out<<name<<','<<jitter.size()<<','<<span<<','<<elapsed<<','<<effective<<','<<(effective/rate-1)*1e6<<','<<drift<<','<<hi-lo<<','<<minGap<<','<<maxGap<<','<<sum/jitter.size()<<','<<jitter[std::min(jitter.size()-1,size_t(.99*jitter.size()))]<<','<<jitter.back()<<','<<gaps.size()<<','<<excess<<','<<maxExcess<<','<<pending.size()<<'\n';
            for(auto& x:gaps){g<<name<<','<<x.frame<<','<<x.gap<<','<<x.expected<<','<<x.excess<<','<<x.pre<<','<<x.post<<','<<x.recovered<<',';if(x.recovered)g<<x.recovery;g<<'\n';}
        }
    }
    delay<<"metric,measurement_status,records,weight,p50_ms,p99_ms,max_ms\nT01,NOT_MEASURED_NO_P0,,,,,\nT02,NOT_MEASURED_NO_P0,,,,,\n";
    std::vector<WeightedDelay> t12;for(auto& r:rows)if(r.observed>=r.h.p1_qpc)t12.push_back({ms(r.observed-r.h.p1_qpc),1});
    if(!t12.empty()){auto n=t12.size();delay<<"T12,MEASURED,"<<n<<','<<n<<','<<delayQuantile(t12,.5)<<','<<delayQuantile(t12,.99)<<','<<delayQuantile(t12,1)<<'\n';}
    if(!out||!g||!delay)throw std::runtime_error("metric write");
}
#include <functional>
#include <mutex>
struct FormatNotice {uint64_t tick;};
class FormatWatch : public IMMNotificationClient {
    volatile LONG refs_=1;
    std::wstring target_;
    std::mutex mutex_;
    std::vector<FormatNotice> events_;
public:
    explicit FormatWatch(std::wstring target):target_(std::move(target)){}
    HRESULT STDMETHODCALLTYPE QueryInterface(REFIID iid,void** p) override {
        if(!p)return E_POINTER;*p=nullptr;
        if(iid==__uuidof(IUnknown)||iid==__uuidof(IMMNotificationClient)){*p=static_cast<IMMNotificationClient*>(this);AddRef();return S_OK;}
        return E_NOINTERFACE;
    }
    ULONG STDMETHODCALLTYPE AddRef() override {return InterlockedIncrement(&refs_);}
    ULONG STDMETHODCALLTYPE Release() override {auto n=InterlockedDecrement(&refs_);if(!n)delete this;return n;}
    HRESULT STDMETHODCALLTYPE OnDeviceStateChanged(LPCWSTR,DWORD) override{return S_OK;}
    HRESULT STDMETHODCALLTYPE OnDeviceAdded(LPCWSTR) override{return S_OK;}
    HRESULT STDMETHODCALLTYPE OnDeviceRemoved(LPCWSTR) override{return S_OK;}
    HRESULT STDMETHODCALLTYPE OnDefaultDeviceChanged(EDataFlow,ERole,LPCWSTR) override{return S_OK;}
    HRESULT STDMETHODCALLTYPE OnPropertyValueChanged(LPCWSTR id,const PROPERTYKEY key) override {
        // PKEY_AudioEngine_DeviceFormat: system notification, not UI click time.
        static const GUID formatKey={0xf19f064d,0x082c,0x4e27,{0xbc,0x73,0x68,0x82,0xa1,0xbb,0x8e,0x4c}};
        if(id&&target_==id&&key.pid==0&&IsEqualGUID(key.fmtid,formatKey)){
            auto t=uint64_t(qpc());
            try{std::lock_guard<std::mutex> lock(mutex_);events_.push_back({t});}catch(...){return E_OUTOFMEMORY;}
        }
        return S_OK;
    }
    std::vector<FormatNotice> snapshot(){std::lock_guard<std::mutex> lock(mutex_);return events_;}
};
struct FormatRegistration {
    ComPtr<IMMDeviceEnumerator> en;ComPtr<FormatWatch> watch;bool registered=false;
    ~FormatRegistration(){if(registered)en->UnregisterEndpointNotificationCallback(watch.Get());}
};
struct EpochTiming {uint64_t first=0,last=0,arm=0,firstP1=0;uint32_t rate=0,bits=0,valid=0,encoding=0;};

static int observeEpoch(const fs::path& dir,const wchar_t* adapter,uint64_t deadline,std::vector<std::function<int()>>& analyses,bool& transition,EpochTiming& timing){
    bool created=false;int rc=2;transition=false;
    try{
        if(fs::exists(dir)||!fs::create_directories(dir))throw std::runtime_error("new output directory required");
        created=true;
        auto d=selectEndpoint(adapter,dir);mixEvidence(d.Get(),dir/L"WindowsMix.txt");
        if(!defaultEvidence(d.Get(),dir/L"DefaultBefore.txt"))throw std::runtime_error("default console/multimedia endpoint not Sound Device");
        sessionsEvidence(d.Get(),dir/L"SessionsBefore.csv");
        Trace trace(G2,dir/L"P1.etl");sdclient::Client consumer;
        if(consumer.caps().max_payload_bytes!=TestPayloadCap||consumer.caps().max_pending_requests!=TestCreditCap||
           consumer.caps().max_retained_output_bytes!=uint64_t(TestCreditCap)*(sizeof(sdpcm::Record)+TestPayloadCap))throw std::runtime_error("capacity contract");
        save(dir/L"Caps.bin",&consumer.caps(),sizeof(consumer.caps()));
        std::vector<uint8_t> p2;std::vector<AppObservation> rows;std::vector<AppResource> res;
        p2.reserve(64*1024*1024);rows.reserve(30000);
        struct Mmc {HANDLE h=nullptr;~Mmc(){if(h)AvRevertMmThreadCharacteristics(h);}} mm;
        DWORD task=0;mm.h=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        if(!mm.h||!AvSetMmThreadPriority(mm.h,AVRT_PRIORITY_NORMAL))win(GetLastError(),"receiver MMCSS");
        {std::ofstream x(dir/L"ConsumerScheduling.txt");x<<"requested_credits=7\nactual_credits=7\nreceiver_mmcss=Pro Audio\nreceiver_relative_priority=NORMAL\n";}
        consumer.prepare(7);
        uint64_t arm=0,first=0,last=0,stopAt=0,lastStatusCheck=0;
        bool window=false,sourceEnded=false,terminalValid=false,resourceValid=true;sdpcm::Status terminal{};
        std::string receiveError,stopError;unsigned chromeActive=0;bool defaultAfter=false;
        // Audio-session COM enumeration runs off the MMCSS receiver data path.
        std::atomic<bool> sampleSessions{false},cancelSessions{false};
        std::thread sessionWorker([&]{
            while(!sampleSessions.load()&&!cancelSessions.load())Sleep(10);
            if(cancelSessions.load())return;
            HRESULT h=CoInitializeEx(nullptr,COINIT_MULTITHREADED);
            if(FAILED(h))return;
            try{chromeActive=sessionsEvidence(d.Get(),dir/L"SessionsDuring.csv");}
            catch(const std::exception& e){std::ofstream x(dir/L"SessionEvidenceError.txt");x<<e.what();}
            CoUninitialize();
        });
        struct JoinSession{std::atomic<bool>& stop;std::thread& worker;~JoinSession(){stop.store(true);if(worker.joinable())worker.join();}} joinSession{cancelSessions,sessionWorker};
        consumer.arm();arm=uint64_t(qpc());lastStatusCheck=arm;
        const auto sessionId=consumer.caps().session_id;
        sdclient::Consumer receive=[&](const sdpcm::Record& h,uint64_t observed,const uint8_t* pcm){
            size_t offset=p2.size();append(p2,&observed,sizeof(observed));append(p2,&h,sizeof(h));append(p2,pcm,h.payload_bytes);
            rows.push_back({h,observed,offset});if(!first)first=observed;last=observed;
        };
        std::cout<<"ARMED epoch "<<sessionId<<": keep YouTube playing; Windows format changes allowed.\n"<<std::flush;
        try{
            res.push_back(appResource());
            for(;;){
                bool progress=consumer.pump(100,receive);auto now=uint64_t(qpc());
                if(now-res.back().q>=uint64_t(freq))res.push_back(appResource());
                if(first&&!sampleSessions.load())sampleSessions.store(true);
                if(now>=deadline){window=true;stopAt=now;break;}
                if(!progress||now-lastStatusCheck>=uint64_t(freq)){
                    lastStatusCheck=now;auto state=consumer.status();
                    if(state.state>=sdpcm::StateDraining){
                        if(state.reason==sdpcm::ReasonSourcePauseOrStop||state.reason==sdpcm::ReasonSourceRelease||state.reason==sdpcm::ReasonEos){sourceEnded=true;stopAt=now;break;}
                        throw std::runtime_error("unexpected terminal reason="+std::to_string(state.reason));
                    }
                    if(state.state==sdpcm::StateRunning&&first&&now-last>=uint64_t(freq)*3)throw std::runtime_error("running supply timeout (3s without P2)");
                }
            }
        }catch(const std::exception& e){receiveError=e.what();}
        try{terminal=consumer.stopAndDrain(receive);terminalValid=true;}catch(const std::exception& e){stopError=e.what();}
        try{res.push_back(appResource());}catch(...){resourceValid=false;}
        trace.stop();cancelSessions.store(true);if(sessionWorker.joinable())sessionWorker.join();
        try{defaultAfter=defaultEvidence(d.Get(),dir/L"DefaultAfter.txt");auto afterChrome=sessionsEvidence(d.Get(),dir/L"SessionsAfter.csv");if(!chromeActive)chromeActive=afterChrome;}catch(const std::exception& e){std::ofstream x(dir/L"RouteEvidenceError.txt");x<<e.what();}
        // Capture ends here. Defer expensive PCM audit until all epochs finish.
        // Client and trace objects are destroyed before the next ARM.
        timing.arm=arm;timing.first=first;timing.last=last;
        if(!rows.empty()){auto h=rows.front().h;timing.firstP1=h.p1_qpc;timing.rate=h.sample_rate_hz;timing.bits=h.container_bits;timing.valid=h.valid_bits;timing.encoding=h.encoding;}
        const auto traceLost=trace.lost;
        transition=sourceEnded&&terminalValid&&sdclient::exactNormal(terminal)&&receiveError.empty()&&stopError.empty()&&
            (terminal.reason==sdpcm::ReasonSourcePauseOrStop||terminal.reason==sdpcm::ReasonSourceRelease||terminal.reason==sdpcm::ReasonEos);
        const bool reconnect=transition;
        analyses.emplace_back([=,p2=std::move(p2),rows=std::move(rows),res=std::move(res)]() mutable ->int {
        save(dir/L"P2.bin",p2.data(),p2.size());if(terminalValid)save(dir/L"TerminalStatus.bin",&terminal,sizeof(terminal));
        {std::ofstream x(dir/L"ExecutionErrors.txt");x<<"receiver="<<(receiveError.empty()?"NONE":receiveError)<<"\nstop_and_drain="<<(stopError.empty()?"NONE":stopError)<<"\nterminal_status_valid="<<terminalValid<<'\n';}
        {std::ofstream x(dir/L"Resources.csv");x<<"qpc,process_cpu_100ns,system_idle_100ns,system_kernel_100ns,system_user_100ns,working_set_bytes,private_bytes,peak_working_set_bytes\n";for(auto& v:res)x<<v.q<<','<<v.cpu<<','<<v.idle<<','<<v.kernel<<','<<v.user<<','<<v.ws<<','<<v.priv<<','<<v.peak<<'\n';if(!x)resourceValid=false;}
        auto p1=loadP1(dir/L"P1.etl",sessionId);
        {std::ofstream x(dir/L"Boundary.csv");x<<"version,seq,branch,qpc_lo,qpc_hi,session_lo,session_hi,packet,current,next,running,packet_count,slot_index,slot_valid,slot_packet,flags,eos_bytes,packet_bytes,block_align,eos_submitted,submission_fault,accepted_records,ntstatus,slot_bytes,slot_flags,source_attached\n";for(auto& row:p1.boundary){for(size_t i=0;i<row.size();++i)x<<(i?",":"")<<row[i];x<<'\n';}if(!x)throw std::runtime_error("boundary write");}
        uint64_t matched=0,modified=0,metadata=0,missing=0,extra=0,p1Frames=0,p2Frames=0,sequence=0;
        uint64_t nextFrame=0,nextSeq=0;uint32_t prevPacket=0;bool firstP1=true;
        for(auto& kv:p1.records){auto& h=kv.second.header;p1Frames+=h.frame_count;if(h.record_seq!=nextSeq||h.first_frame!=nextFrame||(!firstP1&&h.acx_packet!=uint32_t(prevPacket+1)))++sequence;nextSeq=h.record_seq+1;nextFrame=h.first_frame+h.frame_count;prevPacket=h.acx_packet;firstP1=false;}
        for(auto& x:rows){
            p2Frames+=x.h.frame_count;auto it=p1.records.find(x.h.record_seq);
            if(it==p1.records.end()){extra+=x.h.frame_count;continue;}
            auto& a=it->second;auto& h=x.h;
            if(std::memcmp(&a.header,&h,sizeof(h))||a.payload.size()!=h.payload_bytes){++metadata;continue;}
            auto bytes=p2.data()+x.offset+sizeof(uint64_t)+sizeof(sdpcm::Record);
            for(uint32_t i=0;i<h.frame_count;++i){if(std::memcmp(a.payload.data()+size_t(i)*h.block_align,bytes+size_t(i)*h.block_align,h.block_align))++modified;else ++matched;}
        }
        // P2 client already checks unique consecutive sequence; compare missing keys explicitly.
        for(auto& kv:p1.records)if(kv.first>=rows.size())missing+=kv.second.header.frame_count;
        unsigned b11=0,b13=0,b31=0;for(auto& row:p1.boundary){b11+=row[2]==11;b13+=row[2]==13;b31+=row[2]==31;}
        uint64_t coverage=first&&last>=first?last-first:0;
        bool terminalOk=terminalValid&&sdclient::exactNormal(terminal)&&((window&&terminal.state==sdpcm::StateStopped&&terminal.reason==sdpcm::ReasonClientStop)||reconnect)&&!terminal.pending_requests&&!terminal.in_flight_requests&&terminal.accepted_frames==p1Frames&&terminal.published_frames==p2Frames&&terminal.accepted_records==p1.records.size()&&terminal.published_records==rows.size();
        bool exact=(window||reconnect)&&receiveError.empty()&&stopError.empty()&&terminalOk&&!traceLost&&!p1.malformed&&!p1.boundaryMalformed&&!p1.boundary.empty()&&!b11&&!b13&&!b31&&!sequence&&!metadata&&!modified&&!missing&&!extra&&p1Frames>0&&matched==p1Frames&&matched==p2Frames&&p1.records.size()==rows.size();
        bool route=chromeActive>0&&defaultAfter;
        {std::ofstream x(dir/L"Results.txt");x<<"P01="<<(exact?"PASS":"FAIL_OR_UNPROVEN")<<"\nT01_ROUTE_EVIDENCE="<<(route?"CHROME_ACTIVE_TARGET_DEFAULT":"UNPROVEN")<<"\nP1_records="<<p1.records.size()<<"\nP2_records="<<rows.size()<<"\nP1_frames="<<p1Frames<<"\nP2_frames="<<p2Frames<<"\nmatched_frames="<<matched<<"\nmodified_frames="<<modified<<"\nmissing_frames="<<missing<<"\nextra_frames="<<extra<<"\nmetadata_mismatches="<<metadata<<"\nsequence_errors="<<sequence<<"\nETW_lost="<<traceLost<<"\nmalformed_events="<<p1.malformed<<"\nboundary_malformed="<<p1.boundaryMalformed<<"\nB11="<<b11<<"\nB13="<<b13<<"\nB31="<<b31<<"\nterminal_ok="<<terminalOk<<"\nwindow_complete="<<window<<"\nnormal_source_transition="<<reconnect<<"\nterminal_reason="<<terminal.reason<<"\nP2_span_ms="<<ms(coverage)<<"\nactive_chrome_sessions="<<chromeActive<<"\nP0=UNAVAILABLE\nresource_counters_valid="<<resourceValid<<'\n';if(!x)throw std::runtime_error("results write");}
        {std::ofstream x(dir/L"Context.txt");x<<"session_id="<<sessionId<<"\nqpc_frequency="<<freq<<"\nrequested_observation_seconds=180\narm_qpc="<<arm<<"\nfirst_p2_qpc="<<first<<"\nlast_p2_qpc="<<last<<"\nstop_request_qpc="<<stopAt<<"\nmode_evidence=Windows default endpoint + Chrome active audio session + operator routing; no direct ACX share-mode flag\nP0=UNAVAILABLE\n";
         if(!rows.empty()){auto h=rows.front().h;x<<"sample_rate="<<h.sample_rate_hz<<"\nchannels="<<h.channels<<"\ncontainer_bits="<<h.container_bits<<"\nvalid_bits="<<h.valid_bits<<"\nencoding="<<h.encoding<<"\nblock_align="<<h.block_align<<"\nchannel_mask="<<h.channel_mask<<"\nreference_mapped_68f="<<(68ull*h.sample_rate_hz+24000)/48000<<'\n';std::map<uint32_t,uint64_t> counts;for(auto& v:rows)++counts[v.h.frame_count];for(auto& kv:counts)x<<"actual_frames_"<<kv.first<<"_records="<<kv.second<<'\n';}if(!x)throw std::runtime_error("context write");}
        if(!rows.empty())appTiming(rows,dir); // failed-run values are partial, never pass evidence
        {std::ofstream x(dir/L"ResourceSummary.csv");x<<"status,cpu_ms,one_core_pct,peak_ws_bytes,peak_private_bytes\n";if(resourceValid&&res.size()>1&&res.back().q>res.front().q){double cpu=(res.back().cpu-res.front().cpu)/10000.0;uint64_t ws=0,priv=0;for(auto& v:res){ws=std::max(ws,v.peak);priv=std::max(priv,v.priv);}x<<"MEASURED,"<<cpu<<','<<100.0*cpu/ms(res.back().q-res.front().q)<<','<<ws<<','<<priv<<'\n';}else x<<"NOT_MEASURED,,,,\n";}
        std::cout<<"P01="<<(exact?"PASS":"FAIL_OR_UNPROVEN")<<" CHROME_ROUTE="<<(route?"OBSERVED":"UNPROVEN")<<" MATCHED="<<matched<<std::endl;
        return exact&&route&&resourceValid?0:1;
        });
        rc=(window||transition)&&receiveError.empty()&&stopError.empty()&&terminalValid?0:1;
    }catch(const std::exception& e){if(created){std::ofstream x(dir/L"Failure.txt");x<<e.what()<<'\n';}std::cerr<<"HOLD_OR_FAIL: "<<e.what()<<std::endl;}
    return rc;
}
int wmain(int argc,wchar_t** argv){
    if(argc==4&&std::wstring(argv[2])==L"--identify-only")return FrozenSyntheticMain(argc,argv);
    if(argc!=4||std::wstring(argv[2])!=L"--observe-nonprotected-chrome"||!argv[3][0])return 2;
    HRESULT com=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(com))return 2;
    int rc=2;fs::path root=argv[1];bool created=false;
    try{
        if(fs::exists(root)||!fs::create_directories(root))throw std::runtime_error("new output directory required");
        created=true;LARGE_INTEGER f{};if(!QueryPerformanceFrequency(&f)||f.QuadPart<=0)throw std::runtime_error("QPC");freq=f.QuadPart;
        FormatRegistration registration;
        auto target=selectEndpoint(argv[3],root);
        hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(registration.en.GetAddressOf())),"format watcher enumerator");
        registration.watch.Attach(new FormatWatch(endpointId(target.Get())));
        hr(registration.en->RegisterEndpointNotificationCallback(registration.watch.Get()),"register format notification");
        registration.registered=true;
        uint64_t start=uint64_t(qpc()),deadline=start+uint64_t(freq)*180;
        std::vector<EpochTiming> timings;
        std::vector<std::function<int()>> analyses;
        std::ofstream epochs(root/L"Epochs.csv");epochs<<"epoch,begin_qpc,end_qpc,capture_exit,normal_transition\n";
        unsigned n=0;bool captureOK=true;
        while(uint64_t(qpc())<deadline){
            ++n;bool transition=false;auto begin=uint64_t(qpc());
            EpochTiming timing;int e=observeEpoch(root/(L"epoch_"+std::to_wstring(n)),argv[3],deadline,analyses,transition,timing);timings.push_back(timing);
            epochs<<n<<','<<begin<<','<<qpc()<<','<<e<<','<<transition<<'\n';epochs.flush();
            if(e){captureOK=false;break;}
            if(!transition)break;
            std::cout<<"SOURCE TRANSITION: reconnecting automatically.\n"<<std::flush;
        }
        auto end=uint64_t(qpc());
        hr(registration.en->UnregisterEndpointNotificationCallback(registration.watch.Get()),"unregister format notification");registration.registered=false;
        auto notices=registration.watch.Get()->snapshot();
        {std::ofstream f(root/L"FormatNotifications.csv");f<<"qpc,ms_from_start\n";for(auto& n:notices)f<<n.tick<<','<<(double(n.tick)-double(start))*1000.0/double(freq)<<'\n';}
        {std::ofstream f(root/L"FormatTransitions.csv");f<<"old_epoch,new_epoch,old_rate,old_container,old_valid,old_encoding,new_rate,new_container,new_valid,new_encoding,old_last_p2_qpc,new_first_p1_qpc,new_first_p2_qpc,new_arm_qpc,format_notification_qpc,notification_candidates,notification_to_new_p2_ms,old_to_new_p2_ms,arm_to_new_p2_ms\n";for(size_t i=1;i<timings.size();++i){auto a=timings[i-1],b=timings[i];if(!a.last||!b.first)continue;uint64_t nt=0;unsigned count=0;for(auto& n:notices)if(n.tick>=a.first&&n.tick<=b.first&&(i==1||n.tick>timings[i-2].last)){if(n.tick>=a.last||n.tick>=a.arm){nt=n.tick;++count;}}f<<i<<','<<i+1<<','<<a.rate<<','<<a.bits<<','<<a.valid<<','<<a.encoding<<','<<b.rate<<','<<b.bits<<','<<b.valid<<','<<b.encoding<<','<<a.last<<','<<b.firstP1<<','<<b.first<<','<<b.arm<<',';if(count==1)f<<nt;f<<','<<count<<',';if(count==1)f<<ms(b.first-nt);f<<',';if(b.first>=a.last)f<<ms(b.first-a.last);f<<',';if(b.first>=b.arm)f<<ms(b.first-b.arm);f<<'\n';}}
        std::cout<<"OBSERVATION ENDED: pause/close YouTube; auditing epochs.\n"<<std::flush;
        bool auditOK=!analyses.empty();
        for(auto& audit:analyses){try{if(audit()!=0)auditOK=false;}catch(const std::exception& e){auditOK=false;std::cerr<<e.what()<<std::endl;}}
        std::ofstream result(root/L"Results.txt");
        result<<"P01="<<(captureOK&&auditOK&&end>=deadline?"PASS_EPOCHS_PENDING_TRANSITION_REVIEW":"FAIL_OR_UNPROVEN")<<"\nrequested_seconds=180\nwall_elapsed_ms="<<ms(end-start)<<"\nepochs="<<n<<"\ntransition_reason_requires_format_evidence=1\n";
        rc=captureOK&&auditOK&&end>=deadline?0:1;
    }catch(const std::exception& e){if(created){std::ofstream x(root/L"Failure.txt");x<<e.what();}std::cerr<<e.what()<<std::endl;}
    CoUninitialize();return rc;
}
