# SoundDevice — STEP 02 implementation directive

English | [한국어](DIRECTIVE_KO.md)

## Objective
**Complete direct Windows Mixer shared PCM acquisition at the E02 virtual render endpoint.**

## Pinned identity
- Repository: jjh212/SoundDevice
- Branch: codex/e02-product-development
- Approved product source: e9f17440b470903353c3358d7d1b35f9d2e2d28f
- Independent recheck: 2725fdc602c4256a4f9cf46115e6e9176df09e39
- [STEP01 progression approval](../STEP01/PROGRESSION.md) · [Constitution](../../../AGENTS.md) · [Handover](../../E02_SHARED_PCM_HANDOVER.md)
- Existing source: [product/e02](../../../product/e02/), solution product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln.

## Scope
Reuse the existing ACX render endpoint, actual P1 acquisition boundary (CRenderStreamEngine::ProcessPacket), successful source and instrumentation. First verify existing shared-mode support in source and actual operation; do not reimplement working behavior. Make only essential missing connections. Directly acquire the PCM supplied by Windows Mixer to the render endpoint at P1. Do not substitute the previous high-latency WASAPI loopback path.

72 frames is the successful exclusive-mode baseline. Record negotiated shared-mode format, period and actual block; do not force 72 frames. Start with an actually supported 48kHz stereo format. Define the post-mixer PCM boundary and do not confuse it with application-source bit perfection. Reuse existing test tools/instrumentation and deterministic stimuli to verify actual shared PCM acquisition, continuity, format, supply jitter and measurable T01. Assess complete PCM equality only against an established comparable reference; disclose unverified boundaries.

## Prohibitions
No 64-frame search, candidate research, damage to working exclusive path, unnecessary new tester, unauthorized system changes, protected content bypass or premature P1→P2 implementation. Track STEP01 residual preservation separately without repeating old experiments. Consolidate necessary field actions; retain isolated-test and recovery rules.

## Completion
Actual shared render stream open and P1 acquisition verified; actual format, block, supply characteristics, accuracy/continuity evidence and limits reported; preserve working source; register changed source, execution results and actual measurement artifacts on GitHub; retain failures and residual defects. Request independent verification at a pinned SHA immediately upon implementation and required real verification completion. Independent verifier approves the next step.
