# STEP08 — T01 restore normal PCM delivery using the successful SingleHost baseline
[한국어](T01_STARTUP_OWNERSHIP15_INDEPENDENT_DIRECTIVE_KO.md)

2026-12-13 KST. Objective-centered revision per designer. Intake HEAD 444852b4878f48021270877bdb057aaf815e0cfd.
Preserve [prior independent review and failure history](https://github.com/jjh212/SoundDevice/blob/444852b4878f48021270877bdb057aaf815e0cfd/docs/development/STEP08/T01_STARTUP_OWNERSHIP15_INDEPENDENT_DIRECTIVE.md). This revision supersedes its implementation requirements.

## 1. Objective
**When the user plays audio normally, automatically acquire the final Windows-mixed PCM losslessly and deliver it normally at the selected sample rate's mapped period.** Maintain or restore normal acquisition/delivery through playback and format changes.
STEP08 overall objective is normal PCM acquisition/delivery and compatibility in actual shared/exclusive use. Current scope is T01 Windows shared mode.

## 2. Baseline
- [SingleHost15 field result](T01_SINGLE_HOST15_FIELD_RESULT.md): product692245fc303cdd19f46dd5c038520330d9c33d12, MaxStreams=1, single RUN48kHz68f and719984 observed exact frames (implementer report). Preserve this normal delivery path and successful P01 algorithm as product correction baseline. Overall T01, final mixer identity and success-to-success transitions unproven.
- [StartupOwnership15 failure](T01_STARTUP_OWNERSHIP15_FIELD_RESULT.md): zero PCM delivered. Use KS/ACX diagnostics as reference only. Comparison of current HEAD against SingleHost15 identifies five audio product files and one observer file changed. Preserve failure history and diagnostic source in Git, do not carry unnecessary diagnostic changes into normal delivery product. No forced branch reset.

## 3. Implementation
1. Reuse SingleHost15 success path to restore normal PCM acquisition/delivery at startup and through format changes. Make minimal necessary corrections to failing conditions. B31, ARM, KS/ACX analysis are means, not independent completion objectives. No exhaustive internal analysis or complete decoding of the unresolved KS request as prerequisite. Prioritize existing evidence and working code; investigate only what is needed for actual valid PCM preservation and safety.
2. Automatically detect designer-selected rate and prepare mapped frames62/68/125/136/250/272/500/544f at44.1/48/88.2/96/176.4/192/352.8/384kHz. Preserve1ms declaration, protection/exclusive and P01 exactness. Acquire final Windows-mixed PCM; no custom mixer/arbitrary source selection/omission/duplication/modification of valid PCM/fault concealment/post-splitting. Distinguish test-only requester from product functionality.
3. Reuse existing runner and tester. Fixed six steps: YouTube already playing→single command→driver loading→device/rate guidance→designer changes then Enter→15s measurement. No timed playback manipulation or extra input. Automate necessary preparation promptly. No unnecessary diagnostics/runner development, repeats of established failures or interim approval-only reports. Implementer self-checks, recovers and continues necessary correction/field testing.

## 4. Completion
Confirm normal Windows shared playback, actual final PCM acquisition/delivery at selected mapped rate, P1/P2 exact100% and normal continuity, actual format transitions and restoration. API/allocation success, single RUN or B31 log removal alone is not a pass. Do not conceal loss of actual valid PCM. Retain P02–06 measurements without separate optimization work.15s until transition resolved, existing180s stability verification afterwards. T02 held until T01 complete. Preserve prior exclusive success and normal shared compatibility.
Record actual changes/results in bilingual Git report per constitution; submit title and pinned link. This revision changes directives only, not product/runner source.
