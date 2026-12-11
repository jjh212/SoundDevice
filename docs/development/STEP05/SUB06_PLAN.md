# SUB06 — 44-frame clock screen plan
[한국어](SUB06_PLAN_KO.md)

2026-12-11 KST. SUB05 driver `68b362779b4149eb4e4b9eee56f12ed606ab7575`, SUB06 candidate `406a45e1a1c1822656d1c790e7a4693153286e89`. Comparison shows a single changed line in StreamEngine.cpp (1+/1-). Preserve the original product and SUB05.

Purpose: determine whether changing the existing 7500HNS floor to 6500HNS improves real-time supply at 48k PCM16 stereo exclusive/event, 44 frames. 6500HNS has an R3 precedent; safety at 44 frames is unverified. Scope is the existing lowFrameCandidate and packet size 176B; reassess when expanding formats. Preserve protection/PCM/ABI/7 credits/MMCSS.

Baseline: SUB05 44, 10 s, 480084 exact, B13=0, 43139.7387164Hz, drift 1126.5194ms, jitter P99/max .309033333333/.679733333333ms, B56 1126.729ms, B55 .6441ms. Target 48000Hz, lower absolute drift and jitter, mandatory full PCM/metadata/sequence identity and normal termination. One 10-second trial, record equivalent separate-output and load conditions. Single-candidate observed comparison, not global optimum or product approval. No further descent on failure. Build, execution, installation and results unverified. Runner registration request was blocked; field execution is not ready. Retain approved build/test environment and existing safety/recovery rules.
