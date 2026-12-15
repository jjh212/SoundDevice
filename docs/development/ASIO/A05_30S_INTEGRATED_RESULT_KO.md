# ASIO A05 — A-T01 PASS, 실제 앱 A-T02 정상 공급 관측 및 PCM 비교 OPEN 독립 검증 요청
[English](A05_30S_INTEGRATED_RESULT.md)

2026-12-15 KST · 구현자 · [정정 지시](A05_30S_EXECUTION_CORRECTION_KO.md) · [준비](A05_30S_CORRECTED_PREPARATION_KO.md) · [적응형 채택](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md).

## 1. 신원 및 실행
Full/Review archive 직접 SHA256 일치, libarchive 전량 추출 각각97/94파일, 98022475/5291215B. 내부 manifest96/96 실제 길이/해시 일치, 공통 manifest 대상92/92 및 manifest 자체 동일. 보유 후보17/17·관찰기6/6 source hash 직접 대조 일치, 실행기 및 WAV 직접 SHA256 일치. 현장 기록 동결 DLL 전후 동일, 측정기 identity 동일, ProductBuildPerformed=False(바이너리 원본 직접 재해시 아님). Windows10.0.26300.0, i9-10900K/20 logical, 15:22:04.8779489~15:25:20.2030032 KST, 외부 인위 부하 없음. Configure/BuildObserver/WindowTest/Fixture/AT01Reference30/Observer exit0, 기존 C4324 warning, 변경된 Release-safe WindowTest PASS. 정상 소유권 해제 및 임시 등록 정리 확인 기록. 결과 True는 관측 종료이며 전체 P01 인증 아님.

## 2. A-T01
48k 실제 H=S64 PCM32LE stereo type18, 30.0068432초, 1440448f/22507 single record/span. P1/P2 raw 두 개 전량 독립 결정적 token NumPy 생성과 byte exact; P0 생성 메타 및 결정적 기준(별도 raw 없음), generation/half/position/sequence/frame/epoch/proof/QPC/span 대응 확인, one span/offset0/flags0, stop0/child0/fault0/normal terminal1. 실제 steady P1/P2 47999.938840/47999.892291Hz, 정상 시간축 및 최종 부채0, P01 PASS. 자동 30초 실행, 설계자 조작 없음. 독립 명시적 completion reference host 범위.

## 3. A-T02 실제 경로와 관측
실제 foobar2000 2.25.8.0(DarkOne x64 실행본, UI PID12644), 사용자 제출 스크린샷의 실제 표시 ASIO+DSD : DSDPCM (Sound-Device). 기존 안내 ASIO: 접두가 현장과 달랐으므로 정정한다. 설치 후보2.24.6.0과 실제 실행본 구별. 인증 producer PID20428, 실제 foo_out_asio+dsd/ASIOhost64.exe, expected_module_seen=1 및 동결 DLL 정확한 경로 기록. 자동 endpoint/session 조회 성공, 기본 multimedia/console Acer X34 P(AMD HDMI), communications DualSense; DSDPCM 기본 출력 아님. 10회 during snapshots 및 전후 route 기록에서 active WASAPI render session(state1) 미관측, foobar UI의 inactive(state0) 세션만 관측. snapshot 사이의 모든 순간 미혼입 보장은 아님. 기본 출력 수동 변경 없음.

실제 협상 **44100Hz H=S128 stereoPCM32LE**, 강제 변경 없음. epoch1 전체1510528f/11801 records, P1 first→last34.2466771초, prefill1/explicit completion11800/prior-half0/terminal-proof0. 실제 PCM 감지 자동 시작, window seq3..10340, 10338records/1323264f inclusive, first P1 QPC144984754730→145284781564, QPF10MHz, 실제30.0026834초. 전체 P2 raw 길이12084224B 검증, window10586112B 직접 hash. 모든 record 연속 seq/first_frame, rate/H/frames/epoch/frequency/flags/proof 및 P1≤P2 확인. 원자료에 기록된 publication_to_p2_copy_and_spool_ok=1, record_shape_and_spool_ok=1, data_write_mapping_denied=1, terminal1/normal1; 정상 stop 이후 자동 정리. 독립 원본 P1 raw 없음. 실제 호스트 explicit completion 증거, S=H 정상 공급 및 정상 시간축 확인. P1/P2 >2T0/0. 별도 포맷 전환/재시작/reset 미발생 OPEN.

## 4. 기준 PCM 비교 OPEN 및 제한
생성 WAV 실제 48kHz 16bit stereo 300초, 14400000f, SHA 일치. 실제 앱 협상 44.1kHz로 달라 Fixture_Session_1 exit1, 파일 FixtureComparison.txt에 result=OPEN, reason=window/rate not applicable. **비교 실패/PCM 변형 검출이 아니라 동일 rate 조건이 성립하지 않아 전수 비교 자체 미수행.** 실제 WAV 선택/앱 내부 변환의 원인 확정 불가. 제출 P2 window의 모든 sample 하위16bit=0(실제 32LE container 확인 범위), 진폭 원본과 다름; 다른 신호/앱 설정/변환 등 원인은 미확인. 전송 publication→P2 exact는 observer의 ACK 전 비교·spool 기록이며 독립 P1 PCM 원본 전량 비교의 대체 아님. 실제 앱 P0 완료 시각 및 독립 P1 raw OPEN, T01/T02 미산출. 전체 P01 PASS로 표기하지 않는다. A-T02 실제 ASIO 경로/30초 시간축/단일 레코드/정상 terminal은 PASS, media→P2 및 독립 P1→P2 exact OPEN.

## 5. 전수 계측
기존 P02~06 정의 사용. A-T01 steady prefill 제외, all-gap >2T/max; A-T02 정확히 지정 window 내부 gap/phase/fit/T12, 포함 endpoint frames와 간격 기반 rate 계산 구별. A-T02 CPU는 실제 window 내부 유효29 samples/process (28.037868초 span), observer21168=.008359%, producer20428=.192262%, 실제 UI CPU 포함하지 않음; 20 logical 기준, memory sampled. A-T01 32 samples/process. T12는 전달 계측이며 물리 출력 지연 아님. 조건별 rate/H 차이가 있어 직접 우열 결론 없음.
| Metric | A-T01 reference | A-T02 actual app window |
|---|---:|---:|
| Actual rate / H=S |48000 / 64|44100 / 128|
| Nominal period ms |1.333333|2.902494|
| Actual seconds |30.0068432|30.0026834 (first to last P1)|
| Frames / records |1440448 / 22507|1323264 / 10338 (inclusive endpoints)|
| P1/P2 observed Hz |47999.938840/47999.892291|44100.588683/44100.490494|
| P1/P2 fitted Hz |47999.992758/47999.985099|44100.035353/44100.034817|
| P1/P2 >2T |1/1|0/0|
| P1/P2 sum excess >2T ms |.164533/.184533|0/0|
| P1/P2 gap p50/p95/p99/max ms |1.3239/1.72798/1.886376/2.8312; 1.3213/1.72878/1.895892/2.8512|2.9025/3.26904/3.475496/3.8321; 2.9026/3.27272/3.48402/4.4235|
| P1/P2 abs jitter p50/p95/p99/max ms |.1851667/.4397/.6113227/1.4978667; .1863667/.4444333/.6196653/1.5178667|.1206057/.4708057/.6271264/.9301943; .1218057/.4756966/.6386624/1.7915943|
| P1/P2 gaps <T/2 |0/24|0/1|
| P1/P2 end phase ms |.038233/.067333|-.400500/-.333700|
| P1/P2 max abs phase ms |1.501233/1.546733|.589845/1.392673|
| T01 p50/p95/p99/max ms |.0003/.0007/.001/.0181|OPEN|
| T12 p50/p95/p99/max ms |.035/.0693/.089485/.4462|.0111/.046645/.067789/1.746|
| T02 p50/p95/p99/max ms |.0355/.0698/.0898/.4467|OPEN|
| Combined sampled CPU % all20 |.348879|.200622 (observer + ASIOhost64 only)|
| Host/consumer WS/private max MiB |31.82031/22.38281;22.59375/18.35938|13.17969/3.57422;8.30859/4.29297|
| R3 peak/end debt ms |.8404/0|OPEN (no in-process stats)|
| PCM reference/normal terminal verdict |PASS|publication copy/shape/normal PASS; independent raw P01 OPEN|
A-T01 R3 planned/entries22506/22506, overdue3, extensions139, repayments16, repaid22066ticks, peak8404/end0, max wake late14906; wake cap5000/on1666/off833, estimate/peak3702/4981, lead/peak3702/4981, first/compensated22506/22502, samples22505/clipped9762, early/guard0/0, maxExcess18092, tailWait8928/tailTicks12017152/maxTail4434, QPF10MHz. A-T02 in-process R3/wake stats OPEN.

## 6. 검증 요청
A-T01 P01 PASS. A-T02 관측 범위 정상 공급 PASS, 필수 PCM 원본 비교 OPEN이므로 A05 전체 완료 승인 요청이 아닌 잔여 판정 요청. 기존 성공 A-T01 재시험 금지, 신규 제품/후보/부하 없음. 기준 media rate 일치 및 실제 앱 설정/원본 접근 범위에 대한 최소 후속 조치가 필요한지 검증자 판단 요청. 실제 UI 안내의 ASIO+DSD 정정 및 44.1k 협상과 기준 WAV 불일치는 구현자가 책임지고 기록한다. A06/T03 진입 보류. 제품 수정 없음. 원자료·제한 소스 비공개.
| Artifact | SHA256 |
|---|---|
| Full archive |74ed7fafcb8516cb3586249408c9de815aefa6c847c45837ac47db81b66b48a7|
| Review archive |13315420d351529121c483eff10bc29963c623ba6dfbaa1534f1545ecb10b46f|
| A-T01 P1=P2=independent reference |a3bfe7259ca6f55cd3b0b4d6a58ff59863d89a7587d1d906973d2bd0b2349864|
| A-T02 full P2 raw |1b6ce534611ef0b1790e4ee1c6151d1bda8e0ae25e9a78fc757bb089ab4f1181|
| A-T02 window P2 raw |4ed06c846f36d302227acda932d09f0bf4c73bdd783fb9a30311c9a5593e87c3|
| Generated WAV |36a1be47fe60b04aa92ee9a259af8af56189a8f1a5ceb466ea5b08a058acbb32|
| Runner |e94145d5f582110a85df82dac40c71215db3dc9f670de3fe69a02485a50f393d|
| Adopted DLL before/after (field report) |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
| MeasureHost (field report) |bd116408e73349e174ccf7a7f5735c716baf3a09105bef7ec884a57b48f6f465|
| MeasureConsumer (field report) |40176b7af40b414e544c81acb8f1831d3dde2ae3e7dfddcec3848b33a658a260|
| AppObserver (field report) |9dea70a7cd7e47ad2dc4716b26a94cd53261f32cb2840c2b8c553a561d569ceb|
| WindowTest (field report) |648eadf1bbcd7dc574cfdfc26972d76db2a927cc1e52eef33d0f92b59ccb2a4a|
