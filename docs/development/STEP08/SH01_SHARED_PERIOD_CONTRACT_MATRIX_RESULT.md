# SH01-rc.1 — Shared 0.5ms contract and 24-cell field result: independent review request
[한국어](SH01_SHARED_PERIOD_CONTRACT_MATRIX_RESULT_KO.md) · [Directive](https://github.com/jjh212/SoundDevice/blob/13b81bfadcb62228252d871888822f3784101805/docs/development/STEP08/SH01_SHARED_PERIOD_CONTRACT_MATRIX_DIRECTIVE_KO.md) · [Product commit](https://github.com/jjh212/SoundDevice/commit/98540ef6b512fa67be6d9455a35388505b1fbad6)

2026-12-16 KST · Implementer · run 20261216-014045_f95e3d73. 24 finalized, 23 initialized, 19 exact PCM/normal 30-second observations, five negotiation/interruption failures. **All seven complete 48-family observations fail real-time supply. All eight 64-family observations have exact PCM and best supply stability, but internal terminal debt is not directly measured.** Conservative implementer verdict 1 PASS* (64/352800 trace recovery evidence), 11 HOLD (residual trace debt/recovery uncertain), 12 FAIL (one negotiation, four interruption, seven rate). PASS* is observed recovery evidence, not direct internal debt or independent approval. No new numerical gate, promotion, or additional trial.

## Identity, integrity, recovery
Actual Fix01 runner/builder PowerShell parser PASS; earlier parser failure never ran, fix limited to truncated/duplicated script. WDK/MSVC Release x64 build, existing certificate sign/verify/catalog membership PASS, mapping24/24, tester one C4996 sscanf warning. Product 98540ef6b512fa67be6d9455a35388505b1fbad6 from shared Golden 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16. 44 build source pins, only Device.cpp changed. Direct actual SYS/INF/CAT SHA256 and candidate copies match. Unsigned SYS, complete product source and original Golden preservation rely on build receipts rather than direct whole-file comparison. Four actual tester source Git blobs rehashed and matched. Full three volumes981668037B, Review18489452B, all4 direct SHA256 matches; extracted3058/2970 files, 3607215080/100393651B. All2970 common files hash matched, 2838/2838 entries in24 manifests matched sizes/hashes, all24 completion receipts matched contract/row/manifest.
Directly read P1 ETL provider event2 104-byte TraceChunk and P2 96-byte Record+QPC spool: all576670 records/100721286 frames header and PCM exact, zero missing/duplicate/header/sequence/payload errors. All507747 event3 boundary records match CSV multisets across24. PCM present in23, absent in1; received partial PCM exact does not imply uninterrupted supply. Complete19 matched94980825f and steady observed94960226f. P0 mixer correspondence unestablished, T01/T02 NOT_MEASURED, T12 only. Partial-observation metrics descriptive. Direct recovered SYS/INF/CAT hashes 423b0d835d128c24cb6f4b5a08f9cf18a5c3127b4d7ae00322534cf0e1efc0cb/f712d708fc787f1a700e6387062ca0969d9d04a2502acc6526469f4824b53ded/159c9ece32fbe3f27cf9d92c675f98f134710dcefa8db84b9b8f71a48ec6e428 matched; recovery tester144072f/3s PASS, default roles/format receipt, restored minimum10204hns, no active journal. KS property recovery comparison OPEN; loaded memory and actual app routing/exclusive priority not directly verified. Private evidence D:\SoundDeviceLab\SH01_SharedPeriodContractMatrix30 and split archives.

## Contract and formats
Historical shared Golden min H45/48/89/96/177/192/353/384 → candidate23/24/45/48/89/96/177/192. Fundamental1 all8, default=max441/480/882/960/1764/1920/3528/3840, all24 targets legal. Pre-install actual recheck only44.1/48k, other6 proposed capability HRESULT0x88890008; distinguish historical evidence. GetDevicePeriod10204→5215hns. Unique adapter AUDIO list raw base/RAW/DEFAULT5000hns but topology exact alias match0 and runner DECLARATION_OPEN; exact attribution and recovery property comparison incomplete. Actual target engine H/ACX H/S observed for23 including four interruptions; runner full targetMatch19. 44.1/29 InitializeSharedAudioStream0x88890016. Actual44.1/44 and59 PCM16 integer encoding1 despite requested/engine float32, other21 actual float32 encoding3. Not integer PCM32 comparison. 44.1/59 format target unmet.

## P01–06 24 cells
T=actual H/Fs. Trace debt B53+period, B56 adjustment, B55 repayment, B54 temporary extension excluded, zero-initial reconstruction; not direct internal final debt. CPU one logical core, two processes separately; detailed percentiles/max, phase/gap/T12/memory and review status in private derived CSV. Sum P2 endpoint spans601.8211348s including partial failures, not scheduled720s. HOLD is conservative recovery uncertainty, not new numerical gate.
| Family/Fs | Target H | Actual S | PCM bits/encoding | P1/P2 rate % | Peak/residual trace debt ms | P1/P2 >2T | P2 short | P2 jitter P99 ms | T12 P99 ms | Receiver/render CPU one-core % | P01 |
|---|---:|---:|---|---|---|---|---:|---:|---:|---|---|
| 32_44100 | 29 | — | — | —/— | —/— | —/— | — | — | — | 0.000/— | FAIL negotiation |
| 32_48000 | 32 | 32 | 32/3 | 99.9756/99.9745 | 50.6029/7.8967 | 797/884 | 70 | .7527 | .1398 | 4.631/.677 | HOLD |
| 32_88200 | 59 | 59 | 32/3 | 99.1585/99.1846 | 2.7780/1.7891 | 6/8 | 3 | .8240 | .2447 | 4.321/0 | FAIL interruption |
| 32_96000 | 64 | 64 | 32/3 | 99.9983/99.9989 | 14.0349/.0214 | 735/907 | 127 | .7422 | .1683 | 4.006/.781 | HOLD |
| 32_176400 | 118 | 118 | 32/3 | 99.9995/99.9998 | 7.5041/0 | 436/474 | 26 | .7202 | .1244 | 5.090/.736 | FAIL interruption |
| 32_192000 | 128 | 128 | 32/3 | 99.9980/99.9969 | 7.5376/.0727 | 666/810 | 83 | .7284 | .1483 | 4.526/.989 | HOLD |
| 32_352800 | 235 | 235 | 32/3 | 99.9978/99.9983 | 26.8554/.3649 | 761/894 | 52 | .7465 | .1318 | 5.671/.729 | HOLD |
| 32_384000 | 256 | 256 | 32/3 | 98.7823/98.7749 | 56.4960/56.4960 | 202/225 | 6 | .8110 | .1369 | 3.933/.327 | FAIL interruption |
| 48_44100 | 44 | 44 | 16/1 | 96.9167/96.9161 | 184.7116/183.1202 | 12/11 | 17 | .5229 | .1554 | 2.569/.766 | FAIL interruption |
| 48_48000 | 48 | 48 | 32/3 | 83.8444/83.8446 | 4845.8117/4845.8117 | 727/582 | 33 | 1.0409 | .4668 | 3.485/.937 | FAIL rate |
| 48_88200 | 88 | 88 | 32/3 | 79.2554/79.2557 | 6224.3758/6224.3758 | 935/797 | 120 | 1.0570 | .4687 | 2.861/.469 | FAIL rate |
| 48_96000 | 96 | 96 | 32/3 | 82.0962/82.0958 | 5370.8003/5370.2903 | 964/793 | 30 | 1.0524 | .4668 | 5.358/1.094 | FAIL rate |
| 48_176400 | 176 | 176 | 32/3 | 83.9295/83.9291 | 4820.1898/4820.1898 | 799/642 | 107 | 1.0509 | .4661 | 4.734/1.094 | FAIL rate |
| 48_192000 | 192 | 192 | 32/3 | 81.4901/81.4890 | 5553.4401/5553.3151 | 840/696 | 29 | 1.0517 | .4663 | 3.955/.521 | FAIL rate |
| 48_352800 | 353 | 353 | 32/3 | 80.6385/80.6391 | 5808.0815/5808.0815 | 761/635 | 17 | 1.0600 | .4662 | 4.267/.885 | FAIL rate |
| 48_384000 | 384 | 384 | 32/3 | 82.6564/82.6570 | 5204.4780/5204.3530 | 653/514 | 23 | 1.0439 | .4646 | 4.683/.729 | FAIL rate |
| 64_44100 | 59 | 59 | 16/1 | 99.9965/99.9976 | 66.0329/.7157 | 5/6 | 73 | .7120 | .4635 | 3.381/.625 | HOLD |
| 64_48000 | 64 | 64 | 32/3 | 99.9337/99.9348 | 97.8966/18.8145 | 5/6 | 87 | .7272 | .4645 | 3.226/.677 | HOLD |
| 64_88200 | 118 | 118 | 32/3 | 99.9926/99.9938 | 123.6547/.6875 | 1/3 | 141 | .7667 | .4657 | 3.695/.625 | HOLD |
| 64_96000 | 128 | 128 | 32/3 | 99.9273/99.9262 | 197.2068/20.6774 | 6/6 | 110 | .7244 | .4641 | 3.903/.885 | HOLD |
| 64_176400 | 235 | 235 | 32/3 | 99.9832/99.9842 | 77.8953/5.5420 | 3/4 | 113 | .7884 | .4645 | 4.683/.677 | HOLD |
| 64_192000 | 256 | 256 | 32/3 | 99.9587/99.9597 | 23.6594/11.2250 | 2/6 | 158 | .8060 | .4544 | 3.798/.521 | HOLD |
| 64_352800 | 470 | 470 | 32/3 | 99.9994/100.0007 | 59.5251/0 | 8/10 | 165 | .7764 | .4641 | 4.838/.677 | PASS* |
| 64_384000 | 512 | 512 | 32/3 | 99.9608/99.9619 | 491.2571/10.3624 | 7/8 | 410 | .7821 | .4678 | 5.047/1.093 | HOLD |

## Conclusion and cause isolation
32 family: 44.1/29 negotiation rejected; 88.2/59 B13 .2293s, 176.4/118 B13 21.0474s, 384/256 B11 4.6233s, all reason6 submission invalid. Four complete cells P2 >2T3495/mean873.75. 48 family: 44.1/44 B13 reason6 5.9329s; seven complete cells P2 rate79.2557–83.9291%, residual trace4820.1898–6224.3758ms, P2 >2T4659/mean665.57. P0 submitted count also below nominal, zero render timeouts, suggests submission/consumption coupling but does not establish cause. P1 and P2 both slow, not solely delivery boundary. 64 family: eight complete cells P2 rate99.9262–100.0007%, P1/P2 >2T37/49, P2 mean6.125; residual trace0–20.6774ms, peak23.6594–491.2571ms. Only352.8/470 complete30s+trace0; review other seven. Recommend64 family as stability-priority baseline for next design discussion, not final adoption or automatic abandonment of32/48. Separate severe48 rate regression,32 faults,44.1 format/negotiation. No source modifications, new trials or promotion before designer/independent reviewer instruction.
| Artifact | SHA256 |
|---|---|
| Fix01 runner | b1696291405ab074dfe3bd137abad8f27a8d9b465f74d8299b0576d45411d3a3 |
| Builder | dd0df7403717418d5c8b0c823a9ebc564d5c12ed62e5dc1b1b00886f251a890f |
| Tester source | fe02c667c33c3376089fc5e4c6f4df944520252d0bec3a80a20d0be56a233a3f |
| Tester EXE | 8927d5f7f42150fe2f53f29dee254a3075cdc31044fce938cbbc731bf234b979 |
| Unsigned SYS (build receipt) | ea65853a9cd718efce070636d056e631c9c9aa67fb79adade172df4cb472f290 |
| Signed SYS | a57cc21b1f025682b8e870bf32f5352847d6e45dd9b8d117f1393c41fc851fd4 |
| INF | 754e37aa63f8faa347ffda3ff94294a4fe4ade6d7635213ad564f4deb4716e9e |
| CAT | e1aa5e19e0d958c5bbcafb34853e2e1f1f333e6269fec2850f38cae968e309f8 |
| Full .001 | ef41a305eb739d6e0ae2a7622559b2d675b0fc369b05acfc55dca8c2d797e1d8 |
| Full .002 | 125ee071c2f2748c7650653c317cd7c7a771e68178805375dcf5ac9e417cb850 |
| Full .003 | 2348c502e6603145bcdb377dc1c5bfb48da6acbb5b11a40dd7ea13b11252abe9 |
| Review .001 | 290545a4a475b4b577c8640c5cea65c74402e4a8fd0762b1feb570f7ba6f4e66 |
| Derived 24-cell CSV (private transfer) | 3a2fe9cbf46ba445f4c36a9221d798d9ecf93d7b3eea54d8ab3de50ba25a731c |
