# STEP05·06·07 — 60/180/180 최종 수정 실행계획 및 기술선별표 (독립 검토 제출)
[English](FINAL_05_07_EXECUTION_PLAN_R2.md)

2026-12-11 KST. 인수 9aa2b8cd7c2df50dad443e83db57985f2774c350, [설계자 최종 지시](FINAL_05_07_60_180_180_DIRECTIVE_KO.md), [F-01~05](FINAL_05_07_PLAN_INDEPENDENT_REVIEW_KO.md), [통합 지시](INTEGRATED_05_07_KO.md), [소비 계약](../STEP03/CONTRACT_KO.md), [4모드 FIX](MODE_FRAME_SELECTION_FIX_KO.md). 이 수정계획은 상충 시간 규칙 대체, 기존 절대조건 보존. 구현자 제안 수치는 검증 승인 전 효력 없음. 제품/현장 실행 승인 아님.

## 1. 단계 및 단일 산출물 원칙
|단계|환경|A 4모드 순서|연속 신호|B/C 보완 전체 목표 상한|진입|
|---|---|---|---:|---:|---|
|1-n|정상 무부하(외부 재생·의도적 웹서핑 없음)|52→72→480→4800|4×60=240s|180s|통합 소스/사전 기준 검토|
|2|YouTube+웹서핑|동일|4×180=720s|180s|1차 전체 완료, artifact 동결|
|3|실제 foobar+oxmuseEngine DSD512+웹서핑|동일|4×180=720s|180s|2차 전체 통과|

기본 28분, 보완 상한 포함 37분(7/15/15); 1차 반복당 기본4분+필요 보완 최대3분. 빌드/설치/전환/안전복구/오프라인 분석 별도, 시간 보장 아님. 1-n마다 원인·가설·대상 모드·성공/보존 지표·비용 기록, 단일 신규 driver/tester 빌드 각1회 및 서명1종. 모든 4모드 시험과 영향 범위 보완을 수행. 무근거 반복 금지. 1차 필수 전체 PASS 및 고도화 실익 종료 후 source/binary/runner 동결. 2/3 재빌드 금지; 수정 필요 시 1차 복귀 및 선행 증거 재확립. 합성 PCM 정상 시험과 의도적 fault 분리, 첫 필수 FAIL/HOLD 안전 중단/복구, 누락 PASS 금지. 독립 통합 승인 1회.

## 2. 기술 선별 및 소스 변경 범위
|기술/실험|근거|선택/기각 및 적용|
|---|---|---|
|STEP04 직접 OUT_DIRECT/MDL, prepost, 원본 복사1회, ABI v1|[STEP04 승인](../STEP04/FINAL_INDEPENDENT_REVIEW_KO.md)|공통 보존. branch13 간헐 fault OPEN; 성공만으로 종결 금지|
|1ms 선언|[HQ03](HQ03_CONTRACT_SWEEP_RESULT_KO.md), [FIX](MINIMUM_PERIOD_CONTRACT_FIX_KO.md)|전모드 10000HNS 유지; Windows 보고/협상 별도|
|R5.2 lowFrameCandidate|[R5.2](R52_CLOCK_RESULT_KO.md), source 7b933bdb447f37055ef82d9d49b01ed0c0976ecb|48k16 stereo 52의 wake excess cap4000HNS, guard7500HNS, debt repay T/8 및 저프레임 rebase 범위 유지. 다른 포맷에 임의 확장 금지; 실제 범위 및 가설 검토|
|72 및 일반 frame 경로|[HQ01](HQ01_FRAME_SCREEN_RESULT_KO.md), [HQ04](HQ04_RATIONAL_FRAMES_RESULT_KO.md)|L/M/HQ 일반 spacing/catch-up/debt 경로 보존; 72의 10s와 480/4800의180s 결과 구분|
|수신기 priority|[R6.2](R62_RECEIVER_RESULT_KO.md), [R64](R64_TIMELINE_RESULT_KO.md)|NORMAL/Pro Audio/7 actual credits 채택. HIGH 개선 미재현, OS tuning/wake 원인 단정 금지|
|확장 packet|HQ02-B/HQ04|19200B 연구 cap은 최종 multi-format cap 아님. F-02에 따라 최소 필요 상한 제안, 사전 검토|
|추가 frame/계약 탐색|설계 FIX|49/sub-ms/16ms 및 중간 frame 후보 미채택. 52/72/480/4800 유지|

HQ04 8d6f91a1c6815b6471c8703247e6ca892c1bafe7와 R5.2 비교: 제품 44개 blob 중 PcmDelivery.cpp/측정기만 차이, StreamEngine.cpp/.h 및 Device.cpp 동일. 제품 개발 HEAD와 HQ04 차이는 PcmDelivery.cpp/.h, StreamEngine.cpp/.h, PcmStep04Test.cpp; 제품 정상 경로 보호/EOS/종료/권한 회귀 대조 후 통합. 준비 branch codex/e02-unified-four-mode-load @4fade9e35b0dc4336e7ca99f02f0adce6136a648은 tester 52/72 180s 허용 변경만 있음; 통합 후보 미완.
|파일|실제 필요한 변경/검토|
|---|---|
|Device.cpp|1ms 유지(변경 불필요)|
|AudioFormats.h / RenderCircuit.cpp|정확한 18 stereo format 정의/실제 raw pin 등록, 44.1/48 PCM16 기존 유지. 현재 등록 두 종류(331–339); 헤더 기존 정의만으로 지원 주장 금지. 새 항목만 최소 확장, PCM/float GUID, rate/avg/align/container/valid/mask 대조|
|StreamEngine.cpp/.h|R5.2/HQ04 통합, 실제 format admission/packet alignment/cap, overflow/page-rounded MDL 사전 할당, lifecycle/epoch/low-frame 조건 회귀. 정상 RT 경로 확장 금지|
|PcmDelivery.cpp/.h|정상 direct copy/권한 및 state machine 보존, cap/credit/retained 계약, cap 초과 명시 실패, EOS valid length 및 cleanup/ownership 회귀. 소스상 map 사전 확인과 payload copy 확인|
|PcmContract.h / PcmClient.h / PcmReceiver.cpp|ABI v1 96B 불변, 동적 GET_CAPS 소비 경로 실제 검증; PcmClient.h cap≤1MiB 지원 및 prepare 동적 크기 계산 확인. 하드코딩된 소비자 여부 추가 감사, 필요 최소 수정만|
|SaveData.cpp/.h|기존 합성 P1 ETL chunk8192B 유지, 최대 packet reassembly/overflow 검증; 제품 trace 제외 유지|
|PcmStep04Test.cpp 및 기존 runner|기존 측정/토큰/원자료 형식 재사용. 현재 explicit frames는 48k16/10·60·일부180s에 제한, cap19200 3군데 고정 및 normal STOP만 실행. 실제 mapping/3s, lifecycle 명시 시나리오, cap 검증, 단계 자동 gate·deadline·부하 기록 최소 확장. 새 계측기/가짜 EOS 금지|

실제 구현 변경 리스트/선별표는 source diff로 고정해 검토에 제출. 현재 계획 외 코드 변경 없음, 완성 runner 없음.

## 3. F-01 모드 매핑 및 B 포맷 시험
DSDPCM 상위 [운용 목적 및 총지연](https://github.com/jjh212/DSDPCM/blob/6d764b81d9d4939f5df867720255d87e59a9eb22/R%26D/SoundDevice/OPERATING_MODES_AND_LATENCY_TARGETS_20261209_KO.md)은 native source rate/precision 추종과 공유 Float32 요구, 44.1/16 및 192/24 연구를 명시. 기존 통합 지시 18조합을 우선 요구로 채택; 실제 최종 소비 앱의 전체 format 목록/통합 API는 아직 확인되지 않아 요구 대조 HOLD, 추가 포맷 임의 확대 금지. 현재 48k/44.1k PCM16 등록 외 미확인(등록≠실측). mono/multichannel/64float 및 표 외 포맷 보장하지 않음.
매핑 제안: Tref=F48/48000, Ftarget=floor(F48×rate/48000+0.5), 정수 half-up, 요청 HNS=round(10^7×Ftarget/rate), 실제 협상 Factual 및 주기/편차 기록. 정확한 48k FIX 변경 금지. 48k 외 목표 반올림 오차 ≤0.5 frame; 실제 Factual≠Ftarget이면 모드 보장 HOLD(명시 오류/증거, 안전 종료), 자동 silent fallback 금지. ACX/OS alignment로 다르면 실측하고 승인된 매핑 정책 별도, 무단 모드 변경 금지. 포맷/모드 변경 STOP/drain/close→새 stream/handle/ARM/epoch/seq0. 제품 모드 요청·선택은 소비 측 계약 연동 범위, 임의 kernel DSP/UX 추가 금지.
|Rate Hz|U|L|M|HQ|
|---:|---:|---:|---:|---:|
|44100|48|66|441|4410|
|48000|52|72|480|4800|
|88200|96|132|882|8820|
|96000|104|144|960|9600|
|176400|191|265|1764|17640|
|192000|208|288|1920|19200|

B00 48k PCM16은 각 단계 A의 네 모드 재사용. B01~B17 각3초, 각 부하 단계 동일 매트릭스. 아래 조합은 대표/저지연 경계/최대 용량을 중복 없이 포함한 제안이며 모든 72 조합 PASS 주장 아님.
|ID|Rate Hz|Container/valid|Encoding|Mode|Target frames|Payload B|Signal s|
|---|---:|---|---|---|---:|---:|---:|
|B01|44100|16/16|PCM|U|48|192|3|
|B02|44100|32/24|PCM|M|441|3528|3|
|B03|48000|32/24|PCM|U|52|416|3|
|B04|88200|16/16|PCM|L|132|528|3|
|B05|88200|32/24|PCM|M|882|7056|3|
|B06|96000|16/16|PCM|U|104|416|3|
|B07|96000|32/24|PCM|HQ|9600|76800|3|
|B08|176400|16/16|PCM|L|265|1060|3|
|B09|176400|32/24|PCM|M|1764|14112|3|
|B10|192000|16/16|PCM|U|208|832|3|
|B11|192000|32/24|PCM|HQ|19200|153600|3|
|B12|48000|24/24|PCM|L|72|432|3|
|B13|48000|32/32|PCM|HQ|4800|38400|3|
|B14|48000|32/32|FLOAT|M|480|3840|3|
|B15|96000|24/24|PCM|L|144|864|3|
|B16|96000|32/32|PCM|HQ|9600|76800|3|
|B17|96000|32/32|FLOAT|HQ|9600|76800|3|

B01~17에서 실제 IsFormatSupported/Initialize/GetBufferSize, P1/P2/P0 payload/metadata/sequence/epoch, STOP/drain/자원회수, QPC timing/resource를 기록. 포맷 등록 실패=미지원, 근거 누락=미검증 HOLD, 요구 포맷 미충족은 필수 실패. 대표 경계 외 mode×format은 동일 공통 경로/산술 증거와 별도 미검증 표시. 3초 결과를 장기 성능 보장으로 사용하지 않음.

## 4. F-02 cap 제안 (승인 필요)
최대 지원 후보 192kHz stereo32/24-in32 HQ100ms: 19200 frames×8=153600B payload. v1 header96, exact RECEIVE153696B, 8 credits retained1229568B; 7 credits1075872B. ACX 4KiB page 가정 packet당 ceil(153600/4096)=38 pages=155648B, 2 packets311296B(메타/MDL 별도), 실제 PAGE_SIZE/packet count/MDL 확인. 기존 연구19200B/154368B 대비 비용 공개; 고정 최대 cap이면 저모드도 해당 request buffer 비용을 부담하므로 실제 resource 비교. cap 제안은 목표 mapping 최대값 기준, 실제 협상이 초과하면 HOLD/명시 실패. 무단 여유 확장/분할/절단/재샘플링 금지. 검증: B11 실제 최대 packet/GET_CAPS/RECEIVE length 및 7/8 credits, C-07 oversize/wrong length/9th credit reject, source admission/overflow 및 MDL offset range 소스 감사; RT copy1, RT allocation/I/O/consumer wait0, pre-mapping. 최대 cap 초과 실제 협상 가능한 경우 안전 명시 거부/FAULT 검증, 못 만들면 소스 경계 증거와 미실측 HOLD 분리. 실제 consumer 호환성 및 cap 승인 전 제품 계약 변경 금지.

## 5. F-03 보완 사이클 자동화 (각 단계)
|ID|시나리오|기대 관측/판정|
|---|---|---|
|C01|B01~17 정상 open/ARM/start/stop/drain/close, 최소3회 restart 및 모드/format 전환|새 session/epoch 및 seq0/first0, 정상 terminal5/3 또는5/2(실제 trigger), accepted=published, pending/inflight0, stale record0|
|C02|실제 ACX full EOS|유효 full packet, 단일 EOS, state4/reason1, 이후 신규 record0|
|C03|실제 ACX partial EOS|block-align 유효 길이, 정확 prefix, 단일 EOS/4/1, stale tail0|
|C04|실제 ACX zero EOS|0 bytes/0 frames record 1개 및 정상 metadata/seq,4/1, 추가 PCM0|
|C05|STOP/drain 반복, close/reconnect 및 재-ARM|정확 prefix, 단일 completion, terminal 안정, 새 핸들 및 session|
|C06|pending cancel 및 의도적 credit 소진|정확 prefix; 실제 취득 packet 취소 시6/14, no-credit6/4; 취소 경쟁 합법 완료/취소 분기 계약대로, fault를 정상 PCM으로 변환 금지|
|C07|잘못된 version/length/session/state, cap/credit 초과|명시 I/O 오류, PCM0, 정상 허용 상태/카운터 보존, resource 회수; source cap 초과는 admission/명시 fault|
|C08|안전한 power/release/remove 경계 및 복구|reason11/13 또는 I/O 접근불가 명시, 정확 prefix, 단일 완료/잔여0, 실제 reconnect. 기존 유효 동일 경로 근거 우선; 안전 불가 HOLD|
|C09|D-STEP04-09 branch13, D-STEP04-02/03, D-STEP02-01 개별 추적|기존 실패/원인/수정 diff, 동일 경로 재현/정상·의도적 전환 근거, 단순 무발생으로 종결 금지|

기존 tester 543–580 WASAPI ReleaseBuffer(o.n,0) 및 명시 zero tail 뒤 Stop; 이는 ACX EOS flags/partial/zero 실증 아님. 현재 44개 제품 트리에 별도 실제 EOS producer 확인되지 않음. 기존 계측기에 실제 제출을 유발할 지원 경로 있는지 소스/현장 API 검토. 실제 ACX SetRenderPacket 관측에서 flags/length 확인되지 않으면 C02~04 HOLD; diagnostic 직접 함수 호출/가짜 EOS/무음 tail을 실제 EOS로 승인 금지. cancel/credit invalid는 기존 PcmClient.h IOCTL/OVERLAPPED ownership 경로 활용하여 실제 호출/완료 관측하는 시나리오 확장; 보호 우회 금지. wrap은 소스/기존 유효 근거만.

180초 전체 목표 예산(계획값, 미실측): 시작/신원/종료 기록10s, B17×6s=102s(신호51s+전환/측정기51s), C01/C05 B와 겸용, C02~04 3×7=21s, C06~07 2×12=24s, C08/회수·마감23s(안전한 유효 근거 재사용 전제), 합계180s. 실제 단계별 stopwatch 및 scenario start/end/attempt/pass/hold 기록. 정상 A 사이에 삽입 금지. 기존 runner 정상 경계 시간/ETL 후처리 포함 실제 구현 검토 전 시간 충족 미확인. 단계별 순서 A4→B01~17(각 종료에 C01/C05 병합)→C02~08→gate; C09 및 정적/오프라인 검토는 별도. 절대 deadline에서 새 시나리오 시작 금지, 실행 중이면 안전 STOP/drain/복구 우선(강제 종료/데이터 폐기 금지), 남은 HOLD. 시간 때문에 scenario 생략 PASS 금지. 추가 사이클 별도 근거 검토. 각 2/3 부하 아래 B/C 실제 필요한 항목 반복, 부하 무관 source 근거만 재사용. 장치 전원/제거 안전 조건 불충분 시 HOLD, 위험한 강제 제거 금지.

## 6. F-04 사전 합격 기준 제출 (제안, 승인 전 현장 실행 금지)
공통 절대 gate: P0 가능한 전수 기준 signal/tail, P1/P2 byte/metadata/seq exact100%, 디지털 잔차0, 변형·누락·추가·중복·역순·정상 fault·timeout·불연속0, >2T 0, ETW lost/malformed0, 정확 terminal/ownership/잔여0. 의도적 fault는 사전 정의된 state/reason/prefix/cleanup을 요구. 48k 모든 A의 performance 게이트:
|Mode|T01 P50/P99/MAX ms|T12 P50/P99/MAX ms|T02 P50/P99/MAX ms|Jitter P99/MAX ms|Abs ppm|Phase P-P ms|
|---|---|---|---|---|---:|---:|
|U 52|3.1/3.5/4.1|.10/.50/1.0|3.2/4.0/5.1|.6/1.0|20|6|
|L 72|3.1/3.5/4.1|.10/.50/1.0|3.2/4.0/5.1|.6/1.0|20|6|
|M 480|20.1/20.5/21.1|.10/.50/1.0|20.2/21.0/22.1|.6/1.0|5|2|
|HQ 4800|200.1/200.5/201.1|.10/.50/1.0|200.2/201.0/202.1|.6/1.0|5|2|
U/L 기존 T01/T02 및 공통 T12/jitter 유지. M/HQ T01/T02는 F-04 검증자 제안 2T+여유 채택 요청(기존 목표 대체 승인은 아직 없음). 기준 P50/P99/max 경계 실측, P99/max jitter .6/1.0 유지: HQ04 480 .6393,4800 .677 P99는 FAIL 후보로 선행 개선 필요. HQ04의 M/HQ 180s T01 P99 20.4997/200.4821, T02 P99 20.5822/200.5957 근거. 절대 ppm/phase는 구현자 제안 연구 합격한도: R62 NORMAL60s 52 abs9.2437ppm/phase4.0193ms, R52 60s abs6.4102ppm/phase4.9397ms; U/L 20ppm/6ms 임시 여유(72 장기 근거 부족), HQ04 M/HQ 180s abs.603367/.136187ppm, phase1.0084/.9382ms; M/HQ 5ppm/2ms 임시 여유. 60/180s의 endpoint estimator 차이 및 sample count 보고. 승인 전 강제 제품 수치 아님. Drift 한도 = abs ppm×실측 명목 span(ms)/10^6, rate·drift 부호와 phase 시계열 같이 검증. 이전 10s 52 ppm56.177 및 >2T 사례 숨기지 않음. 48k 외 B/C 3s는 정확 협상/무결성/안정성 절대조건, timing/resource 관측; 성능 long-run 보장 아님.
2/3 A는 동일 절대 gate 및 승인된 상기 성능 한도를 적용. 1차 동결 baseline 대비 제안 회귀 조사 트리거: P99 jitter 증가>0.10ms(4800 기존 .5878→.677 범위 .0892), max jitter 증가>0.26ms(4800 .6595→.9136 차 .2541), P99 T12 증가>0.10ms(공통 .50 한도 별도), phase 증가>1ms U/L(R52/R62 52 차 .9204), >.25ms M/HQ(HQ04 range 및 보수적 제안), abs ppm 증가>10 U/L/>2 M/HQ(공학적 제안, 장기 동등 근거 부족). 비교는 동일 경계/명목 span 및 부하 조건 차이 명시; 조사 트리거는 자동 FAIL 완화 아님. 승인된 절대 한도 초과 FAIL/HOLD 원인 분석, 트리거 초과는 불합리한 성과 손실 여부 검증 판단. CPU process delta/core-normalized, WS/private, 가능한 kernel pool/MDL 실제 증거, credit/retained/peak/종료 회수, RT copy1 및 no RT allocation/I/O/wait. 0 delta=미관측, CPU 절대 예산 미확정; 동일 조건 비교와 누수0/불필요 증가 없음, 차이 근거 없으면 HOLD. phase/ppm/상대 회귀 수치 및 M/HQ 지연 대체는 검증자 승인 요청; 일정 범위 내 추가 개선 실익 없는 경우도 임의 PASS 금지.

## 7. F-05 전수 대응 및 증거
|요구|ID|원자료/판정|
|---|---|---|
|STEP05 A 지연/품질/자원|S1-n.A-U/L/M/HQ|P0 submits/P1 ETL/P2.bin/Timing/Clock/Resources/Negotiation/DevicePeriod/Boundary/terminal, 동일 boundary T01/12/02 및 gate|
|STEP06 B 포맷/모드/용량|S*.B00~17/C07|actual format+frame+cap+epoch+raw compare; 지원/미지원/HOLD 목록, 매핑표, MDL/IOCTL/contract audit|
|STEP07 C 지속/부하|S2/S3.A-U/L/M/HQ|180s 연속 signal, actual external output/playback/interaction evidence, baseline regression|
|STEP07 C 전환/오류/회수|S*.C01~09|actual I/O status/state/reason/sequence/prefix/completion/resource/restore 및 prior defect evidence|
|D 독립 검증|D01~03|D01 source/tree/blob/build/runner/signer/SYS-INF-CAT identity, D02 manifest/raw replay P1 ETL/P2/P0 plus per-ID results, D03 F-01~05 traceability/remaining/approval|

기존 증거 재사용 목록: STEP04 최종 승인(44/44 blob 및 공개 전사, 원 ZIP 접근 HOLD, branch13 OPEN), R5.2/R62/R64 52 최적화/우선순위 근거, HQ01 52/72 각10s, HQ03 1ms 선택, HQ04 5×180s 비교. 모두 기술 선택/기준 수치로 재사용; 변경 최종 artifact/새 포맷/각 부하의 필수 실제 시험 대체 불가. 기존 raw ZIP SHA 및 manifest는 각 결과 문서 링크 보존. 원 ZIP 사용자 파일에서 접근 가능하면 독립 검증자에게 read-only 공유 경로(권한 확인 후 실제 열기/manifest hash 확인) 제공, P1 ETL 독립 decode 및 P2/P0 재현; 접근 제한 지속 시 D02 HOLD, 재생성 목적 재실험 금지. 합성 신호만 ETL/P2 저장, 호스트 민감 로그 최소화 및 공개 Git raw 업로드 금지. 결과 CSV는 stage/iteration/testID/expected/observed/evidence-path/SHA/result/reason/reuse-id, FAIL/HOLD/SKIP 명시. signed/unsigned SYS INF CAT tester runner compiler source identity, exact install/live endpoint 및 recovery log/manifest. 원본 제품 복구/격리 호스트/기존 test signer 유효성+30분 복구 여유/전환 포함 사전 확인; 기존 보안/전원/기본 장치 변경 금지.

부하 시작·종료 2회 환경 확인 및 동일 외부 영상/해상도/장치, DSD512 실제 D2R 출력 표시/engine output evidence 및 연속 구간/중단 기록. 웹서핑 가능한 동일 활동 패턴 기록. 프로세스/CPU 증거는 실제 DSD 출력 증명이 아님. 각 단계 자동 실행, 보완은 동일 부하 유지, 동일 빌드 해시 검증; 사용자 환경 전환 최소, 결과 보존 및 안전 복구 자동화. 2/3는 별도 재생 장치 부하이며 실제 앱 취득/공유/독점 호환성은 STEP08. 엔진 DSP/DAC 아날로그 제외.

## 8. 상태 및 검토 요청
F-01~05 계획 보완 제출. 18포맷의 최종 소비 요구 대조·실제 EOS 지원 경로·cap 및 성능 한도 승인·기술 선별의 완성 소스/runner diff·180초 실행 가능성·독립 raw 접근 미완. 제품 소스 및 성공 브랜치 미변경. 이 문서는 실행 가능한 패키지가 아니다. 검증자에게 수정계획/제안 기준/범위 검토 요청. 현장 실행 HOLD, STEP08 선행 금지.
