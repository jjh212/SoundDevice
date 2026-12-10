# Deferred STEP08 task — exclusive acquisition noise during other-DAC playback

Designer field report (2026-12-10): (1) DSDPCM Sound Device acquires exclusive-mode PCM; (2) another DAC is Windows default output; (3) that DAC actively plays audio; (4) noise appears in acquired exclusive PCM. OPEN, reported observation; raw PCM, cause, recurrence and scope unverified. Separate from YouTube shared acquisition failure and isolated STEP04 synthetic exclusive PASS. Do not presume common causation.

Defer to existing STEP08 application acquisition testing. No STEP04 product/script change, build or extra test now. Independent reviewer decides progression.

Reuse approved path/tester. Compare exclusive acquisition with (A) Sound Device default and other DAC idle, (B) other DAC default but idle, (C) other DAC default and actively playing, (D) other DAC playback start/stop under C. Record actual endpoints, modes, PCM format, routing, load and timing. Compare P1/P2 raw data with available known exclusive source; examine modification, missing/extra frames, order, continuity and noise location. Do not infer digital contamination from audible noise alone. Target unchanged digital integrity with/without concurrent other-DAC playback for a known exclusive input. Preserve existing STEP08 rules and protected-content/anti-cheat restrictions. Investigate before minimal improvement and independent review. No authorization to start or budget change.

Related: [STEP04 review](../STEP04/FINAL_REVIEW_REQUEST.md), [YouTube/concurrent apps](YOUTUBE_CONCURRENT_ACQUISITION.md).
