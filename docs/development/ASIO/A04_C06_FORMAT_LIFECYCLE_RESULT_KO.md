# ASIO A04 — C06 PCM 포맷·수명주기 및 오류 복구 실측 결과
[English](A04_C06_FORMAT_LIFECYCLE_RESULT.md)

2026-12-14 KST · 구현자 · 기준 4661fbeddda27023998d7db0f39e3cbf59218312 · [준비](A04_C06_FORMAT_LIFECYCLE_PREPARATION_KO.md) · [8 rate 성능](A04_C05_RATE_MATRIX_RESULT_KO.md).
**정상 세션 10/10, 기대 오류 및 복구 4/4 PASS.** C03 제품 DLL 동결 유지, 제품 수정/빌드 없음. A04 전체 독립 승인 아님.

## 증거 및 환경
제출 native 7z 1 volume 6441886B SHA256 직접 일치, libarchive 추출 126 files/16 dirs/50312759B. FileHashes.csv 자기 자신 제외125/125 실제 길이/해시 및 파일 집합 일치. 기존 runner 직접 SHA256 일치; runner에서 신규 4개 embedded source를 디코딩·재해시하여 준비 및 NewTestSources 기록과 일치 확인. 기존 C03 6/측정5/A03 C05 13 소스 및 SDK 2 header는 현장 해시 기록, 기존 동결 신원 비교 범위; 해당 원본 및 실행 EXE/DLL 직접 재해시 아님. C03 DLL 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8, C02/C01 및 A03 C05 경계 바이너리 신원 기록 유지. 19:32:27.7974537~19:33:04.7744184 KST, Windows10.0.26300.0, Balanced, QPF10MHz, 추가 외부 부하 미지정. Configure/build/lifecycle/boundary exit0, 테스트 빌드 오류0/경고14(C4324). 임시 등록 정리 확인은 실행기 기록, 직접 레지스트리 검사 아님. 400MiB 분할 규정 적용. 원자료 및 SDK/바이너리 비공개.

## 정상 포맷 및 수명주기
10세션 각2초 이상, 보고 합계20.06505s. 실제 ASIOSTInt32LSB enum18 stereo, min32/max4096/preferred128/granularity1, rate별 H=S. 원래 16/24/32-bit signed 신호를 P0에서 32-bit left-aligned 표현으로 직접 생성, f%3별 989407/989401/989398 frames. Python/NumPy 독립 기준 생성(FormatFixture.h 수식 기반, seed/channel/endpoint 유지) 및 P1/P2 전체 바이트 직접 비교: 2968206f, 각23745648B, 불일치0. 총14181 P0/P1/P2 records와 spans 각각의 generation/half/position/epoch/seq/frame/proof/offset/QPC 대응 전수 검증. 정상 terminal/stop/child exit, data write mapping denied1, callback/product fault0. API 계약369/369 실제=기대. 최초 및 재생성 init/observer, 미준비 start, idle stop, 미지원 rate, mono/duplicate/input, prepared/running rate 및 running dispose 거부, inactive position, stop/dispose 및 buffer pointer 정리 통과. 같은 prepared buffer 재시작 epoch2; 동일 객체 rate change epoch3~9; 새 COM 객체48k epoch1. 44.1k legacy callback, 나머지 time info는 fixture 선택 기록. 드라이버 자체 kAsioResetRequest 또는 모든 호스트 호환을 입증하지 않음. 별도 16/24bit sample type, float, big endian, mono/input 협상 미지원(기존 코드 계약), 32bit 컨테이너의 유효비트 검증과 구분.

## 오류 회귀
기존 C05 BoundaryTest/ConsumerTest 재사용, C03에서 partial-write/duplicate/offlane 모두 기대 fault, 정상 commit 아님. P1 및 P2 prefix 전체를 별도 token 기준과 바이트 직접 비교, 각 generation/first frame/seq/span/QPC 대응 검증. 첫 세 사례 P1 합512f/P2 prefix340f(차이172f), 원본 변조0이나 의도된 비정상 종료이며 정상 무손실 PASS로 계상하지 않는다. 회복4096f 전량 exact, stop0/child0/normal1. data write mapping denied1 전부. H128은 기존 경계 회귀 fixture, 대표 H68 변경 없음.

## 후속
장기 8rate P01~06 및 이번 기능/복구 증거 재사용, 중복 시험 없음. A04 실사용 부하에서 C03의 연속 공급 검증은 남음. 기존 WASAPI 부하를 ASIO 성공으로 대체하지 않는다. 실제 앱/optional no-ready/async/late 및 driver-originated reset, 물리 출력·전환 팝/틱, 다른 계정·remote ACL, 교차 점유 A05/A06, 라이선스/서명 OPEN 범위 유지. 향후 실사용 부하 시험 후 A04 통합 검증 요청을 준비하되 미확인 항목을 명시한다. C03/68f 및 기존 제품 신원 변경 없음.

## 실측 및 신원
| Case | Rate | H=S | Epoch | Frames P0=P1=P2 | Records | Actual ms | P1=P2=reference SHA256 |
|---|---:|---:|---:|---:|---:|---:|---|
|01 start|48000|68|1|96628|1421|2011.2|30bf161c941643f2b9b2807e0a7c2e45db0907d34cb0f80bd37ba72a5460ef8d|
|02 same buffers restart|48000|68|2|96152|1414|2001.12|79e0e9e909a993745d3523f531a43b3cfc1bff7ffae7d84bb6d2d271ba03215f|
|03 rate change|44100|62|3|88288|1424|2001.34|c7cf366bde9c3e59501496755101cab5df8b49718d44a8198492dad7abc91601|
|04 rate change|88200|125|4|177250|1418|2008.29|da5fb05cb80714ed2eabb8132d412b83f4ce470569c7a7170d2ad867fcc13704|
|05 rate change|96000|136|5|192440|1415|2003.98|7f679ba8b01725ee07788aff22255d6e8743cac05963aea6cdb8738411d157f3|
|06 rate change|176400|250|6|355000|1420|2011.16|4ee9476b71ff24360fae28c78ecbce5493898378ad5a1a06d04bb01849e2949a|
|07 rate change|192000|272|7|385424|1417|2006.49|adfd8bf549598d7c8498e806b0f3f0012269b101139475d2860d3e66477980ad|
|08 rate change|352800|500|8|710500|1421|2012.65|7235ab69289ab84aa8a661103b1a6ca0b7abf15de1ad15104cd3dfb933593c87|
|09 rate change|384000|544|9|770304|1416|2004.98|5153d4977a72111e5f99ca76c5aa0d18e2dead98b1898372335c297ae3be7fce|
|10 recreate object|48000|68|1|96220|1415|2003.84|e590b115b33d8c8bf59cd8bd25b31bfd11a51cdbf0dfa500be1d2ca796a8fe30|

| Boundary case | P1 f | P2 prefix f | Stop | Child exit | Driver fault | P1/P2 records/spans | Expected behavior |
|---|---:|---:|---:|---:|---:|---|---|
|partial write|128|68|-999|1|1|1/1/1|PASS|
|duplicate|256|204|-999|1|1|2/3/4|PASS|
|offlane|128|68|-999|1|1|1/1/1|PASS|
|recovery|4096|4096|0|0|0|32/61/91|PASS|

| Evidence | SHA256 |
|---|---|
|ASIO_A04_C06_20261214-193227_a5bb57f0.7z.001|b37fc35b19a8331100bc7a63c8006c44cc5966d40daaf5a14f532403ebedc0aa|
|Run_ASIO_A04_C06.ps1|e5607258f0549b6cf3ebd099ef100e69457f175bfc5a8f2a4824045ff613be3f|
|FileHashes.csv|d439b97b9d1194a78ebc29aed8c80a214c4167e01d602515adce685fdd7d7281|
|Context.txt|56fb8a453f523e49c03077cbd0a718bf240970f3101f23d932bb98c25edccdaf|
|LifecycleSummary.csv|3382d5fd66f6d2a333ebea05a42641f1e4be06590f4ede85ac18994feeaf3bae|
|ContractChecks.csv|411f5122266985f1d11989065e2348e8dd69d5607fbe6c1b55607338f6ee7267|
|BoundarySummary.csv|6d96a3f237e9e6c2fb24b55f22d6d15e8d525e15ff769cd69c14e48394d7c035|
|BinaryHashes.txt|e38e8aadf9798c89fa85e6b9ff285c80ce0289e465f199aaac76b10e90b5bEB2|
|LifecycleHost.exe (reported)|ce1804bc06e252b122a722031ce094697f17853d1c98d0d1fda406635abcc201|
|FormatConsumer.exe (reported)|8ec2e738e408db07d06e8a0a4cef5a2596b2a227cc015d7acd7c4b07844201ef|
