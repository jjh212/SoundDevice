# STEP08 — T01 shared 68f direct-request independent review and multi-source boundary conformance directive
[한국어](T01_SHARED_68F_REQUEST_INDEPENDENT_REVIEW_KO.md)

2026-12-13 KST. Intake HEAD 5dc2f9b5bc1bb45827d79b2f9a543e1bf5d4c0bb. [Field report](T01_SHARED_68F_REQUEST_RESULT.md), [approval](T01_SHARED_68F_REQUEST_APPROVAL.md).

## Decision
Actual shared 68f acquisition/delivery at48kHz demonstrated. Overall T01 FAIL_OR_UNPROVEN; T02 held. Retain 68f specification and 1ms declaration. Authorize isolating conflict between single-source restriction and shared operation and identifying minimal resolution. Persistent low-latency requester product adoption not approved.

## Independent checks
Direct review of original/Results.txt, original/epoch_8/Results.txt and derived/ActiveEpochSummary.csv for run 20261213-192934_895d4482: DEADLINE180000ms,104 epochs,1 PASS,103 failures. Epoch8 68f/159664 matched frames/2348 records, zero modified/missing/extra/metadata/sequence/ETW loss/B11/13/31, terminal_ok=0 reason10. P2 span3325.27ms. Four active epochs total4074544 matched frames, others480f. Reported P1/P2 mean1.416806689/1.416819131ms and zero >2T limited to short 68f interval. Sustained concurrent68f and overall P01 unproven. Reported 105 of181 snapshots68f, return480f after release, two request S_OK are implementer-reported. Exact branch for each of100 ARM Win32=22 failures unresolved.
Directly inspected PcmDelivery.cpp at product 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0 blob 2615912b574862d2082bb6528c4222766fe7137d: lines317–323 reject ARM when entry->running>1; lines614–634 terminate ReasonMultipleSources for running!=1 or existing c->source; lines771–795 reject live attach when running!=1. Multi-source conflict mechanism confirmed. Individual ACX stream roles and final mixed PCM boundary unidentified. App active session count is not equivalent to ACX source count or mixer ownership.

## Continuation
1. Reuse source and field evidence first: identify each ACX render source, processing mode, format/packet size, RUN/STOP, concurrent overlap, actual P1 payload/protection and relation to Windows engine period. Do not equate RAW/DEFAULT with shared/exclusive. Add only missing minimal diagnostics. Distinguish normal final shared mixer PCM from distinct raw/processing paths or lifecycle overlap.
2. Identify a solution delivering actual final shared PCM under single-consumer contract. Preserve consumer isolation, exclusive ownership, protected-content rules, generations/lifecycle and successful P01 paths. No blanket removal of running-count restriction, arbitrary first/last source selection, duplicate PCM concatenation, arbitrary mixing/splitting or forced OS settings. If final mixer boundary cannot be established report constraints and supported architecture.
3. Only propose/implement necessary minimal product correction when evidence establishes cause. Confirm existing successful exclusive path, actual shared PCM exactness, concurrent shared/transition restoration and actual 68f P1/P2. Reuse180s observer, P01–P06, transition and pop/tick evidence; no unnecessary repeats or new numerical gates. After48kHz stabilization assess eight-rate mapping. Persistent requester adoption requires designer decision. Distinguish test audio from final product output; no unauthorized dummy stream.
4. Preserve implementer responsibility for missing playback guidance; do not reclassify as user error. Clear preparation instructions and actually perceptible cues. Apply native 7-Zip -t7z requirement; do not recompress or repeat historical results.

## Limits and submission
Direct review of registered core original text/derived CSV and pinned product source only; no independent full 7z, ETL/PCM or raw API/timing audit. No product modification or new field measurement here. Submit bilingual cause/resolution report and necessary minimal correction/actual results with pinned link. Retain T02–T08 scope.
