# STEP05·06·07 — U01-R2 3차 고부하 실측 중단 결과 및 독립 판정 요청
[English](STAGE3_U01_R2_HIGH_LOAD_RESULT.md)

2026-12-12 KST. **A52 중단, 전체 HOLD, 정상0/45·제어0/3.** 승인 1회 소진. [실행 승인](STAGE3_U01_R2_HIGH_LOAD_APPROVAL_KO.md). 설계자 제공 고부하(foobar2000 DSD512 재생 설정); 외부 재생의 실측 부하/실제 지속 상태/인과관계 독립 입증 없음.

## 신원
- Approval 53afc9cdfeb5cf760155984f384cc7a3783f35d2; runner dd150db28f2b5e57653cf0d8994ad9fc65681fc5, SHA256 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB.
- ZIP STEP07_Integrated_U01_R2_Long_S3_20261212-001156_a772eb84.zip, 79469216 bytes, SHA256 34A5A9B254F6E03D9EFC847DB15F61B934F76B7D13EFDAC1791B4FBE635F507B. Manifest78/78 bytes/hash match; extras0 except manifest.
- Driver 1cc792f2c234e2e0985143571127f1b17b3d6677; tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- Actual SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.
실제 4개 바이너리와 runner 해시 확인; parser0, build/sign false, reuse true. 원본 60s manifest994/source map44+3 검사는 현장 기록. 복구 상태 ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED; endpoint GUID 달라 원래 앱 라우팅/GUID 복구 및 loaded-memory attestation 주장 금지.

## 실제 중단과 증거
A52 180초 목표 중 P1/P2 158770 records/8256040 frames exact. 172.000833s 상당 신호 취득, 목표 8640000 중 383960 signal frames 미수집(정상 종료 tail도 미실행). P2.bin 49536240B, 158770×312; seed2762450592로 모든 8256040 uint32 PCM token 직접 비교 0 오류. Results 변형·누락·중복·역순·metadata·P0 signal/tail·ETW lost0 보고. 이는 실제 취득된 prefix 일치이며 전체 시험 무손실 PASS가 아님. P1 ETL 독립 decode 미수행.
TerminalStatus 104B state6/reason6, accepted=published158770/8256040, pending/inflight0, first_missing_frame/status_missing_frames=UINT64_MAX(Unknown), Context aborted_requests7. PcmContract.h 고정 소스 L22–32: StateFault/ReasonSubmissionInvalid. Boundary.csv 마지막 B31 seq984960 packet/current/next158770, slot index0/valid0/slot_packet158768, ntstatus3221225534(0xC000003E); B30/B50 직전 정상 packet158769. [PcmDelivery.cpp](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L758-L775) 유효 슬롯 검사 및 SourceFault 경로와 일치. B11/B13=0이지만 B31 fault 존재. producer error 'render event timeout or abort', receiver/stop_and_drain NONE. [PcmStep04Test.cpp](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L1021-L1028) WaitForSingleObject 3000ms 또는 abort 통합 오류로 실제 wait 반환값 미확인. 슬롯 미공급의 근본 원인/고부하 인과 미확정. Runner 'Unsafe or unknown cleanup at A_52; no next trial'로 중단·복구. DelayMetrics.csv 없음; T01/T12/T02 전체 비교 미산출. A72 이후 미실행.

## A52 부분 비교
| A52 | Stage1 (180s) | Stage2 (180s) | Stage3 (partial) |
|---|---:|---:|---:|
| P1/P2 matched frames |8640060|8640060|8256040|
| Jitter P99 ms |.483867|.480067|.511866666667|
| Jitter max ms |1.202967|1.109167|1.40426666667|
| >2T |2|1|2|
| abs ppm |1.522792|1.812801|1.84244793311|
| phase P-P ms |5.994467|4.4598|6.14656666666|
3차 P1 adjacent gap 직접 재계산: seq1823→1824 2.2102ms(첫 P1 이후1.976799s), seq153128→153129 2.4876ms(165.890802s), 2T=2.1666667ms. B31 중단과 별도 관측. 서로 다른 span으로 전체 3차 합격/성능 판정 불가. 1·2차 기준 및 기존 미달 보존.
추가 시험·고도화·제품/시험기/runner 변경 없음. 3차 승인 소진, 독립 판정 요청. 원자료 사용자 제공 ZIP 보존.
