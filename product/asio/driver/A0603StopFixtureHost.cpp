// Drives the real scheduler and adapter in the fixture DLL, which never acquires D3.
#include "DriverIdentity.h"
#include <array>
#include <cstdio>
#include <cwchar>

namespace {
IASIO* active{};
std::array<ASIOBufferInfo,2> buffers{};
uint32_t nextFrame{};

void pcm(ASIOInt32 half,ASIOBool){
    for(std::size_t channel=0;channel<buffers.size();++channel){
        auto samples=static_cast<uint32_t*>(buffers[channel].buffers[half]);
        for(uint32_t i=0;i<32;++i)samples[i]=(nextFrame+i)^(channel?0x6a09e667u:0);
    }
    nextFrame+=32;
    active->outputReady();
}
}

int wmain(int argc,wchar_t** argv){
    if(argc!=3&&argc!=4)return 2;
    const bool cleanup=argc==4&&std::wcscmp(argv[3],L"cleanup")==0;
    const bool fault=argc==4&&std::wcscmp(argv[3],L"fault")==0;
    if(argc==4&&!cleanup&&!fault)return 2;
    auto module=LoadLibraryExW(argv[1],nullptr,LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR|LOAD_LIBRARY_SEARCH_SYSTEM32);
    if(!module)return 2;
    using GetFactory=HRESULT(WINAPI*)(REFCLSID,REFIID,void**);
    auto factoryExport=reinterpret_cast<GetFactory>(GetProcAddress(module,"DllGetClassObject"));
    IClassFactory* factory=nullptr;
    int code=2;
    bool prepared=false;
    if(factoryExport&&SUCCEEDED(factoryExport(SDClsid,IID_IClassFactory,reinterpret_cast<void**>(&factory)))&&
       SUCCEEDED(factory->CreateInstance(nullptr,SDClsid,reinterpret_cast<void**>(&active)))&&active->init(nullptr)){
        ASIOCallbacks callbacks{};
        callbacks.bufferSwitch=pcm;
        buffers[1].channelNum=1;
        prepared=active->createBuffers(buffers.data(),2,32,&callbacks)==ASE_OK;
        if(prepared&&active->start()==ASE_OK){
            std::printf("PLAYING pid=%lu\n",GetCurrentProcessId());
            std::fflush(stdout);
            for(;;){
                if(GetFileAttributesW(argv[2])!=INVALID_FILE_ATTRIBUTES)break;
                Sleep(10);
            }
            if(cleanup){
                active->Release();
                active=nullptr;
                prepared=false;
                std::puts("FIXTURE_DESTRUCTOR_CLEANUP");
                code=0;
            }else{
                if(fault)active->outputReady(); // Explicitly invalid completion lane in the test host only.
                const auto result=active->stop();
                std::printf("FIXTURE_STOP=%ld\n",static_cast<long>(result));
                code=result==ASE_OK?0:1;
            }
            std::fflush(stdout);
        }
    }
    if(prepared)active->disposeBuffers();
    if(active)active->Release();
    if(factory)factory->Release();
    FreeLibrary(module);
    return code;
}
