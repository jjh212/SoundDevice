# A06-02-R2 — H32 adaptive R5.2/R3 candidate and integrated field preparation
[한국어](A06_02_R2_H32_IMPLEMENTATION_KO.md) · [Directive](A06_02_R2_H32_ADAPTIVE_DIRECTIVE.md)

2026-12-15 KST · Implementer · authority 2f20f05c8e9d0cd0f6d69da39620954a273aec6e. **One candidate authored and statically checked; Windows build/sign/install/field measurements not performed.** Objective: 0.5ms contract, actual H32 eight-rate S=H, 100% exact valid PCM, zero abnormal interruptions and 30s normal continuous supply/terminal. Record P02–06 without additional numeric gates. Preserve previous 24 1ms successes and R1. A06-03 waits.

## Direct R1 evidence and hypothesis
Recomputed Review SHA256 B0992D43A98D81368D5FDDEECA9D45F43414D504125867A367DF914FA608344E, matched. Compared all eight previously extracted Boundary/Submissions QPC10MHz records. Seven B13 B2→B1→B13 same generation/current, 192k B11 packet=current318. B50 row timestamps just after real notify return (includes instrumentation); not a complete B50 series, last two retained failure-window rows. All faults within actual successful host ReleaseBuffer call/return intervals. Association, not proof of root cause of duplicate/late callbacks. Hypothesis: short completion spacing under R3 sub1ms T/2 floor and wake/debt recovery competes with host refill ownership. Do not weaken protection or just expand R5.2 flag.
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

## One adaptive candidate
Validated actual PCM32 stereo integer H=round(32*rate/48000), eight supported rates, valid MDL/format, actual period<1ms, render catchup only. Existing >=1ms/52/legacy ScheduleNextPass and callback text byte-identical. ACX does not explicitly expose WASAPI share mode at this boundary: matching actual H32 format activates scheduler, not a mode assertion. No shared S68 reconfiguration or ASIO change. Shared negotiation impact of 0.5ms remains OPEN.
- N=actual packetBytes*10^7/bytesPerSecond, absolute deadline=RUN start+floor(cumulative bytes*10^7/bytesPerSecond)+debt. T=floor(N), guard=ceil(7N/8). Existing T/2 (~329–335us) would not exclude R1 358–551us gaps; choose 7T/8 (575.4–585.4us) for single candidate, efficacy subject to field test, not fixed 650/750us.
- safe=max(now+1,last actual notify return+guard). Use T instead of guard after failed prior notify; overdue without prior valid successful notify also use now+T. Existing PcmSubmit/PcmPublish/ACX completion and counter ordering preserved, no invented generation/slot. If deadline<safe add extension exactly once to debt and deadline; else healthy prior notify permits repayment min(T/8,debt,deadline-safe). Track peak debt, no separate catchup completion.
- EWMA alpha1/8, cap=min(T/2,500us), activate>=T/8, deactivate<=T/16. Observe from first RUN arm with lead0, learn normal original wake excess only; exclude guard rearm, anomalous early, excess>T and failed previous notify. Arm early but never process before full deadline; existing high-resolution one-shot WDF rearm, no spin/global settings. RUN reset, existing synchronous WdfTimerStop before pause diagnostic, free clears flag.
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

## Diagnostics and tester
Existing B50/53/54/55/57/58 and 26-word diagnostic payload unchanged. New sampled B59 due,60 deadline,61 entry,62 applied lead,63 debt,64 peak,65 arm sample,66 actual notify return HNS, first eight/every1024, B67/68 pause debt/peak when source active. Existing fault history and PCM protection/ABI unchanged. Missing first/final samples OPEN, label retained/sampled B50. AdaptiveTiming.json and Matrix8.csv summarize counts/lead/debt, final debt only actual final sample. Arm timestamp sampled before WdfTimerStart and can include instrumentation time.
Minimal exception accounting: after producer.join sum successful subs.count, distinguish unobserved valid signal from unobserved explicit zero drain. Original P01 gate/raw comparison/30s/normal terminal unchanged; failures not hidden. New tester build necessary; old EXE preserved.

## Self-check and runner
45 driver source map originals match R1 and directive head. Three changed driver files: StreamEngine.cpp 6934fb374bdee77b2e6d2c50adb95b64c584d4c8, StreamEngine.h c476dddd085a37f84ed25ba6b433b05c22b05851, PcmDelivery.cpp d27305d8207947354564ae63e600c3c5cc6207af (diagnostic whitelist/comment only). Device.cpp 91a163c4d37f371c59577fb5e1cc4146e258f5e6 unchanged. Legacy scheduler and callback byte-identical, PcmDelivery unchanged outside diagnostic edits, tester only two authorized accounting edits 964d19d903e4b4ba963e350ed67ee227b150d7df. 1600 arithmetic model cases (8 rates ×5 debt ×5 wake lag ×2 prior notify health ×2 prior notify presence ×2 lead): deadline=nominal+debt, safe bound, repayment cap, positive wait; not kernel execution or WDK build. No overlap with 52/68/64/128/256 mapped frames.
Build_A06_02_R2_Adaptive.ps1 8aef17e20a76b31f9e04dbea3614d81d098a27b2: verify prior R1 signed SYS9526059A772CB137F1935D7E20A79B7CD5E20344308F087E62907F04804B4CD9/cache/receipt, clone separate cache, change three source files, require StreamEngine/PcmDelivery compile and link proof, existing signer/catalog validation, preserve 1ms success; dependent TU recompiles possible. Run_A06_02_R2_H32_Adaptive30.ps1 94593353ab65e97dcfc1a59350c941de7792c7f0: reuse R1 runner, build corrected tester, one candidate build/sign/install normal path, eight automatic 30s cases, record actual period/H/S/P01–06; safe restoration and remaining cases after failure, original rollback contract/API/3s PCM check, native7z -t7z -v400m Full/Review SHA256. Reuse completed case manifests. No repeat of 24 successes, load or manual changes. D:\SoundDeviceLab\A06_02_R2_H32_Adaptive30, archives in parent. Windows PS/C#/WDK build, kernel and actual field validation not performed. Root cause, guard sufficiency and shared impact await verification.
