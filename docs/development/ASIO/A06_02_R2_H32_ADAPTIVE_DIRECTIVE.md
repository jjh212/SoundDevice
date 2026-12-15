# A06-02-R2 — independent 0.5ms H32 R1 review and R5.2/R3 adaptive refinement directive
[한국어](A06_02_R2_H32_ADAPTIVE_DIRECTIVE_KO.md) · [R1 submission](A06_02_R1_H32_FIELD_REVIEW_REQUEST.md) · [ASIO adaptive evidence](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW.md)
2026-12-15 KST · Designer authorized proceeding · R1 report 5d6bce610859fcc827e75e32d6f4d90038fb7195, actual candidate 6475d34a3c3593d9eb542b81e4524b871b5d2473.

## 1. Objective
**Achieve S=H, 100% lossless PCM, zero abnormal interruptions and actual 30s normal continuous supply at eight time-proportional H32 rates referenced to 48kHz under the 0.5ms minimum capability contract. Reuse R5.2/R3 protection and clock recovery and the successful ASIO adaptive early-wake principle; prioritize supply stability, minimize latency and resource cost.** Preserve successful H64/128/256, shared and ASIO paths. One adaptive candidate only.

## 2. Independent R1 verdict
Negotiation8/8, observed H=S8/8, P01 0/8 FAIL; adoption held. Declared5000hns changed API minimum10204→5215→10204hns, default100000 unchanged. Raw interface property QueryCR37/bytes0 OPEN distinct from API effect. Observed P1=P2 662459f exact (reported), P0 successful664301f, unobserved1842f (2H each, signal before zero drain). Total observed3.1844803s/240s, each below1s, continuity failed. P1/P2>2T5/106, short failure P02–04/06 only, P05 OPEN. B13 seven conditions slot.valid conflict, 192k B11 late/current packet318, reason6. Direct fault boundary, root cause unproven. Tester exception path actual_signal_frames=0 due to missing total=sent, separate measurement defect. Recovery144072/144072 PASS.
Direct verification: compare6f279df→5d6bce610859fcc827e75e32d6f4d90038fb7195 two commits, driver change only Device.cpp declaration/comment4+4-. Pinned source and Library console 붙여넣은 텍스트(1)(20261215-095358).txt lines424–502 match5215hns and eight HOLD_OR_FAIL exact counts, 516–519 recovery PASS. Review684752B exists; raw-byte materialization unauthorized, no direct rehash/extraction/PCM/ETL independent decode. Detailed metrics and B13/B11 trace verdict based on submitted report. Full inaccessible. No resubmission.
Direct source: StreamEngine.cpp blob bd72b9ebe0878fad370aeb93d49c878043ea219e 979–989 mapped52 and period>=10000 exclude all eight H32 from R5.2. 560–600 existing EWMA(1/8), excess cap4000hns/guard rearm; 674–678 legacy49/52/48 and7500hns floor; 683–776 overdue/guard/R3 T/8 repayment, sub1ms T/2 floor; 779–797 lead arm/callback floor. 600–637 completion→current increment→notify→next reservation. PcmDelivery.cpp blob21a437454cc97bc8405aa6264059e49ddc1a4a39 1031–1056 late/slot protection, 1075–1088 generation admission. Preserve protection. Old750us guard exceeds nominal H32 period657.6–668.9us.
Prior ASIO adaptive48k32 success: rate96.8371%→99.99984%, P2>2T498→131, final debt948.9614→0ms, P2 jitter P99 .693311→.519813ms. Reference principle, not proof of identical ACX cause or performance guarantee. [Prior directive](A04_SH_ADAPTIVE_REFINEMENT_DIRECTIVE.md).

## 3. Implementation — one adaptive candidate
Preserve R1 0.5ms candidate SYS9526059A772CB137F1935D7E20A79B7CD5E20344308F087E62907F04804B4CD9 and successful 1ms SYS95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8. Retain0.5ms declaration. Authorize refinement of H32-family actual H/rate timing only; preserve existing52f/legacy R5.2 and >=1ms paths. No ASIO changes/shared reblocking/new ABI.
- Analyze existing R1 Boundary.csv/host submissions/notify/slot generations and B53–58 before failure, propose actual callback/notify/slot timing hypothesis. No removing protection, blindly ignoring duplicate, accepting late submission, fake completion, packet counter/epoch reinterpretation, padding/splitting/merging. No simple R5.2 flag extension alone.
- Preserve absolute cumulative rational timeline with actual T=H/rate. Evaluate safe spacing starting at actual T/2 (existing R3 basis); repayment at most T/8, available safe slack and existing debt. Do not copy750us/650us constants to new path. Safe deadline includes actual notify return/ownership and valid generation constraints. Check guard extension/overdue/repayment debt consistency. No removal of existing recovery or unbounded repayment.
- Evaluate successful ASIO principle: EWMA alpha1/8, wake lead cap=min(T/2,500us), activation T/8/deactivation T/16. Separate actual wake-lateness learning, early arm and permitted actual completion deadline. Evaluate first normal arm; exclude guard rearms/stop/abnormal observation from learning. No processing before actual deadline on early wake. Respect ACX/WDF callback/IRQL/timer lifetime constraints; no copying user-mode spin into kernel, unnecessary busy waiting/blocking/global timer changes. Prefer existing safe rearm; document minimal differences and basis. Adjust constants only with evidence if actual timing differs; retain one candidate.
- Record actual activation, arm/due/entry/guard/notify-return/completion/generation, overdue/extension/repayment/peak/end debt and lead statistics as available through existing diagnostics. Preserve timing/ownership/ABI v1/D3/actual format/S=H. Minimally fix tester exception-path actual successful submission/valid signal accounting only; no hiding failures.
- Confirm unchanged H64/128/256/shared/ASIO paths. Minimum affected regression self-check only. Separate source/build/field results. Track shared negotiation impact of0.5ms declaration OPEN; final adoption separately reviewed.

## 4. One execution — H32 eight rates
| Hz | H=S |
|---:|---:|
|44100|29|
|48000|32|
|88200|59|
|96000|64|
|176400|118|
|192000|128|
|352800|235|
|384000|256|
PCM32 stereo, each30s, pure240s (4min), reuse existing reference PCM/tester/runner/valid certificate. Build/sign/install candidate once, auto sequence eight, record actual H/rate/minimum negotiation. On condition failure normal stop/recovery then next safe condition, stop only actual unsafe unrecovered state. No full repetition of24 successes, extra load/candidates/long tests/manual changes. Compare entire actual valid signal P0→P1→P2 at observable boundaries, distinguish all successful submissions and explicit drain. P01 normal continuous30s/normal terminal and H=S mandatory. All P02–06 (do not compare short failure stats as normal30s). Compare stability/latency/resources without new numeric gates. Report eight actual results and source SHA/hash, R1 comparison and recovery, native7z -v400m, one bilingual consolidated review request. A06-03 pending. Verifier registered docs only.
