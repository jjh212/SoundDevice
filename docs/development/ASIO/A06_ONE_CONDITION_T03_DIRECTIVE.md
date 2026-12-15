# ASIO A06 — One test condition at a time and T03 start directive
[한국어](A06_ONE_CONDITION_T03_DIRECTIVE_KO.md)

2026-12-15 KST · Designer correction: one test at a time. Correct the verifier's compound integrated test design.
Baseline 55a93e098a487f12edca00b5e7dc9855527e6feb. [R2 handover](A06_R2_IMPLEMENTER_HANDOVER.md) · [Previous A06 scope](A06_INTEGRATED_30S_DIRECTIVE.md).

## 1. Execution-unit correction
Cancel the earlier A06 instruction to execute all T03–T08 in one run. Under the latest designer decision for A06, run one test condition at a time. The single-command principle applies to automating preparation, necessary build/install, observation, shutdown/recovery and evidence collection for that one condition; do not combine different app/route/condition changes in one run. Reuse valid build/check/signature/field evidence. Previous compound test list is scope reference; direct the next condition individually after reviewing the current result. Do not require successive WASAPI and ASIO changes in one T07/T08 run. This neither changes the objective or D3 policy nor discards prior successes.

## 2. Only test now — T03
Existing T03 objective: actual TIDAL app WASAPI exclusive acquisition and unchanged normal independent PCM delivery. Windows default output separate physical DAC (no change if already correct); select DSDPCM (Sound-Device) directly in TIDAL, exclusive ON, play chosen supported unprotected music normally. No competing apps/ASIO request. Observe actual exclusive opening and negotiation. Automatically acquire and measure 30 seconds. No fixture WAV, expected rate, fixed app buffer, Enter or timed playback. Preserve WASAPI 68f reference/1ms/ABI v1 and existing ASIO S=H/R5.2/R3 and D3 candidate. Retain P01/P02–06, normal termination/recovery and actual route evidence. No protected-content bypass; unavailable app path or inaccessible original OPEN. Do not insert additional ASIO counterpart, load or transition experiments into this T03.

## 3. Resume R2
Inherit unexecuted R2. Reuse kernel correction 405986ebd8127ed93e3149b5f7a34f1abff4367c, ASIO candidate and successful user-mode checks. If R2 runner executes all T03–T08, minimally adjust to T03 only and record actual changed SHA/hash. Reuse approved sources/binaries/certificate; retain necessary Windows kernel build/sign/install safety checks. No algorithm changes, unnecessary rebuilds or repeat of successful tests. Provide command with precise actual app-menu and stepwise instructions for T03 only. Display actual measurement start/completion; automate necessary normal stop/recovery and native 7z -v400m/hash/results collection. Do not request next-test setup/actions. Submit bilingual pinned result and evidence. This correction registers instructions, not R2 execution or product change.
