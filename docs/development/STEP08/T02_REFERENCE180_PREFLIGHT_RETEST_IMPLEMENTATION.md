# STEP08 — T02 independent reference runner local preflight correction and 180s retest preparation

[Korean](T02_REFERENCE180_PREFLIGHT_RETEST_IMPLEMENTATION_KO.md)

2026-12-14 KST. Revised directive c675ce8881be4e90aa3ce7559518e481a27acdbe. Preserve both previous independent decision 763a4a645cccc1a36b3a306f57ed81063e5e7124 and revised directive branch history; retain original preflight record.

## Changes
- Replace runner's name-only abort with contextual logging of UTC, matched process names, PIDs and count in GameProcessNameObservation.json and console. Name alone establishes neither external rejection nor protection activity.
- Independent unprotected WASAPI reference only; no actual DJMAX execution request, game/anti-cheat process/service/settings or OS signing policy changes, or external rejection bypass.
- Preserve devcon original output, exit code, stage and recovery handling. Add FailureDetail.json with UTC, stage, original error, ID and category; preserve observer console. Attribute errors only to evidenced command/source.
- Keep existing ExperimentContract identical to reuse the already compiled observer and signed package from the blocked experiment. Separate RetestAuthority in RunStatus. No product/observer source change or driver build/signing.

## Self-check
Static text comparisons confirm unchanged contract, Install-ForTrials and Recover-Active functions; name-only throw removed, diagnostic logging present. Preserve 180s, Enter, P01–06 collection, package identity/signature, collision checks, recovery and native7z. No Windows parser/runtime test or confirmation of external rejection. Observer blob36bd6ca3708aea8e103a2a59d19c7fdc2f5237bc and product3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 unchanged.
Pinned runner 9fa55d07effaa2cd01894471fe8784b1465596f6, blob6d16cf84c439caf9815ad945180cef6a7fc8fcc9. Same filename and result root D:\SoundDeviceLab\STEP08_T02_Reference180. Acer default, automatic reference preparation, Enter then180s. Actual DJMAX remains NOT_TESTED_ANTICHEAT. Record bilingual field results after measurement.
