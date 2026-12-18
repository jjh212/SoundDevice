#include "DriverIdentity.h"
#include <cstdio>
#include <initializer_list>

namespace {
void switchBuffer(ASIOInt32, ASIOBool) {}

bool check(IASIO& driver) {
    ASIOInt32 minimum=0, maximum=0, preferred=0, step=0;
    if (!driver.init(nullptr) || driver.setSampleRate(48000)!=ASE_OK ||
        driver.getBufferSize(&minimum,&maximum,&preferred,&step)!=ASE_OK ||
        minimum!=32 || maximum!=4096 || preferred!=32 || step!=1) return false;

    ASIOCallbacks callbacks{};
    callbacks.bufferSwitch=switchBuffer;
    ASIOBufferInfo channels[2]{};
    channels[1].channelNum=1;
    if (driver.createBuffers(channels,2,31,&callbacks)!=ASE_InvalidParameter) return false;
    for (ASIOInt32 requested : {32,128}) {
        ASIOInt32 input=0, output=0;
        if (driver.createBuffers(channels,2,requested,&callbacks)!=ASE_OK ||
            driver.getLatencies(&input,&output)!=ASE_OK || output!=requested ||
            driver.disposeBuffers()!=ASE_OK) return false;
    }
    return driver.setSampleRate(96000)==ASE_OK &&
        driver.getBufferSize(&minimum,&maximum,&preferred,&step)==ASE_OK &&
        minimum==64 && preferred==128;
}
}

int wmain(int argc, wchar_t** argv) {
    if (argc!=2) return 2;
    auto module=LoadLibraryExW(argv[1],nullptr,LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR|LOAD_LIBRARY_SEARCH_SYSTEM32);
    if (!module) return 2;
    using FactoryFunction=HRESULT (WINAPI*)(REFCLSID,REFIID,void**);
    auto getFactory=reinterpret_cast<FactoryFunction>(GetProcAddress(module,"DllGetClassObject"));
    IClassFactory* factory=nullptr;
    IASIO* driver=nullptr;
    const bool ok=getFactory && SUCCEEDED(getFactory(SDClsid,IID_IClassFactory,reinterpret_cast<void**>(&factory))) &&
        SUCCEEDED(factory->CreateInstance(nullptr,SDClsid,reinterpret_cast<void**>(&driver))) && check(*driver);
    if (driver) driver->Release();
    if (factory) factory->Release();
    FreeLibrary(module);
    std::puts(ok?"PASS: 48 kHz min/preferred 32f, accepts 32f/128f, rejects 31f; 96 kHz preferred remains 128f":
        "FAIL: candidate host contract");
    return ok?0:1;
}
