# SH01-rc.4 — 공유 H32 44.1kHz/29f 초기화 계약 고도화 및 단일 실측 준비
[English](SH01_RC4_H32_44100_NEGOTIATION_PREPARATION.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/2386d7db717fdc216c07eaa7639df5bb7548dfae/docs/development/STEP08/SH01_RC4_H32_44100_NEGOTIATION_DIRECTIVE_KO.md) · [rc.3 결과](https://github.com/jjh212/SoundDevice/blob/1b99bec95f927dad0941f4a2ad3f7ba7577908b0/docs/development/STEP08/SH01_RC3_H32_REMAINING_RESULT_KO.md)
2026-12-16 KST · 구현자 · 별도 codex/sh01-rc.4-product. **제품/측정기/실행기 등록 및 정적 대조 완료. Windows WDK/MSVC 빌드, 서명, 협상, 실측 미실행.** 기존 7조건 성공 증거 및 88.2/59 T/4 회수 정책 보존. 동일 DLL 8조건 증명이나 Golden 승격 아님.

## 원인 분석 및 최소 변경
rc.3 기록: native float32 stereo 요청 H29, min23/fundamental1/legal, IsFormatSupported S_OK, MATCH_FORMAT=0, 0x88890016. B75~78 실제116B/count2/blockAlign4, MDL4096B/offset3980,0 및 bounds 성공. 실제 ACX encoding/channel은 미확정. rc.1 44/59f PCM16 정상 관측과 RenderCircuit 실제 지원 목록의 기존 PCM16 44100 및 추가 integer/float32 등록을 근거로 동일 H29의 한정된 PCM16 대조를 선택. Microsoft [ACX allocation](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_allocate_rtpackets), [ACX streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming), [IAudioClient3](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-initializesharedaudiostream) 원문 대조. 기존 2-MDL page-aligned allocation 방식은 Microsoft 예제와 일치. base allocator, actual GetHWLatency return, format list, safe validation, H29 및 0.5ms 유지. 포맷 차이가 실패 원인이라는 단정 없음.

구현자 선택: 반복 실패한 native float32 대신 한 번의 명시적 WAVEFORMATEXTENSIBLE PCM16 stereo/44100/valid16/blockAlign4/avg176400/mask3/MATCH_FORMAT 스트림 요청. IsFormatSupported S_OK 및 실제 legal period일 때만 동일29 초기화. closest 포맷 미사용, 다른 H/형식 자동 대체/재시도 없음. 지속 OS 설정 쓰기 없음. P0 결정적 16bit sample 저장, stride와 전체 byte count 실제 요청 blockAlign으로 수정; 실제 engine/ACX/PCM representation 별도 계측. 동일 30초, 기존 수신기 credits/priority/측정 경계. P0 대응 미입증 T01/T02 NOT_MEASURED. 정상 구동 미확정.

## 초기화 경계 계측
기존 B75~78 보존, actual44100에 한정 B79 rate/channel/container/valid, B80 tag/encoding/blockAlign/avg, B81 subtype GUID(4 ULONG), B82 mode GUID(4 ULONG), B83 stage0 mask 및 stage1~5 실제 callback registration/RT stream create/engine construction/final status, B84 Prepare enter/return, B85 latency enter/return(FIFO/delay), B86 Free enter/return(void), B87 Release enter/return, B88 descriptor type/MDL byte offset. 기존 26-word trace schema, packet/current/flags/eos_bytes/result, sequence/QPC, no pointer/PCM. 다른 rate는 trace lock 전 return. 실제 callback 부재 이벤트는 미관측으로 처리. AllocationBoundary.csv 및 AllocationDuringInitialize.csv에 B75~88 분리, P1/P2 actual H 판정에서는 제외. 기존 B63/B67/B68 및 P01~06 그대로. 실패 시 HRESULT/실제 최종 경계, 복구 상태 기록.

## 자체검수 및 실행
rc.3 Full 실제 SYS/INF/CAT 재해시 3/3 일치: d38781b516dbf68bb962b0b51ccdbf7b19dc716b65c9d6fad9bccf6ed9ff8096 / 28ae7fad3dca15a42c339e171f31b1f8fb0937c889a8ab99650151170e276000 / 11750ea52b49e0aa1ea5cf36a1c00741bf5c1f807a81fa4d50076fc8b01c7f25. 44개 build source map 이전 후보 핀 대조, 4 변경/40 동일. base allocation, base latency, R3 timer/schedule, refill, supported format list 원문 직접 대조 일치, 88.2 T/4 분기 동일. Source readback 일치; builder250/runner884행 정적 delimiter/string/here-string 구조검사, 단일 종료, SHA256 pin 길이 검사. 추가 계측 코드 비용/바이너리 차이로 기존 7조건 실행 타이밍 동일성은 미입증. 실제 Windows parser/build/field 미실행.
Start_SH01_RC4_H32_30.ps1 SHA256 1698aba148f33eec8ae65e9447ec7c197eaa8fc3f77d97e82f19f18008bee004. 기존 검증된 launcher 구조에서 핀/파일명만 갱신. 실제 PowerShell parser 및 Git blob 확인 후 한 번 실행. rc.3 D: cache 및 signed package 보호, 별도 D: build cache, 기존 서명자, 단일 후보 빌드/설치/44100/29 정상30초 시도/복구 및 기존 3초 기능 복구/Full·Review native7z -t7z -v400m 및 SHA256. 기존 4GiB evidence 운영 여유 유지. 기존 7조건/48·64계열/독점 성능/외부 부하/추가 후보 없음. 협상 성공 보장 없음. 독립 검증 후 다음 결정.
| Artifact | Fixed commit | Git blob |
|---|---|---|
| Candidate product | 757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d | four files below |
| RenderCircuit.cpp | 757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d | a28ce0ad00d40baf6d3d27ba553c5eddfd5a68b9 |
| StreamEngine.cpp | 757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d | 6f2a14b9ecb049a247baa7a76dbc1e96dd97efb6 |
| StreamEngine.h | 757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d | 78665a39fdf6ab3dbdd0ff31cbc546861a8bdd6e |
| PcmDelivery.cpp | 757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d | 77cb2e3558dab74ebf2f9bb9eb404b7d2a79ac76 |
| PcmSH01Rc4H32Test.cpp | 757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d | 244f5c39abe14fd0df35c98853da045cdcb37fd2 |
| Build_SH01_RC4_H32.ps1 | 31d2db82b23f5cb7f050c2bd306718a8f2d72943 | 1bfdedf1ea654668f1204904a6631663f9aa5bd2 |
| Run_SH01_RC4_H32_30.ps1 | 3c64dc2763dd5969ae3437ff9d5cd1d6417ba476 | c1aaa8f6d7fc1d5938a6b9642ed70f5bb2907b11 |
