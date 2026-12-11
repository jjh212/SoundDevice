# STEP05·06·07 — U01-R2 original R5.2 path preservation implementation and independent pre-review
[한국어](STAGE1_ULTRA_R52_R2_IMPLEMENTATION_KO.md)

2026-12-11 KST. Minimal source change under implementation approval, not field authorization. Prior comparison approval consumed.
[Directive / 지시](https://github.com/jjh212/SoundDevice/blob/dddc7c9f82eeb94716776b178b931103d858591b/docs/development/STEP05/STAGE1_ULTRA_R52_DRIVER_COMPARISON_REVIEW_KO.md)
[Product diff / 제품 변경](https://github.com/jjh212/SoundDevice/compare/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e...1cc792f2c234e2e0985143571127f1b17b3d6677)
[Static source identity map / 소스 대응표](STAGE1_ULTRA_R52_R2_SOURCE_MAP.csv) · [Static matrix / 정적 조합표](STAGE1_ULTRA_R52_R2_MATRIX.csv)

- Driver candidate: 1cc792f2c234e2e0985143571127f1b17b3d6677; StreamEngine.cpp blob 72687caad42fb6980bbd19eb1e9237b4088641b8; StreamEngine.h blob 15280ded54dece7d834ba374558be8cbf8e0f037.
- Tester source: f9db0a61f6a49137d9bf96bfddc85d07f9eae78e; PcmStep04Test.cpp blob 39020080957d44d3c49fd900e399be376ce4ba6b; prior U01 executable SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.
- Existing full Stage1 runner: 6b03449369357f2b77fe5f5b418cf4c1b65aab15, Run_Integrated_60_180_180.ps1 blob 9e60c6b344728fc9cfddf8911ac7b06f2e06dfd0. Locked retest runner 0f2c2e65ad6f74067ed76cab80b10ea91fe98efe blob fb5e935ed1c73c29b9df45d6c4084f8975079f0e; comparison runner b844f81a76ec5fddcb9dfa0103f2e19aba83aba3 blob e4e51811b67d863b3989e3dfd3e2ff073a590491. No runner changes this round.

## 1. Implementation and self-check
Inherited research HEAD aebea07fbbe481e51e5a219171d5009eaea3f522. 42/44 product blobs byte-identical, StreamEngine.cpp +12/-11, StreamEngine.h comments only +2/-2. Restore original bytesPerSecond==192000 and packet208/196/192 as direct first predicate in ScheduleNextPass. True legacy does not depend on cached values and directly uses original packet!=192 wake condition. Extension cache retains allocation MDL validation, formatValid, 8 rates/5 representations, stereo/align/period>=10000HNS and proportional52 mapping, excludes existing48k16. Both extension flags are true together; existing FreeRtPackets reset remains. Existing formatValid initialization checks blockAlign/avgBytesPerSec. No new format gate on original byte predicate. Within supported native representations, only48k16 stereo has192000B/s; capture(m_DeferRenderCatchup=false) enters neither path. Unchanged750us floor/400us cap/EWMA1/8/debt1/8T/callback guard and RUN reset, PcmSubmit/PcmPublish, other modes, PcmDelivery/ABI/cap/consumer and C06 tester. No added RT allocation/I/O/wait/copy or instrumentation. No time-policy equation changed.
## 2. Static mapping
Five supported representations PCM16/16,24/24,32/24,32/32,float32/32 each follow the table. CSV160 rows plus three legacy rows are arithmetic/Boolean checks of new predicates, not OS negotiation or measurement. Ultra40: one direct legacy48k16/52,39 cached extension; non-Ultra120 all false. Capture disabled. Legacy48/49/52 floor yes/yes/yes, wake false/true/true; 44.1k16/48 packet192B has176400B/s, extension and wake true. Legacy selection unchanged even with false cache. Invalid extension fails existing formatValid/alignment/allocation/period gates. No runtime PASS claimed.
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

## 3. Existing time-policy evidence (no change)
Directly read existing uploaded U01 retest and previous-driver comparison A_52 Boundary.csv/Submissions.csv/P2_observations.csv. 10MHz QPC, signal P1 and pre-ReleaseBuffer submission aligned by sequence, excluding initial two prerolls and zero tails; callback return/lock wait not separately observed.
| Metric | U01 retest prefix | Prior driver comparison60s |
|---|---:|---:|
| P1 min/max interval ms | .7568/2.3321 | .7568/2.3518 |
| Pre-release→previous P1 minimum/median ms | .0471/.7554 | .2325/.9387 |
| Prior P1 gap below .8ms: next generation margin minimum/median ms | .0471/.7263 (389) | .3155/.7289 (382) |
| B56 added/B55 repaid ms | 599.5459/599.5459 | 518.5162/518.3959 |
| Reconstructed B56−B55 max/final ms | 5.0401/0 | 3.3277/.1203 |
| B53/B11 | 0/1 | 0/0 |
Failure generation margin .0464ms and pre-release→B1 .0518ms; previous driver still has two >2T gaps(packet9819→9820 2.1700ms,21141→21142 2.3518ms). 750us guard is referenced to notification return, not P1 interval or submit margin. Nominal T1.083333ms, repayment limit about .1354ms/packet, floor-to-nominal difference about .3333ms. B50 retained only three rows in comparison and nine in retest; cannot establish full-run notification-return guard violations or DPC/lock delays. Debt reconstruction is trace sum, not direct internal state. Small intervals and margin risks observed, but uncontrolled single trial/different span prevent causal inference. Insufficient isolated evidence for floor/debt/lead parameter change; no additional timing modification proposed. No independent P1 ETL decode or full reanalysis of other past ZIPs.
## 4. Existing integrated verification plan (locked; pre-approval requested)
No further A52-only repetition. Reuse original full Stage1 runner 6b034...: A52 first, A4×60s(52/72/480/4800), B39×3s, two C01×3s, existing three controls C05/C06_IDLE/C07, C06_NO_CREDIT, C06_ACTIVE_CANCEL, supplement wall-clock limit240s. Normal45/controls3; retain60/180/180 contract. Continue safe performance misses; stop and recover on fault/unsafe/identity/cleanup/deadline. Unchanged R6.2/R2 limits, >2T0, late0, exact100%, normal terminal/cleanup. Ordinary use allowed; document actual apps/playback/endpoint/time/Resources/Context, no false unloaded claim. Preserve1ms declaration,7 credits NORMAL, existing tester and evidence formats.
Full runner pins source=f9db0... and old unloaded gate; running unchanged would not test R2. Identical artifact retest and single comparison runners are different scopes and approvals consumed. Per runner lock, **no runner bytes changed and no execution now**. Only after independent approval bind full runner's driver source/map to candidate; independently pin tester source/map and reuse existing EXE hash; update ordinary-use metadata and confirmation, bind independent approval/fixed runner SHA and Windows parser check. Reuse existing safety preflight, isolated host,12GiB,60min signer margin including before install, actual signer/catalog/trust/original package/live endpoint/manifest/recovery. Existing runner code, targets and recovery evidence preserved. New driver binary/signature, Windows build/parser/field verification not performed; prior signer expiry reported2026-12-12 03:20:06 KST; HOLD if gate fails, no re-sign bypass. No user field request before approval.
C06 unevaluated, EOS/in-flight/C08/C09/historical raw HOLD, Stage2/3 locked, overall HOLD. Request verifier decision on source fix and approval to prepare/execute integrated runner.
