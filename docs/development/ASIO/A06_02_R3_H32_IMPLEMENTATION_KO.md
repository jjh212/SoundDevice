# A06-02-R3 — P01/C02·ASIO 성공 원리 통합 H32 회복 후보 구현 및 통합 실측 준비
[English](A06_02_R3_H32_IMPLEMENTATION.md) · [독립 검증 및 지시](A06_02_R3_H32_RECOVERY_DIRECTIVE_KO.md)
2026-12-15 KST · 구현자 · 승인 0d61da2d62d0beaba025bfd9b625eef9a59a1144.

**단일 후보 구현 및 정적 자체검수 완료. Windows 실제 빌드/서명/설치/실측 미실시.** 0.5ms 계약 H32 8rate, 실제 H=S, 유효신호 전량 exact100%, 비정상 중단0, 실제 30초 정상 샘플링 시간축 및 정상 종료 목적. P01 기존 단일 성능 gate 그대로, P02~06 기록, 별도 숫자 gate 추가 없음. 30초 느린 생성 신호 exact만으로 정상 cadence 목적 달성 주장하지 않는다. R2 미채택, 기존 R1/1ms 및 R2 증거 보존. A06-03 대기.

## 성공 기술 및 실제 실패 근거
P01 1cc792f2c234e2e0985143571127f1b17b3d6677 StreamEngine.cpp blob72687caad42fb6980bbd19eb1e9237b4088641b8와 R1 6475d34a3c3593d9eb542b81e4524b871b5d2473 blob bd72b9ebe0878fad370aeb93d49c878043ea219e의 ScheduleNextPass 전체 텍스트 일치 직접 확인. [P02 결과 및 C02 성공 저지연 역분석](../STEP05/PROBLEM_REFINEMENT/P02_RESULT_KO.md): P01/C02 L P02 각각8/8, 16/16 종료 재구성 부채0, one-shot 절대 명목 시간축, actual notify return ceil(T/2), <=T/8 debt 회수, B54 일시 연장 별도. C02 periodic M/HQ 실패, C02 전체8/32이므로 해당 성공 공통 기술만 계승. [C02D](../STEP05/PROBLEM_REFINEMENT/P02_C02D_INDEPENDENT_REVIEW_KO.md) 실제 due→entry 변동과 계측 한계. [ASIO 성공](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md) adaptive EWMA 1/8, cap=min(T/2,500us), T/8 활성/T/16 비활성, H32 rate96.8371→99.99984%, final debt948.9614→0ms. ASIO 사용자 모드 tail wait/커널 busy wait 및 periodic 이식 없음. ASIO private 구현과 소스 동일성 주장하지 않음.

기존 R1/R2 Review 추출본의 Boundary.csv와 Submissions.csv 재사용. R2 B54 176982회/64287.8663ms 영구 적립, B55 762회/22.4527ms 회수 및 B58 130082회. B59/60/61/62를 current별 최초 관측값 pivot, due/selected/entry 완전 결합 232개, QPC→HNS 값 직접 대조. 124/232 최초 entry가 selected보다 앞섬. 표는 샘플/분포(선택 편향 및 ETW 비용 포함), 전수 wake 지연이나 OS 내부 원인 확정 아님.
|Hz|R2 sampled due/entry/selected joins|Wake excess P10 us|Median wake excess us|Median applied lead us|Entry before selected|
|---:|---:|---:|---:|---:|---:|
|44100|27|27.7|67.6|109.1|15|
|48000|22|18.5|132.0|114.5|11|
|88200|29|21.6|65.8|125.6|19|
|96000|36|53.8|427.2|121.6|15|
|176400|11|53.3|87.9|119.2|6|
|192000|35|28.6|67.9|120.3|23|
|352800|36|29.4|78.6|114.5|19|
|384000|36|45.6|327.4|116.8|16|

48k R1 B13: 최종 B50 packet591/current592, 직전 B50 간격391.4us, B2 packet593/current592 성공 뒤 동일 packet의 B13, 마지막 B50→fault75.8us. R2 48k B11: B30 packet15339, B50 완료15339/current15340, 뒤 B11 packet=current15340, 마지막 B50→fault6.9us, 직전 B50 간격657.9us. R2 192k B11도 packet=current28454, 마지막 B50→fault6.1us. 실제 오류는 host ReleaseBuffer 호출 중(이전 원자료 분석). B50의 slot은 완료된 packet의 slot이며 다음 슬롯 전체 상태의 증거로 확대하지 않는다. B13은 이미 등록된 generation 중복, B11은 current late; 두 유형은 간격만 늘려 해결됐다는 근거 없음. 다음 generation 등록 여부가 적절한 actual completion 예약 판단에 도움이 될 수 있다는 단일 가설. host ReleaseBuffer 반환이나 ACX 내부 소유권 경쟁의 근본 원인은 OPEN.

## 단일 R1 기반 R3 알고리즘
R2 scheduler를 누적하지 않고 R1 소스에서 재구성. validated actual PCM32 integer stereo, two-slot MDL, 8rate, actual H=round(32*rate/48000), period<1ms render에서만 선택. ACX 경계는 WASAPI share mode를 직접 증명하지 않으므로 같은 actual H32 format이면 적용됨; 공유 S68/ASIO/기존 52/legacy 및 >=1ms 성공 경로 변경 없음. 0.5ms 선언과 공유 협상 영향 OPEN 유지.
- N=packetBytes*10^7/bytesPerSecond, T=floor(N), nominal=runStart+floor(cumulativeBytePosition*10^7/bytesPerSecond). virtual debt가 D이면 selected=nominal+D. 실제 overdue이면 P01 원칙으로 D+=now-selected+T, selected=now+T (B53 detail은 overdue만). 실제 notify return이 있으면 safe=max(now+1,lastReturn+ceil(N/2)); 직전 notify 실패면 T floor 및 lead 금지. selected<safe이면 B54 extension만 selected에 가산, D 불변. 다른 정상 예약에서는 min(T/8,D,selected-safe) 회수(B55). overdue reservation 당일 중복 회수 없음. B53+T/B55로 실제 부채 재구성, B54/B69 제외.
- EWMA alpha1/8, estimate cap=min(T/2,500us), 활성 T/8·비활성 T/16. 최초 original arm부터 정상 wake 관측 가능(첫 lead0). 정상 original dispatch만 학습, guard/refill 재예약/early due/초과 T/실패 notify 제외. applied lead=min(estimate,cap,T/8,availableSlack/2), availableSlack=max(0,selected-max(safe,arm)). R2 sample median lead109.1~125.6us 및 fast dispatch P10 18.5~53.8us에 근거한 보수적 T/8 상한; 실제 EWMA estimate cap은 ASIO 원리 그대로. safety floor 이전으로 arm 금지. 실제 selected와 safety floor를 분리하고, 안전 floor와 등록된 refill 확인 시 selected 전이어도 첫 callback 처리 허용(강제 full-deadline rearm 폐기). 실제 rearm 발생 시 lead/estimate reset, 정상 관측으로 재학습. lead가 항상 켜지거나 rate 개선을 보장하지 않음.
- PcmH32RefillState: 기존 gLock에서 read-only current 및 next generation/slot/format/running/EOS/fault snapshot. state0=startup/EOS/fault/unavailable, 1=current 등록/next 미등록, 2=양쪽 등록, 3=current 미등록. 실제 snapshot이 2가 아니면 조기 처리하지 않는다. safety floor에 도달한 뒤 state1 또는 early && state!=2일 때 generation 당 최대 한 번 refill-specific defer: target=max(safety floor,selected,now+max(1,T/8)). 이미 defer된 이후에도 실제 floor/selected 안전 시간 조건은 검사; 시간 이전 재호출이면 정확한 양수 잔여 재예약. 보통 deadline 이후 unresolved면 B70 기록, 기존 ProcessPacket/PcmPublish/Acx notify 및 모든 소유권 보호로 진행하여 기존 fault를 그대로 노출. 무한 refill wait/slot 변경/duplicate 무시/가짜 completion 없음. snapshot은 host ReleaseBuffer 반환 또는 원자적인 소유권 보증이 아님; unresolved 또는 실제 B11/B13 발생 가능, 실측으로 판정. 첫 generation/명시적 EOS 등 state0에 대해 정상 deadline 기존 경로 유지.
- 기존 one-shot high-resolution WDF timer/동기 stop 및 수명주기 보존. validated allocation에서 base의 non-owning PcmSource pointer 설정, Free에서 clear, RUN 초기화, pause WdfTimerStop 이후 final 진단. 추가 worker/spin/blocking/전역 timer 설정 없음. PcmDelivery.cpp는 내부 read-only helper와 진단 whitelist/주석 외 원본 동일. 기존 PCM/ABI v1/D3/SetRenderPacket/PcmSubmit/PcmPublish/counter 의미 유지.
|Hz|H|T floor HNS|Safety ceil(T/2) HNS|Applied lead ceiling floor(T/8) HNS|
|---:|---:|---:|---:|---:|
|44100|29|6575|3288|821|
|48000|32|6666|3334|833|
|88200|59|6689|3345|836|
|96000|64|6666|3334|833|
|176400|118|6689|3345|836|
|192000|128|6666|3334|833|
|352800|235|6660|3331|832|
|384000|256|6666|3334|833|

## 측정
R2 회계 수정 시험기 source blob 964d19d903e4b4ba963e350ed67ee227b150d7df 및 실제 EXE SHA256 7BCDD4980B345101E14F84FBE189DF0EFD64986F151664E3AD400C7AD2F5C23B 재사용(이전 receipt 자체 미존재 시 동일 source 빌드). 시험기 gate/측정식/30초 불변. P0 성공 제출/유효신호/미관측 유효신호/명시 drain 구분 유지. Runner 추가 표시: 실제 P1/P2 effective Hz·목표율 %, nominal 30초 frame count 및 실제 P0 signal 비율(숫자 gate 아님), endpoint drift, 실제 end debt와 last sample 구분. B53/54/55/57/58 및 sampled B59-66/71-73, B67/68 pause, B69 refill defer, B70 unresolved, B74 rearm due. B50 startup/failure window만; B59-66/71-73 first8/every1024, B74 sampled 또는 refill. B71 state code; 나머지 HNS. AdaptiveTiming.json/Matrix8.csv actual overdue debt=B53 sum+count*T, reconstructed debt=actual added−B55; B54 별도. 해당 trace 범위의 재구성이며 누락/최종 OPEN 구분. arm/due는 WdfTimerStart 호출 전 계산값, 실제 OS 만료 아님. 진단/추가 read-only gLock snapshot 비용 및 wake 회귀 가능성 기록.

## 자체검수·실행
R1 driver map45/45 일치, 이전 R2 세 driver 변경을 기반으로 누적하지 않음. R1 대비 변경4파일:
- product/e02/audio/Acx/Samples/Common/StreamEngine.cpp: 4e299573b4d3d236e6e4fb155d8b762bf5cf73c1
- product/e02/audio/Acx/Samples/Common/StreamEngine.h: 4227a93e7b68dfe1a148503f61336f2050895d2e
- product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp: 67f67cb4dbde323d6c5c1be4756b08684fa4d185
- product/e02/audio/Acx/Samples/Common/PcmDelivery.h: 42530d8ca067afc8ee1957d6b11897cc3098bc24
Device.cpp 91a163c4d37f371c59577fb5e1cc4146e258f5e6 그대로. 기존 scheduler R1/P01 byte-identical, 기존 callback R1 byte-identical, PcmDelivery 보호는 helper/진단 외 R1 byte-identical, 시험기 R2 byte-identical, 52/68/64/128/256 매핑 H32와 겹침 없음. 산술 모형 6400개(8rate×5 debt×5 wake lag×2 prior presence×2 prior health×2 activation×4 estimate) 검사: debt=old+overdue−repayment, selected=nominal+debt+temporary extension, safety bound, repayment<=T/8, applied lead<=T/8, arm target>=safe, positive wait. 실제 kernel runtime/Windows build 검증 아님.
- Build_A06_02_R3_Recovery.ps1 blob 7d8a2f2591939609f201f6a54747d9097c0329a2: R1 signed package/cache/receipt 기반 별도 incremental copy, 4파일 변경 및 compile/link proof, 기존 signer/CAT 검증. R1/R2/1ms package 및 기존 source/cache 보존, 종속 TU 재컴파일 가능.
- Run_A06_02_R3_H32_Recovery30.ps1 blob 6140d34caab9d79592aac645c501975ed83d56fe: 기존 R2 실행기 기반. 수정 완료 시험기 EXE 재사용, 단일 후보 빌드/서명/설치, H32 8×30초 순차 자동, 안전한 조건 실패 시 잔여 실행, 기존 드라이버/계약/3초 PCM 복구, native7z -t7z -v400m Full/Review SHA256, 완료 manifest 재사용. 기존24 재시험/추가 부하/수동 변경/장기 시험 없음. 새 경로 D:\SoundDeviceLab\A06_02_R3_H32_Recovery30, 압축 상위 D:\SoundDeviceLab. Windows PowerShell/C#/WDK 및 실제 kernel 실측 미실시. R3 가설 및 정상 cadence 회복 여부 실측 후 독립 판단.