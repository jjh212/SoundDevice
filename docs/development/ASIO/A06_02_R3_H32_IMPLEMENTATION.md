# A06-02-R3 — H32 recovery candidate integrating successful P01/C02 and ASIO principles
[한국어](A06_02_R3_H32_IMPLEMENTATION_KO.md) · [Directive](A06_02_R3_H32_RECOVERY_DIRECTIVE.md)
2026-12-15 KST · Implementer · authority 0d61da2d62d0beaba025bfd9b625eef9a59a1144.

**Single candidate authored and statically checked; Windows build/sign/install/field measurement not performed.** Objective: 0.5ms H32 eight-rate actual H=S, exact100% valid PCM, zero abnormal interruptions, normal 30s sample-rate timeline and termination. Original P01 gate only, P02–06 measured with no additional numeric gate. Slow generation exact alone is not normal real-time cadence. Preserve R1, R2, prior 1ms evidence; A06-03 waits.

## Successful principles and field evidence
Directly compared entire ScheduleNextPass text of P01 1cc792f2c234e2e0985143571127f1b17b3d6677 StreamEngine.cpp blob72687caad42fb6980bbd19eb1e9237b4088641b8 and R1 6475d34a3c3593d9eb542b81e4524b871b5d2473 blob bd72b9ebe0878fad370aeb93d49c878043ea219e: identical. [P02/C02 successful low-latency analysis](../STEP05/PROBLEM_REFINEMENT/P02_RESULT_KO.md): each P01/C02 L P02 8/8, reconstructed final debt zero16/16, absolute one-shot, actual notify return ceil(T/2), <=T/8 repayment, temporary B54 separated. C02 periodic M/HQ failed, C02 overall8/32; only successful common principles reused. [C02D](../STEP05/PROBLEM_REFINEMENT/P02_C02D_INDEPENDENT_REVIEW_KO.md) due→entry variability and instrumentation limits. [ASIO success](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md): EWMA1/8, cap=min(T/2,500us), T/8 activation/T/16 deactivation, H32 rate96.8371→99.99984%, final debt948.9614→0ms. No port of user-mode tail wait/kernel busy wait or periodic; no claim of identical private ASIO code.

Reused existing extracted R1/R2 Review Boundary.csv and Submissions.csv. R2 176982 B54/64287.8663ms permanent additions, 762 B55/22.4527ms repayment, 130082 B58 rearms. Pivot first observed B59/60/61/62 per current, 232 complete due/selected/entry joins, 124/232 first entries before selected. Sample statistics only, possible selection/instrumentation effects; not exhaustive wake latency or proof of OS internals.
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

R1 48k B13: last B50 packet591/current592, preceding B50 gap391.4us; successful B2 packet593/current592 followed by B13 same packet; B50→fault75.8us. R2 48k B11: B30 packet15339, B50 completed15339/current15340, B11 packet=current15340, last B50→fault6.9us, prior B50 gap657.9us. R2 192k B11 packet=current28454, B50→fault6.1us. Faults inside actual host ReleaseBuffer calls (prior trace analysis). B50 slot belongs to completed packet, not a full snapshot of next slot. B13 is already registered generation duplicate; B11 current late. Longer guard alone did not solve. Hypothesis: actual registered refill state may improve completion reservation. Root cause of ACX ownership competition and host ReleaseBuffer return remains OPEN.

## Single R1-based R3 algorithm
Reconstructed from R1, not cumulative R2 scheduler. Only validated PCM32 integer stereo, two-slot MDL, eight rates, actual H=round(32*rate/48000), period<1ms render. ACX boundary does not identify WASAPI sharing mode, so same actual H32 format selects it; shared S68, ASIO, 52/legacy and >=1ms success paths unchanged. Keep 0.5ms declaration and shared negotiation impact OPEN.
- N=packetBytes*10^7/bytesPerSecond, T=floor(N), nominal=runStart+floor(cumulativeBytePosition*10^7/bytesPerSecond). With virtual debt D, selected=nominal+D. Actual overdue rebase P01 style: D+=now-selected+T, selected=now+T (B53 detail overdue only). With actual prior notify return, safe=max(now+1,lastReturn+ceil(N/2)); failed prior notify uses T and disables lead. B54 selected extension is temporary and never debt. Other healthy reservations repay min(T/8,D,selected-safe) (B55); no repayment in the same overdue reservation. Actual debt reconstruction B53+T minus B55, exclude B54/B69.
- EWMA alpha1/8, estimate cap=min(T/2,500us), activation T/8, deactivation T/16. Observe first original arm (initial lead0). Learn only normal original dispatch; exclude guard/refill rearm, early due, excess>T and failed notify. Applied lead=min(estimate,cap,T/8,availableSlack/2), slack=max(0,selected-max(safe,arm)). Conservative T/8 applied cap grounded in R2 sampled median lead109.1–125.6us and fast dispatch P10 18.5–53.8us; estimator retains ASIO cap. Never arm before safety floor. Separate selected and actual floor: first callback may process before selected when safe floor and refill snapshot satisfied; no mandatory full-deadline second timer. Actual rearm resets lead/estimate and relearns normal samples. No guaranteed activation/rate improvement.
- PcmH32RefillState uses existing gLock for read-only current/next generation and valid slot/format/running/EOS/fault snapshot. 0=startup/EOS/fault/unavailable;1=current registered/next not;2=both registered;3=current not registered. No early processing unless snapshot2. After safety floor, state1 or early&&state!=2 permits at most one refill-specific defer per generation, target=max(safety floor,selected,now+max(1,T/8)). After that still enforce actual time floor and selected-time condition when not ready; positive exact remainder for premature dispatch. At ordinary deadline if unresolved, B70 and existing ProcessPacket/PcmPublish/ACX notify and ownership protection, so existing faults remain visible. No endless refill polling, slot edits, ignoring duplicate or invented completion. Snapshot does not prove actual host ReleaseBuffer return or atomic ownership guarantee; unresolved/B11/B13 can occur, field test required. Startup/EOS state0 uses ordinary deadline unchanged.
- Existing one-shot high-resolution WDF timer/synchronous stop/lifecycle. Non-owning PcmSource pointer set on validated allocation, clear on free, reset RUN, final pause trace after WdfTimerStop. No worker/spin/blocking/global timer settings. PcmDelivery.cpp unchanged outside read-only helper and diagnostic whitelist/comment. Preserve PCM/ABI v1/D3/SetRenderPacket/PcmSubmit/PcmPublish/counter meaning.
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

## Measurement
Reuse R2 corrected tester blob 964d19d903e4b4ba963e350ed67ee227b150d7df and actual EXE SHA256 7BCDD4980B345101E14F84FBE189DF0EFD64986F151664E3AD400C7AD2F5C23B (build same source only if prior receipt absent). Tester gates/metrics/30s unchanged. Preserve successful P0 submissions/valid signal/unobserved signal/explicit drain distinctions. Runner reports actual P1/P2 effective Hz and percent of nominal, nominal 30s frame count and actual P0 signal ratio (not numeric gate), drift and final debt vs last sample. B53/54/55/57/58, sampled B59-66/71-73, B67/68 pause, B69 refill defer, B70 unresolved, B74 rearm due. B50 only retained startup/failure window; B59-66/71-73 first8/every1024, B74 sampled or refill. B71 state code, other details HNS. AdaptiveTiming.json/Matrix8.csv reconstruct actual debt B53 sum+count*T−B55, B54 separate; capture-scope only and final sample OPEN if unavailable. Arm/due computed pre-WdfTimerStart, not OS expiration. Instrumentation and extra read-only gLock snapshot costs may regress.

## Self-check and runner
45/45 driver map matches R1; not cumulative R2. Four changed files from R1:
- product/e02/audio/Acx/Samples/Common/StreamEngine.cpp: 4e299573b4d3d236e6e4fb155d8b762bf5cf73c1
- product/e02/audio/Acx/Samples/Common/StreamEngine.h: 4227a93e7b68dfe1a148503f61336f2050895d2e
- product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp: 67f67cb4dbde323d6c5c1be4756b08684fa4d185
- product/e02/audio/Acx/Samples/Common/PcmDelivery.h: 42530d8ca067afc8ee1957d6b11897cc3098bc24
Device.cpp 91a163c4d37f371c59577fb5e1cc4146e258f5e6 unchanged. Legacy scheduler byte-identical R1/P01; legacy callback byte-identical R1; PcmDelivery protection identical outside helper/diagnostics; tester byte-identical R2. No H32 mapping overlap with 52/68/64/128/256. 6400 arithmetic model cases (8 rates×5 debt×5 wake lag×2 prior presence×2 prior health×2 activation×4 estimates), checked actual debt=old+overdue−repayment, selected=nominal+debt+temporary extension, safety bound, repayment/applied lead<=T/8, arm target>=safe, positive wait. Not kernel runtime/Windows compile validation.
- Build_A06_02_R3_Recovery.ps1 blob 7d8a2f2591939609f201f6a54747d9097c0329a2: separate incremental copy of R1 verified signed package/cache/receipt, four changed files, compile/link proof and existing signer/catalog checks. Preserve R1/R2/1ms packages and old cache; dependent TU recompiles possible.
- Run_A06_02_R3_H32_Recovery30.ps1 blob 6140d34caab9d79592aac645c501975ed83d56fe: reuse R2 integrated runner and corrected EXE; single candidate build/sign/install, eight 30s cases, safe remaining execution after failures, restore original driver/contract/3s PCM, native7z -t7z -v400m Full/Review SHA256, reuse completed manifests. No repeat of previous24, load/manual changes/long test. New root D:\SoundDeviceLab\A06_02_R3_H32_Recovery30, archives parent D:\SoundDeviceLab. Windows PowerShell/C#/WDK and kernel field measurement not performed. Independent assessment after field test.