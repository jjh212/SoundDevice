# STEP08 — New implementer handover and T01 final shared PCM 68f implementation directive
[한국어](T01_NEW_IMPLEMENTER_HANDOVER_DIRECTIVE_KO.md)

2026-12-13 KST. Designer decision: replace previous implementer. Addressed to the new implementer.
Repository jjh212/SoundDevice, branch codex/step05-07-problem-refinement, intake HEAD 1a06b808c076eb19237b415ca6c24f1c6c300341. T01 incomplete; T02 held.

## 1. Objective
Acquire only final PCM mixed by Windows shared audio engine and deliver it losslessly at the actual negotiated rate's 68f time mapping. Reference48kHz68f (1.416667ms), retain1ms minimum declaration. Windows owns per-app management, mixing and format conversion. Preserve successful exclusive operation and mandatory P01 exactness/normal continuity. Diagnostics and preparation serve the objective, not product feature expansion.

## 2. Handover and successful baselines
- [Constitution](../../../AGENTS.md), [overall directive](../../IMPLEMENTATION_DIRECTIVE.md), [schedule](../../E02_DEVELOPMENT_SCHEDULE.md), [STEP08 directive](DIRECTIVE.md), [fixed68f](../STEP05/PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md), [final180s success](../STEP05/PROBLEM_REFINEMENT/FINAL_RESULT.md).
- Successful P01 original 1cc792f2c234e2e0985143571127f1b17b3d6677, no C01/C02/C03. All modes same68f reference; rates44.1/48/88.2/96/176.4/192/352.8/384kHz map62/68/125/136/250/272/500/544f. Former per-mode52/72/480/4800 retired.
- STEP08 live attach candidate1b54d5327a48c39e5bd0917b99e281bb69a4e7d0, diagnostic candidate1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d (signed SYS F03FEC08AF3D1FEA60CE9726D6119AFDBDC7FBF6F8095EAA8B665792A039B7B9), diagnostic exclusive regression not performed. Latest observer2c4c426017329f50a713b9fa2a06ec8fe44861c9, runner fc505b3cc620ff75f52b9f6479397e3455540452. Separate product/tester and compare actual changes.
- Read [Stable180](T01_STABLE180_FIELD_RESULT.md), [shared capability](T01_SHARED_68F_PROBE_RESULT.md), [direct request](T01_SHARED_68F_REQUEST_RESULT.md), [dual ACX paths](T01_MIXER_BOUNDARY_DIAG_RESULT.md), [latest failure](T01_REQUESTER_FIRST_ORIGINAL_FLOW_RESULT.md), [responsibility boundary](T01_SHARED_68F_REQUEST_INDEPENDENT_REVIEW.md). Reuse historical evidence; no field repetition solely to reconfirm established facts.

## 3. Replacement reasons and latest independent decision
Designer stated that the implementer must not require designer/operator to time player start/restart, that 68f preparation is implementer's responsibility, and that failure to achieve this reflects implementation capability. Prior implementer responsibility, not user error. New implementer inherits these constraints.
Direct review of original/Results.txt, Request_1/Request.log, SourceLifecycleStatus.txt, epoch_10/Results.txt and derived/PhaseSummary.csv of Run20261213-211452_e87eda5b:
- Initial actual mix/current44.1kHz float32 stereo, default/current441f, fundamental1/min45/max441, target62f legal. 48kHz-only guard returned NOT_48K_STEREO_FLOAT32_MIX_NO_REQUEST. No InitializeSharedAudioStream/Start calls. Preparation implementation did not adapt to actual format; not an OS request rejection.
- Nine pre-Enter44.1kHz B31 reason6 failures, separate from observation. Reported initial packet1 submission followed by invalid packet0 is evidence for diagnosis, exact original missing/order cause unresolved. Examine possible relation to earlier32/48 B31 without assuming same cause. Separate defect even with one source.
- After Enter180s at48kHz24/24 480f: 8,640,000 observed matched frames, epoch10 total8,832,480 (prep192000+observed8640000+drain480),18401 records, zero PCM/sequence/ETW/B11/B13/B31 errors. Overall P01 FAIL_OR_UNPROVEN,10 epochs/9 failures/1 PASS, preparation68f unestablished. Preserve480f acquisition success, not68f compliance.
- Earlier direct request demonstrated68f/159664 exact frames about3.325s. Chrome-first dual480f/68f ACX RUN about69.9s;77 ARM failures running2/mask16/status0xC0000184 established. Final mixer ownership unresolved. User-mode current period alone cannot establish P1/P2 or final mixer conformance.

## 4. Immutable user procedure — implementer responsibility
Designer fixed single-command six steps:
1. YouTube already playing before command.
2. Designer/operator runs command.
3. Runner loads driver.
4. Runner instructs default playback device and sample-rate change.
5. Designer/operator changes settings and presses Enter.
6. Start independent180s measurement.

**Do not require designer/operator to time player start/restart/pause/stop, additional Enter, separate commands or user-performed 68f preparation. The implementer owns automatic 68f preparation.** Runner/test code handles necessary preparation between steps3–4 and renegotiation/restoration following format changes. Untimed preparation, 180s from Enter, ESC partial retention and continued observation after failures. Never mark unsuccessful preparation successful or hide it behind default480f success. Failure despite correct procedure is an implementation issue or evidenced platform constraint, not user fault.

## 5. Implementation priorities and scope
1. Review existing code and compute actual endpoint format/rate/capability-based 68f mapping automatically.62f at44.1kHz,68f at48kHz. Correct48kHz-only requester. Establish lawful low-latency request before already-playing YouTube routes to Sound Device. Find a solution handling preparation/renegotiation/lifecycle when user format change rebuilds engine. Do not assume initial62f guarantees subsequent68f. No hidden user-setting changes or forced player stop/restart.
2. Establish Windows final mixed PCM boundary and actual68f P1/P2. Reuse dual ACX RUN evidence; only necessary extra diagnostics. No per-app source management/custom mixer/arbitrary source selection/blanket removal of running restriction/post-splitting/timer acceleration. Preserve exclusive/protection/single-consumer and actual generation/lifecycle rules. If supported Windows architecture cannot satisfy objective, report evidence and alternatives; no specification relaxation without designer decision. Distinguish test-only requester from persistent product functionality, which requires separate design decision.
3. Compare44.1kHz B31 initial submission/consumption order, slot/generation and RUN/ARM/STOP boundary with successful paths; resolve actual cause. Distinguish first fault from nine repeated attempts with persistent source fault. No unsupported reset, removal of validity checks or PCM recreation. Preserve successful exclusive P01 and normal shared PCM; minimal necessary product correction and relevant regression. Reuse signed candidate if product unchanged; existing certificate and incremental build when needed.
4. Reuse Stable180 observer/runner/diagnostics. After necessary self-check provide single integrated field procedure. P01 100%, zero abnormal supply failure, actual final PCM rate-mapped packet/time conformance and actual format transitions/normal restoration. Separate preparation failure, observation, normal drain and ESC/failure continuation. Reuse P02–P06, transition and pop/tick measurements. No arbitrary new numerical gates, repeated approvals or unnecessary exhaustive retests. Resolve and verify current44.1→48kHz path first, then necessary eight-rate conformance.
5. Self-recover on failures per constitution and continue approved scope after confirming safety/function, no separate recovery-only approval or repeated commands for designer. Retain raw data; native 7-Zip -t7z for all archives, retry compression alone if compression fails. Protect nonpublic PCM/private data.

## 6. Submission and review limits
New implementer proceeds with resolution and necessary implementation/field tests, registers bilingual GitHub report with actual change SHA, runner, performance and failure/recovery evidence, and submits title plus pinned link. No extra handover approval gate. Do not add user burden to six-step procedure. This independent review relies on registered core text/derived CSV and implementer report; no independent full7z/ETL/PCM or actual Windows execution verification. This commit adds directives only, no product source changes.
