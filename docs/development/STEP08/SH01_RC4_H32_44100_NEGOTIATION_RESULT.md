# SH01-rc.4 — Shared H32 44.1kHz/29f initialization field result and independent review request
[한국어](SH01_RC4_H32_44100_NEGOTIATION_RESULT_KO.md) · [Directive](https://github.com/jjh212/SoundDevice/blob/2386d7db717fdc216c07eaa7639df5bb7548dfae/docs/development/STEP08/SH01_RC4_H32_44100_NEGOTIATION_DIRECTIVE_KO.md) · [Preparation](SH01_RC4_H32_44100_NEGOTIATION_PREPARATION.md)
2026-12-16 KST · Implementer · run20261216-032405_207a1ba6 · product757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d. **1/1 finalized, P01 FAIL negotiation, no 30-second supply.** Prior rc.2/rc.3 cumulative7/8 unchanged; no new pass or Golden promotion.

## Actual format and initialization
Native mix float32 stereo44100; explicit PCM16 stereo WAVEFORMATEXTENSIBLE/valid16/mask3/blockAlign4/avg176400, MATCH_FORMAT=1, SetClientProperties S_OK, IsFormatSupported S_OK, fundamental1/min23/target29 legal, default441/max441. Actual ACX B79/80 encoding1/channels2/container16/valid16/blockAlign4/rate44100/avg176400/tag65534. B81 PCM subtype00000001-0000-0010-8000-00aa00389b71, B82 RAW GUID9e90ea20-b493-4fd1-a1a8-7e1361a956cf, B83 mask3. Same failure with matching requested/actual ACX formats; float32/PCM16 difference is not necessary for failure. Persistent mix unchanged. No running engine H or actual S established; allocation H29 is not stream success. Released mix float32/H441. Init QPC578025576518–578025782081 at10MHz, 20.5563ms.
| B / stage | Relative to Initialize begin (ms) | Actual result |
|---|---:|---|
| 79–82 | 18.4949–18.5221 | PCM16 stereo 44100, subtype PCM, RAW GUID |
| 83 stage0–5 | 18.5222–18.5838 | mask3, all five status0 |
| 75/76 | 18.6704/18.6779 | 116B ×2, allocation status0 |
| 77/78/88 | 18.6781–18.6789 | MDL4096B ×2, packet offsets3980/0, bounds1/1, descriptor type2, MDL byte offsets0/0 |
| 85 | 18.7311/18.7316 | GetHWLatency entry/return status0, FIFO128B, Delay0 |
| 86 | 19.2668/19.2773 | FreeRtPackets entry/return |
| HRESULT | 20.5563 | 0x88890016 |
B84 Prepare/B87 Release zero observations, not proof of noninvocation. B86 returns void, not a success NTSTATUS. All22 raw event3 26-ULONG payloads and provider/event headers checked against CSV one-to-one; ETW_lost/malformed/boundary_malformed0. P0/P2 actual0B, P1/P2 frames0. No steady supply, debt, jitter, T01/T02/T12 or P02–06 steady performance measurements. Exclude failure-window resource data from performance comparison. Normal worker terminal cleanup is not P01 pass.

## Leading follow-up hypothesis
Actual CStreamEngine::GetHWLatency returns fixed FifoSize128, Delay0. Microsoft callback contract specifies FIFO bytes and delay 100ns: https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_get_hw_latency . PCM16 H29 packet116B, FIFO128B=32f, exceeds one packet by12B/3f. Prior successful rc.1 44100/44 and59 PCM16 packets176/236B exceed128B, other successful float32 H32 packets at least256B. Observed allocation success→latency return→free→HRESULT failure. Prioritize reviewing FIFO declaration versus individual packet size. Internal Windows rejection rule and causal relationship not yet proven; distinguish two-packet total232B. Establish actual virtual device FIFO existence/size before independent reviewer approves a justified latency contract correction. No FIFO reduction, H substitution or new experiment on this result alone.

## Audit and recovery
Full2749365B/Review600374B direct SHA2562/2; extracted173/154 files, 21553921/2745278B, common154/154 SHA match, manifest49/49 sizes/hashes and Complete contract/row/manifest match. Actual signed SYS/INF/CAT, installation copies and receipt match, actual unsigned SYS receipt match. Four changed source hashes and Git blobs match; 44-entry source map40 unchanged per field SHA records, not direct complete protected source comparison; four tester source blobs directly verified. Windows parser/build/sign/catalog membership/eight mapping self-test passed, existing C4996 warning1. Declaration5000hns/min5215hns, rollback min10204hns. Actual rollback SYS/INF/CAT hashes match prior423b0d835d128c24cb6f4b5a08f9cf18a5c3127b4d7ae00322534cf0e1efc0cb/f712d708fc787f1a700e6387062ca0969d9d04a2502acc6526469f4824b53ded/159c9ece32fbe3f27cf9d92c675f98f134710dcefa8db84b9b8f71a48ec6e428. Recovery tester144072f/2001records PASS, default roles/device format receipt match, no active journal. Loaded memory/app route/exclusive priority unverified. Runner SHA from field receipt. Other seven not repeated. Raw evidence private. Further implementation/trial awaits approval.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | 39d921b9263318f80722ed854a4b92d92a80b76590869f3933c3c33be1c55e8c |
| Builder | 7b619de137dbbce7b15296bf5d9a74ca2ca98b910debcdfc77afbf18160c8d40 |
| Signed SYS | 73d554eb016d7b086ad272a3b8ba2715fd47138ca9bd2c10f941bd84d8e89936 |
| Unsigned SYS | a9e00d8794fe75f94df4132909564664f507d3300d831eb3b194a30cc7fce183 |
| INF | d0a4e22b4c6baf736f0cd0a0b397b3f9acd894f09aadc991274a2bd5aae1dbc0 |
| CAT | f92c18fb89b666fe7dc997514ec6e1418c8c3c3f2dda1a1572a39f5b9cc16982 |
| Tester EXE | ebd9a7d5e9dbc479f21efbee6348f71ec2224fcca3dae82d658623aa890e7e6a |
| Tester source | ad9314665008bd0470fd1e052ac3513bffd4c8699564544086462547f5da20f4 |
| PcmDelivery.cpp | 8e8993d733d0dc05b045a702c57414f0b0b274f34295a97a04fa24f193a3868c |
| RenderCircuit.cpp | fbeda31ccfddf39480a0a9e68ce1dafca68fcc5213c99cb02feebf5a1b831f57 |
| StreamEngine.cpp | 3e61e57b3dc969021d647897619436d1a492eeadc6e927982ecc537bb181e2a5 |
| StreamEngine.h | de02850e578e932258b71d353171ded297a328ac325738b44252bc25ebce201d |
| Full .001 | 4a8da2e451b8c3eb7c581d76cf995cf6246f1c05f98bc5a8307d1ff819b7c3c5 |
| Review .001 | da16973de91521adf3186413ce342c30ea1297e787a7e60e43d63be55a461338 |
| Derived CSV | 541e3caff723648947df1ebc477c6bbb6679a702aeb6df5d1a5dee5934eaca88 |
