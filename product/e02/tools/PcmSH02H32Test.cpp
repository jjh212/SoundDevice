// SH01 derived from STEP08 T02 observer blob 11af13e0a45137457f6f348093e4be0fda0d0bf1; preserve P1/P2 audit and consumer.
// No loopback, resampling, source selection or protection override.
#define wmain FrozenSyntheticMain
#include "PcmFinal68f180Test.cpp"
#undef wmain
static constexpr unsigned TransitionObservationSeconds = 30;
static UINT32 shFamily=32;
#include <audiopolicy.h>
#include <set>
#include <iterator>
#include <map>
#include <mutex>
#include <cwctype>

static std::wstring endpointId(IMMDevice* d) {
    LPWSTR p=nullptr; hr(d->GetId(&p),"GetId");
    std::wstring id(p); CoTaskMemFree(p); return id;
}
// Resolve a uniquely identified physical monitor endpoint, then compare its
// stable ID, not the display-name spelling. Log all property HRESULTs.
static std::string probeUtf8(const wchar_t* p);
struct PhysicalEndpointEvidence {
    std::wstring id, friendly, description, interfaceName;
    HRESULT idHr=E_FAIL, storeHr=E_FAIL, friendlyHr=E_FAIL, descHr=E_FAIL, interfaceHr=E_FAIL;
};
static std::wstring propertyText(IPropertyStore* store,REFPROPERTYKEY key,HRESULT& h){
    PROPVARIANT v;PropVariantInit(&v);
    h=store->GetValue(key,&v);
    std::wstring text;
    if(SUCCEEDED(h)&&v.vt==VT_LPWSTR&&v.pwszVal)text=v.pwszVal;
    else if(SUCCEEDED(h))h=HRESULT_FROM_WIN32(ERROR_INVALID_DATA);
    PropVariantClear(&v);return text;
}
static PhysicalEndpointEvidence physicalEvidence(IMMDevice* ep){
    PhysicalEndpointEvidence v;LPWSTR id=nullptr;
    v.idHr=ep->GetId(&id);if(SUCCEEDED(v.idHr)&&id)v.id=id;CoTaskMemFree(id);
    ComPtr<IPropertyStore> p;v.storeHr=ep->OpenPropertyStore(STGM_READ,p.GetAddressOf());
    if(SUCCEEDED(v.storeHr)&&p){
        v.friendly=propertyText(p.Get(),PKEY_Device_FriendlyName,v.friendlyHr);
        v.description=propertyText(p.Get(),PKEY_Device_DeviceDesc,v.descHr);
        v.interfaceName=propertyText(p.Get(),PKEY_DeviceInterface_FriendlyName,v.interfaceHr);
    }
    return v;
}
static bool acerModel(const std::wstring& name){
    const std::wstring key=L"acerx34p";
    for(size_t at=0;at<name.size();++at){
        if(at&&std::iswalnum(name[at-1]))continue;
        size_t pos=at,k=0;
        while(k<key.size()&&pos<name.size()){
            if(std::iswspace(name[pos])){++pos;continue;}
            if(std::towlower(name[pos])!=key[k])break;
            ++pos;++k;
        }
        if(k==key.size()&&(pos==name.size()||!std::iswalnum(name[pos])))return true;
    }return false;
}
static void writePhysical(std::ostream& o,const std::string& p,const PhysicalEndpointEvidence& v){
    o<<p<<"_id="<<probeUtf8(v.id.c_str())<<"\n"<<p<<"_friendly_name="<<probeUtf8(v.friendly.c_str())
     <<"\n"<<p<<"_description="<<probeUtf8(v.description.c_str())<<"\n"<<p<<"_interface_name="<<probeUtf8(v.interfaceName.c_str())
     <<"\n"<<p<<"_id_hr=0x"<<std::hex<<uint32_t(v.idHr)
     <<"\n"<<p<<"_store_hr=0x"<<uint32_t(v.storeHr)<<"\n"<<p<<"_friendly_hr=0x"<<uint32_t(v.friendlyHr)
     <<"\n"<<p<<"_description_hr=0x"<<uint32_t(v.descHr)<<"\n"<<p<<"_interface_hr=0x"<<uint32_t(v.interfaceHr)<<std::dec<<'\n';
}
static std::mutex physicalLock;
static std::wstring pinnedPhysicalId;
static bool defaultEvidence(IMMDevice* d,const fs::path& file) {
    ComPtr<IMMDeviceEnumerator> en;
    hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(en.GetAddressOf())),"enumerator");
    std::ofstream out(file);if(!out)throw std::runtime_error("default evidence open");
    const auto target=endpointId(d);
    std::wstring expected;
    {
        std::lock_guard<std::mutex> lock(physicalLock);
        if(pinnedPhysicalId.empty()){
            ComPtr<IMMDeviceCollection> collection;auto e=en->EnumAudioEndpoints(eRender,DEVICE_STATE_ACTIVE,collection.GetAddressOf());
            UINT count=0;auto c=SUCCEEDED(e)&&collection?collection->GetCount(&count):E_FAIL;
            out<<"enumerate_hr=0x"<<std::hex<<uint32_t(e)<<"\ncount_hr=0x"<<uint32_t(c)<<std::dec<<"\nendpoint_count="<<count<<'\n';
            std::set<std::wstring> candidates;
            if(SUCCEEDED(c))for(UINT i=0;i<count;++i){
                ComPtr<IMMDevice> ep;auto h=collection->Item(i,ep.GetAddressOf());
                out<<"candidate_"<<i<<"_item_hr=0x"<<std::hex<<uint32_t(h)<<std::dec<<'\n';
                if(FAILED(h)||!ep)continue;
                auto v=physicalEvidence(ep.Get());writePhysical(out,"candidate_"+std::to_string(i),v);
                if(!v.id.empty()&&v.id!=target&&(acerModel(v.friendly)||acerModel(v.description)||acerModel(v.interfaceName)))candidates.insert(v.id);
            }
            out<<"expected_candidate_count="<<candidates.size()<<'\n';
            if(candidates.size()==1)pinnedPhysicalId=*candidates.begin();
        }
        expected=pinnedPhysicalId;
    }
    out<<"expected_physical_id="<<probeUtf8(expected.c_str())<<"\ntarget_endpoint_id="<<probeUtf8(target.c_str())<<'\n';
    bool match=!expected.empty()&&expected!=target;
    for(int i=0;i<3;++i){
        ComPtr<IMMDevice> ep;HRESULT h=en->GetDefaultAudioEndpoint(eRender,ERole(i),ep.GetAddressOf());
        PhysicalEndpointEvidence v;if(SUCCEEDED(h)&&ep)v=physicalEvidence(ep.Get());
        const bool same=!v.id.empty()&&v.id==target;
        const bool physical=!expected.empty()&&!v.id.empty()&&!same&&v.id==expected;
        auto tag="role_"+std::to_string(i);writePhysical(out,tag,v);
        out<<tag<<"_matches_target="<<same<<"\n"<<tag<<"_matches_expected_physical="<<physical<<"\n"<<tag<<"_hr=0x"<<std::hex<<uint32_t(h)<<std::dec<<'\n';
        if(i<2&&!physical)match=false;
    }
    out<<"physical_default_confirmed="<<match<<'\n';
    if(!out)throw std::runtime_error("default evidence write");
    return match;
}
static DWORD requestPid=0;
static unsigned sessionsEvidence(IMMDevice* d,const fs::path& path,unsigned* other=nullptr,unsigned* requester=nullptr,unsigned* chromeCount=nullptr,unsigned* gameCount=nullptr) {
    ComPtr<IAudioSessionManager2> mgr;
    hr(d->Activate(__uuidof(IAudioSessionManager2),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(mgr.GetAddressOf())),"session manager");
    ComPtr<IAudioSessionEnumerator> list; hr(mgr->GetSessionEnumerator(list.GetAddressOf()),"session list");
    int n=0;hr(list->GetCount(&n),"session count");
    std::ofstream out(path);out<<"pid,is_chrome,state,process_name_known,is_requester,is_djmax,pid_hr\n";
    unsigned activeChrome=0,activeOther=0,activeRequester=0,activeGame=0;
    for(int i=0;i<n;++i){
        ComPtr<IAudioSessionControl> control;hr(list->GetSession(i,control.GetAddressOf()),"session item");
        ComPtr<IAudioSessionControl2> c;hr(control.As(&c),"session control2");
        DWORD pid=0;HRESULT ph=c->GetProcessId(&pid);AudioSessionState state;hr(c->GetState(&state),"session state");
        bool chrome=false,known=false,game=false;
        Handle p;if(SUCCEEDED(ph)&&pid)p.h=OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION,FALSE,pid);
        if(p.h){wchar_t name[32768];DWORD len=32768;if(QueryFullProcessImageNameW(p.h,0,name,&len)){
            std::wstring full(name,len);auto pos=full.find_last_of(L"\\/");
            auto leaf=full.substr(pos==std::wstring::npos?0:pos+1);
            chrome=_wcsicmp(leaf.c_str(),L"chrome.exe")==0;
            game=_wcsicmp(leaf.c_str(),L"DJMAX RESPECT V.exe")==0;known=true;
        }}
        bool isRequester=SUCCEEDED(ph)&&requestPid&&pid==requestPid;
        out<<pid<<','<<chrome<<','<<int(state)<<','<<known<<','<<isRequester<<','<<game<<",0x"<<std::hex<<uint32_t(ph)<<std::dec<<'\n';
        if(state==AudioSessionStateActive){if(chrome)++activeChrome;else if(isRequester)++activeRequester;else if(game)++activeGame;else ++activeOther;}
    }
    if(!out)throw std::runtime_error("session evidence write");
    if(other)*other=activeOther;if(requester)*requester=activeRequester;if(chromeCount)*chromeCount=activeChrome;if(gameCount)*gameCount=activeGame;return activeOther||activeChrome?0:activeRequester+activeGame;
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
static void appTiming(const std::vector<AppObservation>& rows,const std::vector<AppObservation>& p1Rows,const fs::path& dir){
    std::ofstream timing(dir/L"P2_observations.csv");
    timing<<"record_seq,first_frame,frames,p1_qpc,p2_qpc,qpc_frequency,acx_packet,flags\n";
    for(auto& r:rows)timing<<r.h.record_seq<<','<<r.h.first_frame<<','<<r.h.frame_count<<','<<r.h.p1_qpc<<','<<r.observed<<','<<r.h.qpc_frequency<<','<<r.h.acx_packet<<','<<r.h.flags<<'\n';
    if(!timing)throw std::runtime_error("timing write");
    std::ofstream out(dir/L"Clock.csv"),g(dir/L"GapEvents.csv"),delay(dir/L"DelayMetrics.csv");
    out<<"boundary,intervals,span_frames,elapsed_ms,effective_rate_hz,rate_error_ppm,drift_ms,phase_pp_ms,min_gap_ms,max_gap_ms,mean_gap_ms,jitter_p50_ms,jitter_p95_ms,jitter_p99_ms,jitter_max_ms,gaps_over_2T,total_excess_ms,max_excess_ms,unrecovered_at_end,short_gaps\n";
    g<<"boundary,frame,gap_ms,expected_ms,excess_over_2T_ms,pre_phase_ms,post_phase_ms,recovered,recovery_ms\n";
    out<<std::setprecision(12);g<<std::setprecision(12);delay<<std::setprecision(12);
    if(rows.size()>1||p1Rows.size()>1){
        for(int edge=0;edge<2;++edge){
            const auto& data=edge?rows:p1Rows;if(data.size()<2)continue;
            const char* name=edge?"P2":"P1";
            auto tick=[&](size_t i){return edge?data[i].observed:data[i].h.p1_qpc;};
            const auto rate=data.front().h.sample_rate_hz;
            std::vector<double> jitter;
            struct Gap{uint64_t frame,q;double gap,expected,excess,pre,post,recovery;bool recovered;};
            std::vector<Gap> gaps;std::vector<size_t> pending;
            double minGap=0,maxGap=0,sum=0,lo=0,hi=0,prevPhase=0,excess=0,maxExcess=0;
            bool valid=true;uint64_t shortGaps=0;
            for(size_t i=1;i<data.size();++i){
                if(tick(i)<=tick(i-1)||data[i].h.first_frame!=data[i-1].h.first_frame+data[i-1].h.frame_count||!data[i-1].h.frame_count){valid=false;break;}
                double dt=ms(tick(i)-tick(i-1)),nom=1000.0*data[i-1].h.frame_count/rate;
                double phase=ms(tick(i)-tick(0))-1000.0*(data[i].h.first_frame-data.front().h.first_frame)/rate;
                if(i==1||dt<minGap)minGap=dt;maxGap=std::max(maxGap,dt);sum+=dt;
                lo=std::min(lo,phase);hi=std::max(hi,phase);jitter.push_back(std::abs(dt-nom));
                for(size_t j=pending.size();j>0;--j){auto& x=gaps[pending[j-1]];if(phase<=x.pre){x.recovered=true;x.recovery=ms(tick(i)-x.q);pending.erase(pending.begin()+j-1);}}
                if(dt<nom/2)++shortGaps;
                if(dt>2*nom){double over=dt-2*nom;excess+=over;maxExcess=std::max(maxExcess,over);pending.push_back(gaps.size());gaps.push_back({data[i].h.first_frame,tick(i),dt,nom,over,prevPhase,phase,0,false});}
                prevPhase=phase;
            }
            // P2 completion observation may be nonmonotonic despite logical sequence;
            // never invent a clock metric in that case.
            if(!valid||jitter.empty())continue;
            std::sort(jitter.begin(),jitter.end());double elapsed=ms(tick(data.size()-1)-tick(0));
            uint64_t span=data.back().h.first_frame-data.front().h.first_frame;
            double effective=1000.0*span/elapsed,drift=elapsed-1000.0*span/rate;
            out<<name<<','<<jitter.size()<<','<<span<<','<<elapsed<<','<<effective<<','<<(effective/rate-1)*1e6<<','<<drift<<','<<hi-lo<<','<<minGap<<','<<maxGap<<','<<sum/jitter.size()<<','<<jitter[std::min(jitter.size()-1,size_t(.50*jitter.size()))]<<','<<jitter[std::min(jitter.size()-1,size_t(.95*jitter.size()))]<<','<<jitter[std::min(jitter.size()-1,size_t(.99*jitter.size()))]<<','<<jitter.back()<<','<<gaps.size()<<','<<excess<<','<<maxExcess<<','<<pending.size()<<','<<shortGaps<<'\n';
            for(auto& x:gaps){g<<name<<','<<x.frame<<','<<x.gap<<','<<x.expected<<','<<x.excess<<','<<x.pre<<','<<x.post<<','<<x.recovered<<',';if(x.recovered)g<<x.recovery;g<<'\n';}
        }
    }
    delay<<"metric,measurement_status,records,weight,p50_ms,p99_ms,max_ms\nT01,NOT_MEASURED_NO_MATCHED_P0_BOUNDARY,,,,,\nT02,NOT_MEASURED_NO_MATCHED_P0_BOUNDARY,,,,,\n";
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

#include <condition_variable>
#include <deque>
#include <sstream>
#include <iterator>
#include <chrono>

// Supervisor and worker are separate processes. All interprocess state is
// fixed-size, aligned, and accessed using Win32 interlocked operations.
struct Shared {
    alignas(8) volatile LONG64 heartbeat, frames, first, last, session, engine68Tick;
    volatile LONG stop, stage, rate, bits, valid, encoding, packet, requesterPid, preparation, engineRate, engineFrames;
};
static LONG get32(volatile LONG& x){return InterlockedCompareExchange(&x,0,0);}
static LONG64 get64(volatile LONG64& x){return InterlockedCompareExchange64(&x,0,0);}
static void set32(volatile LONG& x,LONG v){InterlockedExchange(&x,v);}
static void set64(volatile LONG64& x,LONG64 v){InterlockedExchange64(&x,v);}
enum Stage {Starting=0,Arming=1,Waiting=2,Capturing=3,Draining=4,Writing=5,Done=6};
struct View {
    Shared* p=nullptr;
    ~View(){if(p)UnmapViewOfFile(p);}
};
struct CaptureMeta {
    uint64_t magic=0x5344303853544231ull, session=0, arm=0, stopAt=0, terminalObserved=0, traceLost=1;
    uint32_t window=0,sourceEnded=0,terminalValid=0,resourceValid=1,chromeActive=0,defaultAfter=0,receiveFailed=0,stopFailed=0,writerFailed=0,requesterActive=0,otherActive=0,gameActive=0;
    sdpcm::Status terminal{};
};
static void logText(const fs::path& p,const std::string& msg){
    std::ofstream f(p,std::ios::app);f<<qpc()<<' '<<msg<<'\n';f.flush();
}
static uint64_t nowQ(){return uint64_t(qpc());}
static void touch(Shared& s){set64(s.heartbeat,qpc());}
static bool shouldStop(Shared& s,uint64_t deadline){return get32(s.stop)!=0||nowQ()>=deadline;}

// Bounded, incremental raw writer; no disk writes on the receiver callback.
// Queue exhaustion is a measurement failure, never hidden data loss.
class Spool {
    std::mutex m_;std::condition_variable cv_;
    std::deque<std::vector<uint8_t>> queue_;
    size_t bytes_=0,peakBytes_=0;bool closing_=false;
    std::atomic<bool> error_{false};
    std::ofstream file_;std::thread thread_;
    void run(){
        try{
            auto last=nowQ();
            for(;;){
                std::vector<uint8_t> item;
                {std::unique_lock<std::mutex> l(m_);
                 cv_.wait_for(l,std::chrono::milliseconds(250),[&]{return closing_||!queue_.empty();});
                 if(queue_.empty()&&closing_)break;
                 if(!queue_.empty()){item=std::move(queue_.front());queue_.pop_front();bytes_-=item.size();}}
                if(!item.empty())file_.write(reinterpret_cast<const char*>(item.data()),std::streamsize(item.size()));
                if(nowQ()-last>=uint64_t(freq)){file_.flush();last=nowQ();}
                if(!file_)throw std::runtime_error("P2 spool write");
            }
            file_.flush();if(!file_)throw std::runtime_error("P2 spool flush");
        }catch(...){error_.store(true);}
    }
public:
    explicit Spool(const fs::path& p):file_(p,std::ios::binary){
        if(!file_)throw std::runtime_error("open P2 spool");thread_=std::thread([this]{run();});
    }
    void push(const sdpcm::Record& h,uint64_t tick,const uint8_t* p){
        std::vector<uint8_t> item;item.reserve(sizeof(tick)+sizeof(h)+h.payload_bytes);
        append(item,&tick,sizeof(tick));append(item,&h,sizeof(h));append(item,p,h.payload_bytes);
        {std::lock_guard<std::mutex> l(m_);
         if(error_.load()||closing_||bytes_+item.size()>32ull*1024*1024){error_.store(true);throw std::runtime_error("P2 writer failed or queue overflow");}
         bytes_+=item.size();peakBytes_=std::max(peakBytes_,bytes_);queue_.push_back(std::move(item));}
        cv_.notify_one();
    }
    void finish(){ {std::lock_guard<std::mutex> l(m_);closing_=true;}cv_.notify_one();if(thread_.joinable())thread_.join();}
    bool failed()const{return error_.load();}
    size_t peakBytes(){std::lock_guard<std::mutex> l(m_);return peakBytes_;}
    ~Spool(){finish();}
};
static bool normalSource(uint32_t r){return r==sdpcm::ReasonSourcePauseOrStop||r==sdpcm::ReasonSourceRelease||r==sdpcm::ReasonEos;}

#include <cfgmgr32.h>
#include <devpropdef.h>

// Read-only diagnostics. No audio stream is initialized or started here.
// The probe runs on the existing session evidence thread, never the receiver.
static std::string probeUtf8(const wchar_t* p){
    if(!p)return {};
    int n=WideCharToMultiByte(CP_UTF8,0,p,-1,nullptr,0,nullptr,nullptr);
    if(n<=0)return {};
    std::string s(size_t(n),'\0');
    if(!WideCharToMultiByte(CP_UTF8,0,p,-1,s.data(),n,nullptr,nullptr))return {};
    s.pop_back();return s;
}
static void probeGuid(std::ostream& o,const GUID& g){
    wchar_t b[40]{};StringFromGUID2(g,b,40);o<<probeUtf8(b);
}
static void probeHex(std::ostream& o,const void* data,size_t n){
    auto p=static_cast<const unsigned char*>(data);
    auto flags=o.flags();auto fill=o.fill();
    for(size_t i=0;i<n;++i)o<<std::hex<<std::setw(2)<<std::setfill('0')<<unsigned(p[i]);
    o.flags(flags);o.fill(fill);
}
static void probeHr(std::ostream& o,const char* name,HRESULT h){
    o<<name<<"_hr=0x"<<std::hex<<uint32_t(h)<<std::dec<<'\n';
}
static void probeCr(std::ostream& o,const char* name,CONFIGRET cr){
    o<<name<<"_cr=0x"<<std::hex<<unsigned(cr)<<std::dec
     <<"\n"<<name<<"_win32="<<CM_MapCrToWin32Err(cr,ERROR_GEN_FAILURE)<<'\n';
}
static UINT32 mapped68(UINT32 rate){
    switch(rate){case 44100:case 48000:case 88200:case 96000:case 176400:case 192000:case 352800:case 384000:
        return UINT32((uint64_t(shFamily)*rate+24000)/48000);default:return 0;}
}
static bool packetMatchesMappedPeriod(UINT32 rate,UINT32 frames,UINT32 flags){
    const UINT32 target=mapped68(rate);
    if(!target)return false;
    return flags==sdpcm::Eos?frames<=target:flags==0&&frames==target;
}
static const char* legal68(UINT32 target,UINT32 fundamental,UINT32 minimum,UINT32 maximum){
    if(!target||!fundamental||!minimum||maximum<minimum)return "UNKNOWN";
    return target>=minimum&&target<=maximum&&target%fundamental==0?"LEGAL":"ILLEGAL";
}
static void probeFormat(std::ostream& o,const char* tag,const WAVEFORMATEX* w){
    if(!w){o<<tag<<"_format=UNKNOWN\n";return;}
    o<<tag<<"_rate="<<w->nSamplesPerSec<<"\n"<<tag<<"_channels="<<w->nChannels
     <<"\n"<<tag<<"_container_bits="<<w->wBitsPerSample<<"\n"<<tag<<"_align="<<w->nBlockAlign
     <<"\n"<<tag<<"_avg_bytes="<<w->nAvgBytesPerSec<<"\n"<<tag<<"_format_tag="<<w->wFormatTag
     <<"\n"<<tag<<"_cb_size="<<w->cbSize<<'\n';
    if(w->wFormatTag==WAVE_FORMAT_EXTENSIBLE&&w->cbSize>=22){
        auto x=reinterpret_cast<const WAVEFORMATEXTENSIBLE*>(w);
        o<<tag<<"_valid_bits="<<x->Samples.wValidBitsPerSample<<"\n"<<tag<<"_channel_mask="<<x->dwChannelMask
         <<"\n"<<tag<<"_subformat=";probeGuid(o,x->SubFormat);o<<'\n';
    }
    o<<tag<<"_raw_hex=";probeHex(o,w,sizeof(WAVEFORMATEX)+w->cbSize);o<<'\n';
}
static void probePeriods(IAudioClient3* c,const WAVEFORMATEX* w,const char* tag,std::ostream& o){
    if(!w){o<<tag<<"_capabilities=UNKNOWN_NO_FORMAT\n";return;}
    UINT32 def=0,fund=0,min=0,max=0;
    o<<tag<<"_cap_query_begin_qpc="<<qpc()<<'\n';
    auto h=c->GetSharedModeEnginePeriod(w,&def,&fund,&min,&max);
    o<<tag<<"_cap_query_end_qpc="<<qpc()<<'\n';probeHr(o,tag,h);
    if(FAILED(h)){o<<tag<<"_target_legality=UNKNOWN\n";return;}
    UINT32 target=mapped68(w->nSamplesPerSec);
    o<<tag<<"_default_frames="<<def<<"\n"<<tag<<"_fundamental_frames="<<fund
     <<"\n"<<tag<<"_min_frames="<<min<<"\n"<<tag<<"_max_frames="<<max
     <<"\n"<<tag<<"_target_frames="<<target<<"\n"<<tag<<"_target_legality="<<legal68(target,fund,min,max)<<'\n';
    if(w->nSamplesPerSec) o<<tag<<"_default_ms="<<1000.0*def/w->nSamplesPerSec
       <<"\n"<<tag<<"_fundamental_ms="<<1000.0*fund/w->nSamplesPerSec
       <<"\n"<<tag<<"_min_ms="<<1000.0*min/w->nSamplesPerSec
       <<"\n"<<tag<<"_max_ms="<<1000.0*max/w->nSamplesPerSec
       <<"\n"<<tag<<"_target_ms="<<1000.0*target/w->nSamplesPerSec<<'\n';
}
static void probeSharedEngine(IMMDevice* d,const fs::path& path,unsigned activeChrome,unsigned activeRequester,unsigned activeOther,unsigned activeGame,Shared& shared,uint64_t sessionSampleBegin,uint64_t sessionSampleEnd){
    std::ofstream o(path);if(!o)throw std::runtime_error("shared negotiation output");
    o<<std::setprecision(12)<<"sample_begin_qpc="<<qpc()<<"\nqpc_frequency="<<freq
     <<"\nendpoint_id="<<probeUtf8(endpointId(d).c_str())<<"\nchrome_active_sessions="<<activeChrome<<"\nrequester_active_sessions="<<activeRequester<<"\nother_active_sessions="<<activeOther<<"\ndjmax_active_sessions="<<activeGame
     <<"\nsession_sample_begin_qpc="<<sessionSampleBegin<<"\nsession_sample_end_qpc="<<sessionSampleEnd<<"\np2_last_before_query_qpc="<<get64(shared.last)<<"\np2_frames_before_query="<<get64(shared.frames)
     <<"\nquery_client_properties=DEFAULT_UNMODIFIED\nsnapshot_only=1\n";
    set64(shared.engine68Tick,0);
    ComPtr<IAudioClient3> c;
    HRESULT h=d->Activate(__uuidof(IAudioClient3),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf()));
    probeHr(o,"activate_client3",h);
    if(SUCCEEDED(h)&&c){
        struct Wave{WAVEFORMATEX* p=nullptr;~Wave(){CoTaskMemFree(p);}} mix,current;
        h=c->GetMixFormat(&mix.p);probeHr(o,"mix",h);
        if(SUCCEEDED(h)&&mix.p){probeFormat(o,"mix",mix.p);probePeriods(c.Get(),mix.p,"mix",o);}
        UINT32 frames=0;
        o<<"current_query_begin_qpc="<<qpc()<<'\n';
        h=c->GetCurrentSharedModeEnginePeriod(&current.p,&frames);
        o<<"current_query_end_qpc="<<qpc()<<'\n';probeHr(o,"current",h);
        if(SUCCEEDED(h)&&current.p){
            probeFormat(o,"current",current.p);
            o<<"current_frames="<<frames<<'\n';
            const UINT32 target=mapped68(current.p->nSamplesPerSec);
            if(target&&frames==target&&activeRequester&&!activeOther&&!activeChrome){
                set32(shared.engineRate,LONG(current.p->nSamplesPerSec));set32(shared.engineFrames,LONG(frames));
                set64(shared.engine68Tick,qpc());
            }
            if(current.p->nSamplesPerSec)o<<"current_ms="<<1000.0*frames/current.p->nSamplesPerSec<<'\n';
            probePeriods(c.Get(),current.p,"current_format",o);
        }
    }
    o<<"p2_last_after_query_qpc="<<get64(shared.last)<<"\np2_frames_after_query="<<get64(shared.frames)<<"\nsample_end_qpc="<<qpc()<<'\n';o.flush();if(!o)throw std::runtime_error("shared negotiation write");
}
static void probePacketProperty(const wchar_t* link,std::ostream& o){
    const DEVPROPKEY key={{0x9404f781,0x7191,0x409b,{0x8b,0x0b,0x80,0xbf,0x6e,0xc2,0x29,0xae}},2};
    DEVPROPTYPE type=0;ULONG bytes=0;
    auto cr=CM_Get_Device_Interface_PropertyW(link,&key,&type,nullptr,&bytes,0);
    probeCr(o,"property_size",cr);o<<"property_size_bytes="<<bytes<<'\n';
    if(cr!=CR_BUFFER_SMALL||!bytes||bytes>65536){o<<"property_decode=UNAVAILABLE\n";return;}
    std::vector<BYTE> b(bytes);
    cr=CM_Get_Device_Interface_PropertyW(link,&key,&type,b.data(),&bytes,0);
    probeCr(o,"property_read",cr);o<<"property_type="<<type<<"\nproperty_bytes="<<bytes<<'\n';
    if(cr!=CR_SUCCESS||bytes>b.size()){o<<"property_decode=UNAVAILABLE\n";return;}
    o<<"property_raw_hex=";probeHex(o,b.data(),bytes);o<<'\n';
    // SDK structure: four ULONGs followed by GUID + ULONG + ULONG entries.
    if(type!=DEVPROP_TYPE_BINARY||bytes<16){o<<"property_decode=INVALID_HEADER\n";return;}
    ULONG a[4]{};std::memcpy(a,b.data(),16);
    o<<"min_packet_hns="<<a[0]<<"\nfile_alignment="<<a[1]<<"\nmax_packet_bytes="<<a[2]<<"\nmode_count="<<a[3]<<'\n';
    if(a[3]>(bytes-16)/24){o<<"property_decode=TRUNCATED_MODES\n";return;}
    for(ULONG i=0;i<a[3];++i){
        GUID g{};ULONG v[2]{};auto p=b.data()+16+24*i;
        std::memcpy(&g,p,16);std::memcpy(v,p+16,8);
        const GUID raw={STATIC_AUDIO_SIGNALPROCESSINGMODE_RAW},def={STATIC_AUDIO_SIGNALPROCESSINGMODE_DEFAULT};
        o<<"mode_"<<i<<"_name="<<(IsEqualGUID(g,raw)?"RAW":IsEqualGUID(g,def)?"DEFAULT":"OTHER")<<'\n';
        o<<"mode_"<<i<<"_guid=";probeGuid(o,g);o<<"\nmode_"<<i<<"_samples="<<v[0]<<"\nmode_"<<i<<"_duration_hns="<<v[1]<<'\n';
    }
    o<<"property_decode=OK\n";
}
static void probeKsInterface(IMMDevice* d,const wchar_t* adapter,const fs::path& path){
    std::ofstream o(path);if(!o)throw std::runtime_error("KS property output");
    o<<"begin_qpc="<<qpc()<<"\nendpoint_id="<<probeUtf8(endpointId(d).c_str())<<"\nadapter="<<probeUtf8(adapter)<<'\n';
    struct End{std::ostream& o;~End(){o<<"end_qpc="<<qpc()<<'\n';o.flush();}} end{o};
    ComPtr<IDeviceTopology> top;ComPtr<IConnector> connector;
    HRESULT h=d->Activate(__uuidof(IDeviceTopology),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(top.GetAddressOf()));
    probeHr(o,"topology",h);if(FAILED(h))return;
    UINT n=0;h=top->GetConnectorCount(&n);probeHr(o,"connector_count",h);o<<"connector_count="<<n<<'\n';if(FAILED(h)||n!=1)return;
    h=top->GetConnector(0,connector.GetAddressOf());probeHr(o,"connector",h);if(FAILED(h))return;
    struct Id{LPWSTR p=nullptr;~Id(){CoTaskMemFree(p);}} link;
    h=connector->GetDeviceIdConnectedTo(&link.p);probeHr(o,"connected_filter",h);if(FAILED(h)||!link.p)return;
    o<<"connected_filter_id="<<probeUtf8(link.p)<<'\n';
    GUID audio={0x6994ad04,0x93ef,0x11d0,{0xa3,0xcc,0x00,0xa0,0xc9,0x22,0x31,0x96}};
    // Alias API requires a non-null buffer and positive character count.
    std::wstring alias;ULONG cap=1024;std::vector<wchar_t> aliasBuffer(cap+1,0);
    auto cr=CM_Get_Device_Interface_AliasW(link.p,&audio,aliasBuffer.data(),&cap,0);
    probeCr(o,"alias_initial",cr);o<<"alias_required_chars="<<cap<<'\n';
    if(cr==CR_BUFFER_SMALL&&cap&&cap<32768){
        aliasBuffer.assign(cap+1,0);
        cr=CM_Get_Device_Interface_AliasW(link.p,&audio,aliasBuffer.data(),&cap,0);probeCr(o,"alias_retry",cr);
    }
    if(cr==CR_SUCCESS)alias=aliasBuffer.data();
    o<<"audio_alias="<<probeUtf8(alias.c_str())<<'\n';
    std::wstring id(adapter);ULONG chars=0;
    cr=CM_Get_Device_Interface_List_SizeW(&chars,&audio,id.data(),CM_GET_DEVICE_INTERFACE_LIST_PRESENT);
    probeCr(o,"list_size",cr);if(cr!=CR_SUCCESS||!chars||chars>1048576)return;
    std::vector<wchar_t> list(chars+2,0);
    cr=CM_Get_Device_Interface_ListW(&audio,id.data(),list.data(),chars,CM_GET_DEVICE_INTERFACE_LIST_PRESENT);
    probeCr(o,"list",cr);if(cr!=CR_SUCCESS)return;
    std::wstring connected(link.p);
    // MMDevice topology wraps the interface with the literal {2}. prefix
    // on the observed endpoint. Compare the entire remaining KS path.
    const std::wstring prefix=L"{2}.";
    if(connected.rfind(prefix,0)==0&&connected.compare(prefix.size(),4,L"\\\\?\\")==0)
        connected.erase(0,prefix.size());
    o<<"normalized_connected_filter_id="<<probeUtf8(connected.c_str())<<'\n';
    unsigned count=0,matched=0;
    for(const wchar_t* p=list.data();*p;p+=wcslen(p)+1){
        ++count;bool exact=_wcsicmp(p,connected.c_str())==0||(!alias.empty()&&_wcsicmp(p,alias.c_str())==0);
        matched+=exact;o<<"interface_index="<<count<<"\ninterface_id="<<probeUtf8(p)<<"\nexact_topology_or_alias_match="<<exact<<'\n';
        probePacketProperty(p,o);
    }
    o<<"interface_count="<<count<<"\nexact_matches="<<matched
     <<"\nidentity_disposition="<<(matched==1?"EXACT_TOPOLOGY_AUDIO_INTERFACE":"UNRESOLVED_DO_NOT_ATTRIBUTE")<<'\n';
}

static int captureWorker(const fs::path& dir,const wchar_t* adapter,Shared& shared,uint64_t deadline){
    CaptureMeta m;std::vector<AppResource> res;
    std::string receiveError,stopError;unsigned beforeChrome=0,beforeReq=0,beforeOther=0,beforeKnown=0,beforeGame=0;
    requestPid=DWORD(get32(shared.requesterPid));
    try{
        touch(shared);
        auto d=selectEndpoint(adapter,dir);
        mixEvidence(d.Get(),dir/L"WindowsMix.txt");
        const bool defaultBefore=defaultEvidence(d.Get(),dir/L"DefaultBefore.txt");
        if(!defaultBefore&&!get32(shared.preparation))throw std::runtime_error("expected physical default endpoint not established");
        beforeKnown=sessionsEvidence(d.Get(),dir/L"SessionsBefore.csv",&beforeOther,&beforeReq,&beforeChrome,&beforeGame);m.chromeActive=beforeChrome;m.requesterActive=beforeReq;m.otherActive=beforeOther;m.gameActive=beforeGame;
        sdclient::Client consumer;m.session=consumer.caps().session_id;set64(shared.session,LONG64(m.session));
        if(consumer.caps().max_payload_bytes!=TestPayloadCap||consumer.caps().max_pending_requests!=TestCreditCap||
           consumer.caps().max_retained_output_bytes!=uint64_t(TestCreditCap)*(sizeof(sdpcm::Record)+TestPayloadCap))throw std::runtime_error("capacity contract");
        save(dir/L"Caps.bin",&consumer.caps(),sizeof(consumer.caps()));
        Trace trace(G2,dir/L"P1.etl");
        {std::wofstream f(dir/L"TraceName.txt");f<<trace.name;f.flush();if(!f)throw std::runtime_error("trace name write");}
        Spool spool(dir/L"P2.bin");
        struct Mmc{HANDLE h=nullptr;~Mmc(){if(h)AvRevertMmThreadCharacteristics(h);}} mm;
        DWORD task=0;mm.h=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        if(!mm.h||!AvSetMmThreadPriority(mm.h,AVRT_PRIORITY_NORMAL))win(GetLastError(),"receiver MMCSS");
        {std::ofstream f(dir/L"ConsumerScheduling.txt");f<<"requested_credits=7\nactual_credits=7\nreceiver_mmcss=Pro Audio\nreceiver_relative_priority=NORMAL\n";}
        std::atomic<bool> quit{false};std::atomic<unsigned> active{beforeChrome},activeNow{beforeKnown},activeSamples{0},requesterSeen{beforeReq},otherSeen{beforeOther},gameSeen{beforeGame};
        std::atomic<bool> physicalDefaultMaintained{defaultBefore||get32(shared.preparation)!=0};
        std::thread sessionWorker([&]{
            HRESULT co=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(co))return;
            unsigned n=0;
            std::ofstream routeLog(dir/L"SessionTimeline.csv");
            routeLog<<"begin_qpc,end_qpc,djmax,requester,chrome,other,physical_default,valid\n";routeLog.flush();
            while(!quit.load()){
                const uint64_t sessionSampleBegin=nowQ();unsigned chrome=0,requester=0,other=0,game=0;bool valid=true,physical=false;
                try{auto c=sessionsEvidence(d.Get(),dir/(L"SessionsSample_"+std::to_wstring(++n)+L".csv"),&other,&requester,&chrome,&game);activeNow.store(c);if(chrome)active.store(chrome);if(requester)requesterSeen.store(requester);if(other)otherSeen.store(other);if(game)gameSeen.store(game);if(c)activeSamples.fetch_add(1);else activeSamples.store(0);}
                catch(const std::exception& e){valid=false;activeNow.store(0);activeSamples.store(0);logText(dir/L"SessionEvidenceError.txt",e.what());}
                const uint64_t sessionSampleEnd=nowQ();
                // Independent read-only route and period snapshots.
                try{
                    physical=defaultEvidence(d.Get(),dir/(L"DefaultSample_"+std::to_wstring(n)+L".txt"));if(!physical&&!get32(shared.preparation))physicalDefaultMaintained.store(false);
                    if(n==1)probeKsInterface(d.Get(),adapter,dir/L"KS_PacketConstraints.txt");
                    probeSharedEngine(d.Get(),dir/(L"SharedEngine_"+std::to_wstring(n)+L".txt"),
                        chrome,requester,other,game,shared,sessionSampleBegin,sessionSampleEnd);
                }catch(const std::exception& e){valid=false;if(!get32(shared.preparation))physicalDefaultMaintained.store(false);logText(dir/L"NegotiationProbeError.txt",e.what());}
                routeLog<<sessionSampleBegin<<','<<nowQ()<<','<<game<<','<<requester<<','<<chrome<<','<<other<<','<<physical<<','<<valid<<'\n';routeLog.flush();
                for(int i=0;i<10&&!quit.load();++i)Sleep(100);
            }
            CoUninitialize();
        });
        struct Join{std::atomic<bool>& stop;std::thread& t;~Join(){stop.store(true);if(t.joinable())t.join();}} join{quit,sessionWorker};
        uint64_t lastStatus=0,lastPCM=0;bool armed=false;
        sdclient::Consumer receive=[&](const sdpcm::Record& h,uint64_t observed,const uint8_t* pcm){
            spool.push(h,observed,pcm);
            if(h.frame_count){
                if(!get64(shared.first)){set64(shared.first,observed);set32(shared.rate,h.sample_rate_hz);set32(shared.bits,h.container_bits);set32(shared.valid,h.valid_bits);set32(shared.encoding,h.encoding);}
                set64(shared.last,observed);set32(shared.packet,h.frame_count);InterlockedAdd64(&shared.frames,h.frame_count);lastPCM=observed;set32(shared.stage,Capturing);
            }
        };
        try{
            touch(shared);set32(shared.stage,Arming);consumer.prepare(7);
            if(!shouldStop(shared,deadline)){
                m.arm=nowQ();logText(dir/L"Lifecycle.log","ARM_REQUEST");
                consumer.arm();armed=true;logText(dir/L"Lifecycle.log","ARM_COMPLETE");set32(shared.stage,Waiting);
                lastStatus=nowQ();res.push_back(appResource());
                while(!shouldStop(shared,deadline)){
                    touch(shared);bool progress=consumer.pump(100,receive);auto now=nowQ();touch(shared);
                    if(spool.failed())throw std::runtime_error("writer failure");
                    if(now-res.back().q>=uint64_t(freq))res.push_back(appResource());
                    if(!progress||now-lastStatus>=uint64_t(freq)){
                        lastStatus=now;auto st=consumer.status();
                        if(st.state>=sdpcm::StateDraining){
                            m.terminalObserved=now;m.sourceEnded=normalSource(st.reason);
                            logText(dir/L"Lifecycle.log","TERMINAL_OBSERVED reason="+std::to_string(st.reason));
                            if(!m.sourceEnded)throw std::runtime_error("unexpected terminal reason="+std::to_string(st.reason));
                            break;
                        }
                        // No source while ARMED is not an error. RUNNING without
                        // P2 is a bounded failed attempt, not a supervisor stop.
                        if(st.state==sdpcm::StateRunning&&now-(lastPCM?lastPCM:m.arm)>=uint64_t(freq)*3)throw std::runtime_error("running supply timeout 3s");
                        if(st.state==sdpcm::StateArmed&&activeNow.load()&&activeSamples.load()>=2&&now-m.arm>=uint64_t(freq)*3)throw std::runtime_error("active intended session observed but no PCM while armed; retry; cause unproven");
                    }
                }
                m.window=shouldStop(shared,deadline)&&!m.sourceEnded;
            }else{m.window=1;}
        }catch(const std::exception& e){m.receiveFailed=1;receiveError=e.what();logText(dir/L"Lifecycle.log",receiveError);}
        set32(shared.stage,Draining);touch(shared);m.stopAt=nowQ();logText(dir/L"Lifecycle.log","STOP_REQUEST");
        try{m.terminal=consumer.stopAndDrain(receive);m.terminalValid=1;if(normalSource(m.terminal.reason))m.sourceEnded=1;logText(dir/L"Lifecycle.log","STOP_DRAIN_COMPLETE");}
        catch(const std::exception& e){m.stopFailed=1;stopError=e.what();logText(dir/L"Lifecycle.log",stopError);}
        if(!armed&&!m.receiveFailed&&!m.window){m.receiveFailed=1;receiveError="ARM_NOT_COMPLETED";}
        touch(shared);try{res.push_back(appResource());}catch(...){m.resourceValid=0;}
        set32(shared.stage,Writing);
        // Persist terminal metadata before slow cleanup; final receipt below
        // supersedes this only after trace and spool closure.
        save(dir/L"TerminalStatus.bin",&m.terminal,sizeof(m.terminal));
        spool.finish();m.writerFailed=spool.failed();touch(shared);
        {std::ofstream f(dir/L"SpoolStats.txt");f<<"queue_limit_bytes="<<(32ull*1024*1024)<<"\npeak_queue_bytes="<<spool.peakBytes()<<"\nwriter_failed="<<m.writerFailed<<'\n';}
        trace.stop();m.traceLost=trace.lost;touch(shared);
        quit.store(true);if(sessionWorker.joinable())sessionWorker.join();
        m.chromeActive=active.load();m.requesterActive=requesterSeen.load();m.otherActive=otherSeen.load();m.gameActive=gameSeen.load();
        try{m.defaultAfter=defaultEvidence(d.Get(),dir/L"DefaultAfter.txt")&&physicalDefaultMaintained.load();unsigned other=0,req=0,chrome=0,game=0;sessionsEvidence(d.Get(),dir/L"SessionsAfter.csv",&other,&req,&chrome,&game);if(chrome)m.chromeActive=chrome;if(req)m.requesterActive=req;if(other)m.otherActive=other;if(game)m.gameActive=game;}
        catch(const std::exception& e){logText(dir/L"RouteEvidenceError.txt",e.what());}
        {std::ofstream f(dir/L"Resources.csv");f<<"qpc,process_cpu_100ns,system_idle_100ns,system_kernel_100ns,system_user_100ns,working_set_bytes,private_bytes,peak_working_set_bytes\n";for(auto& v:res)f<<v.q<<','<<v.cpu<<','<<v.idle<<','<<v.kernel<<','<<v.user<<','<<v.ws<<','<<v.priv<<','<<v.peak<<'\n';if(!f)m.resourceValid=0;}
        {std::ofstream f(dir/L"ResourceSummary.csv");f<<"status,cpu_ms,one_core_pct,peak_ws_bytes,peak_private_bytes\n";if(m.resourceValid&&res.size()>1&&res.back().q>res.front().q){double cpu=(res.back().cpu-res.front().cpu)/10000.0;uint64_t ws=0,priv=0;for(auto& v:res){ws=std::max(ws,v.peak);priv=std::max(priv,v.priv);}f<<"MEASURED,"<<cpu<<','<<100*cpu/ms(res.back().q-res.front().q)<<','<<ws<<','<<priv<<'\n';}else f<<"NOT_MEASURED,,,,\n";}
        {std::ofstream f(dir/L"ExecutionErrors.txt");f<<"receiver="<<(receiveError.empty()?"NONE":receiveError)<<"\nstop_and_drain="<<(stopError.empty()?"NONE":stopError)<<"\nwriter_failed="<<m.writerFailed<<"\nterminal_status_valid="<<m.terminalValid<<'\n';}
        // Client destruction occurs before process exit; supervisor cannot
        // launch another consumer until this process is signaled.
    }catch(const std::exception& e){m.receiveFailed=1;logText(dir/L"Failure.txt",e.what());}
    save(dir/L"CaptureMeta.bin",&m,sizeof(m));
    set32(shared.stage,Done);touch(shared);
    return m.receiveFailed||m.stopFailed||m.writerFailed||!m.terminalValid||m.traceLost?1:0;
}

struct EpochTiming {
    uint64_t first=0,last=0,firstP1=0,lastP1=0,arm=0,stop=0,terminal=0,frames=0,tailFrames=0,prepFrames=0;
    uint32_t rate=0,bits=0,valid=0,encoding=0,channels=0,packet=0,reason=0;
    uint64_t driverTerminal=0,sourceStart=0;
    bool exact=false,idle=false,route=false,metaValid=false;
    uint64_t mappedP1=0,mappedP2=0,mismatchP1=0,mismatchP2=0,formatChanges=0;
    std::vector<double> first1,last1,first2,last2;
};
static bool decodeSample(const sdpcm::Record& h,const uint8_t* p,unsigned ch,double& out){
    if(ch>=h.channels||h.container_bits%8||h.block_align<h.channels*(h.container_bits/8))return false;
    unsigned n=h.container_bits/8;p+=ch*n;
    if(h.encoding==3&&n==4&&h.valid_bits==32){float x;std::memcpy(&x,p,4);if(!std::isfinite(x))return false;out=x;return true;}
    if(h.encoding!=1||(n!=2&&n!=3&&n!=4)||!h.valid_bits||h.valid_bits>h.container_bits)return false;
    uint64_t v=0;for(unsigned i=0;i<n;++i)v|=uint64_t(p[i])<<(8*i);
    int64_t x=int64_t(v);if(v&(1ull<<(h.container_bits-1)))x-=int64_t(1ull<<h.container_bits);
    // Valid bits in a larger PCM container are left aligned.
    out=std::ldexp(double(x),1-int(h.container_bits));return true;
}
struct SampleAt {double value;uint64_t frame,qpc;};
static void popEdges(const TraceData& p1,const std::vector<AppObservation>& rows,const std::vector<uint8_t>& p2,
                     const fs::path& dir,uint64_t start,uint64_t cutoff,EpochTiming& t){
    std::ofstream candidates(dir/L"PopTickCandidates.csv"),summary(dir/L"PopTickEdgeSummary.csv");
    candidates<<"boundary,side,channel,frame,packet_qpc,abs_delta,abs_sample,impulse_candidate,attribution\n";
    summary<<"boundary,side,channel,samples,peak_abs,rms,max_delta,zero_samples,candidates,impulses,threshold,baseline_delta_rms,limits\n";
    if(!t.rate||!t.channels){summary<<"P1,UNKNOWN,,,,,,,,,,,NO_PCM\nP2,UNKNOWN,,,,,,,,,,,NO_PCM\n";return;}
    using Samples=std::vector<SampleAt>;
    auto collect=[&](bool edge,unsigned ch,bool tail,uint64_t count)->Samples{
        Samples a; a.reserve(size_t(count));bool decodeFailed=false;
        auto add=[&](const sdpcm::Record& h,uint64_t tick,const uint8_t* data,bool backwards){
            if(decodeFailed||tick<start||tick>cutoff||!h.frame_count)return;
            for(uint32_t k=0;k<h.frame_count&&a.size()<count;++k){uint32_t i=backwards?h.frame_count-1-k:k;double v=0;if(!decodeSample(h,data+size_t(i)*h.block_align,ch,v)){a.clear();decodeFailed=true;return;}a.push_back({v,h.first_frame+i,tick});}
        };
        if(edge){
            if(tail){for(auto it=rows.rbegin();it!=rows.rend()&&a.size()<count;++it)add(it->h,it->observed,p2.data()+it->offset+sizeof(uint64_t)+sizeof(sdpcm::Record),true);}
            else for(auto& x:rows){if(a.size()>=count)break;add(x.h,x.observed,p2.data()+x.offset+sizeof(uint64_t)+sizeof(sdpcm::Record),false);}
        }else{
            if(tail){for(auto it=p1.records.rbegin();it!=p1.records.rend()&&a.size()<count;++it){auto& x=it->second;if(x.payload.size()==x.header.payload_bytes)add(x.header,x.header.p1_qpc,x.payload.data(),true);}}
            else for(auto& kv:p1.records){if(a.size()>=count)break;auto& x=kv.second;if(x.payload.size()==x.header.payload_bytes)add(x.header,x.header.p1_qpc,x.payload.data(),false);}
        }
        if(decodeFailed)a.clear();if(tail)std::reverse(a.begin(),a.end());return a;
    };
    uint64_t n=(t.rate*20ull+999)/1000,baseN=(t.rate*120ull+999)/1000;
    for(unsigned ch=0;ch<t.channels;++ch)for(int tail=0;tail<2;++tail){
        auto a=collect(false,ch,tail!=0,baseN),b=collect(true,ch,tail!=0,baseN);
        auto edgeOnly=[&](const Samples& x){size_t k=std::min<size_t>(x.size(),size_t(n));return tail?Samples(x.end()-k,x.end()):Samples(x.begin(),x.begin()+k);};
        auto aa=edgeOnly(a),bb=edgeOnly(b);
        for(int edge=0;edge<2;++edge){
            auto& all=edge?b:a;auto& x=edge?bb:aa;auto& other=edge?aa:bb;
            auto& endpoint=edge?(tail?t.last2:t.first2):(tail?t.last1:t.first1);
            endpoint.push_back(x.empty()?std::numeric_limits<double>::quiet_NaN():(tail?x.back().value:x.front().value));
            double sum=0,peak=0,delta=0,baseSq=0;size_t baseCount=0,zeros=0,found=0,impulses=0;
            for(size_t i=1;i<all.size();++i){if(tail?i<all.size()-x.size():i>x.size()){double d=all[i].value-all[i-1].value;baseSq+=d*d;++baseCount;}}
            double baseline=baseCount?std::sqrt(baseSq/baseCount):0,threshold=std::max(.15,6*baseline);
            for(size_t i=0;i<x.size();++i){
                double v=x[i].value;sum+=v*v;peak=std::max(peak,std::abs(v));zeros+=(v==0);
                if(!i||x[i].frame!=x[i-1].frame+1)continue;
                double d=v-x[i-1].value;delta=std::max(delta,std::abs(d));
                if(std::abs(d)<threshold)continue;
                bool impulse=i+1<x.size()&&x[i+1].frame==x[i].frame+1&&(x[i+1].value-v)*d<0&&std::abs(x[i+1].value-v)>=threshold;
                ++found;impulses+=impulse;
                auto same=std::lower_bound(other.begin(),other.end(),x[i].frame,[](const SampleAt& z,uint64_t f){return z.frame<f;});
                bool aligned=same!=other.end()&&same->frame==x[i].frame&&same!=other.begin()&&(same-1)->frame==x[i-1].frame;
                bool equal=aligned&&same->value==v&&(same-1)->value==x[i-1].value;
                const char* attribution=t.exact&&equal?"P1_EXISTING_IDENTICAL":!edge?"P1_PRESENT_MATCH_NOT_PROVEN":aligned&&!equal?"P2_SAMPLE_DIFFERENCE_REVIEW":"UNKNOWN";
                candidates<<(edge?"P2":"P1")<<','<<(tail?"LAST":"FIRST")<<','<<ch<<','<<x[i].frame<<','<<x[i].qpc<<','<<std::abs(d)<<','<<std::abs(v)<<','<<impulse<<','<<attribution<<'\n';
            }
            summary<<(edge?"P2":"P1")<<','<<(tail?"LAST":"FIRST")<<','<<ch<<','<<x.size()<<','<<peak<<','<<(x.empty()?0:std::sqrt(sum/x.size()))<<','<<delta<<','<<zeros<<','<<found<<','<<impulses<<','<<threshold<<','<<baseline<<','<<(baseCount?"CANDIDATES_ONLY":"NO_INTERIOR_BASELINE")<<'\n';
        }
    }
    if(!candidates||!summary)throw std::runtime_error("pop/tick analysis write");
}
static int auditEpoch(const fs::path& dir,uint64_t start,uint64_t cutoff,EpochTiming& t){
    CaptureMeta meta{};bool metaValid=false;
    {std::ifstream f(dir/L"CaptureMeta.bin",std::ios::binary);if(f.read(reinterpret_cast<char*>(&meta),sizeof(meta))&&meta.magic==0x5344303853544231ull)metaValid=true;}
    sdpcm::Caps caps{};{std::ifstream f(dir/L"Caps.bin",std::ios::binary);if(!f.read(reinterpret_cast<char*>(&caps),sizeof(caps)))throw std::runtime_error("no caps; attempt unproven");}
    const auto sessionId=caps.session_id;
    if(metaValid&&meta.session!=sessionId)throw std::runtime_error("capture metadata session mismatch");
    std::vector<uint8_t> p2;std::vector<AppObservation> rows;bool spoolIncomplete=false;
    {std::ifstream f(dir/L"P2.bin",std::ios::binary);if(!f)throw std::runtime_error("no P2 spool");
     for(;;){uint64_t tick=0;sdpcm::Record h{};f.read(reinterpret_cast<char*>(&tick),sizeof(tick));if(f.gcount()==0&&f.eof())break;
        if(f.gcount()!=sizeof(tick)||!f.read(reinterpret_cast<char*>(&h),sizeof(h))||h.session_id!=sessionId||h.version!=sdpcm::Version||h.header_bytes!=sizeof(h)||h.payload_bytes>TestPayloadCap||!h.block_align||uint64_t(h.frame_count)*h.block_align!=h.payload_bytes){spoolIncomplete=true;break;}
        size_t offset=p2.size();append(p2,&tick,sizeof(tick));append(p2,&h,sizeof(h));size_t payload=p2.size();p2.resize(payload+h.payload_bytes);
        if(h.payload_bytes&&!f.read(reinterpret_cast<char*>(p2.data()+payload),h.payload_bytes)){spoolIncomplete=true;p2.resize(offset);break;}
        rows.push_back({h,tick,offset});
        if(h.frame_count){
            if(tick<start){t.prepFrames+=h.frame_count;}else if(tick<=cutoff){if(!t.first){t.first=tick;t.rate=h.sample_rate_hz;t.bits=h.container_bits;t.valid=h.valid_bits;t.encoding=h.encoding;t.channels=h.channels;t.packet=h.frame_count;}
            t.first=std::min(t.first,tick);t.last=std::max(t.last,tick);t.frames+=h.frame_count;}else t.tailFrames+=h.frame_count;
        }
     }}
    const bool window=meta.window!=0,reconnect=meta.sourceEnded!=0,terminalValid=metaValid&&meta.terminalValid,resourceValid=metaValid&&meta.resourceValid;
    const bool defaultAfter=meta.defaultAfter!=0;const unsigned chromeActive=meta.chromeActive;
    const auto terminal=meta.terminal;const auto traceLost=metaValid?meta.traceLost:1;
    const auto arm=meta.arm,first=t.first,last=t.last,stopAt=meta.stopAt;
    const std::string receiveError=(!metaValid||meta.receiveFailed||meta.writerFailed||spoolIncomplete)?"FAILED":"",stopError=(!metaValid||meta.stopFailed)?"FAILED":"";
    t.arm=arm;t.stop=stopAt;t.terminal=meta.terminalObserved;t.reason=terminal.reason;t.metaValid=metaValid;t.driverTerminal=terminalValid?terminal.terminal_qpc:0;
        auto p1=loadP1(dir/L"P1.etl",sessionId);
        for(auto& row:p1.boundary)if(row[2]==20&&!t.sourceStart)t.sourceStart=uint64_t(row[3])|(uint64_t(row[4])<<32);
        for(auto& kv:p1.records){auto& h=kv.second.header;if(!h.frame_count||h.p1_qpc<start||h.p1_qpc>cutoff)continue;if(!t.firstP1){t.firstP1=h.p1_qpc;if(!t.rate){t.rate=h.sample_rate_hz;t.bits=h.container_bits;t.valid=h.valid_bits;t.encoding=h.encoding;t.channels=h.channels;t.packet=h.frame_count;}}t.firstP1=std::min(t.firstP1,h.p1_qpc);t.lastP1=std::max(t.lastP1,h.p1_qpc);}
        {std::ofstream x(dir/L"Boundary.csv");x<<"version,seq,branch,qpc_lo,qpc_hi,session_lo,session_hi,packet,current,next,running,packet_count,slot_index,slot_valid,slot_packet,flags,eos_bytes,packet_bytes,block_align,eos_submitted,submission_fault,accepted_records,ntstatus,slot_bytes,slot_flags,source_attached\n";for(auto& row:p1.boundary){for(size_t i=0;i<row.size();++i)x<<(i?",":"")<<row[i];x<<'\n';}if(!x)throw std::runtime_error("boundary write");}
        uint64_t matched=0,modified=0,metadata=0,missing=0,extra=0,p1Frames=0,p2Frames=0,sequence=0,nonzeroObservedFrames=0,decodedObservedFrames=0;
        uint64_t nextFrame=0,nextSeq=0;uint32_t prevPacket=0;bool firstP1=true;
        uint64_t p2Next=0,p2NextFrame=0;for(auto& row:rows){if(row.h.record_seq!=p2Next||row.h.first_frame!=p2NextFrame)++sequence;p2Next=row.h.record_seq+1;p2NextFrame=row.h.first_frame+row.h.frame_count;}
        for(auto& kv:p1.records){auto& h=kv.second.header;p1Frames+=h.frame_count;if(h.record_seq!=nextSeq||h.first_frame!=nextFrame||(!firstP1&&h.acx_packet!=uint32_t(prevPacket+1)))++sequence;nextSeq=h.record_seq+1;nextFrame=h.first_frame+h.frame_count;prevPacket=h.acx_packet;firstP1=false;}
        for(auto& x:rows){
            p2Frames+=x.h.frame_count;auto it=p1.records.find(x.h.record_seq);
            if(it==p1.records.end()){extra+=x.h.frame_count;continue;}
            auto& a=it->second;auto& h=x.h;
            if(std::memcmp(&a.header,&h,sizeof(h))||a.payload.size()!=h.payload_bytes){++metadata;continue;}
            auto bytes=p2.data()+x.offset+sizeof(uint64_t)+sizeof(sdpcm::Record);
            for(uint32_t i=0;i<h.frame_count;++i){if(std::memcmp(a.payload.data()+size_t(i)*h.block_align,bytes+size_t(i)*h.block_align,h.block_align))++modified;else ++matched;}
        }

        // Objective marker amplitudes, derived only from accepted PCM.
        // Fixed integer-Hz correlations over contiguous one-second windows at the actual rate.
        // No numerical acceptance threshold; correlate with session/lifecycle
        // and exact P1/P2 comparison. No protected/unselected PCM access.
        {std::ofstream out(dir/L"MixedSignalMarkers.csv");
         out<<"first_p1_qpc,last_p1_qpc,first_p2_qpc,last_p2_qpc,first_frame,frames,p1_equals_p2,requester_left_997,requester_right_1499,exploratory_left_431,exploratory_right_659,left_rms,right_rms\n";
         constexpr double tau=6.2831853071795864769;const unsigned n=t.rate;
         std::array<double,4> cs{},sn{};double sumL=0,sumR=0;uint32_t count=0;uint64_t first=0,fp1=0,fp2=0,lp1=0,lp2=0,expected=0;bool equal=true;
         auto reset=[&](){cs={};sn={};sumL=sumR=0;count=0;equal=true;};
         for(auto& x:rows){auto& h=x.h;
             if(x.observed<start||h.p1_qpc<start||x.observed>cutoff||h.p1_qpc>cutoff||!n||h.sample_rate_hz!=n||h.channels!=2||!h.frame_count){reset();continue;}
             if(count&&h.first_frame!=expected)reset();
             auto it=p1.records.find(h.record_seq);
             const auto bytes=p2.data()+x.offset+sizeof(uint64_t)+sizeof(sdpcm::Record);
             bool packetEqual=it!=p1.records.end()&&!std::memcmp(&it->second.header,&h,sizeof(h))&&it->second.payload.size()==h.payload_bytes&&!std::memcmp(it->second.payload.data(),bytes,h.payload_bytes);
             for(uint32_t j=0;j<h.frame_count;++j){
                 double l=0,r=0;auto data=bytes+size_t(j)*h.block_align;
                 if(!decodeSample(h,data,0,l)||!decodeSample(h,data,1,r)){reset();continue;}
                 ++decodedObservedFrames;if(l!=0.0||r!=0.0)++nonzeroObservedFrames;
                 if(!count){first=h.first_frame+j;fp1=h.p1_qpc;fp2=x.observed;}
                 double t=double(count)/n;const double f[4]={997,1499,431,659};const double v[4]={l,r,l,r};
                 for(unsigned k=0;k<4;++k){cs[k]+=v[k]*std::cos(tau*f[k]*t);sn[k]+=v[k]*std::sin(tau*f[k]*t);}
                 sumL+=l*l;sumR+=r*r;equal=equal&&packetEqual;++count;lp1=h.p1_qpc;lp2=x.observed;
                 if(count==n){out<<fp1<<','<<lp1<<','<<fp2<<','<<lp2<<','<<first<<','<<count<<','<<equal;
                     for(unsigned k=0;k<4;++k)out<<','<<2.0*std::hypot(cs[k],sn[k])/n;
                     out<<','<<std::sqrt(sumL/n)<<','<<std::sqrt(sumR/n)<<'\n';reset();}
             }expected=h.first_frame+h.frame_count;
         }out.flush();if(!out)throw std::runtime_error("marker audit write");}

        // P2 client already checks unique consecutive sequence; compare missing keys explicitly.
        for(auto& kv:p1.records)if(kv.first>=rows.size())missing+=kv.second.header.frame_count;
        unsigned b11=0,b13=0,b31=0;for(auto& row:p1.boundary){b11+=row[2]==11;b13+=row[2]==13;b31+=row[2]==31;}
        uint64_t coverage=first&&last>=first?last-first:0;
        bool terminalOk=terminalValid&&sdclient::exactNormal(terminal)&&((window&&terminal.state==sdpcm::StateStopped&&terminal.reason==sdpcm::ReasonClientStop)||reconnect)&&!terminal.pending_requests&&!terminal.in_flight_requests&&terminal.accepted_frames==p1Frames&&terminal.published_frames==p2Frames&&terminal.accepted_records==p1.records.size()&&terminal.published_records==rows.size();
        bool exact=metaValid&&(window||reconnect)&&receiveError.empty()&&stopError.empty()&&terminalOk&&!traceLost&&!p1.malformed&&!p1.boundaryMalformed&&!p1.boundary.empty()&&!b11&&!b13&&!b31&&!sequence&&!metadata&&!modified&&!missing&&!extra&&t.frames>0&&p1Frames>0&&matched==p1Frames&&matched==p2Frames&&p1.records.size()==rows.size();
        // Read sampled session evidence within the actual observation, not prep.
        unsigned observedSamples=0,gameSamples=0,requestSamples=0,routeInvalid=0,unrelatedSamples=0;
        {std::ifstream f(dir/L"SessionTimeline.csv");std::string line;std::getline(f,line);
         while(std::getline(f,line)){unsigned long long a=0,b=0;unsigned game=0,req=0,chrome=0,other=0,physical=0,valid=0;
            if(std::sscanf(line.c_str(),"%llu,%llu,%u,%u,%u,%u,%u,%u",&a,&b,&game,&req,&chrome,&other,&physical,&valid)!=8){++routeInvalid;continue;}
            if(a<start||b>cutoff||b<a)continue;
            ++observedSamples;if(game)++gameSamples;if(req)++requestSamples;
            if(!valid)++routeInvalid;if(chrome||other)++unrelatedSamples; // default route is evidence only
         }}
        bool route=observedSamples>0&&requestSamples==observedSamples&&!gameSamples&&!routeInvalid&&!unrelatedSamples&&nonzeroObservedFrames>0;
        {std::ofstream f(dir/L"AppContribution.txt");f<<"session_samples_observed="<<observedSamples<<"\ndjmax_active_samples="<<gameSamples
          <<"\nsilent_requester_active_samples="<<requestSamples<<"\ninvalid_route_samples="<<routeInvalid
          <<"\nunrelated_active_samples="<<unrelatedSamples<<"\ndecoded_observed_frames="<<decodedObservedFrames
          <<"\nnonzero_observed_frames="<<nonzeroObservedFrames
          <<"\nrequester_signal=DETERMINISTIC_NONZERO\ncontribution="<<(route?"REQUESTER_SESSION_AND_NONZERO_PCM_SAMPLED_REVIEW_REQUIRED":"UNPROVEN")
          <<"\napp_initialize_share_mode=NOT_DIRECTLY_OBSERVED\nfinal_mixer_identity=UNPROVEN\n";}
        bool idle=metaValid&&rows.empty()&&p1.records.empty()&&terminalOk&&chromeActive==0&&!meta.requesterActive&&!meta.otherActive&&!meta.gameActive&&!traceLost&&!p1.malformed&&!p1.boundaryMalformed&&!b11&&!b13&&!b31&&receiveError.empty()&&stopError.empty();
        {std::ofstream x(dir/L"Results.txt");x<<"P01="<<(exact?"PASS":idle?"NO_PCM_UNPROVEN":"FAIL_OR_UNPROVEN")<<"\nT02_APP_ROUTE_EVIDENCE="<<(route?"REQUESTER_ACTIVE_NONZERO_PCM_SAMPLED":"UNPROVEN")<<"\nP1_records="<<p1.records.size()<<"\nP2_records="<<rows.size()<<"\nP1_frames="<<p1Frames<<"\nP2_frames="<<p2Frames<<"\nmatched_frames="<<matched<<"\nmodified_frames="<<modified<<"\nmissing_frames="<<missing<<"\nextra_frames="<<extra<<"\nmetadata_mismatches="<<metadata<<"\nsequence_errors="<<sequence<<"\nETW_lost="<<traceLost<<"\nmalformed_events="<<p1.malformed<<"\nboundary_malformed="<<p1.boundaryMalformed<<"\nB11="<<b11<<"\nB13="<<b13<<"\nB31="<<b31<<"\nterminal_ok="<<terminalOk<<"\nwindow_complete="<<window<<"\nnormal_source_transition="<<reconnect<<"\nterminal_reason="<<terminal.reason<<"\nP2_span_ms="<<ms(coverage)<<"\nactive_chrome_sessions="<<chromeActive<<"\nactive_requester_sessions="<<meta.requesterActive<<"\nactive_other_sessions="<<meta.otherActive<<"\nactive_djmax_sessions="<<meta.gameActive<<"\nP0=UNAVAILABLE\nresource_counters_valid="<<resourceValid<<'\n';if(!x)throw std::runtime_error("results write");}
        {std::ofstream x(dir/L"Context.txt");x<<"session_id="<<sessionId<<"\nqpc_frequency="<<freq<<"\nrequested_observation_seconds="<<TransitionObservationSeconds<<"\narm_qpc="<<arm<<"\nfirst_p2_qpc="<<first<<"\nlast_p2_qpc="<<last<<"\nlast_p1_qpc="<<t.lastP1<<"\nfirst_p1_qpc="<<t.firstP1<<"\nstop_request_qpc="<<stopAt<<"\nmode_evidence=explicit endpoint shared synthetic requester; mixer input/output equality not assumed\nP0=UNAVAILABLE\n";
         if(!rows.empty()){auto h=rows.front().h;x<<"sample_rate="<<h.sample_rate_hz<<"\nchannels="<<h.channels<<"\ncontainer_bits="<<h.container_bits<<"\nvalid_bits="<<h.valid_bits<<"\nencoding="<<h.encoding<<"\nblock_align="<<h.block_align<<"\nchannel_mask="<<h.channel_mask<<"\nreference_mapped_frames="<<(uint64_t(shFamily)*h.sample_rate_hz+24000)/48000<<'\n';std::map<uint32_t,uint64_t> counts;for(auto& v:rows)++counts[v.h.frame_count];for(auto& kv:counts)x<<"actual_frames_"<<kv.first<<"_records="<<kv.second<<'\n';}if(!x)throw std::runtime_error("context write");}
        // Test every real header, not just the first packet in an epoch.
        {std::ofstream f(dir/L"PacketMapping.csv");
         f<<"scope,boundary,rate,frames,flags,records,target,disposition\n";
         using Key=std::array<uint32_t,5>;
         std::map<Key,uint64_t> counts;
         auto count=[&](const sdpcm::Record& h,uint64_t tick,uint32_t boundary){
             const uint32_t scope=tick<start?0:tick<=cutoff?1:2;
             ++counts[{scope,boundary,h.sample_rate_hz,h.frame_count,h.flags}];
             if(scope==1){
                 if(h.sample_rate_hz!=t.rate||h.container_bits!=t.bits||h.valid_bits!=t.valid||h.encoding!=t.encoding||h.channels!=t.channels)++t.formatChanges;
                 const bool ok=packetMatchesMappedPeriod(h.sample_rate_hz,h.frame_count,h.flags);
                 if(boundary==1){++t.mappedP1;if(!ok)++t.mismatchP1;}
                 else{++t.mappedP2;if(!ok)++t.mismatchP2;}
             }
         };
         for(auto& kv:p1.records)count(kv.second.header,kv.second.header.p1_qpc,1);
         for(auto& row:rows)count(row.h,row.observed,2);
         for(auto& kv:counts){auto& k=kv.first;
             f<<(k[0]==0?"PREPARATION":k[0]==1?"OBSERVATION":"DRAIN")<<",P"<<k[1]<<','<<k[2]<<','<<k[3]<<','<<k[4]<<','<<kv.second<<','<<mapped68(k[2])<<','<<(packetMatchesMappedPeriod(k[2],k[3],k[4])?(k[4]==sdpcm::Eos?"EOS_BOUNDARY":"MATCH"):"MISMATCH")<<'\n';
         }if(!f)throw std::runtime_error("packet mapping audit write");}
        {std::ofstream f(dir/L"ObservedPacketCounts.csv");f<<"boundary,rate,frames,records\n";std::map<std::pair<uint32_t,uint32_t>,uint64_t> a,b;for(auto& kv:p1.records)if(kv.second.header.p1_qpc>=start&&kv.second.header.p1_qpc<=cutoff)++a[{kv.second.header.sample_rate_hz,kv.second.header.frame_count}];for(auto& row:rows)if(row.observed>=start&&row.observed<=cutoff)++b[{row.h.sample_rate_hz,row.h.frame_count}];for(auto& kv:a)f<<"P1,"<<kv.first.first<<','<<kv.first.second<<','<<kv.second<<'\n';for(auto& kv:b)f<<"P2,"<<kv.first.first<<','<<kv.first.second<<','<<kv.second<<'\n';}
        {std::vector<AppObservation> observed,p1Observed;for(auto& row:rows)if(row.observed>=start&&row.observed<=cutoff)observed.push_back(row);for(auto& kv:p1.records){auto h=kv.second.header;if(h.p1_qpc>=start&&h.p1_qpc<=cutoff)p1Observed.push_back({h,h.p1_qpc,0});}if(!observed.empty()||!p1Observed.empty())appTiming(observed,p1Observed,dir);} // failed-run values are partial, never pass evidence
        std::cout<<"P01="<<(exact?"PASS":"FAIL_OR_UNPROVEN")<<" APP_ROUTE="<<(route?"OBSERVED":"UNPROVEN")<<" MATCHED="<<matched<<std::endl;

    t.exact=exact;t.idle=idle;t.route=route;
    {std::ofstream f(dir/L"ObservationScope.txt");f<<"cutoff_qpc="<<cutoff<<"\nobservation_start_qpc="<<start<<"\npreparation_frames="<<t.prepFrames<<"\nobserved_frames="<<t.frames<<"\npost_cutoff_drain_frames="<<t.tailFrames<<"\nspool_incomplete="<<spoolIncomplete<<"\nmeta_valid="<<metaValid<<"\n";}
    popEdges(p1,rows,p2,dir,start,cutoff,t);
    return exact&&t.frames?0:idle?3:1; // separate route/resource review
}
static std::wstring quote(const std::wstring& s){
    // All arguments here are paths/IDs without embedded quotes or final slash.
    if(s.find(L'"')!=std::wstring::npos||(!s.empty()&&s.back()==L'\\'))throw std::runtime_error("unsupported argument quoting");
    return L"\""+s+L"\"";
}
static bool stopOrphanTrace(const fs::path& dir,DWORD pid){
    std::wifstream f(dir/L"TraceName.txt");std::wstring name;std::getline(f,name);
    if(name.empty()||name.rfind(L"SoundDeviceLab_"+std::to_wstring(pid)+L"_",0)!=0)return false;
    std::vector<BYTE> b(sizeof(EVENT_TRACE_PROPERTIES)+2048*sizeof(wchar_t));auto p=reinterpret_cast<EVENT_TRACE_PROPERTIES*>(b.data());
    p->Wnode.BufferSize=ULONG(b.size());p->LoggerNameOffset=sizeof(EVENT_TRACE_PROPERTIES);p->LogFileNameOffset=sizeof(EVENT_TRACE_PROPERTIES)+256*sizeof(wchar_t);
    ULONG rc=ControlTraceW(0,name.c_str(),p,EVENT_TRACE_CONTROL_STOP);
    logText(dir/L"Supervisor.log","orphan trace stop rc="+std::to_string(rc));return rc==ERROR_SUCCESS||rc==ERROR_WMI_INSTANCE_NOT_FOUND;
}

struct ShWave {WAVEFORMATEX* p=nullptr;~ShWave(){CoTaskMemFree(p);}};
static ComPtr<IAudioClient3> shClient(IMMDevice* d){
    ComPtr<IAudioClient3> c;
    hr(d->Activate(__uuidof(IAudioClient3),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf())),"activate IAudioClient3");
    return c;
}
static bool shFloat(const WAVEFORMATEX* w){
    const GUID sub={3,0,0x0010,{0x80,0,0,0xaa,0,0x38,0x9b,0x71}};
    return w->wFormatTag==WAVE_FORMAT_IEEE_FLOAT||(w->wFormatTag==WAVE_FORMAT_EXTENSIBLE&&w->cbSize>=22&&IsEqualGUID(reinterpret_cast<const WAVEFORMATEXTENSIBLE*>(w)->SubFormat,sub));
}
static bool shPcm(const WAVEFORMATEX* w){
    const GUID sub={1,0,0x0010,{0x80,0,0,0xaa,0,0x38,0x9b,0x71}};
    return w->wFormatTag==WAVE_FORMAT_PCM||(w->wFormatTag==WAVE_FORMAT_EXTENSIBLE&&w->cbSize>=22&&IsEqualGUID(reinterpret_cast<const WAVEFORMATEXTENSIBLE*>(w)->SubFormat,sub));
}
static std::vector<BYTE> shFloatProposal(IAudioClient3* c,UINT32 rate,std::ostream& o){
    ShWave mix;auto h=c->GetMixFormat(&mix.p);probeHr(o,"get_mix",h);hr(h,"GetMixFormat");
    if(!mix.p||mix.p->cbSize>256)throw std::runtime_error("invalid actual mix");
    probeFormat(o,"original_mix",mix.p);
    if(mix.p->nChannels!=2||mix.p->wBitsPerSample!=32||mix.p->nBlockAlign!=8||
       (!shFloat(mix.p)&&!shPcm(mix.p)))throw std::runtime_error("actual mix is not supported 32-bit stereo; no substitute");
    if(mix.p->wFormatTag==WAVE_FORMAT_EXTENSIBLE&&reinterpret_cast<const WAVEFORMATEXTENSIBLE*>(mix.p)->Samples.wValidBitsPerSample!=32)
        throw std::runtime_error("actual mix valid bits not 32; no substitute");
    std::vector<BYTE> b(sizeof(WAVEFORMATEX)+mix.p->cbSize);std::memcpy(b.data(),mix.p,b.size());
    auto w=reinterpret_cast<WAVEFORMATEX*>(b.data());w->nSamplesPerSec=rate;w->nAvgBytesPerSec=rate*w->nBlockAlign;
    AudioClientProperties props{};props.cbSize=sizeof(props);props.bIsOffload=FALSE;props.eCategory=AudioCategory_Other;props.Options=(rate==44100 && mix.p->nSamplesPerSec==rate)?AUDCLNT_STREAMOPTIONS_NONE:AUDCLNT_STREAMOPTIONS_MATCH_FORMAT;
    o<<"match_format_requested="<<(props.Options==AUDCLNT_STREAMOPTIONS_MATCH_FORMAT)<<'\n';
    h=c->SetClientProperties(&props);probeHr(o,"set_match_format",h);hr(h,"SetClientProperties MATCH_FORMAT");
    probeFormat(o,"proposed",w);
    ShWave closest;auto support=c->IsFormatSupported(AUDCLNT_SHAREMODE_SHARED,w,&closest.p);probeHr(o,"is_format_supported",support);
    if(closest.p)probeFormat(o,"closest_not_used",closest.p);
    return b;
}
static std::vector<BYTE> shProposal(IAudioClient3* c,UINT32 rate,std::ostream& o){
    if(rate!=44100)return shFloatProposal(c,rate,o);
    ShWave mix;auto h=c->GetMixFormat(&mix.p);probeHr(o,"get_mix",h);hr(h,"GetMixFormat");
    if(!mix.p||mix.p->cbSize>256)throw std::runtime_error("invalid actual mix");
    probeFormat(o,"original_mix",mix.p);
    // Prior native float32 H29 failed repeatedly while ACX allocated 4B/frame.
    // Test one explicitly supported PCM16 stereo request, not a system setting.
    WAVEFORMATEXTENSIBLE requested{};
    requested.Format.wFormatTag=WAVE_FORMAT_EXTENSIBLE;
    requested.Format.nChannels=2;requested.Format.nSamplesPerSec=rate;
    requested.Format.wBitsPerSample=16;requested.Format.nBlockAlign=4;
    requested.Format.nAvgBytesPerSec=rate*4;requested.Format.cbSize=22;
    requested.Samples.wValidBitsPerSample=16;requested.dwChannelMask=3;
    const GUID pcm={1,0,0x0010,{0x80,0,0,0xaa,0,0x38,0x9b,0x71}};
    requested.SubFormat=pcm;
    std::vector<BYTE> b(sizeof(requested));std::memcpy(b.data(),&requested,sizeof(requested));
    AudioClientProperties props{};props.cbSize=sizeof(props);props.bIsOffload=FALSE;props.eCategory=AudioCategory_Other;props.Options=AUDCLNT_STREAMOPTIONS_MATCH_FORMAT;
    o<<"proposal_policy=EXPLICIT_PCM16_STEREO_SAME_H29\nmatch_format_requested=1\n";o.flush();
    h=c->SetClientProperties(&props);probeHr(o,"set_match_format",h);o.flush();hr(h,"SetClientProperties MATCH_FORMAT");
    auto w=reinterpret_cast<WAVEFORMATEX*>(b.data());probeFormat(o,"proposed",w);
    ShWave closest;auto support=c->IsFormatSupported(AUDCLNT_SHAREMODE_SHARED,w,&closest.p);probeHr(o,"is_format_supported",support);
    if(closest.p)probeFormat(o,"closest_not_used",closest.p);
    o.flush();
    if(support!=S_OK)throw std::runtime_error("explicit PCM16 proposal not exactly supported; no substitution");
    return b;
}
static void shCurrent(IMMDevice* d,std::ostream& o,const char* name,UINT32& rate,UINT32& frames){
    auto c=shClient(d);ShWave w;frames=0;rate=0;
    auto h=c->GetCurrentSharedModeEnginePeriod(&w.p,&frames);probeHr(o,name,h);
    if(SUCCEEDED(h)&&w.p){rate=w.p->nSamplesPerSec;probeFormat(o,name,w.p);probePeriods(c.Get(),w.p,name,o);}
    o<<name<<"_current_rate="<<rate<<'\n'<<name<<"_current_frames="<<frames<<'\n';o.flush();
}
static bool shCapabilities(IMMDevice* d,IAudioClient3* c,const WAVEFORMATEX* w,UINT32 target,std::ostream& o){
    UINT32 def=0,fund=0,min=0,max=0;
    auto h=c->GetSharedModeEnginePeriod(w,&def,&fund,&min,&max);probeHr(o,"proposed_capability",h);
    REFERENCE_TIME dd=0,dm=0;auto ph=c->GetDevicePeriod(&dd,&dm);probeHr(o,"device_period",ph);
    o<<"default_frames="<<def<<"\nfundamental_frames="<<fund<<"\nmin_frames="<<min<<"\nmax_frames="<<max
     <<"\ndevice_default_hns="<<dd<<"\ndevice_min_hns="<<dm<<"\nrequested_frames="<<target<<"\nlegal="<<(SUCCEEDED(h)?legal68(target,fund,min,max):"UNKNOWN")<<'\n';o.flush();
    return SUCCEEDED(h)&&std::string(legal68(target,fund,min,max))=="LEGAL";
}
static bool shNoOtherSessions(IMMDevice* d,const fs::path& file,bool allowOwn){
    requestPid=GetCurrentProcessId();unsigned other=0,own=0,chrome=0,game=0;
    sessionsEvidence(d,file,&other,&own,&chrome,&game);
    return !other&&!chrome&&!game&&(allowOwn||!own);
}
static int shRun(const fs::path& dir,const wchar_t* adapter,UINT32 rate,bool probeOnly){
    fs::create_directories(dir);
    auto d=selectEndpoint(adapter,dir);
    std::ofstream o(dir/L"Negotiation.txt");
    o<<std::setprecision(12)<<"requested_rate="<<rate<<"\nfamily="<<shFamily<<"\nqpc_frequency="<<freq<<"\nendpoint_id="<<probeUtf8(endpointId(d.Get()).c_str())<<"\n";
    const UINT32 target=mapped68(rate);if(!target)throw std::runtime_error("unsupported rate");
    probeKsInterface(d.Get(),adapter,dir/L"KS_PacketConstraints.txt");
    UINT32 beforeRate=0,beforeH=0;shCurrent(d.Get(),o,"before",beforeRate,beforeH);
    auto c=shClient(d.Get());auto bytes=shProposal(c.Get(),rate,o);auto w=reinterpret_cast<WAVEFORMATEX*>(bytes.data());
    bool legal=shCapabilities(d.Get(),c.Get(),w,target,o);
    if(probeOnly){o<<"disposition=PROPOSED_FORMAT_CAPABILITY_ONLY_NO_STREAM\n";return 0;}
    if(!legal){o<<"disposition=TARGET_NOT_LEGAL_OR_UNPROVEN\n";return 1;}
    if(!shNoOtherSessions(d.Get(),dir/L"SessionsPreflight.csv",false)){o<<"disposition=EXISTING_ACTIVE_SESSION_NO_FORCE\n";return 1;}
    // Actual mix/device settings are never written. MATCH_FORMAT is an ordinary
    // stream-scoped request. A lock or rejection remains a failed cell.
    Handle ev;ev.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);if(!ev.h)win(GetLastError(),"render event");
    Handle mapping,process;View view;
    const auto key=L"Local\\SDPCM_SH01_"+std::to_wstring(GetCurrentProcessId())+L"_"+std::to_wstring(nowQ());
    mapping.h=CreateFileMappingW(INVALID_HANDLE_VALUE,nullptr,PAGE_READWRITE,0,sizeof(Shared),key.c_str());
    if(!mapping.h)win(GetLastError(),"capture mapping");
    view.p=static_cast<Shared*>(MapViewOfFile(mapping.h,FILE_MAP_ALL_ACCESS,0,0,sizeof(Shared)));if(!view.p)win(GetLastError(),"capture view");
    std::memset(view.p,0,sizeof(Shared));set32(view.p->preparation,1);set32(view.p->requesterPid,LONG(GetCurrentProcessId()));touch(*view.p);
    const auto epoch=dir/L"epoch_1";fs::create_directories(epoch);
    wchar_t exe[32768];DWORD len=GetModuleFileNameW(nullptr,exe,DWORD(std::size(exe)));if(!len||len>=std::size(exe))throw std::runtime_error("module path");
    std::wstring cmd=quote(exe)+L" "+quote(epoch.wstring())+L" --sh-worker "+quote(adapter)+L" "+quote(key)+L" "+std::to_wstring(nowQ()+uint64_t(freq)*75)+L" "+std::to_wstring(shFamily);
    SECURITY_ATTRIBUTES sa{sizeof(sa),nullptr,TRUE};Handle out,in;
    out.h=CreateFileW((epoch/L"WorkerConsole.log").c_str(),GENERIC_WRITE,FILE_SHARE_READ,&sa,CREATE_ALWAYS,FILE_ATTRIBUTE_NORMAL,nullptr);
    in.h=CreateFileW(L"NUL",GENERIC_READ,FILE_SHARE_READ|FILE_SHARE_WRITE,&sa,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,nullptr);
    if(out.h==INVALID_HANDLE_VALUE||in.h==INVALID_HANDLE_VALUE)throw std::runtime_error("worker stdio");
    STARTUPINFOW si{};si.cb=sizeof(si);si.dwFlags=STARTF_USESTDHANDLES;si.hStdOutput=out.h;si.hStdError=out.h;si.hStdInput=in.h;
    PROCESS_INFORMATION pi{};if(!CreateProcessW(exe,cmd.data(),nullptr,nullptr,TRUE,CREATE_NO_WINDOW,nullptr,nullptr,&si,&pi))win(GetLastError(),"capture worker");
    CloseHandle(pi.hThread);process.h=pi.hProcess;
    bool clean=false,started=false,window=false;DWORD workerExit=999;
    uint64_t first=0,cutoff=0,submitted=0,events=0,timeouts=0;
    std::vector<AppResource> renderRes;bool renderResourceValid=true;
    auto sampleResources=[&](){try{renderRes.push_back(appResource());}catch(...){renderResourceValid=false;}};
    UINT32 currentRate=0,currentH=0,endRate=0,endH=0,buffer=0;
    std::string failure;std::vector<uint8_t> p0;std::vector<uint64_t> submitTicks,submitCounts;
    ComPtr<IAudioRenderClient> render;
    struct Mmc{HANDLE h=nullptr;~Mmc(){if(h)AvRevertMmThreadCharacteristics(h);}} mm;
    try{
        const auto readyBy=nowQ()+uint64_t(freq)*8;
        while(get32(view.p->stage)<Waiting){
            if(WaitForSingleObject(process.h,0)!=WAIT_TIMEOUT||nowQ()>=readyBy)throw std::runtime_error("receiver ARM not ready");
            Sleep(5);
        }
        if(get32(view.p->stage)!=Waiting)throw std::runtime_error("unexpected source before requester start");
        if(!shNoOtherSessions(d.Get(),dir/L"SessionsBeforeInit.csv",false))throw std::runtime_error("competing source; no force");
        o<<"initialize_begin_qpc="<<nowQ()<<'\n';o.flush();
        auto h=c->InitializeSharedAudioStream(AUDCLNT_STREAMFLAGS_EVENTCALLBACK,target,w,nullptr);
        o<<"initialize_end_qpc="<<nowQ()<<'\n';probeHr(o,"initialize_shared",h);o.flush();hr(h,"InitializeSharedAudioStream");
        auto eventHr=c->SetEventHandle(ev.h);probeHr(o,"set_event_handle",eventHr);hr(eventHr,"SetEventHandle");
        auto sizeHr=c->GetBufferSize(&buffer);probeHr(o,"get_buffer_size",sizeHr);hr(sizeHr,"GetBufferSize");o<<"buffer_frames="<<buffer<<'\n';o.flush();
        if(!buffer||uint64_t(buffer)*w->nBlockAlign>TestPayloadCap)throw std::runtime_error("invalid render buffer");
        auto serviceHr=c->GetService(__uuidof(IAudioRenderClient),reinterpret_cast<void**>(render.GetAddressOf()));probeHr(o,"render_service",serviceHr);o.flush();hr(serviceHr,"render service");
        p0.reserve(size_t(rate)*w->nBlockAlign*40);submitTicks.reserve(100000);submitCounts.reserve(100000);
        const bool pcm16=rate==44100;
        if(pcm16?(!shPcm(w)||w->wBitsPerSample!=16||w->nChannels!=2||w->nBlockAlign!=4):(!shFloat(w)||w->wBitsPerSample!=32||w->nChannels!=2||w->nBlockAlign!=8))throw std::runtime_error("baseline representation changed");
        auto fill=[&](UINT32 n){
            if(!n)return;
            if(submitted+n>uint64_t(rate)*42)throw std::runtime_error("bounded source submission");
            BYTE* b=nullptr;hr(render->GetBuffer(n,&b),"GetBuffer");
            for(UINT32 j=0;j<n;++j)for(UINT32 ch=0;ch<2;++ch){
                uint32_t x=(uint32_t((submitted+j)*2+ch+1)*0x9e3779b1u)^0xa4a7a6a0u;
                if(pcm16){
                    const uint16_t sample=static_cast<uint16_t>(x>>16);
                    std::memcpy(b+size_t(j)*w->nBlockAlign+ch*2,&sample,2);
                }else{
                    x=(x&0x807fffffu)|0x3e800000u;
                    std::memcpy(b+size_t(j)*w->nBlockAlign+ch*4,&x,4);
                }
            }
            const auto old=p0.size();append(p0,b,size_t(n)*w->nBlockAlign);
            auto releaseHr=render->ReleaseBuffer(n,0);auto tick=nowQ();
            if(FAILED(releaseHr)){p0.resize(old);hr(releaseHr,"ReleaseBuffer");}
            submitTicks.push_back(tick);submitCounts.push_back(n);submitted+=n;
        };
        fill(buffer);
        sampleResources();
        DWORD task=0;mm.h=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
        if(!mm.h||!AvSetMmThreadPriority(mm.h,AVRT_PRIORITY_NORMAL))win(GetLastError(),"render MMCSS");
        auto startHr=c->Start();o<<"start_return_qpc="<<nowQ()<<'\n';probeHr(o,"start",startHr);hr(startHr,"Start");started=true;
        const auto firstBy=nowQ()+uint64_t(freq)*8;
        bool currentChecked=false;
        while(true){
            if(WaitForSingleObject(process.h,0)!=WAIT_TIMEOUT)throw std::runtime_error("capture worker ended during observation");
            if(!first){first=uint64_t(get64(view.p->first));if(first){cutoff=first+uint64_t(freq)*30;}else if(nowQ()>=firstBy)throw std::runtime_error("no first P2");}
            if(first&&!currentChecked){shCurrent(d.Get(),o,"running",currentRate,currentH);currentChecked=true;}
            if(cutoff&&nowQ()>=cutoff){window=true;break;}
            if(renderResourceValid&&!renderRes.empty()&&nowQ()-renderRes.back().q>=uint64_t(freq))sampleResources();
            auto wait=WaitForSingleObject(ev.h,100);
            if(wait==WAIT_TIMEOUT)++timeouts;else if(wait==WAIT_OBJECT_0)++events;else win(GetLastError(),"render wait");
            UINT32 padding=0;hr(c->GetCurrentPadding(&padding),"GetCurrentPadding");if(padding>buffer)throw std::runtime_error("render padding");
            fill(buffer-padding);
        }
        shCurrent(d.Get(),o,"end_running",endRate,endH);
        if(!shNoOtherSessions(d.Get(),dir/L"SessionsEndRunning.csv",true))failure="competing active session at end";
    }catch(const std::exception& e){failure=e.what();}
    sampleResources();
    {std::ofstream f(dir/L"RenderResources.csv");f<<"qpc,process_cpu_100ns,system_idle_100ns,system_kernel_100ns,system_user_100ns,working_set_bytes,private_bytes,peak_working_set_bytes\n";for(auto& v:renderRes)f<<v.q<<','<<v.cpu<<','<<v.idle<<','<<v.kernel<<','<<v.user<<','<<v.ws<<','<<v.priv<<','<<v.peak<<'\n';if(!f)renderResourceValid=false;}
    // End the requester first at the existing cutoff, while P1 tracing and
    // the receiver remain active. R3 Pause B67/B68 must precede consumer STOP.
    // No synthesized debt when the actual source fails to emit Pause evidence.
    if(started){auto h=c->Stop();probeHr(o,"stop",h);o<<"stop_return_qpc="<<nowQ()<<'\n';if(FAILED(h)&&failure.empty())failure="render Stop failed";}
    render.Reset();c.Reset();
    set32(view.p->stop,1);
    DWORD wait=WaitForSingleObject(process.h,20000);
    if(wait==WAIT_OBJECT_0){GetExitCodeProcess(process.h,&workerExit);clean=fs::exists(epoch/L"CaptureMeta.bin");}
    else{
        std::ofstream(dir/L"CleanupHold.txt")<<"isolated worker did not terminate normally\n";
        if(TerminateProcess(process.h,91)&&WaitForSingleObject(process.h,5000)==WAIT_OBJECT_0)stopOrphanTrace(epoch,pi.dwProcessId);
    }
    if(!clean){std::ofstream(dir/L"CleanupHold.txt",std::ios::app)<<"worker cleanup requires review\n";return 2;}
    UINT32 afterRate=0,afterH=0;try{shCurrent(d.Get(),o,"released",afterRate,afterH);}catch(const std::exception& e){if(failure.empty())failure=e.what();}
    save(dir/L"P0.bin",p0.data(),p0.size());
    {std::ofstream f(dir/L"Submissions.csv");f<<"release_success_qpc,submitted_frames\n";for(size_t i=0;i<submitTicks.size();++i)f<<submitTicks[i]<<','<<submitCounts[i]<<'\n';}
    EpochTiming t{};int audit=1;
    try{audit=auditEpoch(epoch,first,cutoff,t);}catch(const std::exception& e){if(failure.empty())failure=e.what();}
    std::set<UINT32> acx;
    {std::ifstream f(epoch/L"Boundary.csv");std::string line;std::getline(f,line);
     while(std::getline(f,line)){std::vector<unsigned long> x;std::istringstream in(line);std::string word;while(std::getline(in,word,','))x.push_back(std::stoul(word));if(x.size()==26&&(x[2]<75||x[2]>88)&&x[17]&&x[18]&&x[17]%x[18]==0)acx.insert(UINT32(x[17]/x[18]));}}
    const bool representationMatch=t.channels==2 && (rate==44100?(t.bits==16&&t.valid==16&&t.encoding==1):(t.bits==32&&t.valid==32&&t.encoding==3));
    const bool targetMatch=representationMatch&&currentRate==rate&&endRate==rate&&currentH==target&&endH==target&&t.rate==rate&&t.packet==target&&t.mappedP1&&t.mappedP2&&!t.mismatchP1&&!t.mismatchP2&&!t.formatChanges&&acx.size()==1&&*acx.begin()==target;
    std::ofstream v(dir/L"SH01Verdict.txt");
    v<<"requested_rate="<<rate<<"\nrequested_frames="<<target<<"\ncurrent_rate="<<currentRate<<"\ncurrent_frames="<<currentH<<"\nend_rate="<<endRate<<"\nend_frames="<<endH<<"\nactual_acx_frames=";
    for(auto h:acx)v<<h<<';';
    v<<"\nactual_pcm_rate="<<t.rate<<"\nactual_pcm_frames="<<t.packet<<"\nactual_pcm_container="<<t.bits<<"\nactual_pcm_valid="<<t.valid<<"\nactual_pcm_encoding="<<t.encoding<<"\nactual_pcm_channels="<<t.channels
     <<"\nformat_changes="<<t.formatChanges<<"\nrender_resource_counters_valid="<<renderResourceValid<<"\nP1_mapped="<<t.mappedP1<<"\nP2_mapped="<<t.mappedP2<<"\nP1_mismatch="<<t.mismatchP1<<"\nP2_mismatch="<<t.mismatchP2<<"\nobserved_frames="<<t.frames<<"\nstart_qpc="<<first<<"\ncutoff_qpc="<<cutoff<<"\nwindow_complete="<<window
     <<"\nworker_exit="<<workerExit<<"\naudit_exit="<<audit<<"\nP1_P2_exact="<<t.exact<<"\nrequester_route_sampled="<<t.route<<"\nP0_submitted_frames="<<submitted<<"\nrender_events="<<events<<"\nrender_timeouts="<<timeouts
     <<"\nT01=NOT_MEASURED_NO_MATCHED_P0_BOUNDARY\nT02=NOT_MEASURED_NO_MATCHED_P0_BOUNDARY\nTARGET_MATCH="<<targetMatch<<"\nP01="<<(t.exact&&window&&!workerExit&&audit==0&&t.route&&targetMatch&&failure.empty()?"REALTIME_REVIEW_REQUIRED":"FAIL_OR_UNPROVEN")
     <<"\nerror="<<failure<<'\n';
    return t.exact&&window&&!workerExit&&audit==0&&t.route&&targetMatch&&failure.empty()?0:1;
}
int wmain(int argc,wchar_t** argv){
    if(argc==4&&std::wstring(argv[2])==L"--identify-only")return FrozenSyntheticMain(argc,argv);
    HRESULT co=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(co))return 2;int rc=2;
    try{
        LARGE_INTEGER f{};if(!QueryPerformanceFrequency(&f)||f.QuadPart<=0)throw std::runtime_error("QPC");freq=f.QuadPart;
        std::wstring mode=argc>=3?argv[2]:L"";
        if(argc==7&&mode==L"--sh-worker"){
            shFamily=UINT32(std::stoul(argv[6]));
            Handle map;map.h=OpenFileMappingW(FILE_MAP_ALL_ACCESS,FALSE,argv[4]);if(!map.h)throw std::runtime_error("worker mapping");
            View view;view.p=static_cast<Shared*>(MapViewOfFile(map.h,FILE_MAP_ALL_ACCESS,0,0,sizeof(Shared)));if(!view.p)throw std::runtime_error("worker view");
            rc=captureWorker(argv[1],argv[3],*view.p,std::stoull(argv[5]));
        }else if(argc==4&&mode==L"--sh-idle"){
            fs::create_directories(argv[1]);auto d=selectEndpoint(argv[3],argv[1]);
            bool idle=shNoOtherSessions(d.Get(),fs::path(argv[1])/L"Sessions.csv",false);
            std::ofstream f(fs::path(argv[1])/L"Idle.txt");f<<"endpoint_id="<<probeUtf8(endpointId(d.Get()).c_str())<<"\nactive_sessions_absent="<<idle<<'\n';if(!f)throw std::runtime_error("idle evidence write");rc=idle?0:1;
        }else if(argc==6&&(mode==L"--sh-capability"||mode==L"--sh-matrix")){
            shFamily=UINT32(std::stoul(argv[5]));if(shFamily!=32)throw std::runtime_error("only approved H32 family");
            const UINT32 requestedRate=UINT32(std::stoul(argv[4]));
            if(requestedRate!=44100&&requestedRate!=48000&&requestedRate!=88200&&requestedRate!=96000&&requestedRate!=176400&&requestedRate!=192000&&requestedRate!=352800&&requestedRate!=384000)throw std::runtime_error("only approved eight H32 conditions");
            rc=shRun(argv[1],argv[3],requestedRate,mode==L"--sh-capability");
        }else if(argc==3&&mode==L"--self-test-sh01"){
            const UINT32 rates[]={44100,48000,88200,96000,176400,192000,352800,384000};
            const UINT32 expected[3][8]={{29,32,59,64,118,128,235,256},{44,48,88,96,176,192,353,384},{59,64,118,128,235,256,470,512}};
            for(unsigned i=0;i<1;++i){shFamily=32+i*16;for(unsigned j=0;j<8;++j)if(mapped68(rates[j])!=expected[i][j]||std::string(legal68(expected[i][j],1,1,4096))!="LEGAL")throw std::runtime_error("mapping self test");}
            std::cout<<"PASS 8 H32 mappings and 1f legality\n";rc=0;
        }
    }catch(const std::exception& e){std::cerr<<"SH01_ERROR: "<<e.what()<<'\n';if(argc>1&&fs::exists(argv[1]))std::ofstream(fs::path(argv[1])/L"Failure.txt")<<e.what()<<'\n';}
    CoUninitialize();return rc;
}
