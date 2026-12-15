# ASIO v1.1.0 — Performance refinement closure and selected policies
[Korean](A04_V11_REFINEMENT_CLOSURE_KO.md) · [rc.6 result](A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_RESULT.md)

2026-12-16 KST · Independent verifier · Designer decision: close performance refinement because the approved acceptance criteria are satisfied and move to shared-mode design discussion. Baseline f7481d59d7f8b3c7143e3ba1068fa98d3c4a978e.

## Closure
Cumulative P01 PASS 32/32, PCM exact100%, normal continuous delivery/terminal, final debt0. P02–06 measured and compared; no separate numeric gates; prioritize delivery stability. Combined evidence across different successful DLLs, not a completed single-DLL matrix. Accept rc.4 44.1/384k policies; reject rc.4 changes for 48/88.2k. Reject both rc.5/6 changes, retain rc.1 successful policies. rc.6 48k P01 HOLD(D=.1629ms), 88.2k P01 PASS but inferior P03. End further performance candidates and repeat field trials.

|Fs kHz|H32 actual H|Selected policy/measured version|P2 >2T|Peak debt ms|
|---:|---:|---|---:|---:|
|44.1|29|rc.4 preventive500us, T/4|243|2.1889|
|48|32|rc.1 baseline, T/8|64|40.7451|
|88.2|59|rc.1 baseline, T/8|36|40.0616|
|96|64|rc.1 baseline, T/8|53|2.7264|
|176.4|118|rc.1 baseline, T/8|106|7.0231|
|192|128|rc.2 debtOnly500us, T/8|99|1.9283|
|352.8|235|rc.1 baseline, T/8|99|1.4499|
|384|256|rc.4 debtOnly500us, T/8|71|1.6609|

All eight rates in each 64/128/256f family retain rc.1 baseline, T/8. Totals rc.1 29, rc.2 1, rc.4 2. Preserve Hmin=round-half-up(32*Fs/48000), actual variable S=H, max4096/granularity1/preferred=max(128,Hmin). Exact actual rate/H selection only; preserve safety floors, rational nominal, ownership/PCM/transport/ABI and normal restoration.

## Pinned evidence
|Version|Report commit|Field DLL SHA256|
|---|---|---|
|rc.1|738c0cec9981da6329230922b9c0169c3ed81254|5924bc8d0798da2c4b401a058e05706230eff353dc58c01c29411d9deaf5efe3|
|rc.2|90e0043afa7ea248459dd47833768c059eef4599|085a44e533b9472de4815a18906b22890957f70e41863f665620266bb8e1675b|
|rc.3|a2d0636141240fba994384fa6b61e925e51225e2|e3f6f19f64abd44c6fc774952c4a5249b4cd664fbd55fc7261b974e6391c7362|
|rc.4|39ce6aada26486efd527b287cef908a4c652bf31|3305ab77de3de839fdbf52704088e068cc0029df85463c9a15bf2f2e20cb6ca1|
|rc.5|3a8e17ded0b78925e40ee4645b8a7e4aa877c297|8019932e2b8187f41115787cf77b6b3890b24c1c0b8f04244621785ee93ff9af|
|rc.6|f7481d59d7f8b3c7143e3ba1068fa98d3c4a978e|d2dc120c459daab0bc339c15b682b6a9464aa807fc91a025080bcfdd32383d88|

Verifier compared submitted CSVs, field logs and embedded actual source changes. Direct archive extraction/rehash unavailable due to access restrictions; inherit implementer raw-data audit. Binary identity from field hashes. Preserve originals and failed evidence.

## Next status
- Performance refinement and policy selection complete. Single-DLL integration/identity verification and Golden v1.1.0 designation remain open. Do not adopt the entire rc.4 DLL unchanged; restore 48/88.2k baseline policies. Retain existing ASIO v1.0.0 Golden. No implementation/retest/promotion without separate approval.
- Begin discussion of both shared modes. Designer has decided to change the prior 68f reference to rate-scaled 64f@48k. Target negotiation versus actual ACX H=S delivery, common engine period for simultaneous apps, requester policy, preparation/conflicts/transitions/restoration remain design discussion items. Preserve both existing 68f Goldens. No shared implementation directive or field-run approval yet.
- A06-03–06 and release tasks remain pending; settle sequence after design discussion. No product source changes.
