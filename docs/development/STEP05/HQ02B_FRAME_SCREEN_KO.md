# HQ02-B — 1ms 선언 유지, 4800 frames 탐색 상한
[English](HQ02B_FRAME_SCREEN.md) | 한국어

2026-12-11 KST. 설계자 지시: HQ02를 1ms에서 완료한 다음 동일 프레임에서 최소 주기 선언 상향 영향 연구. [HQ02-A 결과](https://github.com/jjh212/SoundDevice/blob/8b14e0fdf5d240312682cc3689c6b9aaf5bb85a3/docs/development/STEP05/HQ02A_FRAME_SCREEN_RESULT_KO.md). HQ02-A 4/4 PCM PASS. 1536 지터/위상 유력, 3072 클럭/자원 유력. 4800 탐색 상한을 검증하되 채택 강제 금지. HQ02-B source 685165646f13aa9c183a16daf8805594ee697f46, base e0b9e9ebbd33460e63fedf8132e70c8dba7345f7. Ultra/Low Latency FIX 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 불변, 미디어 보류.

## 변경 및 계약
Device.cpp(1ms 선언)와 StreamEngine.cpp 및 PcmContract.h(ABI Version1, Record96B) 불변. 기존 PayloadCap 16384→19200B, OutputBytes 16480→19296B, max_retained_output_bytes 131840→154368B(8 credits), 실제 7 credits 135072B. PcmDelivery.cpp의 기존 synthetic slot 관측 목록 4800 추가. PcmStep04Test.cpp의 요청/협상/ETW payload 제한 19200B, 4800 허용, GET_CAPS 정확한 19200B/8/154368B 일치 gate 추가. PcmClient.h 기존 dynamic caps 소비, 정상 PCM 복사/완료/타이밍 로직 불변. SaveData.cpp P1 ETW chunk 8192B 기존 구현 유지. 4800은 48k PCM16 stereo의 용량만 입증하며 고SR/32bit의100ms 일반 지원 아님. ABI 구조 불변이나 공개 capacity 값 변경으로 제품 계약 동결 해제하지 않는다. 별도 연구용 package. 44개 cache blob 대조, 2개 파일 교체, HQ02-A cache 복제, tester/driver 각1 build, test sign1 package. 원제품 rollback 및 file/live endpoint 검사, 기존 서명/30분 margin. Windows 빌드 및 실제 협상 미검증.

## 시험
48k PCM16 stereo exclusive/event, 3072/4800 각60초(120초 신호), 동일 19200B cap, NORMAL/7 credits/worker0, 별도 출력 동일 YouTube 연속 재생, 외부 부하 비통제. 명목64/100ms, payload12288/19200B. 첫 필수 gate 실패 중단. exact negotiation 및 PCM/metadata/sequence/terminal/ETW/clock/priority/resource 증거. 지터 P50/P99/max, phase P-P, drift/ppm, >2T, CPU/memory, T01/T12/T02. 3072 동등 확장 계약 비교군 및 HQ02-A 이전 값 비교, 단일 순차 run 한계. 실제 thread wake 횟수 미계측, packet count와 구분. 디지털 잔차와 DAC 물리 jitter/noise 구분. 품질 개선 없으면 4800 채택하지 않음. HQ03은 결과 후 동일 실제 frames/동일 payload와 credit에서 최소 주기 선언만 상향, live GetDevicePeriod/협상 기록. 180초/DSD512 부하 이후 최종 후보 판단. 제품 승인 아님.
