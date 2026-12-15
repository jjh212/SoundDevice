# SH01-rc.3 — Shared H32 44.1kHz negotiation boundary and 88.2kHz recovery field result, independent review request
[한국어](SH01_RC3_H32_REMAINING_RESULT_KO.md) · [Directive](https://github.com/jjh212/SoundDevice/blob/f0897e1568a5e534a6cb09f0d6b9901a53eabfe0/docs/development/STEP08/SH01_RC3_H32_REMAINING_DIRECTIVE_KO.md) · [Preparation](SH01_RC3_H32_REMAINING_PREPARATION.md)
2026-12-16 KST · Implementer · run20261216-030114_7be102ff · product6f4999b685b8e9d0ec60ee4787cac51dfa3461b3. **2/2 finalized, recommend P01 PASS for88.2/59, FAIL negotiation for44.1/29.** Cumulative success evidence7/8 across rc.2 six and rc.3 one, not same-DLL full matrix. No automatic adoption or Golden promotion.

## Actual 44.1kHz initialization boundary
Identical native/proposed float32 stereo44100; MATCH_FORMAT=0, IsFormatSupported S_OK, min23/fundamental1/target29 legal. InitializeSharedAudioStream still0x88890016. Actual begin/end QPC564319849975/564320045926 (19.5951ms), no P1/P2. All six B75–78 raw ETW events within initialization (18.6626–18.6752ms). B75 request116B/count2/blockAlign4; B76 NTSTATUS0; B77 two MDLs4096B each/offset3980,0; B78 each116B/bounds1. Allocated29 frames=116/4. Allocation call, return and MDL observations succeeded before initialization failure. 4B/frame differs from proposed float32 stereo8B/frame, but diagnostic did not record actual encoding/channel, so PCM16 stereo not established. Exact subsequent ACX/engine failure boundary remains open. Released current H441. No successful shared H29/S29 stream. No speculative allocator changes, relaxed guards, larger H substitution or automatic repeat. Recommend independent review of actual ACX format contract and subsequent initialization boundary.

## Actual 88.2kHz recovery
Actual engine H=S59, float32 stereo, full30s and normal source transition terminal. P1/P2 44857 records/2646563 frames exact (2646032 observed/531 drain). R3 B63 observed, B67/B68 each one unique; zero B11/B13/B31. B55 7510, 6386 above836hns, maximum1672hns, zero above1672. B53+period additions8946846hns equal B55 repayment8946846hns; reconstructed peak158770hns/final0 match direct B68/B67. Recommend P01 PASS. P2 endpoint span29999.778ms; independent raw P1/P2 rate/gap/short/jitter/drift match. Raw T12 P95 .0650ms added (absent in runner aggregation). P2 >2T down43.43%, short gaps down74.82%, accumulated excess down48.09%. Recommend adopting rc.3 repayment for88.2 only, preserve prior six approved cells. Single observation does not establish causation/reproducibility.
| Metric (88.2kHz/59f) | rc.2 | rc.3 |
|---|---:|---:|
| P1/P2 rate % | 99.992449/99.992576 | 99.999307/99.999720 |
| Internal peak/final debt ms | 16.0368/1.8148 | 15.8770/0 |
| Added/repaid debt ms | 1069.4812/1067.6664 | 894.6846/894.6846 |
| P1/P2 >2T | 541/1430 | 518/809 |
| P2 excess ms | 154.194673 | 80.042399 |
| P2 short gaps | 1783 | 449 |
| P2 max gap ms | 2.0195 | 1.9266 |
| P2 jitter P99 ms | .791666 | .740566 |
| P1/P2 endpoint drift ms | 2.265294/2.227059 | .207957/.084122 |
| T12 P99/max ms | .4426/.7670 | .2611/.6946 |
| Receiver/render CPU one-core % | 9.22757/1.457996 | 6.73846/.885214 |
| B53/B55 | 1347/13995 | 1113/7510 |
| B69/B70 | 15/0 | 3/0 |
| P01 | HOLD | PASS |

## Audit and recovery
Full32414907B/Review1733168B direct SHA2562/2; extracted315/293 files, 116850481/8573407B. All293 common file hashes and182/182 entries in two manifests verified sizes/hashes; both Complete contract/row/manifest receipts matched. Direct full comparison of P1 ETL event2 104B TraceChunk and P2 96B record+QPC:44857 records/2646563 frames exact. Event3 boundary21685 (44.1 six/88.2 21679) matches CSV multiset. Raw P2 observation window44848 timestamps/frame entries match CSV. Field source map44 inputs3 changed/41 unchanged, direct hashes of three submitted sources match; complete protected sources not directly compared. Actual SYS/INF/CAT and installation copies match. Windows parser, WDK/MSVC build, existing signer/catalog membership, eight mapping self-test passed; existing sscanf C4996 warning. 0.5ms DECLARATION_MATCH actual min5215hns; rollback restores10204hns. Actual rollback package hashes match prior, 144072f three-second functional recovery PASS, no active journal. App route/priority separate unverified. T01/T02 unmeasured absent P0 mixer correspondence; T12 capture-to-consumer. Other six not rerun. Request independent review without additional edits/trials/promotion.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | 5924c3970121757636c5ad213101bd30837380cee3cd1553bd37f7403f059f79 |
| Builder | cfdb00ac981a3491e8aa637b8f437b41366cdfbb1537163835376bca44e8614f |
| SYS | d38781b516dbf68bb962b0b51ccdbf7b19dc716b65c9d6fad9bccf6ed9ff8096 |
| INF | 28ae7fad3dca15a42c339e171f31b1f8fb0937c889a8ab99650151170e276000 |
| CAT | 11750ea52b49e0aa1ea5cf36a1c00741bf5c1f807a81fa4d50076fc8b01c7f25 |
| Tester EXE | ac1eb72e6a082601e1b263f08c5d1b19c4573da175a8c58e04e03be7c5c9414e |
| Tester source | 022365dbfaffc672a6cfd7816f448c84d65d38b028fe3bac2313878e769dbe7d |
| StreamEngine.cpp | 91b69d10e9bda47ac56d0a3decda211568050d5069783c062597ff5fd019ee2c |
| PcmDelivery.cpp | 84310af4475cf1ab4de757a7aaea5b524c8faaa4d4d8df6378d07b9668792e3a |
| PcmDelivery.h | cbfdfed45de98f565fee9879e2d80e219091fdbd6e561ba7709b586f990f84ff |
| Full .001 | eb2a65a639a797b2aaa64cc0891c6ca082be7082c16091c3f8bba903c985774e |
| Review .001 | 280b7a40b54636600c823d0549be05d7724868e0fe4206ac85e0c3eb088944a1 |
| Derived CSV | 8e132f0af2a4939dc2803c09ec30972647e4724fd8f709be1f90fae9745416e6 |
