# ASIO A04 — S=H 기능 회귀 전수검수 및 실사용 부하 30초 준비
[English](A04_SH_REGRESSION_RESULT.md)

2026-12-15 KST · 구현자 · [지시](A04_SH_DIRECT_SUPPLY_DIRECTIVE_KO.md) · [직접 공급 실측 및 회귀 준비](A04_SH30_RESULT_KO.md).

## 판정
정상 기능 10/10, API 369/369, 오류/정상 복구 4/4, IPC 7/7 PASS. 기존 direct DLL 동결, 제품 재빌드 없음. 제출 archive 직접 SHA256 일치, libarchive 전량 추출 153파일/50565542B, manifest 152/152 길이 및 해시 일치. 실제 보유 제품 소스15/15와 신규 시험 소스7/7 해시 일치, runner 실제 해시 일치. 바이너리 identity는 현장 보고(원본 미제출), DLL 전후 동일 기록. Windows 10.0.26300.0, 14:34:11.8707875~14:34:59.0239382 KST. Configure/BuildTests/Lifecycle/BoundaryRegression/IPCRegression exit0, 기존 C4324 warning, 오류 없음, 임시 등록 정리 확인 기록.

## 정상 기능
20.09262초 합계 실제 세션 시간, 각각 약2초. 실제 PCM32LE type18의 16/24/32-bit left-aligned fixture, 별도 ASIO sample type16/24 협상으로 주장하지 않는다. 2,972,356f, 15,071 record/단일 span. P1/P2 원본 모두 독립 NumPy fixture 생성과 전량 byte exact; P0/P1/P2 generation, seq, epoch, first_frame, H=S, exact, proof, QPC, span offset0/flags0 전수 일치, normal terminal 및 read-only data mapping 기록. P0 별도 raw 없음, 결정적 fixture+메타. 같은 객체 epoch1..9, COM 재생성 epoch1 새 객체, 동일 버퍼 재시작 및 rate 변경 확인. 짧은 기능시험, 30초/180초 성능시험과 구분. Driver reset request/일반 host/실제 앱은 기존 OPEN.

| Session | rate | H=S | epoch | exact frames | records |
|---|---:|---:|---:|---:|---:|
|01 start|48000|64|1|96576|1509|
|02 restart same buffers|48000|64|2|96128|1502|
|03 rate change|44100|59|3|88854|1506|
|04 rate change|88200|118|4|176882|1499|
|05 rate change|96000|128|5|193024|1508|
|06 rate change|176400|235|6|354850|1510|
|07 rate change|192000|256|7|384512|1502|
|08 rate change|352800|470|8|710170|1511|
|09 rate change|384000|512|9|774656|1513|
|10 recreate COM object|48000|64|1|96704|1511|
| Total ||||2972356|15071|

## 오류/IPC
partial_write/duplicate/offlane 기대 오류: 각각 128/256/128f 유효 prefix 전량 독립 기준과 일치, 비정상 terminal 및 child1/driver_fault1 의도대로. recovery 4224f 33 record exact, stop0/child0/normal1, 4/4. IPC fixture 7/7 oldhello/disconnect/badack/noack/drain/exit/recover. 실제 이전 magic/control2 hello는 hello 단계 opened=0, nonce0, handle count61→61; disconnect/badack/noack도 opened0, handle61→61. drain/recover 각각 128f single record, drain normal0 및 recover normal1. IPC TransportTest 독립 fixture의 결과이며 실제 DLL 전체의 다른 계정/remote ACL 검증으로 확대하지 않는다.

## 잔여 부하
Run_ASIO_A04_SH_Load30.ps1: 기존 direct 30초 성공 DLL/Host/Consumer 3개 및 제품 소스15개 SHA256 확인, 48k H=S64 30초 단일 실측, 재빌드 없음. 기존 30초 부하 미확인 기록 보존, 설계자가 별도 물리 DAC의 foobar DSD512를 평상시처럼 재생한 상태에서 실행; 시작 타이밍 맞출 필요 없음. ProcessName foobar* 및 브라우저 전후 snapshot, 선언 부하와 실제 DAC 포맷 증거 구분. 제품 DLL 전후 해시 확인, 임시 COM 등록/정리, full/review 400MiB native 7z 및 해시. 기존 실행기 정적 수정 및 해시 확인, Windows parser/실행 미검증. 이후 실제 부하 결과 및 필요한 독립 검증 요청. 32 추가 탐색/기존 성공 자료 재시험 금지. C03/WASAPI 유지, A04 독립 승인 전 A05 진입 금지. 원자료와 제한 소스 비공개.

| Artifact | SHA256 |
|---|---|
|Full archive (6445101 B)|69988e6116acf681adc55502ae81c072b31c44d09b884b5cf63b15b9635511ee|
|Regression runner|0e8f9215aa5224f61840ec36123f9bbdf104875caea316b194e2365ff804fe70|
|Frozen direct DLL (field report)|23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
|LifecycleHost.exe (field report)|dcf86bdb13a498606af07992784bd896a8c84ecec986bfac14709837e41f2d04|
|FormatConsumer.exe (field report)|f4327b7172a5bf484c363918656df275734f23bacb2ef2cd5fdf69bbcd44eaf5|
|BoundaryTest.exe (field report)|4037fef0f26eb072c43c795642ae6c9d1aacce9e31cd923129c409c26fc9097d|
|ConsumerTest.exe (field report)|c5335ea8bded666755015f6fa41344b571b8e1dfc4cf9d6f49e04a156f9090eb|
|TransportTest.exe (field report)|e3af6360fb7177938b2d7f4912582d34321b5b37b76f79314c1cbde8139a6c7b|
|Run_ASIO_A04_SH_Load30.ps1|505f170426fa85150fdae4b2320d86178d3f50fa9ef97cb8e825d6132ba7c20b|
