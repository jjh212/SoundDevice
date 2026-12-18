#include "WinTransport.h"
#include <fstream>
#include <iostream>
#include <vector>

using namespace sd::asio_supply;
struct Sample {
    uint64_t epoch,seq,first,generation,p1,p2,frequency;
    uint32_t rate,h,frames;
};
static void put32(std::ofstream& out,uint32_t value){
    const unsigned char b[]={static_cast<unsigned char>(value),static_cast<unsigned char>(value>>8),
        static_cast<unsigned char>(value>>16),static_cast<unsigned char>(value>>24)};
    out.write(reinterpret_cast<const char*>(b),sizeof b);
}
static bool wav(const std::vector<std::byte>& pcm){
    std::ofstream out("Captured.wav",std::ios::binary);
    const auto bytes=static_cast<uint32_t>(pcm.size());
    out.write("RIFF",4);put32(out,36+bytes);out.write("WAVEfmt ",8);put32(out,16);
    put32(out,0x00020001);put32(out,48000);put32(out,384000);put32(out,0x00200008);
    out.write("data",4);put32(out,bytes);
    out.write(reinterpret_cast<const char*>(pcm.data()),bytes);out.close();
    return bool(out);
}
int wmain(int argc,wchar_t** argv){
    wchar_t* end=nullptr;
    const DWORD pid=argc==2?wcstoul(argv[1],&end,10):0;
    if(!pid||!end||*end||argv[1][0]<L'0'||argv[1][0]>L'9')return 2;
    constexpr size_t capacity=(48000ull*30+maxSupply)*8;
    std::vector<std::byte> pcm;
    pcm.reserve(capacity);
    std::vector<Sample> rows;
    rows.reserve(capacity/8/32+1);
    sd::asio_win::Consumer capture;
    bool normal=false;
    const char* state="NO_RUNNING_PRODUCER";
    if(capture.open(3000,pid,true)){
        const auto deadline=GetTickCount64()+37000;
        auto last=GetTickCount64();
        LARGE_INTEGER clock{};
        QueryPerformanceFrequency(&clock);
        Record r;
        state="NO_PCM";
        while(GetTickCount64()<deadline){
            switch(capture.pop(r)){
            case QueueResult::empty:
                if(capture.peerExited()||GetTickCount64()-last>=4000)goto done;
                capture.wait(25);
                continue;
            case QueueResult::terminal:
                normal=capture.normalEnd();
                state=normal?(pcm.size()/8>=48000ull*30?"COMPLETE_WINDOW":"COMPLETE_AT_STREAM_END"):"ABNORMAL_CAPTURE_TERMINAL";
                goto done;
            case QueueResult::ok: break;
            default: state="INVALID_TRANSPORT";goto done;
            }
            LARGE_INTEGER now{};
            if(r.rate!=48000||r.frequency!=uint64_t(clock.QuadPart)||!QueryPerformanceCounter(&now)||
               r.spans[0].p1Qpc>uint64_t(now.QuadPart)||pcm.size()+r.frames*8>capacity){
                state="INVALID_CAPTURE_FORMAT_OR_CLOCK";goto done;
            }
            pcm.insert(pcm.end(),r.pcm.begin(),r.pcm.begin()+r.frames*8);
            rows.push_back({r.epoch,r.seq,r.firstFrame,r.spans[0].generation,r.spans[0].p1Qpc,
                uint64_t(now.QuadPart),r.frequency,r.rate,r.hostFrames,r.frames});
            last=GetTickCount64();
            state="INCOMPLETE_CAPTURE";
        }
    }
done:
    std::ofstream csv("P2.csv");
    csv<<"epoch,seq,first_frame,generation,p1_qpc,p2_qpc,frequency,rate,H,S\n";
    for(const auto& row:rows)
        csv<<row.epoch<<','<<row.seq<<','<<row.first<<','<<row.generation<<','<<row.p1<<','<<row.p2
           <<','<<row.frequency<<','<<row.rate<<','<<row.h<<','<<row.frames<<'\n';
    csv.close();
    const bool saved=pcm.empty()||wav(pcm);
    const bool ok=normal&&!pcm.empty()&&saved&&csv;
    std::ofstream meta("CaptureResult.txt");
    meta<<"result="<<(ok?"PASS":"FAIL")<<"\nreason="<<(saved&&csv?state:"OUTPUT_WRITE_FAILED")
        <<"\nproducer_pid="<<pid<<"\nframes="<<pcm.size()/8<<"\nrecords="<<rows.size()
        <<"\nfile="<<(!pcm.empty()&&saved?"Captured.wav":"NONE")<<'\n';
    if(!rows.empty())meta<<"epoch="<<rows.front().epoch<<"\nfirst_frame="<<rows.front().first
        <<"\nfirst_sequence="<<rows.front().seq<<"\nrate="<<rows.front().rate
        <<"\nH="<<rows.front().h<<"\nS="<<rows.front().frames<<'\n';
    meta.close();
    std::cout<<"CAPTURE="<<(ok&&meta?"PASS":"FAIL")<<" frames="<<pcm.size()/8
             <<" file="<<(!pcm.empty()&&saved?"Captured.wav":"NONE")<<" reason="<<state<<'\n';
    return ok&&meta?0:1;
}