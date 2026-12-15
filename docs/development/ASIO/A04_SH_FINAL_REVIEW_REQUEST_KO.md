# ASIO A04 — S=H 최종 30초 실측 및 통합 독립 검증 요청
[English](A04_SH_FINAL_REVIEW_REQUEST.md)

2026-12-15 KST · 구현자 · [최종 지시](A04_SH_DIRECT_SUPPLY_DIRECTIVE_KO.md) · [구현](A04_SH30_PREPARATION_KO.md) · [프레임 실측](A04_SH30_RESULT_KO.md) · [기능 회귀](A04_SH_REGRESSION_RESULT_KO.md) · [기존 S64 8rate](A04_S64_RATE_MATRIX_RESULT_KO.md).

## 1. 최종 제출 실측
ASIO_A04_SH_LOAD30_FoobarDSD512_20261215-143814_f959f42f. Full/Review archive 실제 SHA256 일치, libarchive 전량 추출(23/22파일, 27480235/4429106B). 내부 manifest 22/22 길이 및 SHA256 일치, Review 공통 manifest 대상20/20 및 manifest 자체 byte 동일. 보유 후보 소스15/15 및 실행기 실제 해시 일치. 현장 기록 DLL 전후 동일, 측정기 신원 동일, BuildPerformed=False, 임시 등록 정리 확인 기록(바이너리 원본·레지스트리 직접 검사 아님). Windows10.0.26300.0, Balanced, 20 logical, 14:38:14.7412236~14:38:52.4673909 KST.
48kHz 실제 H=S64, PCM32LE stereo type18, 30.0125295초, 1440704f, 22511 blocks/records/spans. P1/P2 각각11525632B, 독립 생성 token과 전량 byte 비교 exact. P0 generation 메타 및 결정적 기준(별도 raw 없음), generation/half/position/frame/seq/epoch/proof/QPC/span correspondence 전수 일치, one span/offset0/flags0, stop0/child0/fault0/terminal1/normal1, 데이터 쓰기 매핑 거부 기록. P01 PASS, 실제 steady P1/P2 47999.370180/47999.374658Hz(99.998688/99.998697%), fitted 48000.101227/48000.101376Hz, 정상 시간축. P1/P2 2T 초과 모두0.
부하 선언 FoobarDSD512. 실제 전후 snapshot 모두 Chrome 19개 동일 PID, CPU 누적 차이9.5 CPU초. foobar* 미관측; 실제 DSD512/DAC 상태 미확인. PCM 합격은 유지하되 DSD512 고부하 검증으로 확정하지 않는다. 설계자 실제 재생 사실 확인 및 검증자 판단 필요. 단순 프로세스 부재만으로 재생하지 않았다고 단정하지 않음. 불필요한 반복 시험 요청 없음.

## 2. P02~06
기존 동일 정의, steady prefill 제외, all gap >2T/max, jitter abs(gap-T), QPC least squares/phase, frame 동일 가중 latency, CPU QPC 차분/20 logical(32 samples/process), memory sampled maxima. QPF10MHz. 기존 비교값 기록 재사용.
| Metric | S64 prior 30s | Direct initial 30s | Direct final 30s |
|---|---:|---:|---:|
| Actual seconds |30.0070027|30.0062301|30.0125295|
| Exact frames |1440448|1440320|1440704|
| P1/P2 >2T |2/2|1/1|0/0|
| P1/P2 max gap ms |3.1313/3.1576|2.7262/2.7079|2.5956/2.6136|
| P1/P2 jitter P99 ms |.684651/.696451|.690161/.698565|.6484587/.6550347|
| T02 P99/max ms |.101595/1.1657|.102197/.6693|.081191/.5109|
| Peak/final debt ms |2.5308/0|1.6156/0|1.9280/0|
| Combined CPU % (20 logical) |.135385|.169236|.132757|

P1 gap p50/p95/p99/max 1.2813/1.74362/1.981792/2.5956ms, P2 1.2823/1.73876/1.9844/2.6136ms. P1 jitter .2343667/.4257667/.6484587/1.2622667ms, P2 .2348333/.4287067/.6550347/1.2802667ms. P1/P2 end phase .3938/.3910ms, max abs phase 2.7778333/2.7771333ms; excess >2T 0/0ms, steady <T/2 0/6. T01 .0002/.0007/.0009/.018ms, T12 .0174/.0668/.080591/.5104ms, T02 .0176/.0673/.081191/.5109ms (p50/p95/p99/max). Reblock residence proxy0, 실제 지연0 또는 물리 출력 지연 의미 아님. Host/consumer CPU .640625/.15625초, .106726/.026031%; WS/private max31.8125/22.37109 및22.59375/18.359375MiB. R3 planned/entries22510/22510, overdue144, extensions4252, repayments1182, repaid1124844ticks, peak19280/end0, max wake late18466. 비교는 단일 관측 및 배경 미통제, 동등 고부하 비교 또는 원인 확정 아님.

## 3. 통합 검증 요청
- C03 스케줄러 유지, 실제 H=S 직접 공급, 분할/병합/누적 대기 제거. ASIO schema v2/control v3, 32..4096f advertised getter 유지, 4096f 단일 레코드 실측 확인. 이전 버전 거부와 독립 소비자 동시 갱신. WASAPI SYS/ABI v1/68f/1ms 및 이전 승인 불변.
- 신규 48k 30초 H64/128/256/4096 정상 실시간 PASS. H32 생성분 무손실이나 실시간 공급률96.8371%, final debt948.9614ms로 FAIL; 64 성공본 보존, 32 성능 보장/추가 탐색 없음. min32 getter와 성능 합격 범위 구분.
- 신규 직접 구조 정상 기능 10/10, API369/369, boundary4/4, IPC fixture7/7; 8rate 대표 H=S에서 각 약2초, PCM32LE 내 16/24/32-bit fixture, 전체 2972356f exact. 기존 S64 8rate180초 결과는 이전 제품 증거로 보존, 신규 제품의 8rate180초 또는 별도 16/24-bit ASIO type 지원으로 표시하지 않음. 실제 이전 control2 hello 거부는 IPC fixture 범위.
- 최종 30초 PCM PASS, DSD512 외부 부하만 미확인. 변경 영향의 추가 30초 rate 검증 필요 여부, 부하 확인 및 A04 완료 가능 범위를 독립 검증자에게 판단 요청. 드라이버 기원 reset request, 일반 host 완료 증명/실제 앱, cross-API 점유, 다른 계정/remote ACL, 라이선스 등 기존 OPEN 유지.
- 동결 direct DLL 및 소비 계약을 검증 대상으로 제출. A04 독립 완료 승인 자체를 주장하지 않음. A05 및 A06 진입 보류. 원자료/제한 SDK 비공개, 기존 성공 증거 및 실패 자료 보존.

| Artifact | SHA256 |
|---|---|
| Full archive (12091102 B) |49e62dcea58b20968a0763554c1ed007693697c376aad8744fa6a998047886f1|
| Review archive (569220 B) |d9163952213324df264494233d118c36b53455160a6012764b317d947d99262c|
| P1=P2=independent reference |18f3ca02216caa9cb456270f6019317c0b8d5abe65378dbb77c4dd62109b311d|
| Run_ASIO_A04_SH_Load30.ps1 |505f170426fa85150fdae4b2320d86178d3f50fa9ef97cb8e825d6132ba7c20b|
| Frozen DLL (field report before/after) |23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
| MeasureHost (field report) |4cdc24bbe88e45e1c843f8490c37416c7953d02a8fc206e7181fb8539c70e978|
| MeasureConsumer (field report) |5306b64eb2e61a6d7d93f0ddc29d64b443953e54d0342007ce2fbd656fff8083|
