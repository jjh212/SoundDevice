#include "LateCapture.h"
#include <iostream>

using namespace sd::asio_supply;
using namespace sd::asio_win;
constexpr uint64_t epoch=42;
constexpr uint32_t pcmFrames=32, dsdFrames=512, dsdRate=768000;
void token(std::byte* out,uint64_t first,Encoding encoding){
    if(encoding==Encoding::dsdLsb1){
        out[0]=std::byte((first/8*37+0xbf)&255);
        out[1]=std::byte((first/8*71+0x1a)&255);
        return;
    }
    const uint32_t left=uint32_t(first),right=left^0xabcdf123;
    std::memcpy(out,&left,4);std::memcpy(out+4,&right,4);
}
int wmain(int argc,wchar_t** argv){
    const bool externalHost=argc==2&&wcscmp(argv[1],L"--fixture-host")==0;
    const bool dsdHost=argc==2&&wcscmp(argv[1],L"--dsd-test")==0;
    const bool refusedPeer=argc==3&&wcscmp(argv[2],L"--reject")==0;
    const auto encoding=dsdHost||argc==3&&!refusedPeer?Encoding::dsdLsb1:Encoding::pcm32le;
    const auto frames=encoding==Encoding::dsdLsb1?dsdFrames:pcmFrames;
    const auto rate=encoding==Encoding::dsdLsb1?dsdRate:48000;
    const auto stride=encoding==Encoding::dsdLsb1?8u:1u;
    const auto width=encoding==Encoding::dsdLsb1?2u:8u;
    if((argc==2&&!externalHost&&!dsdHost)||argc==3){
        Consumer in;
        const bool opened=in.open(3000,wcstoul(argv[1],nullptr,10),false,encoding);
        if(refusedPeer)return !opened&&in.refused()?0:19;
        if(!opened)return 2;
        Record r;
        uint64_t start=0,received=0;
        const auto deadline=GetTickCount64()+5000;
        for(;;){
            auto status=in.pop(r);
            if(status==QueueResult::empty){
                if(GetTickCount64()>=deadline)return 3;
                in.wait(20);
                continue;
            }
            if(status==QueueResult::terminal)
                return in.normalEnd()&&start>=8ull*frames&&received>0?0:4;
            if(status!=QueueResult::ok||r.epoch!=epoch)return 5;
            if(!received)start=r.firstFrame;
            if(r.firstFrame!=start+received||r.spans[0].generation*frames!=r.firstFrame)return 6;
            for(unsigned i=0;i<frames;i+=stride){
                std::byte sample[8];
                token(sample,r.firstFrame+i,encoding);
                if(std::memcmp(sample,r.pcm.data()+i/stride*width,width)!=0)return 7;
            }
            received+=frames;
        }
    }
    // Nothing listens before the producer starts, so a premature capture must fail.
    Consumer before;
    if(before.open(100,0,true))return 8;
    Handle stop(CreateEventW(nullptr,TRUE,FALSE,nullptr));
    LateCapture capture;
    LARGE_INTEGER freq{};
    if(!stop||!QueryPerformanceFrequency(&freq)||!capture.start(epoch,rate,stop.get(),encoding))return 9;
    // A lease/listener thread without a completed generation is still not a running PCM producer.
    if(WaitNamedPipeW(pipeName().c_str(),0)||GetLastError()!=ERROR_FILE_NOT_FOUND)return 17;
    DirectSupply source;
    if(!source.start(epoch,rate,frames,freq.QuadPart,encoding))return 10;
    auto emit=[&](const Record& r){return capture.emit(r);};
    auto feed=[&](uint64_t seq){
        Block b;
        b.ticket.epoch=epoch;b.ticket.generation=seq;b.ticket.half=unsigned(seq%2);
        b.rate=rate;b.frames=frames;b.firstFrame=seq*frames;b.encoding=encoding;
        LARGE_INTEGER stamp{};QueryPerformanceCounter(&stamp);b.qpc=stamp.QuadPart;
        for(unsigned i=0;i<frames;i+=stride)token(b.pcm.data()+i/stride*width,b.firstFrame+i,encoding);
        return source.push(b,emit);
    };
    // Actual completed source records exist before the external capture process.
    for(uint64_t i=0;i<8;++i)if(!feed(i))return 11;
    if(externalHost){
        std::cout<<"FIXTURE_READY pid="<<GetCurrentProcessId()<<" pre_frames=256\n"<<std::flush;
        for(uint64_t i=8;i<1100;++i){
            if(!feed(i))return 18;
            capture.service();
            Sleep(2);
        }
        capture.finish(source.finish(true,emit));
        return 0;
    }
    wchar_t path[MAX_PATH];
    if(!GetModuleFileNameW(nullptr,path,MAX_PATH))return 12;
    const std::wstring command=L"\""+std::wstring(path)+L"\" "+std::to_wstring(GetCurrentProcessId());
    STARTUPINFOW si{};si.cb=sizeof si;
    PROCESS_INFORMATION pi{};
    if(dsdHost){
        auto refusal=command+L" --reject";
        if(!CreateProcessW(path,refusal.data(),nullptr,nullptr,FALSE,CREATE_NO_WINDOW,nullptr,nullptr,&si,&pi))return 20;
        Handle oldPeer(pi.hProcess),oldThread(pi.hThread);
        DWORD result=99;
        if(WaitForSingleObject(oldPeer.get(),5000)!=WAIT_OBJECT_0||
           !GetExitCodeProcess(oldPeer.get(),&result)||result)return 21;
    }
    auto cmd=command+(dsdHost?L" --dsd":L"");
    if(!CreateProcessW(path,cmd.data(),nullptr,nullptr,FALSE,CREATE_NO_WINDOW,nullptr,nullptr,&si,&pi))return 13;
    Handle process(pi.hProcess),thread(pi.hThread);
    for(uint64_t i=8;i<300;++i){
        if(!feed(i))return 14;
        capture.service();
        Sleep(2);
    }
    capture.finish(source.finish(true,emit));
    DWORD result=99;
    if(WaitForSingleObject(process.get(),5000)!=WAIT_OBJECT_0||!GetExitCodeProcess(process.get(),&result))return 15;
    if(result){std::cerr<<"client="<<result<<'\n';return 16;}
    std::cout<<"PASS producer started before separate capture; exact same epoch and nonzero original frame offset"
             <<(dsdHost?"; PCM-only peer refused before DSD opt-in":"")<<'\n';
}
