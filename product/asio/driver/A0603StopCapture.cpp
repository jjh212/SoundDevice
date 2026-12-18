#include "WinTransport.h"
#include <fstream>
#include <iostream>
#include <limits>

using namespace sd::asio_supply;
namespace {
constexpr uint32_t sampleRate=48000;
constexpr uint32_t periodFrames=32;
constexpr uint32_t frameBytes=8;

void put32(std::ofstream& out,uint32_t value){
    const unsigned char bytes[]={static_cast<unsigned char>(value),static_cast<unsigned char>(value>>8),
        static_cast<unsigned char>(value>>16),static_cast<unsigned char>(value>>24)};
    out.write(reinterpret_cast<const char*>(bytes),sizeof bytes);
}
void wavHeader(std::ofstream& out,uint32_t size){
    out.seekp(0);
    out.write("RIFF",4);put32(out,size+36);out.write("WAVEfmt ",8);put32(out,16);
    put32(out,0x00020001);put32(out,sampleRate);put32(out,sampleRate*frameBytes);put32(out,0x00200008);
    out.write("data",4);put32(out,size);
}
}

int wmain(int argc,wchar_t** argv){
    wchar_t* end=nullptr;
    const DWORD pid=argc==2?wcstoul(argv[1],&end,10):0;
    if(!pid||!end||*end||argv[1][0]<L'0'||argv[1][0]>L'9')return 2;
    std::ofstream csv("P2.csv"),wav("Captured.wav",std::ios::binary);
    csv<<"epoch,seq,first_frame,generation,p1_qpc,p2_qpc,frequency,rate,H,S\n";
    wavHeader(wav,0);
    sd::asio_win::Consumer capture;
    uint64_t frames=0,records=0,terminalEpoch=0,terminalFrames=0,terminalRecords=0,terminalReason=0;
    LARGE_INTEGER terminalQpc{},stopSignalQpc{};
    bool terminalSeen=false,normal=false,stopSignaled=false;
    const char* state="NO_RUNNING_PRODUCER";
    LARGE_INTEGER frequency{};
    if(!csv||!wav)state="OUTPUT_OPEN_FAILED";
    else if(!QueryPerformanceFrequency(&frequency)||frequency.QuadPart<=0)state="QPC_UNAVAILABLE";
    else if(capture.open(3000,pid,true)){
        Record record;
        ULONGLONG terminalAt=0;
        for(;;){
            auto result=capture.pop(record);
            if(result==QueueResult::empty){
                const bool stop=capture.stopResultSignaled(),exited=capture.peerExited();
                if(!stop&&!exited){capture.wait(25);continue;}
                // Recheck publication after acquiring the Stop-result signal or peer exit.
                result=capture.pop(record);
                if(result==QueueResult::empty){
                    state=stop?"TERMINAL_MISSING_AFTER_STOP":"PRODUCER_EXIT_WITHOUT_TERMINAL";break;
                }
            }
            if(result==QueueResult::terminal){
                if(!terminalSeen){
                    terminalSeen=capture.terminalSnapshot(terminalEpoch,terminalFrames,terminalRecords,terminalReason);
                    if(!terminalSeen){state="TERMINAL_METADATA_INVALID";break;}
                    normal=capture.normalEnd();
                    terminalAt=GetTickCount64();
                    if(!QueryPerformanceCounter(&terminalQpc)){state="QPC_UNAVAILABLE";break;}
                }
                stopSignaled=capture.stopResultSignaled();
                if(stopSignaled){
                    if(!QueryPerformanceCounter(&stopSignalQpc)){state="QPC_UNAVAILABLE";break;}
                    state=normal?"PRODUCER_TERMINAL":"ABNORMAL_PRODUCER_TERMINAL";break;
                }
                // This bounds only a missing Stop result after terminal, never live capture duration.
                if(capture.peerExited()||GetTickCount64()-terminalAt>=5000){
                    state="STOP_RESULT_SIGNAL_MISSING";break;
                }
                Sleep(10);
                continue;
            }
            if(result!=QueueResult::ok){state="INVALID_TRANSPORT";break;}
            LARGE_INTEGER now{};
            if(record.rate!=sampleRate||record.hostFrames!=periodFrames||record.frames!=periodFrames||
               record.frequency!=uint64_t(frequency.QuadPart)||!QueryPerformanceCounter(&now)||
               record.spans[0].p1Qpc>uint64_t(now.QuadPart)){
                state="INVALID_32F_RECORD_OR_CLOCK";break;
            }
            if((frames+record.frames)*frameBytes>std::numeric_limits<uint32_t>::max()-36){
                state="WAV_SIZE_LIMIT";break;
            }
            wav.write(reinterpret_cast<const char*>(record.pcm.data()),record.frames*frameBytes);
            csv<<record.epoch<<','<<record.seq<<','<<record.firstFrame<<','<<record.spans[0].generation<<','
               <<record.spans[0].p1Qpc<<','<<now.QuadPart<<','<<record.frequency<<','<<record.rate<<','
               <<record.hostFrames<<','<<record.frames<<'\n';
            if(!csv||!wav){state="OUTPUT_WRITE_FAILED";break;}
            frames+=record.frames;
            if(++records==1){
                std::cout<<"MEASUREMENT_START PID="<<pid<<" EPOCH="<<record.epoch<<" H=32 S=32\n"
                         <<"After at least ten seconds of measurement, press Stop once in foobar2000.\n"<<std::flush;
            }
        }
    }
    wavHeader(wav,uint32_t(frames*frameBytes));
    wav.close();
    csv.close();
    const bool saved=wav&&csv;
    const bool complete=saved&&normal&&stopSignaled&&terminalQpc.QuadPart>0&&stopSignalQpc.QuadPart>0&&
                        records&&frames==terminalFrames&&records==terminalRecords;
    std::ofstream meta("CaptureResult.txt");
    meta<<"result="<<(complete?"TRANSPORT_COMPLETE":"INCOMPLETE")<<"\nreason="<<(saved?state:"OUTPUT_WRITE_FAILED")
        <<"\nproducer_pid="<<pid<<"\nrecords="<<records<<"\nframes="<<frames
        <<"\nterminal_seen="<<terminalSeen<<"\nterminal_normal="<<normal<<"\nterminal_epoch="<<terminalEpoch
        <<"\nterminal_frames="<<terminalFrames<<"\nterminal_records="<<terminalRecords<<"\nterminal_reason="
        <<terminalReason<<"\nstop_result_signal="<<stopSignaled
        <<"\nterminal_qpc="<<terminalQpc.QuadPart<<"\nstop_signal_qpc="<<stopSignalQpc.QuadPart<<'\n';
    meta.close();
    return complete&&meta?0:1;
}
