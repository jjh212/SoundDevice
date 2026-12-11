# SUB07 결과 — 무손실 PCM PASS, 클럭 개선 FAIL
[English](SUB07_PCM_RESULT.md) | 한국어

2026-12-11 KST. 48k PCM16 stereo exclusive/event 44 frames 10초, 기존 7 credits/MMCSS, 유튜브 별도 출력·부하 비통제, DSD512 동시 미시험. SUB05 guard 7500HNS 복원 및 44에 한해 선행 예약을 guard 이전으로 당기지 않음. 기존 PCM/ABI 불변. 실제 빌드/시험서명/설치 및 원제품 파일/live endpoint 복구 보고(loaded-memory attestation 아님). 사용자 모드 재빌드 없음. 증분 빌드 명령에도 여러 TU 재컴파일. 원본 ZIP/바이너리는 현장 보존, 공개 미등록.

Runner 312802e6f0695189455c4b5a73c97700d9f2847e; driver 26e0b3f786466e613190d2805dde4b851b06fd99; tester ee09f33690a12d34523383a774398e9b899d177d.
ZIP STEP07_SUB07_PCM_20261211-130712_b11948fc.zip, 5658318 bytes, SHA256 F076B302AEABA67447F8B32783581E04008A435DB803A867C49C91BC330F8DD0.
Manifest 2C1D3536FFFF3302BD9F1BBB40403C44C15396D2D04620CD47C69B74E845CB38; BuildIdentity 5A9FC2F5055BEF21523A1B02DCCC81CE44DAA63714B94BF07BE965C7D8A814BF; RunStatus 3F19455EC4719341D3A3D6C24C982832E6BB5CB19F7F0FF71D2E0C4B3DD92CA6; SourceBlobs B3FD5061C6B5ABADF09D7A1D2F2C3E6146764FF5EE1651C38842AC420CDEC541; Trials BB9D0CBF8DB606768FEE2A5BD6B7456C49E2510A817DD9AE643FE2C2AA6E803F.
Signed SYS 99A6698C5FD89BF5EA124D2E442F3F1C5D055686F4E59928A2A7DBE675E46B55; unsigned SYS 0E92A8084DD66DF32AE5F8A4281EE19617C2C3E1B42125AB3CF24FEDC5D62DC8; INF B5DC68D7D2C33BFD0946A0DC2167106F607159DDAD842939D04565D53AF36CBF; CAT 8298953917815224D5B60DA80344FD69652F1BEC49340A81BA95DC62FBD6E07C; tester DDDC1A3D8B560AD74869DF93CF2F6ABBCACE0D2496035AF41A9DCC843898C31E.

|Metric|SUB05 F44|SUB06 F44|SUB07 F44|
|---|---:|---:|---:|
|Guard HNS|7500|6500|7500|
|Exact frames|480084|480084|480084|
|Effective Hz|43139.7387164|43044.4371716|39772.8369321|
|Drift ms|1126.5194|1151.1516|2068.3313|
|Jitter P99/max ms|.309033333333/.679733333333|.239833333333/.653633333333|.658833333333/1.06213333333|
|Gaps >2T|0|0|8|
|B58|4321|6803|0|
|B56 added ms|1126.729|1153.5397|2081.9633|
|B55 repaid ms|.6441|2.6293|13.4558|
|T01 P50/P99/max ms|2.0077/2.3150/2.8052|1.7576/2.1534/2.7732|2.0944/2.8523/3.2922|
|T12 P50/P99/max ms|.0057/.04533/.4824|.2898/.54526/.7618|.0445/.45279/.7434|
|T02 P50/P99/max ms|2.0154/2.3627/2.8763|2.0228/2.4964/2.9788|2.1640/2.9189/3.3306|
|Process CPU % (one core)|1.9468|6.5179|6.9248|

원자료 독립 확인: manifest 64/64 크기/SHA 일치, 추가 manifest만. P2.bin 10911 records, record_seq/first_frame 연속 및 P1 QPC 일치, 합성 480000 token과 zero tail 84 전수 일치. 현장 P1/P2 exact, 별도 P1 ETL 디코드 미수행. B13=0, B40/41=3/3, ETW lost/malformed=0, terminal 5/3, accepted=published=10911 records, pending/inflight=0. T01/T02는 P0 제출과 P1/P2 QPC를 signal 480000 frames에 매핑한 frame-weighted 선형 percentile, T12 전 10911 records, QPC 10MHz. CPU 최초/최종 Resources 차분, 커널 단독 비용 아님. Peak working set 14462976, private max 5234688 bytes. 장기 누수 미판정.

B54=8386, B55=226, B56=2299, B58=0. B56−B55=2068.5075ms, 실측 drift 2068.3313ms와 근접. Clock.csv 평균 공급 간격 1.1062826641ms, 목표 .916667ms. 재예약 제거 성공, 공급률/지터 악화로 후보 미채택. 단일 부하 비통제 시험으로 인과관계 확정 불가. 기존 선행 기상이 실제 처리율에 도움이 되었을 가능성. 타이머 재예약만이 병목이라는 가설은 지지되지 않음.

구현자 판단: 현재 WDF timer 기반 44 후보 추가 근거 없는 파라미터 조정 및 frame 하향 시험 중단. SUB05/06/07 동결, SUB05의 36~44 PCM 선별 성공과 실시간 클럭 실패 구분. R5.2 52 frames 60초 기존 48000.3076909Hz, drift −.3846ms를 실시간 후보로 유지(다른 조건과 직접 동등 비교 아님, 최종 모드 승인 아님). 52의 장기/포맷/부하/수명주기 및 통합 STEP05~07 완료 조건은 별도 확인 필요. 새로운 타이머 구조 연구는 별도 근거/계획 및 필요시 설계 승인 필요. 제품 소스 변경 없음.
