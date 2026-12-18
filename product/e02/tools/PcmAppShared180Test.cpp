// STEP08 T02 shared-route observer, 180 seconds; public Core Audio APIs only; no game control.
// No loopback, resampling, source selection or protection override.
#define wmain FrozenSyntheticMain
#include "PcmFinal68f180Test.cpp"
#undef wmain
static constexpr unsigned TransitionObservationSeconds = 180;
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
    out<<"boundary,intervals,span_frames,elapsed_ms,effective_rate_hz,rate_error_ppm,drift_ms,phase_pp_ms,min_gap_ms,max_gap_ms,mean_gap_ms,jitter_p99_ms,jitter_max_ms,gaps_over_2T,total_excess_ms,max_excess_ms,unrecovered_at_end\n";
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
            bool valid=true;
            for(size_t i=1;i<data.size();++i){
                if(tick(i)<=tick(i-1)||data[i].h.first_frame!=data[i-1].h.first_frame+data[i-1].h.frame_count||!data[i-1].h.frame_count){valid=false;break;}
                double dt=ms(tick(i)-tick(i-1)),nom=1000.0*data[i-1].h.frame_count/rate;
                double phase=ms(tick(i)-tick(0))-1000.0*(data[i].h.first_frame-data.front().h.first_frame)/rate;
                if(i==1||dt<minGap)minGap=dt;maxGap=std::max(maxGap,dt);sum+=dt;
                lo=std::min(lo,phase);hi=std::max(hi,phase);jitter.push_back(std::abs(dt-nom));
                for(size_t j=pending.size();j>0;--j){auto& x=gaps[pending[j-1]];if(phase<=x.pre){x.recovered=true;x.recovery=ms(tick(i)-x.q);pending.erase(pending.begin()+j-1);}}
                if(dt>2*nom){double over=dt-2*nom;excess+=over;maxExcess=std::max(maxExcess,over);pending.push_back(gaps.size());gaps.push_back({data[i].h.first_frame,tick(i),dt,nom,over,prevPhase,phase,0,false});}
                prevPhase=phase;
            }
            // P2 completion observation may be nonmonotonic despite logical sequence;
            // never invent a clock metric in that case.
            if(!valid||jitter.empty())continue;
            std::sort(jitter.begin(),jitter.end());double elapsed=ms(tick(data.size()-1)-tick(0));
            uint64_t span=data.back().h.first_frame-data.front().h.first_frame;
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
        return UINT32((68ull*rate+24000)/48000);default:return 0;}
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
    unsigned count=0,matched=0;
    for(const wchar_t* p=list.data();*p;p+=wcslen(p)+1){
        ++count;bool exact=_wcsicmp(p,link.p)==0||(!alias.empty()&&_wcsicmp(p,alias.c_str())==0);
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
    uint64_t mappedP1=0,mappedP2=0,mismatchP1=0,mismatchP2=0;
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
            if(!physical||!valid)++routeInvalid;if(chrome||other)++unrelatedSamples;
         }}
        bool route=observedSamples>0&&gameSamples==observedSamples&&!routeInvalid&&!unrelatedSamples&&defaultAfter&&nonzeroObservedFrames>0;
        {std::ofstream f(dir/L"AppContribution.txt");f<<"session_samples_observed="<<observedSamples<<"\ndjmax_active_samples="<<gameSamples
          <<"\nsilent_requester_active_samples="<<requestSamples<<"\ninvalid_route_samples="<<routeInvalid
          <<"\nunrelated_active_samples="<<unrelatedSamples<<"\ndecoded_observed_frames="<<decodedObservedFrames
          <<"\nnonzero_observed_frames="<<nonzeroObservedFrames
          <<"\nrequester_signal=AUDCLNT_BUFFERFLAGS_SILENT\ncontribution="<<(route?"DJMAX_SESSION_AND_NONZERO_PCM_SAMPLED_REVIEW_REQUIRED":"UNPROVEN")
          <<"\napp_initialize_share_mode=NOT_DIRECTLY_OBSERVED\nfinal_mixer_identity=UNPROVEN\n";}
        bool idle=metaValid&&rows.empty()&&p1.records.empty()&&terminalOk&&chromeActive==0&&!meta.requesterActive&&!meta.otherActive&&!meta.gameActive&&!traceLost&&!p1.malformed&&!p1.boundaryMalformed&&!b11&&!b13&&!b31&&receiveError.empty()&&stopError.empty();
        {std::ofstream x(dir/L"Results.txt");x<<"P01="<<(exact?"PASS":idle?"NO_PCM_UNPROVEN":"FAIL_OR_UNPROVEN")<<"\nT02_APP_ROUTE_EVIDENCE="<<(route?"DJMAX_ACTIVE_NONZERO_PCM_PHYSICAL_DEFAULT_SAMPLED":"UNPROVEN")<<"\nP1_records="<<p1.records.size()<<"\nP2_records="<<rows.size()<<"\nP1_frames="<<p1Frames<<"\nP2_frames="<<p2Frames<<"\nmatched_frames="<<matched<<"\nmodified_frames="<<modified<<"\nmissing_frames="<<missing<<"\nextra_frames="<<extra<<"\nmetadata_mismatches="<<metadata<<"\nsequence_errors="<<sequence<<"\nETW_lost="<<traceLost<<"\nmalformed_events="<<p1.malformed<<"\nboundary_malformed="<<p1.boundaryMalformed<<"\nB11="<<b11<<"\nB13="<<b13<<"\nB31="<<b31<<"\nterminal_ok="<<terminalOk<<"\nwindow_complete="<<window<<"\nnormal_source_transition="<<reconnect<<"\nterminal_reason="<<terminal.reason<<"\nP2_span_ms="<<ms(coverage)<<"\nactive_chrome_sessions="<<chromeActive<<"\nactive_requester_sessions="<<meta.requesterActive<<"\nactive_other_sessions="<<meta.otherActive<<"\nactive_djmax_sessions="<<meta.gameActive<<"\nP0=UNAVAILABLE\nresource_counters_valid="<<resourceValid<<'\n';if(!x)throw std::runtime_error("results write");}
        {std::ofstream x(dir/L"Context.txt");x<<"session_id="<<sessionId<<"\nqpc_frequency="<<freq<<"\nrequested_observation_seconds="<<TransitionObservationSeconds<<"\narm_qpc="<<arm<<"\nfirst_p2_qpc="<<first<<"\nlast_p2_qpc="<<last<<"\nlast_p1_qpc="<<t.lastP1<<"\nfirst_p1_qpc="<<t.firstP1<<"\nstop_request_qpc="<<stopAt<<"\nmode_evidence=explicit endpoint shared silent requester; DJMAX session and nonzero PCM sampled; app share mode and final mixer unproven\nP0=UNAVAILABLE\n";
         if(!rows.empty()){auto h=rows.front().h;x<<"sample_rate="<<h.sample_rate_hz<<"\nchannels="<<h.channels<<"\ncontainer_bits="<<h.container_bits<<"\nvalid_bits="<<h.valid_bits<<"\nencoding="<<h.encoding<<"\nblock_align="<<h.block_align<<"\nchannel_mask="<<h.channel_mask<<"\nreference_mapped_68f="<<(68ull*h.sample_rate_hz+24000)/48000<<'\n';std::map<uint32_t,uint64_t> counts;for(auto& v:rows)++counts[v.h.frame_count];for(auto& kv:counts)x<<"actual_frames_"<<kv.first<<"_records="<<kv.second<<'\n';}if(!x)throw std::runtime_error("context write");}
        // Test every real header, not just the first packet in an epoch.
        {std::ofstream f(dir/L"PacketMapping.csv");
         f<<"scope,boundary,rate,frames,flags,records,target,disposition\n";
         using Key=std::array<uint32_t,5>;
         std::map<Key,uint64_t> counts;
         auto count=[&](const sdpcm::Record& h,uint64_t tick,uint32_t boundary){
             const uint32_t scope=tick<start?0:tick<=cutoff?1:2;
             ++counts[{scope,boundary,h.sample_rate_hz,h.frame_count,h.flags}];
             if(scope==1){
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
    return exact&&route&&resourceValid&&t.frames?0:idle?3:1;
}
static std::wstring quote(const std::wstring& s){
    // All arguments here are paths/IDs without embedded quotes or final slash.
    if(s.find(L'"')!=std::wstring::npos||(!s.empty()&&s.back()==L'\\'))throw std::runtime_error("unsupported argument quoting");
    return L"\""+s+L"\"";
}
static bool enterOrEsc(HANDLE input,bool& enter){
    DWORD n=0;if(!GetNumberOfConsoleInputEvents(input,&n)||!n)return false;
    INPUT_RECORD r[32];DWORD got=0;
    if(!ReadConsoleInputW(input,r,std::min<DWORD>(n,32),&got))return false;
    bool esc=false;for(DWORD i=0;i<got;++i)if(r[i].EventType==KEY_EVENT&&r[i].Event.KeyEvent.bKeyDown){auto k=r[i].Event.KeyEvent.wVirtualKeyCode;if(k==VK_ESCAPE)esc=true;if(k==VK_RETURN)enter=true;}
    return esc;
}
static bool stopOrphanTrace(const fs::path& dir,DWORD pid){
    std::wifstream f(dir/L"TraceName.txt");std::wstring name;std::getline(f,name);
    if(name.empty()||name.rfind(L"SoundDeviceLab_"+std::to_wstring(pid)+L"_",0)!=0)return false;
    std::vector<BYTE> b(sizeof(EVENT_TRACE_PROPERTIES)+2048*sizeof(wchar_t));auto p=reinterpret_cast<EVENT_TRACE_PROPERTIES*>(b.data());
    p->Wnode.BufferSize=ULONG(b.size());p->LoggerNameOffset=sizeof(EVENT_TRACE_PROPERTIES);p->LogFileNameOffset=sizeof(EVENT_TRACE_PROPERTIES)+256*sizeof(wchar_t);
    ULONG rc=ControlTraceW(0,name.c_str(),p,EVENT_TRACE_CONTROL_STOP);
    logText(dir/L"Supervisor.log","orphan trace stop rc="+std::to_string(rc));return rc==ERROR_SUCCESS||rc==ERROR_WMI_INSTANCE_NOT_FOUND;
}
struct Attempt {fs::path dir;uint64_t begin=0,end=0;DWORD exit=999,pid=0;bool forced=false,orphan=false;EpochTiming timing;};
static std::vector<BYTE> requestMixKey(IMMDevice* d);
struct NoticeState {
    std::mutex lock;
    std::vector<FormatNotice> notices;
    std::atomic<bool> stop{false},done{false},ready{false},failed{false};
    std::atomic<uint64_t> mixGeneration{0};
};
static void watchFormats(std::shared_ptr<NoticeState> state,fs::path dir,std::wstring adapter){
    HRESULT co=CoInitializeEx(nullptr,COINIT_MULTITHREADED);
    if(FAILED(co)){state->failed.store(true);state->done.store(true);return;}
    try{
        FormatRegistration registration;
        auto target=selectEndpoint(adapter.c_str(),dir);
        hr(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(registration.en.GetAddressOf())),"format watcher enumerator");
        registration.watch.Attach(new FormatWatch(endpointId(target.Get())));
        hr(registration.en->RegisterEndpointNotificationCallback(registration.watch.Get()),"format watch registration");registration.registered=true;
        state->ready.store(true);
        std::vector<BYTE> lastMix;uint64_t nextMixCheck=0;bool mixError=false;
        do{
            auto snap=registration.watch.Get()->snapshot();
            {std::lock_guard<std::mutex> lock(state->lock);state->notices.swap(snap);}
            if(state->stop.load())break;
            // Read-only format polling is outside the real-time render loop.
            if(nowQ()>=nextMixCheck){
                nextMixCheck=nowQ()+uint64_t(freq)/10;
                try{
                    auto key=requestMixKey(target.Get());
                    if(!lastMix.empty()&&key!=lastMix)state->mixGeneration.fetch_add(1);
                    lastMix=std::move(key);
                    if(mixError){logText(dir/L"MixWatch.log","mix query recovered");mixError=false;}
                }catch(const std::exception& e){if(!mixError)logText(dir/L"MixWatch.log",e.what());mixError=true;}
            }
            Sleep(25);
        }while(true);
        hr(registration.en->UnregisterEndpointNotificationCallback(registration.watch.Get()),"unregister format watch");
        registration.registered=false;
        auto snap=registration.watch.Get()->snapshot();
        {std::lock_guard<std::mutex> lock(state->lock);state->notices.swap(snap);}
    }catch(const std::exception& e){state->failed.store(true);try{logText(dir/L"NotificationFailure.txt",e.what());}catch(...){}}
    CoUninitialize();state->done.store(true);
}

// Bounded test-only shared render requester. Silent buffers negotiate the
// public shared period without adding diagnostic tones to app PCM.
struct RequestState {
    std::atomic<bool> stop{false},done{false},failed{false},allow{false},reopen{false},externalRejected{false};
    std::atomic<uint64_t> generation{0},activeGeneration{UINT64_MAX},attemptTick{0};
    std::atomic<UINT32> activeRate{0};
};
// Fresh read-only mix query. Never initialize a query client or set OS format.
static std::vector<BYTE> requestMixKey(IMMDevice* d){
    ComPtr<IAudioClient3> c;
    hr(d->Activate(__uuidof(IAudioClient3),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf())),"adaptive mix activate");
    struct Wave{WAVEFORMATEX* p=nullptr;~Wave(){CoTaskMemFree(p);}} w;
    hr(c->GetMixFormat(&w.p),"adaptive mix query");
    if(!w.p||w.p->cbSize>256)throw std::runtime_error("invalid mix descriptor");
    const auto p=reinterpret_cast<const BYTE*>(w.p);
    return std::vector<BYTE>(p,p+sizeof(WAVEFORMATEX)+w.p->cbSize);
}
static bool requestInvalidated(HRESULT h){return h==AUDCLNT_E_DEVICE_INVALIDATED||h==AUDCLNT_E_RESOURCES_INVALIDATED;}
static void requestSnapshot(IMMDevice* d,std::ostream& o,const char* name){
    ComPtr<IAudioClient3> q;HRESULT h=d->Activate(__uuidof(IAudioClient3),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(q.GetAddressOf()));
    o<<"snapshot="<<name<<"\nqpc="<<qpc()<<'\n';probeHr(o,"snapshot_activate",h);
    if(SUCCEEDED(h)&&q){WAVEFORMATEX* w=nullptr;UINT32 f=0;h=q->GetCurrentSharedModeEnginePeriod(&w,&f);probeHr(o,"snapshot_current",h);if(SUCCEEDED(h)&&w){probeFormat(o,"snapshot",w);o<<"snapshot_frames="<<f<<'\n';}CoTaskMemFree(w);}
    o.flush();
}
static void requestOne(const fs::path& root,IMMDevice* d,const std::shared_ptr<RequestState>& state,uint64_t generation,unsigned phase){
    auto obsolete=[&](){return state->stop.load()||state->generation.load()!=generation;};
    struct ActiveGuard{std::shared_ptr<RequestState> s;~ActiveGuard(){s->activeRate.store(0);s->activeGeneration.store(UINT64_MAX);}} activeGuard{state};
    state->attemptTick.store(nowQ());
    auto dir=root/(L"Request_"+std::to_wstring(phase));fs::create_directories(dir);
    std::ofstream o(dir/L"Request.log"),stats(dir/L"RenderStats.csv");
    if(!o||!stats)throw std::runtime_error("request evidence open");
    o<<"request_pid="<<GetCurrentProcessId()<<"\nphase="<<phase<<"\nrequest_begin_qpc="<<qpc()<<"\ngeneration="<<generation<<"\nsignal=AUDCLNT_BUFFERFLAGS_SILENT\n";o.flush();
    stats<<"qpc,submitted_frames,render_events,event_timeouts,buffer_frames,padding\n";stats.flush();
    // Explicit verified endpoint; no default-route or player manipulation.
    bool routeReady=defaultEvidence(d,dir/L"DefaultBefore.txt");
    if(!routeReady)std::cout<<"SETUP: expected Acer physical default not confirmed; see DefaultBefore.txt. Automatic preparation continues.\n"<<std::flush;
    unsigned routeWait=0;
    while(!routeReady&&!obsolete()){
        Sleep(1000);
        if(!obsolete())routeReady=defaultEvidence(d,dir/(L"DefaultWait_"+std::to_wstring(++routeWait)+L".txt"));
    }
    if(!routeReady||obsolete()){o<<"disposition=EXPECTED_PHYSICAL_DEFAULT_NOT_CONFIRMED_OR_WINDOW_CHANGED\n";if(!obsolete())state->failed.store(true);return;}
    unsigned other=0,req=0,chrome=0,game=0;
    sessionsEvidence(d,dir/L"SessionsBefore.csv",&other,&req,&chrome,&game);
    o<<"chrome_before="<<chrome<<"\nother_before="<<other<<"\nrequester_before="<<req<<"\ndjmax_before="<<game<<'\n';o.flush();
    if(other||req||chrome){o<<"disposition=UNRELATED_OR_DUPLICATE_SESSION_DO_NOT_REQUEST\n";state->failed.store(true);return;}
    o<<"order_evidence="<<(game?"DJMAX_ALREADY_ACTIVE_PUBLIC_SHARED_REQUEST_ONLY":"REQUESTER_BEFORE_DJMAX_TARGET_SELECTION")<<'\n';o.flush();
    requestSnapshot(d,o,"BEFORE_INIT");
    Handle event;event.h=CreateEventW(nullptr,FALSE,FALSE,nullptr);if(!event.h)win(GetLastError(),"request event");
    ComPtr<IAudioClient3> c;HRESULT h=d->Activate(__uuidof(IAudioClient3),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(c.GetAddressOf()));probeHr(o,"activate",h);o.flush();if(h==E_ACCESSDENIED)state->externalRejected.store(true);hr(h,"request client3");
    struct Wave{WAVEFORMATEX* p=nullptr;~Wave(){CoTaskMemFree(p);}} w;
    h=c->GetMixFormat(&w.p);probeHr(o,"mix",h);o.flush();hr(h,"request mix");
    if(!w.p)throw std::runtime_error("null mix format");
    probeFormat(o,"mix",w.p);probePeriods(c.Get(),w.p,"mix",o);
    bool float32=w.p->wFormatTag==WAVE_FORMAT_IEEE_FLOAT;
    const GUID ieeeFloat={0x00000003,0x0000,0x0010,{0x80,0x00,0x00,0xaa,0x00,0x38,0x9b,0x71}};
    if(w.p->wFormatTag==WAVE_FORMAT_EXTENSIBLE&&w.p->cbSize>=22)float32=IsEqualGUID(reinterpret_cast<WAVEFORMATEXTENSIBLE*>(w.p)->SubFormat,ieeeFloat)!=0;
    const UINT32 rate=w.p->nSamplesPerSec,target=mapped68(rate);
    o<<"requested_rate="<<rate<<"\nrequested_frames="<<target<<'\n';o.flush();
    if(!target||w.p->nChannels!=2||w.p->wBitsPerSample!=32||w.p->nBlockAlign!=8||!float32||w.p->cbSize>256){
        o<<"disposition=UNSUPPORTED_ACTUAL_MIX_NO_REQUEST\n";o.flush();state->failed.store(true);return;
    }
    UINT32 def=0,fund=0,min=0,max=0;
    h=c->GetSharedModeEnginePeriod(w.p,&def,&fund,&min,&max);probeHr(o,"capability",h);o.flush();
    if(FAILED(h)||std::string(legal68(target,fund,min,max))!="LEGAL"){o<<"disposition=TARGET_NOT_PROVEN_LEGAL\n";state->failed.store(true);return;}
    if(obsolete()){o<<"disposition=WINDOW_CLOSED_BEFORE_INIT\n";return;}
    o<<"initialize_begin_qpc="<<qpc()<<'\n';o.flush();
    h=c->InitializeSharedAudioStream(AUDCLNT_STREAMFLAGS_EVENTCALLBACK,target,w.p,nullptr);
    o<<"initialize_end_qpc="<<qpc()<<'\n';probeHr(o,"initialize_shared_68",h);o.flush();if(h==E_ACCESSDENIED)state->externalRejected.store(true);
    if(FAILED(h)){state->failed.store(true);if(requestInvalidated(h))state->reopen.store(true);o<<"disposition=PUBLIC_SHARED_INITIALIZE_FAILED_NO_FORCE\n";o.flush();requestSnapshot(d,o,"INIT_FAILED");return;}
    h=c->SetEventHandle(event.h);probeHr(o,"set_event",h);o.flush();hr(h,"request SetEventHandle");
    UINT32 buffer=0;h=c->GetBufferSize(&buffer);probeHr(o,"get_buffer_size",h);o<<"buffer_frames="<<buffer<<'\n';o.flush();hr(h,"request buffer size");
    if(!buffer)throw std::runtime_error("empty render buffer");
    ComPtr<IAudioRenderClient> render;h=c->GetService(__uuidof(IAudioRenderClient),reinterpret_cast<void**>(render.GetAddressOf()));probeHr(o,"get_render_service",h);o.flush();hr(h,"request render service");
    uint64_t submitted=0,events=0,timeouts=0;UINT32 padding=0;
    auto fill=[&](UINT32 n){
        if(!n)return;BYTE* data=nullptr;HRESULT x=render->GetBuffer(n,&data);
        if(FAILED(x)){if(requestInvalidated(x))state->reopen.store(true);probeHr(o,"render_get_buffer",x);o.flush();hr(x,"request GetBuffer");}
        // The public WASAPI silent flag specifies silence regardless of buffer contents.
        x=render->ReleaseBuffer(n,AUDCLNT_BUFFERFLAGS_SILENT);
        if(FAILED(x)){if(requestInvalidated(x))state->reopen.store(true);probeHr(o,"render_release_buffer",x);o.flush();hr(x,"request ReleaseBuffer");}submitted+=n;
    };
    o<<"preroll_begin_qpc="<<qpc()<<"\npreroll_frames="<<buffer<<'\n';o.flush();
    fill(buffer);
    o<<"preroll_release_success_qpc="<<qpc()<<'\n';o.flush();
    bool started=false;struct StopGuard{IAudioClient3* c;bool& started;std::ostream& o;~StopGuard(){if(started){o<<"stop_begin_qpc="<<qpc()<<'\n';auto h=c->Stop();probeHr(o,"stop",h);o<<"stop_end_qpc="<<qpc()<<'\n';o.flush();}}} guard{c.Get(),started,o};
    if(obsolete()){o<<"disposition=WINDOW_CLOSED_BEFORE_START\n";return;}
    o<<"start_begin_qpc="<<qpc()<<'\n';o.flush();h=c->Start();o<<"start_end_qpc="<<qpc()<<'\n';probeHr(o,"start",h);o.flush();if(h==E_ACCESSDENIED)state->externalRejected.store(true);if(requestInvalidated(h))state->reopen.store(true);hr(h,"request Start");started=true;
    state->activeGeneration.store(generation);state->activeRate.store(rate);
    uint64_t last=nowQ();DWORD task=0;
    struct Mmc{HANDLE h=nullptr;~Mmc(){if(h)AvRevertMmThreadCharacteristics(h);}} mm;
    mm.h=AvSetMmThreadCharacteristicsW(L"Pro Audio",&task);
    BOOL mmPriority=mm.h?AvSetMmThreadPriority(mm.h,AVRT_PRIORITY_NORMAL):FALSE;
    o<<"render_mmcss="<<(mm.h!=nullptr)<<"\nrender_normal_priority="<<mmPriority<<'\n';o.flush();
    while(!obsolete()){
        DWORD wait=WaitForSingleObject(event.h,100);
        if(wait==WAIT_TIMEOUT)++timeouts;else if(wait==WAIT_OBJECT_0)++events;else win(GetLastError(),"request event wait");
        if(obsolete())break;
        h=c->GetCurrentPadding(&padding);if(FAILED(h)){if(requestInvalidated(h))state->reopen.store(true);probeHr(o,"padding",h);o.flush();hr(h,"request padding");}
        if(padding>buffer)throw std::runtime_error("padding exceeds buffer");
        fill(buffer-padding);
        auto now=nowQ();if(now-last>=uint64_t(freq)){stats<<now<<','<<submitted<<','<<events<<','<<timeouts<<','<<buffer<<','<<padding<<'\n';stats.flush();last=now;}
    }
    state->activeRate.store(0);state->activeGeneration.store(UINT64_MAX);
    stats<<qpc()<<','<<submitted<<','<<events<<','<<timeouts<<','<<buffer<<','<<padding<<'\n';stats.flush();
    o<<"stop_begin_qpc="<<qpc()<<'\n';o.flush();h=c->Stop();o<<"stop_end_qpc="<<qpc()<<'\n';probeHr(o,"stop",h);o.flush();started=false;if(FAILED(h))state->failed.store(true);
    render.Reset();c.Reset();o<<"released_qpc="<<qpc()<<"\nsubmitted_frames="<<submitted<<"\nrender_events="<<events<<"\nevent_timeouts="<<timeouts<<'\n';o.flush();
    requestSnapshot(d,o,"AFTER_RELEASE_IMMEDIATE");
    o<<"end_generation="<<state->generation.load()<<"\n";o.flush();
}
static void requestSequence(std::shared_ptr<RequestState> state,fs::path root,std::wstring adapter,uint64_t){
    HRESULT co=CoInitializeEx(nullptr,COINIT_MULTITHREADED);
    if(FAILED(co)){state->failed.store(true);state->done.store(true);return;}
    try{
        while(!state->stop.load()&&!state->allow.load())Sleep(20);
        if(!state->stop.load()){
            auto dir=root/L"AdaptiveEndpoint";fs::create_directories(dir);
            auto d=selectEndpoint(adapter.c_str(),dir);
            std::vector<BYTE> lastKey;uint64_t lastGeneration=UINT64_MAX;
            unsigned phase=0;bool retried=false;
            while(!state->stop.load()){
                uint64_t generation=state->generation.load();
                std::vector<BYTE> key;
                try{key=requestMixKey(d.Get());}
                catch(const std::exception& e){state->failed.store(true);logText(root/L"RequestErrors.log",e.what());Sleep(100);continue;}
                bool changed=key!=lastKey||generation!=lastGeneration;
                if(changed){lastKey=key;lastGeneration=generation;retried=false;}
                bool retry=state->reopen.exchange(false)&&!retried;
                if(!changed&&!retry){Sleep(100);continue;}
                if(retry)retried=true;
                ++phase;
                try{requestOne(root,d.Get(),state,generation,phase);}
                catch(const std::exception& e){state->failed.store(true);logText(root/L"RequestErrors.log",std::string("phase=")+std::to_string(phase)+" "+e.what());}
            }
        }
    }catch(const std::exception& e){state->failed.store(true);try{logText(root/L"RequestErrors.log",e.what());}catch(...){}}
    CoUninitialize();state->done.store(true);
}

static const GUID SourceDiagProvider={0x418598c2,0x65d4,0x4bc2,{0xab,0x07,0x74,0x45,0x9f,0x12,0x87,0x69}};
struct SourceRows {
    std::vector<std::array<uint32_t,44>> rows;
    uint64_t malformed=0;
};
static SourceRows* sourceReading=nullptr;
static VOID WINAPI onSourceDiag(PEVENT_RECORD e){
    if(!sourceReading||!IsEqualGUID(e->EventHeader.ProviderId,SourceDiagProvider)||e->EventHeader.EventDescriptor.Id!=1)return;
    try{
        std::array<uint32_t,44> row{};
        if(e->UserDataLength!=sizeof(row)){++sourceReading->malformed;return;}
        std::memcpy(row.data(),e->UserData,sizeof(row));
        if(row[0]!=1||row[1]<1||row[1]>13){++sourceReading->malformed;return;}
        sourceReading->rows.push_back(row);
    }catch(...){++sourceReading->malformed;}
}
static uint64_t diag64(const std::array<uint32_t,44>& a,size_t i){return uint64_t(a[i])|(uint64_t(a[i+1])<<32);}
static bool exportSourceDiag(const fs::path& root,uint64_t lost,uint64_t start,uint64_t cutoff){
    SourceRows data;
    auto path=(root/L"SourceLifecycle.etl").wstring();
    EVENT_TRACE_LOGFILEW log{};log.LogFileName=path.data();log.ProcessTraceMode=PROCESS_TRACE_MODE_EVENT_RECORD;log.EventRecordCallback=onSourceDiag;
    auto h=OpenTraceW(&log);if(h==INVALID_PROCESSTRACE_HANDLE)win(GetLastError(),"OpenTrace SourceLifecycle");
    sourceReading=&data;ULONG rc=ProcessTrace(&h,1,nullptr,nullptr);sourceReading=nullptr;CloseTrace(h);win(rc,"ProcessTrace SourceLifecycle");
    std::sort(data.rows.begin(),data.rows.end(),[](const auto& a,const auto& b){return diag64(a,2)<diag64(b,2);});
    std::ofstream o(root/L"SourceLifecycle.csv");
    o<<"version,kind,sequence,qpc,source_id,run_generation,consumer_session,running_count,device_online,device_count,consumer_state,selected,source_running,protected,format_valid,submission_fault,rate,channels,container_bits,valid_bits,encoding,block_align,channel_mask,packet_count,packet_bytes,packet,bytes,flags,detail,ntstatus,pin_type,codec_pin_type,offload,mode_guid,completed_packets,within_observation\n";
    uint64_t gaps=0,prev=0,inside=0,arms=0,prepArms=0,rejects=0,packets=0,initialUnsubmitted=0;std::set<uint64_t> ids;
    for(auto& a:data.rows){
        auto seq=diag64(a,2),q=diag64(a,4),id=diag64(a,6);
        if(prev&&seq!=prev+1)++gaps;prev=seq;
        bool in=q>=start&&q<=cutoff;
        if(q<start&&a[1]==7)++prepArms;
        if(a[1]==13)++initialUnsubmitted;
        if(in){++inside;if(id)ids.insert(id);if(a[1]==7)++arms;if(a[1]==8||a[1]==9)++rejects;if(a[1]==6)++packets;}
        o<<a[0]<<','<<a[1]<<','<<seq<<','<<q<<','<<id<<','<<diag64(a,8)<<','<<diag64(a,10);
        for(size_t i=12;i<=37;++i)o<<','<<a[i];
        GUID g{};std::memcpy(&g,&a[38],16);o<<',';probeGuid(o,g);o<<','<<diag64(a,42)<<','<<in<<'\n';
    }
    o.flush();if(!o)throw std::runtime_error("source lifecycle CSV");
    bool complete=!lost&&!data.malformed&&!gaps&&inside&&(arms||prepArms)&&packets&&!ids.empty();
    std::ofstream f(root/L"SourceLifecycleStatus.txt");
    f<<"ETW_lost="<<lost<<"\nmalformed="<<data.malformed<<"\nsequence_discontinuities="<<gaps<<"\nrows="<<data.rows.size()<<"\nwithin_observation="<<inside<<"\nsource_ids="<<ids.size()<<"\npreparation_arm_events="<<prepArms<<"\narm_events="<<arms<<"\nexplicit_multisource_rejects="<<rejects<<"\npacket_samples="<<packets<<"\ninitial_unsubmitted_intervals="<<initialUnsubmitted<<"\ninitial_slot0_pcm_identity=REQUIRES_REVIEW\nmetadata_collection="<<(complete?"AVAILABLE_REVIEW_REQUIRED":"INCOMPLETE")<<"\nfinal_mixer_identity=REQUIRES_INDEPENDENT_EVIDENCE\n";f.flush();
    return complete&&bool(f);
}


struct LiveSourceState {
    std::mutex lock;
    uint64_t seq=0,lastTick=0,zeroSession=0,zeroTick=0,acceptedSession=0,acceptedId=0,acceptedTick=0;
    uint32_t running=UINT32_MAX,acceptedRate=0;
    bool discontinuity=false;
    // Only actual source lifecycle snapshots can clear a proven fault.
    std::set<uint64_t> faultedRunning;
    std::map<uint64_t,std::array<uint32_t,44>> pending;
    std::atomic<bool> done{false},opened{false};
};
static VOID WINAPI onLiveSource(PEVENT_RECORD e){
    auto st=static_cast<LiveSourceState*>(e->UserContext);
    if(!st||!IsEqualGUID(e->EventHeader.ProviderId,SourceDiagProvider)||e->EventHeader.EventDescriptor.Id!=1)return;
    std::lock_guard<std::mutex> l(st->lock);
    std::array<uint32_t,44> a{};
    if(e->UserDataLength!=sizeof(a)){st->discontinuity=true;return;}
    std::memcpy(a.data(),e->UserData,sizeof(a));
    if(a[0]!=1||a[1]<1||a[1]>13){st->discontinuity=true;return;}
    const auto seq=diag64(a,2);
    if(!seq){st->discontinuity=true;return;}
    if(!st->seq)st->seq=seq-1;
    if(seq<=st->seq||!st->pending.emplace(seq,a).second||st->pending.size()>4096){st->discontinuity=true;return;}
    for(;;){
        auto it=st->pending.find(st->seq+1);if(it==st->pending.end())break;
        auto v=it->second;st->pending.erase(it);++st->seq;
        auto tick=diag64(v,4),session=diag64(v,10);st->running=v[12];st->lastTick=tick;
        const auto id=diag64(v,6);
        // ARM rows have no source id; do not clear a source fault on re-ARM.
        // STOP/destroy or a real source state change may remove the blocker.
        if(id){
            if(v[1]!=11&&v[17]&&v[20])st->faultedRunning.insert(id);
            else st->faultedRunning.erase(id);
        }
        if(v[1]==7&&v[12]==0&&v[13]&&v[14]==1&&v[33]==0&&v[34]==0){st->zeroSession=session;st->zeroTick=tick;}
        if(v[1]==12&&v[12]==1&&v[16]&&v[17]&&!v[18]&&v[19]&&!v[20]&&mapped68(v[21])&&v[26]&&v[31]==mapped68(v[21])*v[26]&&v[34]==0){
            st->acceptedSession=session;st->acceptedId=diag64(v,6);st->acceptedTick=tick;st->acceptedRate=v[21];
        }
    }
}
class LiveSourceTrace {
    std::vector<BYTE> store_;
    EVENT_TRACE_PROPERTIES* p_=nullptr;TRACEHANDLE h_=0;
    std::wstring name_,file_;std::thread thread_;
public:
    std::shared_ptr<LiveSourceState> state=std::make_shared<LiveSourceState>();
    uint64_t lost=0;
    LiveSourceTrace(const fs::path& path):store_(sizeof(EVENT_TRACE_PROPERTIES)+2048*sizeof(wchar_t)),name_(L"SoundDeviceLab_SourceLive_"+std::to_wstring(GetCurrentProcessId())+L"_"+std::to_wstring(qpc())),file_(path.wstring()){
        p_=reinterpret_cast<EVENT_TRACE_PROPERTIES*>(store_.data());
        if(name_.size()>=256||file_.size()>=1792)throw std::runtime_error("source trace path too long");
        p_->Wnode.BufferSize=ULONG(store_.size());p_->Wnode.Flags=WNODE_FLAG_TRACED_GUID;p_->Wnode.ClientContext=1;
        p_->BufferSize=256;p_->MinimumBuffers=32;p_->MaximumBuffers=128;p_->FlushTimer=1;
        p_->LogFileMode=EVENT_TRACE_FILE_MODE_SEQUENTIAL|EVENT_TRACE_REAL_TIME_MODE;
        p_->LoggerNameOffset=sizeof(EVENT_TRACE_PROPERTIES);p_->LogFileNameOffset=sizeof(EVENT_TRACE_PROPERTIES)+256*sizeof(wchar_t);
        memcpy(store_.data()+p_->LogFileNameOffset,file_.c_str(),(file_.size()+1)*sizeof(wchar_t));
        win(StartTraceW(&h_,name_.c_str(),p_),"StartTrace SourceLive");
        try{
            auto shared=state;auto logger=name_;
            thread_=std::thread([shared,logger]{
                EVENT_TRACE_LOGFILEW log{};log.LoggerName=const_cast<wchar_t*>(logger.c_str());
                log.ProcessTraceMode=PROCESS_TRACE_MODE_REAL_TIME|PROCESS_TRACE_MODE_EVENT_RECORD;
                log.EventRecordCallback=onLiveSource;log.Context=shared.get();
                auto t=OpenTraceW(&log);
                if(t==INVALID_PROCESSTRACE_HANDLE){std::lock_guard<std::mutex> l(shared->lock);shared->discontinuity=true;shared->done.store(true);return;}
                shared->opened.store(true);
                ULONG rc=ProcessTrace(&t,1,nullptr,nullptr);
                CloseTrace(t);
                if(rc!=ERROR_SUCCESS&&rc!=ERROR_CANCELLED){std::lock_guard<std::mutex> l(shared->lock);shared->discontinuity=true;}
                shared->done.store(true);
            });
            for(int i=0;i<100&&!state->opened.load()&&!state->done.load();++i)Sleep(20);
            if(!state->opened.load())throw std::runtime_error("source realtime consumer not ready");
            win(EnableTraceEx2(h_,&SourceDiagProvider,EVENT_CONTROL_CODE_ENABLE_PROVIDER,TRACE_LEVEL_VERBOSE,0,0,0,nullptr),"EnableTrace SourceLive");
        }catch(...){stop();throw;}
    }
    bool queryHealthy(ULONG& status,uint64_t& loss){
        // Query the existing ETW controller's real loss counters. Do not reuse
        // the live session's start/stop properties or impose a silence timeout.
        struct Query { EVENT_TRACE_PROPERTIES props; wchar_t logger[256]; wchar_t file[1792]; } q{};
        q.props.Wnode.BufferSize=sizeof(q);q.props.LoggerNameOffset=offsetof(Query,logger);q.props.LogFileNameOffset=offsetof(Query,file);
        status=h_?ControlTraceW(h_,name_.c_str(),&q.props,EVENT_TRACE_CONTROL_QUERY):ERROR_INVALID_HANDLE;
        loss=uint64_t(q.props.EventsLost)+q.props.LogBuffersLost+q.props.RealTimeBuffersLost;
        if(loss){std::lock_guard<std::mutex> l(state->lock);state->discontinuity=true;}
        return status==ERROR_SUCCESS&&!loss&&state->opened.load()&&!state->done.load();
    }
    void stop(){
        if(h_){ULONG r=ControlTraceW(h_,name_.c_str(),p_,EVENT_TRACE_CONTROL_STOP);h_=0;
            lost=uint64_t(p_->EventsLost)+p_->LogBuffersLost+p_->RealTimeBuffersLost+(r!=ERROR_SUCCESS);}
        if(thread_.joinable()){
            for(int i=0;i<100&&!state->done.load();++i)Sleep(20);
            if(state->done.load())thread_.join();else{thread_.detach();++lost;}
        }
    }
    ~LiveSourceTrace(){stop();}
};
static int supervisor(const fs::path& root,const wchar_t* adapter,int mockKind){
    bool mock=mockKind!=0;
    if(fs::exists(root)||!fs::create_directories(root))throw std::runtime_error("new output directory required");
    std::ofstream events(root/L"SupervisorEvents.csv");events<<"qpc,event,attempt,detail\n";events.flush();
    std::ofstream supervisorResources(root/L"SupervisorResources.csv");supervisorResources<<"qpc,process_cpu_100ns,system_idle_100ns,system_kernel_100ns,system_user_100ns,working_set_bytes,private_bytes,peak_working_set_bytes\n";
    auto event=[&](const char* name,size_t n,const std::string& detail){events<<qpc()<<','<<name<<','<<n<<','<<detail<<'\n';events.flush();};
    std::unique_ptr<LiveSourceTrace> sourceTrace;
    if(!mock){try{sourceTrace=std::make_unique<LiveSourceTrace>(root/L"SourceLifecycle.etl");}catch(const std::exception& e){logText(root/L"SourceLifecycleError.txt",e.what());}}
    const uint64_t prepStart=nowQ();uint64_t start=prepStart,deadline=mock?start+uint64_t(freq)*3:UINT64_MAX;
    bool measuring=mock,prompted=false,prepared=false;const uint64_t initialEvidenceNotice=prepStart+uint64_t(freq)*8;
    auto writeStart=[&](){std::ofstream f(root/L"ObservationStart.txt");f<<"start_qpc="<<start<<"\nqpc_frequency="<<freq<<"\nplanned_deadline_qpc="<<deadline<<"\npreparation_begin_qpc="<<prepStart<<'\n';};
    if(mock)writeStart();
    uint64_t cutoff=deadline,stopSignal=0;bool stopped=false,early=false,blocked=false;
    requestPid=GetCurrentProcessId();
    auto reqState=std::make_shared<RequestState>();std::thread requester;
    if(!mock)requester=std::thread(requestSequence,reqState,root,std::wstring(adapter),start);
    struct RequestGuard{std::shared_ptr<RequestState> state;std::thread& t;~RequestGuard(){state->stop.store(true);if(t.joinable())t.detach();}} requestGuard{reqState,requester};
    bool readinessSeen=false;uint64_t zeroProofTick=0,readyTick=0;
    unsigned previousArmHold=0;bool traceQueryOK=false;uint64_t evidenceAfter=0;
    std::vector<Attempt> attempts;std::vector<FormatNotice> notices;
    auto noticeState=std::make_shared<NoticeState>();std::thread watcher;
    if(!mock)watcher=std::thread(watchFormats,noticeState,root,std::wstring(adapter));
    struct WatchGuard{std::shared_ptr<NoticeState> state;std::thread& t;~WatchGuard(){state->stop.store(true);if(t.joinable())t.detach();}} guard{noticeState,watcher};
    wchar_t exe[32768];DWORD len=GetModuleFileNameW(nullptr,exe,DWORD(std::size(exe)));if(!len||len>=std::size(exe))throw std::runtime_error("module path");
    Handle con;HANDLE input=GetStdHandle(STD_INPUT_HANDLE);DWORD mode=0;bool keyboard=GetConsoleMode(input,&mode)!=0;
    if(!keyboard&&!mock){con.h=CreateFileW(L"CONIN$",GENERIC_READ|GENERIC_WRITE,FILE_SHARE_READ|FILE_SHARE_WRITE,nullptr,OPEN_EXISTING,0,nullptr);if(con.h==INVALID_HANDLE_VALUE)con.h=nullptr;if(con.h){input=con.h;keyboard=GetConsoleMode(input,&mode)!=0;}}
    if(!keyboard&&!mock)event("ESC_UNAVAILABLE",0,"no console input");
    if(mock)std::cout<<"Mock observation started.\n"<<std::flush;else std::cout<<"Driver loaded. Automatic shared-period preparation; no game control or security change.\n"<<std::flush;
    uint64_t displayAt=0,retryAt=start,total=0,failures=0;unsigned consecutive=0;bool noticeFailureLogged=false;
    std::string recentGap="UNKNOWN";uint64_t prevLast=0;bool gapRecorded=false;
    Handle process,mapping;View view;DWORD pid=0;size_t noticeCount=0;uint64_t seenMixGeneration=0,enterReadyTick=0,enterGeneration=0;UINT32 enterRate=0;
    std::ofstream notify(root/L"FormatNotifications.csv");notify<<"qpc,ms_from_start\n";notify.flush();
    auto release=[&](){if(view.p){UnmapViewOfFile(view.p);view.p=nullptr;}if(process.h){CloseHandle(process.h);process.h=nullptr;}if(mapping.h){CloseHandle(mapping.h);mapping.h=nullptr;}pid=0;};
    auto collectNotices=[&](uint64_t now){
        std::vector<FormatNotice> snap;
        {std::unique_lock<std::mutex> lock(noticeState->lock,std::try_to_lock);if(lock.owns_lock())snap=noticeState->notices;}
        bool changed=false;
        while(noticeCount<snap.size()){auto tick=snap[noticeCount++].tick;notify<<tick<<','<<ms(LONGLONG(tick)-LONGLONG(start))<<'\n';notify.flush();notices.push_back({tick});retryAt=now;changed=true;}
        const uint64_t mixGeneration=noticeState->mixGeneration.load();
        if(mixGeneration!=seenMixGeneration){seenMixGeneration=mixGeneration;changed=true;event("ACTUAL_MIX_DESCRIPTOR_CHANGED",attempts.size(),std::to_string(mixGeneration));}
        if(changed){evidenceAfter=now;reqState->generation.fetch_add(1);if(prompted)reqState->allow.store(true);}
    };
    for(;;){
        auto now=nowQ();collectNotices(now);
        if(noticeState->failed.load()&&!noticeFailureLogged){event("FORMAT_WATCH_UNAVAILABLE",0,"see log");noticeFailureLogged=true;}
        bool enter=false;bool esc=keyboard&&!mock&&enterOrEsc(input,enter);
        if(!mock&&!stopped&&reqState->externalRejected.load()){event("EXTERNAL_ACCESS_DENIED",attempts.size(),"see request HRESULT; stop without bypass");esc=true;}
        // Readiness is specific to the latest actual format and generation.
        // An old 62f success never qualifies a subsequent 68f/other-rate stream.
        bool currentReady=false;
        // Observe the proven driver blocker independently of worker existence.
        // Keep the global deadline and source trace alive while no ARM is useful.
        unsigned armHold=0;
        if(!mock&&sourceTrace&&now>=displayAt){
            ULONG status=0;uint64_t loss=0;const bool healthy=sourceTrace->queryHealthy(status,loss);
            if(healthy!=traceQueryOK||!healthy)event(healthy?"SOURCE_TRACE_QUERY_OK":"SOURCE_TRACE_QUERY_UNCERTAIN",attempts.size(),"status="+std::to_string(status)+" loss="+std::to_string(loss));
            traceQueryOK=healthy;
        }
        if(!mock&&sourceTrace&&traceQueryOK){
            auto& st=*sourceTrace->state;std::lock_guard<std::mutex> l(st.lock);
            if(st.opened.load()&&!st.done.load()&&st.seq&&!st.discontinuity&&st.pending.empty()&&st.lastTick>=evidenceAfter){
                if(st.running>1&&st.running!=UINT32_MAX)armHold=1;
                else if(st.running==1&&!st.faultedRunning.empty())armHold=2;
            }
        }
        if(armHold!=previousArmHold){
            event(armHold==1?"ARM_HOLD_MULTIPLE_RUN":armHold==2?"ARM_HOLD_SOURCE_FAULT":"ARM_HOLD_RELEASE_OR_EVIDENCE_UNKNOWN",attempts.size(),"live source state; observation continues");
            previousArmHold=armHold;
        }
        if(!mock&&!stopped&&sourceTrace&&view.p&&!reqState->done.load()){
            auto& st=*sourceTrace->state;uint64_t zero=0,accepted=0,id=0;bool permit=false;
            const uint64_t session=uint64_t(get64(view.p->session));
            const UINT32 rate=reqState->activeRate.load(),target=mapped68(rate);
            const uint64_t generation=reqState->generation.load(),attempt=reqState->attemptTick.load();
            {std::lock_guard<std::mutex> l(st.lock);
                if(traceQueryOK&&st.opened.load()&&!st.done.load()&&!st.discontinuity&&st.pending.empty()&&st.lastTick>=evidenceAfter&&session){
                    const bool zeroArmed=get32(view.p->stage)==Waiting&&st.running==0&&st.zeroSession==session&&st.zeroTick;
                    const bool alreadySingle=get32(view.p->stage)==Capturing&&st.running==1&&st.faultedRunning.empty()&&st.acceptedSession==session;
                    // Request the ordinary shared period; never force release of an existing app stream.
                    permit=!reqState->allow.load()&&(zeroArmed||alreadySingle);
                    zero=st.zeroTick;
                    const uint64_t engine=uint64_t(get64(view.p->engine68Tick)),last=uint64_t(get64(view.p->last)),checked=nowQ();
                    currentReady=target&&reqState->activeGeneration.load()==generation&&st.faultedRunning.empty()&&st.running==1&&st.acceptedSession==session&&st.acceptedRate==rate&&
                         st.acceptedTick>=attempt&&st.acceptedId&&engine>=attempt&&checked>=engine&&checked-engine<=uint64_t(freq)*3&&
                         get32(view.p->engineRate)==LONG(rate)&&get32(view.p->engineFrames)==LONG(target)&&
                         last>=attempt&&checked>=last&&checked-last<=uint64_t(freq)&&get32(view.p->rate)==LONG(rate)&&get32(view.p->packet)==LONG(target)&&get64(view.p->frames)>0;
                    accepted=st.acceptedTick;id=st.acceptedId;
                }
            }
            if(permit){if(zero)zeroProofTick=zero;event("PUBLIC_SHARED_REQUEST_ALLOWED",attempts.size(),std::to_string(zero));reqState->allow.store(true);}
            if(currentReady&&!readinessSeen){readyTick=nowQ();event("MAPPED_PERIOD_EVIDENCE_READY",attempts.size(),"rate="+std::to_string(rate)+" frames="+std::to_string(target)+" generation="+std::to_string(generation)+" source="+std::to_string(id)+" accepted_qpc="+std::to_string(accepted));}
        }
        if(readinessSeen&&!currentReady){event("MAPPED_PERIOD_EVIDENCE_INVALIDATED",attempts.size(),"format/lifecycle/current evidence changed");readyTick=0;}
        readinessSeen=currentReady;
        // Initial status deadline only opens the normal setup prompt; it does
        // not cancel, time-limit, or freeze automatic preparation.
        if(!mock&&!prompted&&!stopped&&(readinessSeen||armHold||now>=initialEvidenceNotice||!sourceTrace||reqState->done.load()||!keyboard)){
            prompted=true;
            event(readinessSeen?"INITIAL_MAPPED_PERIOD_EVIDENCE_READY":"INITIAL_PREPARATION_UNPROVEN",attempts.size(),"automatic preparation continues");
            std::cout<<(readinessSeen?"Initial mapped-period evidence available.\n":"Initial mapped-period evidence not yet confirmed; automatic preparation continues.\n")
                <<"Keep Acer X34 P as Windows default. Select Sound Device in DJMAX and set the desired format at your own pace. Press ENTER only when setup is complete.\n"<<std::flush;
            enter=false;
            if(!keyboard)esc=true;
        }
        if(!mock&&!stopped&&!measuring&&prompted&&enter&&!esc){
            start=nowQ();now=start;deadline=start+uint64_t(freq)*TransitionObservationSeconds;cutoff=deadline;measuring=true;
            prepared=currentReady;enterReadyTick=prepared?readyTick:0;enterGeneration=reqState->generation.load();enterRate=reqState->activeRate.load();event(prepared?"ENTER_MAPPED_PERIOD_EVIDENCE_READY":"ENTER_MAPPED_PERIOD_EVIDENCE_UNPROVEN",attempts.size(),"generation="+std::to_string(reqState->generation.load())+" rate="+std::to_string(reqState->activeRate.load()));
            if(view.p)set32(view.p->preparation,0);
            writeStart();event("OPERATOR_ENTER_OBSERVATION_START",attempts.size(),std::to_string(TransitionObservationSeconds)+"s");
            std::cout<<"Observation started: "<<TransitionObservationSeconds<<"s. No additional operator action. ESC to stop.\n"<<std::flush;
        }
        if(!mock&&!stopped&&!measuring&&esc){start=now;deadline=now;cutoff=now;writeStart();event("PREPARATION_CANCELLED",attempts.size(),"no qualification observation");}
        if(mockKind==1&&now-start>=uint64_t(freq)*2){esc=true;}
        if(!stopped&&(esc||now>=deadline)){
            early=esc&&(!measuring||now<deadline);cutoff=early?now:deadline;stopped=true;stopSignal=now;event(early?"ESC_STOP":"DEADLINE",attempts.size(),"observation closed");
            reqState->stop.store(true);if(view.p)set32(view.p->stop,1);
            {std::ofstream f(root/L"ObservationStop.txt");f<<"reason="<<(early?"ESC":"DEADLINE")<<"\ncutoff_qpc="<<cutoff<<"\nstop_signal_qpc="<<stopSignal<<'\n';f.flush();}
        }
        if(process.h){
            DWORD w=WaitForSingleObject(process.h,0);
            if(w==WAIT_OBJECT_0){
                auto& a=attempts.back();GetExitCodeProcess(process.h,&a.exit);a.end=now;total+=uint64_t(get64(view.p->frames));
                event("WORKER_EXIT",attempts.size(),std::to_string(a.exit));
                if(a.exit!=0){++failures;++consecutive;}else consecutive=0;
                if(get64(view.p->last))prevLast=uint64_t(get64(view.p->last));
                if(!mock&&(a.forced||!fs::exists(a.dir/L"CaptureMeta.bin"))){a.orphan=true;blocked=true;event("CLEANUP_UNCONFIRMED",attempts.size(),"hold new ARM until exact orphan trace cleanup after observation");}
                release();retryAt=now+uint64_t(freq)*std::min(1000u,100u*(1u<<std::min(consecutive,3u)))/1000;
            }else if(w!=WAIT_TIMEOUT){if(!blocked)event("WORKER_WAIT_FAILED",attempts.size(),"no duplicate ARM");blocked=true;set32(view.p->stop,1);if(stopped&&now-stopSignal>uint64_t(freq)*15)break;}
            else{
                auto hb=uint64_t(get64(view.p->heartbeat));bool stale=now>hb&&now-hb>uint64_t(freq)*10;
                bool grace=stopped&&now-stopSignal>uint64_t(freq)*10;
                if((stale||grace)&&!attempts.back().forced){
                    attempts.back().forced=true;event("WORKER_WATCHDOG",attempts.size(),"partial evidence; force isolated worker exit");set32(view.p->stop,1);
                    if(!TerminateProcess(process.h,91)){blocked=true;event("TERMINATION_FAILED",attempts.size(),"no duplicate ARM");}
                }
                if(stopped&&now-stopSignal>uint64_t(freq)*15){blocked=true;event("WORKER_NOT_RELEASED",attempts.size(),"capture cleanup unconfirmed");break;}
            }
        }
        if(stopped&&!process.h)break;
        if(!stopped&&!process.h&&!blocked&&now>=retryAt&&(!armHold||attempts.empty())){
            Attempt a;a.dir=root/(L"epoch_"+std::to_wstring(attempts.size()+1));a.begin=now;fs::create_directories(a.dir);attempts.push_back(a);
            std::wstring key=L"Local\\SDPCM_STABLE_"+std::to_wstring(GetCurrentProcessId())+L"_"+std::to_wstring(now);
            mapping.h=CreateFileMappingW(INVALID_HANDLE_VALUE,nullptr,PAGE_READWRITE,0,sizeof(Shared),key.c_str());
            if(mapping.h)view.p=static_cast<Shared*>(MapViewOfFile(mapping.h,FILE_MAP_ALL_ACCESS,0,0,sizeof(Shared)));
            if(!view.p){event("MAPPING_FAILURE",attempts.size(),"retry");attempts.back().end=now;++failures;release();retryAt=now+uint64_t(freq);continue;}
            std::memset(view.p,0,sizeof(Shared));set32(view.p->preparation,measuring?0:1);set32(view.p->requesterPid,LONG(GetCurrentProcessId()));touch(*view.p);
            SECURITY_ATTRIBUTES sa{sizeof(sa),nullptr,TRUE};
            HANDLE out=CreateFileW((a.dir/L"WorkerConsole.log").c_str(),GENERIC_WRITE,FILE_SHARE_READ,&sa,CREATE_ALWAYS,FILE_ATTRIBUTE_NORMAL,nullptr);
            HANDLE in=CreateFileW(L"NUL",GENERIC_READ,FILE_SHARE_READ|FILE_SHARE_WRITE,&sa,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,nullptr);
            STARTUPINFOW si{};si.cb=sizeof(si);si.dwFlags=STARTF_USESTDHANDLES;si.hStdOutput=out;si.hStdError=out;si.hStdInput=in;
            PROCESS_INFORMATION pi{};
            std::wstring cmd=quote(exe)+L" "+quote(a.dir.wstring())+(mock?L" --mock-worker ":L" --capture-worker ")+quote(adapter)+L" "+quote(key)+L" "+std::to_wstring(deadline)+L" "+std::to_wstring(attempts.size());
            BOOL ok=out!=INVALID_HANDLE_VALUE&&in!=INVALID_HANDLE_VALUE&&CreateProcessW(exe,cmd.data(),nullptr,nullptr,TRUE,CREATE_NO_WINDOW,nullptr,nullptr,&si,&pi);
            if(out!=INVALID_HANDLE_VALUE)CloseHandle(out);if(in!=INVALID_HANDLE_VALUE)CloseHandle(in);
            if(ok){CloseHandle(pi.hThread);process.h=pi.hProcess;pid=pi.dwProcessId;attempts.back().pid=pid;gapRecorded=false;event("WORKER_START",attempts.size(),std::to_string(pid));}
            else{event("WORKER_START_FAILED",attempts.size(),std::to_string(GetLastError()));attempts.back().end=now;++failures;release();retryAt=now+uint64_t(freq);}
        }
        if(now>=displayAt){
            displayAt=now+uint64_t(freq);
            try{auto v=appResource();supervisorResources<<v.q<<','<<v.cpu<<','<<v.idle<<','<<v.kernel<<','<<v.user<<','<<v.ws<<','<<v.priv<<','<<v.peak<<'\n';supervisorResources.flush();}catch(const std::exception& e){event("SUPERVISOR_RESOURCE_ERROR",attempts.size(),"counter unavailable");}
            auto p=view.p;if(p&&!gapRecorded&&prevLast&&get64(p->first)){recentGap=std::to_string(ms(LONGLONG(get64(p->first))-LONGLONG(prevLast)));gapRecorded=true;}LONG stage=p?get32(p->stage):Starting;uint64_t lastTick=p?uint64_t(get64(p->last)):0;const char* state=blocked?"CLEANUP_UNCONFIRMED":stopped?"STOPPING":!p?(armHold==1?"ARM_HOLD_MULTIPLE_RUN":armHold==2?"ARM_HOLD_SOURCE_FAULT":"RECONNECTING"):stage==Capturing?((lastTick&&now>=lastTick&&now-lastTick>uint64_t(freq))?"NO_PCM":"CAPTURING"):stage==Waiting?"WAIT_SOURCE":stage==Arming?"ARMING":stage==Draining?"TRANSITION":stage==Writing?"SAVING_EPOCH":"CONNECTING";
            if(!measuring){if(stopped){Sleep(25);continue;}if(prompted)std::cout<<"SETUP: keep Acer default / select Sound Device in DJMAX / set format, then ENTER. mapped evidence="<<(currentReady?"READY":"UNPROVEN")<<" requester rate="<<reqState->activeRate.load()<<" target="<<mapped68(reqState->activeRate.load())<<"\n"<<std::flush;else std::cout<<"PREPARING: "<<state<<"\n"<<std::flush;Sleep(25);continue;}
            std::cout<<"["<<std::fixed<<std::setprecision(1)<<ms(std::min(now,cutoff)-start)/1000.0<<"/"<<(mock?3:TransitionObservationSeconds)<<"s] "<<state<<" epoch="<<attempts.size();
            if(p&&get32(p->rate))std::cout<<" PCM="<<get32(p->valid)<<"bit/"<<get32(p->rate)<<"Hz container="<<get32(p->bits)<<" frames="<<get32(p->packet);else std::cout<<" PCM=UNKNOWN";
            std::cout<<" P2_total="<<total+(p?uint64_t(get64(p->frames)):0)<<" failed_attempts="<<failures<<" notices="<<noticeCount<<" last_gap_ms="<<recentGap<<" P01=PENDING ESC=STOP"<<(!mock&&!stopped?(currentReady?" | current mapped-period evidence; final mixer review required":" | current mapped-period evidence unproven"):"")<<"\n"<<std::flush;
        }
        Sleep(25);
    }
    // Observation end is independent of cleanup and audit. Any still-live
    // child is a fatal cleanup hold; do not start another consumer.
    bool live=process.h&&WaitForSingleObject(process.h,0)!=WAIT_OBJECT_0;
    reqState->stop.store(true);
    if(requester.joinable()){for(int i=0;i<100&&!reqState->done.load();++i)Sleep(50);if(reqState->done.load())requester.join();else{requester.detach();blocked=true;event("REQUESTER_CLEANUP_UNCONFIRMED",0,"process exit releases client; no pass");}}
    noticeState->stop.store(true);
    if(watcher.joinable()){for(int i=0;i<20&&!noticeState->done.load();++i)Sleep(50);if(noticeState->done.load())watcher.join();else{watcher.detach();event("FORMAT_WATCH_CLEANUP_UNCONFIRMED",0,"late notifications may be missing");}}
    collectNotices(nowQ());
    event("OBSERVATION_END",attempts.size(),live?"cleanup_hold":early?"ESC":"DEADLINE");
    if(mock){
        bool timingOK=mockKind==1?(early&&cutoff-start>=uint64_t(freq)*2&&cutoff-start<uint64_t(freq)*3):(!early&&cutoff==deadline);
        bool ok=timingOK&&attempts.size()>=2&&failures>=1&&!live;
        std::ofstream f(root/L"SelfTest.txt");f<<"mock_supervisor="<<(ok?"PASS":"FAIL")<<"\n";return ok?0:1;
    }
    bool sourceDiagOK=false;
    if(sourceTrace){sourceTrace->stop();{std::lock_guard<std::mutex> l(sourceTrace->state->lock);std::ofstream f(root/L"LiveSourceStatus.txt");f<<"last_contiguous_seq="<<sourceTrace->state->seq<<"\npending_rows="<<sourceTrace->state->pending.size()<<"\nrealtime_discontinuity="<<sourceTrace->state->discontinuity<<"\nrealtime_done="<<sourceTrace->state->done.load()<<"\n";}try{sourceDiagOK=exportSourceDiag(root,sourceTrace->lost,start,cutoff);}catch(const std::exception& e){logText(root/L"SourceLifecycleError.txt",e.what());}}
    std::cout<<"Observation ended; auditing saved epochs.\n"<<std::flush;
    if(!live)for(auto& a:attempts)if(a.orphan){
        // Exact logger name and owning PID only. Cleanup is deliberately
        // outside the observation timer. A failed cleanup retains HOLD.
        bool clean=stopOrphanTrace(a.dir,a.pid);event("ORPHAN_TRACE_CLEANUP",0,clean?"stopped":"unconfirmed");
    }
    bool auditOK=measuring&&!early&&!attempts.empty()&&!live&&!blocked&&keyboard&&noticeState->ready.load()&&!noticeState->failed.load()&&noticeState->done.load();unsigned passed=0;bool mappedObserved=true;
    std::ofstream epochs(root/L"Epochs.csv");epochs<<"epoch,begin_qpc,end_qpc,worker_exit,forced,analysis_exit,frames,tail_frames,terminal_reason,route,meta_valid\n";
    for(size_t i=0;i<attempts.size();++i){
        auto& a=attempts[i];int rc=2;
        if(!(live&&i+1==attempts.size()))try{rc=auditEpoch(a.dir,start,cutoff,a.timing);}catch(const std::exception& e){logText(a.dir/L"AuditFailure.txt",e.what());}
        if(rc==0)++passed;else if(rc!=3)auditOK=false;
        if(a.timing.frames&&(!a.timing.mappedP1||!a.timing.mappedP2||a.timing.mismatchP1||a.timing.mismatchP2))mappedObserved=false;
        if(a.exit!=0||a.forced)auditOK=false;
        epochs<<i+1<<','<<a.begin<<','<<a.end<<','<<a.exit<<','<<a.forced<<','<<rc<<','<<a.timing.frames<<','<<a.timing.tailFrames<<','<<a.timing.reason<<','<<a.timing.route<<','<<a.timing.metaValid<<'\n';epochs.flush();
    }
    std::ofstream transitions(root/L"FormatTransitions.csv"),cross(root/L"PopTickTransitions.csv");
    transitions<<"old_epoch,new_epoch,old_rate,old_container,old_valid,old_encoding,old_channels,old_frames,new_rate,new_container,new_valid,new_encoding,new_channels,new_frames,old_last_p1_qpc,old_last_p2_qpc,old_stop_request_qpc,old_terminal_observed_qpc,old_driver_terminal_qpc,new_arm_qpc,new_source_start_qpc,new_first_p1_qpc,new_first_p2_qpc,notification_qpc,notification_candidates,stop_ms,restart_ms,p1_gap_ms,p2_gap_ms,arm_to_p2_ms,intervening_attempts,actual_format_changed,old_p01,new_p01,disposition\n";
    cross<<"old_epoch,new_epoch,channel,p1_boundary_abs_delta,p2_boundary_abs_delta,attribution,limits\n";
    auto delta=[&](uint64_t b,uint64_t a){if(b&&a)transitions<<ms(LONGLONG(b)-LONGLONG(a));};
    size_t prev=attempts.size();uint64_t noticeFloor=start;
    for(size_t i=0;i<attempts.size();++i){
        auto& b=attempts[i].timing;if(!b.first)continue;
        if(prev<attempts.size()){
            auto& a=attempts[prev].timing;uint64_t nt=0;unsigned count=0;
            for(auto& n:notices)if(n.tick>=std::max(noticeFloor,a.first)&&n.tick<=b.first){nt=n.tick;++count;}
            bool changed=a.rate!=b.rate||a.bits!=b.bits||a.valid!=b.valid||a.encoding!=b.encoding||a.channels!=b.channels;
            transitions<<prev+1<<','<<i+1<<','<<a.rate<<','<<a.bits<<','<<a.valid<<','<<a.encoding<<','<<a.channels<<','<<a.packet<<','<<b.rate<<','<<b.bits<<','<<b.valid<<','<<b.encoding<<','<<b.channels<<','<<b.packet<<','<<a.lastP1<<','<<a.last<<','<<a.stop<<','<<a.terminal<<','<<a.driverTerminal<<','<<b.arm<<','<<b.sourceStart<<','<<b.firstP1<<','<<b.first<<',';
            if(count==1&&changed)transitions<<nt;transitions<<','<<count<<',';if(count==1&&changed)delta(a.last,nt);transitions<<',';if(count==1&&changed)delta(b.first,nt);transitions<<',';delta(b.firstP1,a.lastP1);transitions<<',';delta(b.first,a.last);transitions<<',';delta(b.first,b.arm);
            transitions<<','<<i-prev-1<<','<<changed<<','<<a.exact<<','<<b.exact<<",REVIEW_REQUIRED\n";
            for(size_t ch=0;ch<std::min(a.channels,b.channels);++ch){
                cross<<prev+1<<','<<i+1<<','<<ch<<',';
                bool p1=ch<a.last1.size()&&ch<b.first1.size()&&std::isfinite(a.last1[ch])&&std::isfinite(b.first1[ch]);
                bool p2=ch<a.last2.size()&&ch<b.first2.size()&&std::isfinite(a.last2[ch])&&std::isfinite(b.first2[ch]);
                if(p1)cross<<std::abs(b.first1[ch]-a.last1[ch]);cross<<',';if(p2)cross<<std::abs(b.first2[ch]-a.last2[ch]);
                cross<<','<<(p1&&p2&&a.exact&&b.exact?"P1_EXISTING_IDENTICAL_BYTES":"UNKNOWN")<<",NOT_CONTINUOUS_WAVEFORM_OR_ANALOG_PROOF\n";
            }
            noticeFloor=b.first;
        }
        prev=i;
    }
    // Preserve all notifications, including unmatched/late/multiple; last
    // transition may be right-censored with no new PCM at cutoff.
    {std::ofstream f(root/L"Unrecovered.csv");f<<"last_active_epoch,last_p2_qpc,cutoff_qpc,elapsed_ms,notices_after_last,disposition\n";if(prev<attempts.size()){auto& a=attempts[prev].timing;unsigned n=0;for(auto& x:notices)if(x.tick>a.last&&x.tick<=cutoff)++n;f<<prev+1<<','<<a.last<<','<<cutoff<<','<<ms(LONGLONG(cutoff)-LONGLONG(a.last))<<','<<n<<",END_TAIL_REVIEW_REQUIRED\n";}else f<<"0,0,"<<cutoff<<",,"<<notices.size()<<",NO_PCM_UNPROVEN\n";}
    std::ofstream result(root/L"Results.txt");
    result<<"P01="<<(auditOK&&passed?"PASS_EPOCHS_PENDING_TRANSITION_REVIEW":"FAIL_OR_UNPROVEN")<<"\nobservation_status="<<(live||blocked?"CLEANUP_HOLD":!measuring?"PREPARATION_CANCELLED":early?"EARLY_STOP":"DEADLINE")<<"\nrequested_seconds="<<TransitionObservationSeconds<<"\nstart_qpc="<<start<<"\ncutoff_qpc="<<cutoff<<"\nwall_elapsed_ms="<<ms(LONGLONG(cutoff)-LONGLONG(start))<<"\nepochs="<<attempts.size()<<"\npassed_epochs="<<passed<<"\nfailed_attempts="<<failures<<"\nformat_notices="<<notices.size()<<"\nESC_available="<<keyboard<<"\nformat_watch_ready="<<noticeState->ready.load()<<"\nformat_watch_failed="<<(noticeState->failed.load()||(!mock&&!noticeState->done.load()))<<"\ncleanup_unconfirmed="<<(live||blocked)<<"\nzero_run_arm_qpc="<<zeroProofTick<<"\npreparation_begin_qpc="<<prepStart<<"\npreparation_ready_qpc="<<enterReadyTick<<"\nenter_request_generation="<<enterGeneration<<"\nenter_request_rate="<<enterRate<<"\nenter_request_target_frames="<<mapped68(enterRate)<<"\npreparation_68f_confirmed="<<prepared<<"\nmeasurement_started="<<measuring<<"\napplication_identity=DJMAX_SESSION_EVIDENCE_REVIEW_REQUIRED\nrequester_signal=AUDCLNT_BUFFERFLAGS_SILENT"<<"\nsource_metadata_available="<<sourceDiagOK<<"\nexternal_access_denied="<<reqState->externalRejected.load()<<"\nrequester_failed="<<reqState->failed.load()<<"\nrequester_done="<<reqState->done.load()<<"\nrequest_68f_verdict="<<(prepared&&measuring?"REQUIRES_CURRENT_AND_PACKET_EVIDENCE_REVIEW":"PREPARATION_OR_OBSERVATION_UNPROVEN")<<"\nobserved_packet_mapping="<<(mappedObserved&&passed?"MATCHED_EPOCHS_REVIEW_REQUIRED":"MISMATCH_OR_UNPROVEN")<<"\nfinal_mixer_identity=UNPROVEN\nT02=APP_CONTRIBUTION_AND_MAPPING_REVIEW_REQUIRED\ntransition_review_required=1\n";
    return auditOK&&passed&&prepared&&mappedObserved&&!reqState->failed.load()&&!reqState->externalRejected.load()?0:1;
}
int wmain(int argc,wchar_t** argv){
    if(argc==4&&std::wstring(argv[2])==L"--identify-only")return FrozenSyntheticMain(argc,argv);
    HRESULT co=CoInitializeEx(nullptr,COINIT_MULTITHREADED);if(FAILED(co))return 2;
    int rc=2;
    try{
        LARGE_INTEGER f{};if(!QueryPerformanceFrequency(&f)||f.QuadPart<=0)throw std::runtime_error("QPC");freq=f.QuadPart;
        std::wstring mode=argc>=3?argv[2]:L"";
        if(argc==7&&(mode==L"--capture-worker"||mode==L"--mock-worker")){
            Handle mapping;mapping.h=OpenFileMappingW(FILE_MAP_ALL_ACCESS,FALSE,argv[4]);if(!mapping.h)throw std::runtime_error("worker mapping");
            View view;view.p=static_cast<Shared*>(MapViewOfFile(mapping.h,FILE_MAP_ALL_ACCESS,0,0,sizeof(Shared)));if(!view.p)throw std::runtime_error("worker view");
            uint64_t deadline=std::stoull(argv[5]);
            if(mode==L"--mock-worker"){
                // First attempt fails, second and later wait for supervisor
                // stop. No driver or actual audio access.
                if(std::wstring(argv[6])==L"1"){touch(*view.p);Sleep(100);rc=7;}
                else{while(!shouldStop(*view.p,deadline)){touch(*view.p);Sleep(20);}rc=0;}
            }else rc=captureWorker(argv[1],argv[3],*view.p,deadline);
        }else if(argc==4&&mode==L"--observe-app-shared")rc=supervisor(argv[1],argv[3],0);
        else if(argc==4&&mode==L"--self-test-supervisor"){
            fs::path root=argv[1];if(fs::exists(root)||!fs::create_directories(root))throw std::runtime_error("new self-test directory required");
            int esc=supervisor(root/L"MockESC",argv[3],1),deadline=supervisor(root/L"MockDeadline",argv[3],2);
            bool spoolOK=false,decodeOK=false;
            {Spool spool(root/L"MockSpool.bin");sdpcm::Record h{};h.payload_bytes=4;uint8_t data[4]={0,0,0,0};spool.push(h,123,data);spool.finish();spoolOK=!spool.failed()&&fs::file_size(root/L"MockSpool.bin")==sizeof(uint64_t)+sizeof(h)+4;}
            {sdpcm::Record h{};h.channels=1;h.container_bits=16;h.valid_bits=16;h.block_align=2;h.encoding=1;uint8_t sample[2]={0,128};double v=0;decodeOK=decodeSample(h,sample,0,v)&&v==-1;}
            bool physicalNameOK=acerModel(L"5 - Acer X34 P(AMD High Definition Audio Device)")&&acerModel(L"Acer X34 P (2- AMD High Definition Audio Device)")&&acerModel(L"Acer X34P")&&acerModel(L"Acer X34 P AMD High Definition Audio Device")&&!acerModel(L"Acer X34P2")&&!acerModel(L"DSDPCM (Sound-Device)");
            bool mapOK=mapped68(44100)==62&&mapped68(48000)==68&&mapped68(88200)==125&&mapped68(96000)==136&&mapped68(176400)==250&&mapped68(192000)==272&&mapped68(352800)==500&&mapped68(384000)==544&&mapped68(0)==0&&std::string(legal68(68,4,48,480))=="LEGAL"&&std::string(legal68(68,48,48,480))=="ILLEGAL"&&std::string(legal68(68,0,48,480))=="UNKNOWN";
            bool packetOK=packetMatchesMappedPeriod(44100,62,0)&&packetMatchesMappedPeriod(96000,136,0)&&!packetMatchesMappedPeriod(48000,480,0)&&!packetMatchesMappedPeriod(44100,68,0)&&packetMatchesMappedPeriod(48000,20,sdpcm::Eos)&&!packetMatchesMappedPeriod(48000,69,sdpcm::Eos)&&!packetMatchesMappedPeriod(0,0,0);
            bool ok=!esc&&!deadline&&spoolOK&&decodeOK&&mapOK&&packetOK&&physicalNameOK;std::ofstream f(root/L"SelfTest.txt");f<<"mock_supervisor="<<(ok?"PASS":"FAIL")<<"\nmock_ESC="<<esc<<"\nmock_DEADLINE="<<deadline<<"\nspool="<<spoolOK<<"\ndecode="<<decodeOK<<"\nmap_and_legality="<<mapOK<<"\npacket_mapping="<<packetOK<<"\nphysical_name_normalization="<<physicalNameOK<<"\n";rc=ok?0:1;
        }
    }catch(const std::exception& e){std::cerr<<"OBSERVER_ERROR: "<<e.what()<<std::endl;if(argc>=2)try{if(fs::exists(argv[1]))logText(fs::path(argv[1])/L"Fatal.txt",e.what());}catch(...){}}
    CoUninitialize();return rc;
}
