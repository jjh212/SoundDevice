# Designer decision — supplemental verification cap 240 seconds
[한국어](FINAL_05_07_SUPPLEMENT_240_FIX_KO.md)

2026-12-11 KST. Designer instruction: supplemental 180 seconds may be extended to 240 seconds. Amend only the supplemental cap in the [384kHz extension review request](FINAL_05_07_FORMAT_EXTENSION_REVIEW_REQUEST.md) and [60/180/180 directive](FINAL_05_07_60_180_180_DIRECTIVE.md). Continuous signal durations, four-mode FIX, 1ms declaration, stage order and mandatory F-01–05 requirements unchanged.

|Stage|Environment|Four-mode continuous signal|Supplemental cap|Maximum planned test composition|
|---|---|---:|---:|---:|
|1-n|Normal unloaded iterative integration|4×60=240s|240s|480s (8min)|
|2|YouTube+browsing|4×180=720s|240s|960s (16min)|
|3|Actual foobar2000+oxmuseEngine DSD512+browsing|4×180=720s|240s|960s (16min)|

First Stage1 iteration:28min base signal plus up to12min supplement,40min maximum planned test composition. Each additional Stage1 iteration4min base plus up to4min necessary supplement. Excludes build/install/transitions/safe recovery/offline analysis; not a guarantee of total elapsed time or automatic schedule-budget increase. 240s is a permitted cap, not mandatory consumption.

Retain proposed40 native representations/32 rate-mode mappings: reuse48k PCM16 A, extra B39×3s=117s pure signal,123s available for transitions/instruments/lifecycle/errors/reclaim. Previous R2 assumption39×6+78=312s still exceeds cap; redesign using existing tools batched execution, format transitions combined with C, and valid evidence reuse. 240s feasibility unproven. Record actual scenario duration, completion/unattempted and evidence; no new scenario after deadline. Safe STOP/drain/recovery takes precedence; timeout/missing mandatory requirements HOLD/FAIL, no omitted PASS. If exceeding cap is necessary, submit evidence/alternatives for designer decision.

This decision supersedes180s supplemental references in the independent review request. Preserve format/capacity/performance gates/actual EOS/raw evidence review and field approval conditions. Preserve iterative Stage1 and designer adoption/termination, identical frozen build and mandatory per-load supplements in Stages2/3, role boundaries and STEP08 scope. Not field execution approval. No product source or successful binary changes.
