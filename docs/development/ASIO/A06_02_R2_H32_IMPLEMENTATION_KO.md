# A06-02-R2 — H32 R5.2·R3 적응형 공급 후보 구현 및 통합 실측 준비
[English](A06_02_R2_H32_IMPLEMENTATION.md) · [독립 검증 및 구현지시](A06_02_R2_H32_ADAPTIVE_DIRECTIVE_KO.md)

2026-12-15 KST · 구현자 · 승인 2f20f05c8e9d0cd0f6d69da39620954a273aec6e. **단일 후보 작성/정적 자체검수 완료, Windows 실제 빌드·서명·설치·실측 미실시.** 목적: 0.5ms 계약 H32 8rate 실제 S=H, 전체 유효 PCM 100% 무손실, 비정상 중단0, 30초 정상 공급/terminal. P02~06 기록, 추가 수치 합격 관문 없음. 기존 1ms 24 성공조건 및 R1 후보 보존. A06-03 대기.

## R1 직접 재검토 및 가설
기존 Review SHA256 B0992D43A98D81368D5FDDEECA9D45F43414D504125867A367DF914FA608344E 직접 일치. 이전 추출본 각 8조건 Boundary/Submissions QPC10MHz를 대조. R1 7조건 B13은 B2→B1→B13 동일 generation/current, 192k B11 current=packet318. R1 경계의 B50 행 QPC는 실제 notify 반환 직후 기록(계측 포함); B50은 전수 기록 아님, 실패 전 보존 window의 마지막 두 행. 실제 host ReleaseBuffer 호출/성공 반환 QPC 사이에 모든 오류 발생. 정상적인 호스트 호출과 ACX 내부 제출 경계의 연관성은 확인, 중복/late callback의 근본 원인 확정은 아님. 이전 R3 sub1ms T/2 floor와 wake 지연/부채 회수에 따른 짧은 완료 간격이 host refill 소유권 경쟁과 양립한다는 인과 가설. 단순 R5.2 flag 확장이나 보호 완화 금지.
|Hz|H|fault|Last retained B50 gap µs|B50→fault µs|Fault within successful ReleaseBuffer|
|---:|---:|---|---:|---:|---|
|44100|29|B13|365.2|69.0|yes|
|48000|32|B13|391.4|75.8|yes|
|88200|59|B13|550.7|79.1|yes|
|96000|64|B13|365.5|42.3|yes|
|176400|118|B13|499.2|128.5|yes|
|192000|128|B11|534.0|50.6|yes|
|352800|235|B13|357.7|93.7|yes|
|384000|256|B13|544.1|52.9|yes|

## 단일 적응형 알고리즘
실제 PCM32 stereo integer H=round(32*rate/48000), 허용8rate, validated format/MDL, 실제 period<1ms, render catchup만 활성. 기존 >=1ms/52/legacy path의 ScheduleNextPass와 callback 텍스트 완전 동일. ACX가 WASAPI share mode를 명시하지 않는 기존 경계이므로 동일한 실제 H32 포맷에 적용되는 스케줄러이며, 공유 S68 경로 및 ASIO 재구성 없음. 0.5ms 계약의 공유 협상 영향 OPEN.
- N=actual packetBytes*10^7/bytesPerSecond, 절대 deadline=RUN start+floor(cumulative bytes*10^7/bytesPerSecond)+debt. T=floor(N), guard=ceil(7N/8). R3 T/2(약329~335us)로는 R1의 358~551us gap을 차단하지 못하므로, 단일 후보 7T/8(575.4~585.4us) 선택. 이 값의 충분성은 실측 대상이며 650/750us 고정 아님.
- safe=max(now+1,last actual notify return+guard). 이전 notify 실패면 guard 대신 T, overdue이고 prior notify가 없거나 실패하면 now+T도 반영. 기존 소유권 검사 PcmSubmit/PcmPublish/ACX 완료·counter 순서 유지; timer가 새 generation/slot을 만들거나 유효성 강제하지 않음. deadline<safe이면 extension을 debt와 deadline 양쪽에 한 번만 가산. 그렇지 않고 정상 notify가 있으면 min(T/8,debt,deadline-safe)만 회수. peak debt 기록. 별도 catchup completion 없음.
- EWMA alpha1/8, cap=min(T/2,500us), 활성>=T/8, 비활성<=T/16. 최초 RUN arm부터 관측(초기 lead0); original due에서 정상 wake excess만 갱신, guard rearm/비정상 early, excess>T, prior notify 실패 제외. arm은 lead만큼 앞당기되 full deadline 전에 ProcessPacket 하지 않음; 기존 high-resolution one-shot WDF timer 재예약, busy wait/전역 설정 변경 없음. RUN reset, Pause 기존 synchronous WdfTimerStop 후 진단, FreeRtPackets flag 해제.
|Hz|H|T floor HNS|Guard ceil(7T/8) HNS|Lead cap HNS|
|---:|---:|---:|---:|---:|
|44100|29|6575|5754|3287|
|48000|32|6666|5834|3333|
|88200|59|6689|5854|3344|
|96000|64|6666|5834|3333|
|176400|118|6689|5854|3344|
|192000|128|6666|5834|3333|
|352800|235|6660|5829|3330|
|384000|256|6666|5834|3333|

## 진단 및 시험기
기존 B50/53/54/55/57/58, 기존 26word ABI diagnostic payload 그대로. 신규 sampled B59 due,60 deadline,61 entry,62 applied lead,63 debt,64 peak,65 arm sample,66 notify-return absolute HNS; 첫8/1024번째, B67/68 pause debt/peak if active. 기존 fault history, PcmDelivery 실제 admission 보호 및 ABI v1은 변경 없음. 진단의 active source 조건으로 최초/최종 샘플 없으면 OPEN, B50 retained 범위와 sampling 명시. AdaptiveTiming.json 및 Matrix8.csv에 관측 카운터/lead/부채 요약. 실제 final sample만 final debt로 기록. Arm timestamp는 WdfTimerStart 전 QPC sample, 진단 시간 포함할 수 있음.
시험기 동일 source 기반 예외 회계 수정: producer.join 이후 성공 제출 subs.count 합으로 total 재산정, 유효 신호 미관측과 명시적 zero drain 미관측 분리. P01 gate/원본 compare/30초/정상 terminal 유지. 오류 은폐 없음. 새 EXE 빌드 필요, 이전 EXE 보존.

## 자체검수와 실행기
45개 driver map 원본 blob R1/지시 head 전수 일치, driver 변경 3개: StreamEngine.cpp 6934fb374bdee77b2e6d2c50adb95b64c584d4c8, StreamEngine.h c476dddd085a37f84ed25ba6b433b05c22b05851, PcmDelivery.cpp d27305d8207947354564ae63e600c3c5cc6207af(진단 whitelist/주석뿐). Device.cpp 91a163c4d37f371c59577fb5e1cc4146e258f5e6 유지. legacy scheduler와 callback 텍스트 byte-identical, PcmDelivery 진단 외 byte-identical, 시험기 승인된 두 회계 edit만 964d19d903e4b4ba963e350ed67ee227b150d7df. 8rate×5 debt×5 wake-lag×2 prior notify health×2 prior notify presence×2 lead =1600 산술 모형 검증: deadline=nominal+debt, safe bound, repayment cap, positive wait; 실제 kernel 실행/WDK 컴파일 아님. 52/68/64/128/256 frame mapping과 H32 겹침 없음. 
Build_A06_02_R2_Adaptive.ps1 8aef17e20a76b31f9e04dbea3614d81d098a27b2: 이전 R1 signed SYS9526059A772CB137F1935D7E20A79B7CD5E20344308F087E62907F04804B4CD9 및 기존 cache/receipt 신원 고정, 별도 cache 복제, 3 파일만 변경, StreamEngine/PcmDelivery compile 및 link proof, 기존 인증서 서명/카탈로그 검증, 1ms 성공본 보존. 실제 빌드에서 추가 종속 TU 재컴파일 가능. Run_A06_02_R2_H32_Adaptive30.ps1 94593353ab65e97dcfc1a59350c941de7792c7f0: 이전 R1 통합 실행기 재사용, 수정 시험기 build, 후보1회 build/sign/install 정상 경로, H32 8rate 30초 자동 순차, 실제 최소 주기/H/S/P01~06, 실패 후 안전한 복구 및 잔여 실행, 기존 원복 계약/API/3초 PCM 검사, native7z -t7z -v400m Full/Review SHA256. 완료조건 manifest 재사용. 기존 24개 전수 재시험/추가 부하/수동 변경 없음. 저장 D:\SoundDeviceLab\A06_02_R2_H32_Adaptive30, 압축 상위 D:\SoundDeviceLab. 실제 Windows PS/C#/WDK build 및 kernel validation/실측 미수행. H32 원인 및 guard 충분성, 공유 영향은 검증 후 판정. 
