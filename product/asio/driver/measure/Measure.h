#pragma once
#include <windows.h>
#include <psapi.h>
#include <cstdint>
#include <vector>
#include <fstream>
struct Usage {uint64_t qpc{},kernel{},user{},working{},privateBytes{},peak{};DWORD pid{};bool valid{};};
inline uint64_t tick(){LARGE_INTEGER t{};return QueryPerformanceCounter(&t)?uint64_t(t.QuadPart):0;}
inline uint64_t ft(FILETIME t){return (uint64_t(t.dwHighDateTime)<<32)|t.dwLowDateTime;}
inline Usage usage(HANDLE h){Usage u{};FILETIME a{},b{},k{},v{};PROCESS_MEMORY_COUNTERS_EX m{};m.cb=sizeof m;u.qpc=tick();u.pid=GetProcessId(h);u.valid=GetProcessTimes(h,&a,&b,&k,&v)&&GetProcessMemoryInfo(h,reinterpret_cast<PROCESS_MEMORY_COUNTERS*>(&m),sizeof m);u.kernel=ft(k);u.user=ft(v);u.working=m.WorkingSetSize;u.privateBytes=m.PrivateUsage;u.peak=m.PeakWorkingSetSize;return u;}
inline void writeUsage(std::ofstream& o,const Usage& u){o<<u.qpc<<','<<u.pid<<','<<u.kernel<<','<<u.user<<','<<u.working<<','<<u.privateBytes<<','<<u.peak<<','<<u.valid<<'\n';}
inline constexpr const char* usageHeader="qpc,pid,kernel_100ns,user_100ns,working_bytes,private_bytes,peak_working_bytes,valid\n";
inline uint32_t token(uint64_t f,unsigned c){return uint32_t(f*2654435761ull)^(c?0x93bde741u:0x62ed149bu);}
inline uint8_t packedDsdToken(uint64_t index,unsigned channel){
    return uint8_t(token(index,channel)>>24);
}
