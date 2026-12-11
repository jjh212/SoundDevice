# R5.3 result — 52 frames Bit-perfect PASS, mixed performance
English | [한국어](R53_CLOCK_RESULT_KO.md)

2026-12-11 KST. Designer fixed Ultra/Low Latency reference at 52 frames and Bit-perfect as absolute gate. 48k PCM16 stereo exclusive/event, one 60s trial, existing 7 credits/MMCSS, separate YouTube output, uncontrolled load, concurrent DSD512 not tested. R5.2-based cap 3250HNS for 52 only. Actual build/test signing/installation and original file/live endpoint restoration reported successful (not loaded-memory attestation); no user-mode rebuild; multiple common/driver translation units rebuilt. ZIP/binaries retained locally, not publicly uploaded.

Runner 13df7e3a5e7d0bd7c65ec8bf41a4459e894749c6; driver 714dfe34ebc2a107b104d5e77ef39ef8c23cc6e1; tester c7957b34036a04395123fe29b1f2ed7ff64913f0.
ZIP STEP07_R53_Clock_20261211-131617_6dd67436.zip, 30161670 bytes, SHA256 294DA3A04E62AC6317368B22AFE70D1FD11E3E289A503D222D8350D5CEC43ED9.
Manifest 080231D53242C2E0FE51524FC4B71843F61B45C6FC63B35471DBB19D6CFB5955; BuildIdentity 233893A90AA1BA874021B8787E89B0510F9558ABDEBFD605D5F5945F8ACB2AB0; RunStatus D0F8EF15A0DFF521BEB45FBA75F6A0EBBE78990A2106047E2FEEA1CDD05A4FE8; SourceBlobs C5404C98FD24DFA328EE4B162D1310D225451659198F0411BADC6D0C81D785BC; Trials 28240D47E518C0082BDFA1F5159B1DBBF67674AD2C8E9EB054EEBF3CC3F2335C.
Signed SYS 90B77F0F2BDB20E921B7323A430D1C2B184B3E01C22911FF83F9D198A45429D5; unsigned SYS F52787B8FBF587B9E932C54F6E9598BD60724518F6A93FC7A4421FA8605911E3; INF 50D29B7340BF3BA8B07A8A9BD93C037DB17D2CC8A6FAF9824645B2F275D502B2; CAT A24AEBE2E281A35F02CF1A79CEEE5DE7E2C16DE2DC21064529953D15BF8805D7; tester B6A418C7F92D1E48B06F367E0B605990B132E30519594EE7E47ABB53D9406402.

|Metric|R5.1 60s|R5.2 60s|R5.3 60s|
|---|---:|---:|---:|
|Cap HNS|2500|4000|3250|
|Exact frames|2880072|2880072|2880072|
|Effective Hz|47991.8440281|48000.3076909|47999.3011898|
|Drift ms|10.1964|-.3846|.8735|
|Phase p2p ms|71.6575|4.9397|8.30633333333|
|Jitter P99/max ms|.449466666667/1.03416666667|.483866666667/1.27986666667|.488466666667/.990566666667|
|Gaps >2T|0|2|0|
|B58|3676|15423|10392|
|T01 P50/P99/max ms|2.0093/2.7514/3.479|1.9964/2.6991/3.4316|1.9993/2.6693/3.4101|
|T12 P50/P99/max ms|.0617/.4695/.7846|.0777/.4689/.7489|.0747/.4694/.7566|
|T02 P50/P99/max ms|2.1065/2.8623/3.5737|2.121/2.8639/3.6639|2.1185/2.8533/3.521|

Direct raw-evidence checks: all 64 manifest sizes/SHA match, only manifest additional. P2.bin 55386 records, all 2880072 frames (2880000 synthetic tokens + 72 zero tail) exact, contiguous record_seq/first_frame, P1 QPC matches observations. Field P1/P2 exact reported, zero modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap/ETW lost/malformed, B13=0, B40/41=3/3, terminal5/3, accepted=published=55386, pending/inflight=0. No separate independent P1 ETL decoding. T01/T02 signal-frame-weighted and T12 all records, higher percentile (consistent with R5.2), QPC 10MHz. Phase nominal-relative P1 p2p across signal records. Clock.csv 55383 intervals, min/max gap .7543/2.0739ms. One-core normalized test process CPU 6.52482745865% (R5.2 6.70571%), peak WS 29401088, max private bytes 20230144; long-term leaks/kernel-only cost not determined. B54=25371, B55=10974/715.9983ms, B56=805/716.7276ms, B57=54 last .2684ms.

R5.3 passes absolute PCM gate. Meets jitter max≤1ms and >2T=0 goals, improves maximum latency versus R5.2. Absolute drift .8735ms and phase8.3063ms miss proposed .5/4ms targets; jitter P99 .4885ms misses .45ms. Freeze both R5.2 and R5.3; a single uncontrolled run cannot establish superiority. Retain R5.2 clock reference and R5.3 maximum-jitter candidate, no product source changes. Future candidates require equivalent-condition comparison and causal analysis; no unsupported tuning or further frame descent. Final mode settings and integrated approval incomplete.
