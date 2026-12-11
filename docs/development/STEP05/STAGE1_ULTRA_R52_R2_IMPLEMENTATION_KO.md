# STEP05·06·07 — U01-R2 기존 R5.2 경로 보존형 수정 완료 및 독립 사전검토 요청
[English](STAGE1_ULTRA_R52_R2_IMPLEMENTATION.md)

2026-12-11 KST. 구현 승인 범위 내 소스 최소 수정 완료. 실측 승인 아님. 기존 비교 승인 소진.
[Directive / 지시](https://github.com/jjh212/SoundDevice/blob/dddc7c9f82eeb94716776b178b931103d858591b/docs/development/STEP05/STAGE1_ULTRA_R52_DRIVER_COMPARISON_REVIEW_KO.md)
[Product diff / 제품 변경](https://github.com/jjh212/SoundDevice/compare/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e...1cc792f2c234e2e0985143571127f1b17b3d6677)
[Static source identity map / 소스 대응표](STAGE1_ULTRA_R52_R2_SOURCE_MAP.csv) · [Static matrix / 정적 조합표](STAGE1_ULTRA_R52_R2_MATRIX.csv)

- Driver candidate: 1cc792f2c234e2e0985143571127f1b17b3d6677; StreamEngine.cpp blob 72687caad42fb6980bbd19eb1e9237b4088641b8; StreamEngine.h blob 15280ded54dece7d834ba374558be8cbf8e0f037.
- Tester source: f9db0a61f6a49137d9bf96bfddc85d07f9eae78e; PcmStep04Test.cpp blob 39020080957d44d3c49fd900e399be376ce4ba6b; prior U01 executable SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.
- Existing full Stage1 runner: 6b03449369357f2b77fe5f5b418cf4c1b65aab15, Run_Integrated_60_180_180.ps1 blob 9e60c6b344728fc9cfddf8911ac7b06f2e06dfd0. Locked retest runner 0f2c2e65ad6f74067ed76cab80b10ea91fe98efe blob fb5e935ed1c73c29b9df45d6c4084f8975079f0e; comparison runner b844f81a76ec5fddcb9dfa0103f2e19aba83aba3 blob e4e51811b67d863b3989e3dfd3e2ff073a590491. No runner changes this round.

## 1. 구현 및 자체검수
인수 연구 HEAD aebea07fbbe481e51e5a219171d5009eaea3f522. 제품 44개 중 42개 byte-identical, StreamEngine.cpp +12/-11, StreamEngine.h 주석만 +2/-2. R5.2 기존 driver의 원래 bytesPerSecond==192000 및 packet208/196/192 조건을 ScheduleNextPass에서 직접 우선 적용. legacy true면 cached bool 평가에 의존하지 않으며 wake도 기존 packet!=192를 직접 적용한다. 확장 캐시는 allocation의 MDL 검증·formatValid·8 rates/5 representations·stereo·align·period>=10000HNS·비례 52 mapping을 유지하되 기존48k16을 제외. 두 캐시 값은 확장에서 동일하게 true, FreeRtPackets 기존 reset 보존. formatValid는 StreamEngine.cpp 기존 format 초기화의 blockAlign/avgBytesPerSec 검증을 사용. 원래 byte predicate에 신규 format gate를 삽입하지 않음(기존 성공 경로 보존). 명목 지원 형식에서는 192000B/s 일치가 오직 48k16 stereo이며, capture(m_DeferRenderCatchup=false)에는 양 경로 미적용. 기존 750us floor/400us wake cap/EWMA1/8/debt1/8T/callback guard 및 RUN 초기화, PcmSubmit, PcmPublish, 타 mode, PcmDelivery/ABI/cap/consumer, C06 tester 전부 불변. RT allocation/I/O/wait/copy 추가0; 계측 변경0. 기존 형식 분류 외 시간 수식 변경0. 
## 2. 정적 대응표
기존 지원 5표현 PCM16/16,24/24,32/24,32/32,float32/32 각각 아래 모든 rate/mode 적용. CSV 160행 + legacy 3행은 실제 새 조건의 산술/boolean 대조 결과(실제 OS 협상·실측 아님). 40 Ultra 중 legacy48k16/52 1개 direct, 다른 39개 cached extension, 120 non-Ultra 모두 false. capture gate false. legacy48/49/52 각각 floor 적용 yes/yes/yes, wake false/true/true; 44.1k16/48 packet192B에서 bytesPerSecond176400이므로 extension true, wake true. 기존 cache가 false여도 direct legacy48/49/52 조건은 그대로. invalid extension은 기존 formatValid/alignment/allocation/period gate에서 false; 이 결과를 제품 runtime PASS로 간주하지 않는다.
| Rate Hz | Ultra | 72 ref | 480 ref | 4800 ref |
|---:|---:|---:|---:|---:|
|44100|48|66|441|4410|
|48000|52|72|480|4800|
|88200|96|132|882|8820|
|96000|104|144|960|9600|
|176400|191|265|1764|17640|
|192000|208|288|1920|19200|
|352800|382|529|3528|35280|
|384000|416|576|3840|38400|

## 3. 시간 보정 원자료 분석(변경 없음)
기존 첨부 U01 재시험 ZIP 및 이전 driver+U01 tester 비교 ZIP의 A_52 Boundary.csv/Submissions.csv/P2_observations.csv 직접 재확인. 10MHz QPC, P1 signal rows 및 pre-ReleaseBuffer 제출시각을 순번으로 대조(초기 두 preroll 제외, zero-tail 제외); callback return/lock wait 등은 별도 관측 없음.
| 항목 | U01 재시험 prefix | 이전 driver 비교 60s |
|---|---:|---:|
| P1 min/max 간격 ms | .7568/2.3321 | .7568/2.3518 |
| pre-release→직전 P1 최소/중앙 ms | .0471/.7554 | .2325/.9387 |
| 직전 P1 간격 .8ms 미만: 다음 generation margin 최소/중앙 ms | .0471/.7263 (389) | .3155/.7289 (382) |
| B56 added/B55 repaid ms | 599.5459/599.5459 | 518.5162/518.3959 |
| B56−B55 누적 max/final ms | 5.0401/0 | 3.3277/.1203 |
| B53/B11 | 0/1 | 0/0 |
실패 generation margin .0464ms, pre-release→B1 .0518ms; 이전 driver에도 >2T 2회(packet9819→9820 2.1700ms, 21141→21142 2.3518ms). 750us floor는 notify-return 기준이며 P1 간격/제출 여유와 동일하지 않음. 명목 T=1.083333ms, 1/8T repayment 최대 약 .1354ms/packet, guard floor와 명목 주기 차 약 .3333ms. B50은 비교 run 3개만 보존, 재시험 9개; 전 구간 실제 notify-return floor 위반 여부 또는 DPC/lock 지연 독립 확정 불가. Debt 차는 B56/B55 trace 합이며 내부 상태 직접 읽기 아님. 두 조건에서 작은 P1 간격과 margin 위험이 관측되지만 단일 비통제 run, span 차이 때문에 인과 확정 불가. 현재 자료로 floor/debt/lead 파라미터 변경을 정당화할 분리 근거 부족; 이번 변경 이외 시간 보정 대안은 제출하지 않음. P1 ETL 독립 decode 및 다른 과거 ZIP 전수 재분석 미수행.
## 4. 기존 통합 검증 계획(잠금, 사전승인 요청)
별도 A52-only 반복 없음. 기존 Stage1 통합 runner 6b034... 를 기반으로 A52 first, A4 각60s(52/72/480/4800), B39×3s, C01 두 번×3s, 기존 C05/C06_IDLE/C07, C06_NO_CREDIT, C06_ACTIVE_CANCEL 제어3종, 보완 wall-clock240s 상한. 정상45/제어3, 기존 60/180/180 계약 유지. 안전한 성능 미달 기록 후 계속, fault/unsafe/identity/cleanup/deadline 중단·복구. 기존 R6.2/R2 limits 및 >2T0, late0, exact100%, 정상 terminal/cleanup 유지. 일반 실사용 허용, 실제 앱/재생/endpoint/시간/Resources/Context 기록; 무부하 허위 주장 금지. 1ms declaration, 7 credits NORMAL, 기존 tester/측정기와 증거 형식 유지.
기존 full runner는 source=f9db0... 및 과거 무부하 gate를 고정하고 있어 그대로 실행하면 R2 검증이 아님. 동일 artifact retest/단일 비교 runner는 범위가 다르고 사용 승인 소진. 지시의 runner lock에 따라 **현 시점 runner byte 변경/실행 없음**. 독립 승인 후에만 기존 full runner의 driver source/map을 후보로 bind, tester source/map 및 기존 EXE hash를 별도 고정하여 재사용, 일반 실사용 확인 문구/metadata 적용, 독립 승인/고정 runner SHA 및 Windows parser 검수. 기존 안전 preflight/격리/12GiB/signer60분(설치 직전 포함)/실제 signer/catalog/trust/원본 package와 live endpoint/manifest/복구 계약 재사용. 이전 runner의 관련 코드/목표 및 실제 복구 증거는 보존. 새 driver binary/signature, 실제 Windows build/parser/실측 검증은 미수행; 서명 만료 보고 2026-12-12 03:20:06 KST, 기존 gate 실패시 HOLD, 재서명으로 우회 금지. 승인 전 사용자 실행 요구 없음.
C06 미평가, EOS/in-flight/C08/C09/과거 raw HOLD, Stage2/3 잠금, 전체 HOLD. 독립 검증자에게 최소 수정 및 통합 runner 준비·실행 승인 여부 판단 요청.
