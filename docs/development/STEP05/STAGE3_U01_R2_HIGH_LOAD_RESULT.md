# STEP05·06·07 — U01-R2 Stage3 high-load interrupted result and independent verdict request
[한국어](STAGE3_U01_R2_HIGH_LOAD_RESULT_KO.md)

2026-12-12 KST. **A52 interrupted; overall HOLD; normal0/45, controls0/3.** Single execution approval consumed. [Approval](STAGE3_U01_R2_HIGH_LOAD_APPROVAL.md). Designer-provided high load (foobar2000 DSD512 playback settings); actual sustained external playback, quantitative load and causality not independently established.

## Identity
- Approval 53afc9cdfeb5cf760155984f384cc7a3783f35d2; runner dd150db28f2b5e57653cf0d8994ad9fc65681fc5, SHA256 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB.
- ZIP STEP07_Integrated_U01_R2_Long_S3_20261212-001156_a772eb84.zip, 79469216 bytes, SHA256 34A5A9B254F6E03D9EFC847DB15F61B934F76B7D13EFDAC1791B4FBE635F507B. Manifest78/78 bytes/hash match; extras0 except manifest.
- Driver 1cc792f2c234e2e0985143571127f1b17b3d6677; tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- Actual SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.
Actual four binaries and runner hashes checked; parser0, build/sign false, reuse true. Original60s manifest994 and source map44+3 are field records. Recovery ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED; endpoint GUID differs, no claim of original app routing/GUID restoration or loaded-memory attestation.

## Interruption evidence
A52 target180s; P1/P2 158770 records/8256040 frames exact. Signal equivalent172.000833s; 383960 of target8640000 signal frames uncollected (normal terminal tail not executed). P2.bin 49536240B, 158770×312; direct comparison of all8256040 uint32 PCM tokens using seed2762450592 found zero mismatches. Results report zero modified/missing/duplicate/order/metadata/P0 signal or tail/ETW lost errors. Exact captured prefix, not whole experiment lossless PASS. P1 ETL not independently decoded.
TerminalStatus104B state6/reason6, accepted=published158770/8256040, pending/inflight0, first_missing_frame/status_missing_frames=UINT64_MAX (Unknown), Context aborted_requests7. Fixed PcmContract.h L22–32: StateFault/ReasonSubmissionInvalid. Final Boundary.csv B31 seq984960 packet/current/next158770, slot index0/valid0/slot_packet158768, ntstatus3221225534(0xC000003E); prior normal B30/B50 packet158769. Matches validity and SourceFault path in [PcmDelivery.cpp](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L758-L775). B11/B13=0 but B31 fault observed. Producer 'render event timeout or abort', receiver/stop_and_drain NONE. [PcmStep04Test.cpp](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L1021-L1028) combines WaitForSingleObject3000ms and abort; exact wait return unobserved. Root cause of missing slot and high-load causation unresolved. Runner stopped and recovered with 'Unsafe or unknown cleanup at A_52; no next trial'. No DelayMetrics.csv; no full T01/T12/T02 comparison. A72 onward not run.

## Partial A52 comparison
| A52 | Stage1 (180s) | Stage2 (180s) | Stage3 (partial) |
|---|---:|---:|---:|
| P1/P2 matched frames |8640060|8640060|8256040|
| Jitter P99 ms |.483867|.480067|.511866666667|
| Jitter max ms |1.202967|1.109167|1.40426666667|
| >2T |2|1|2|
| abs ppm |1.522792|1.812801|1.84244793311|
| phase P-P ms |5.994467|4.4598|6.14656666666|
Direct recomputation of Stage3 adjacent P1 gaps: seq1823→1824 2.2102ms (1.976799s after first P1), seq153128→153129 2.4876ms (165.890802s), 2T=2.1666667ms. Distinct observations from B31 interruption. Different spans preclude complete Stage3 pass or performance verdict. Preserve Stage1/2 criteria and misses.
No further experiment/refinement/product/tester/runner changes. Stage3 approval consumed, independent verdict requested. Raw user-provided ZIP preserved.
