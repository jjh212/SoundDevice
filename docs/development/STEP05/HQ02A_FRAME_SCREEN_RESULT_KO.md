# HQ02-A 결과 — 1ms 계약 384~3072, 4/4 PCM PASS
[English](HQ02A_FRAME_SCREEN_RESULT.md)

2026-12-11 KST. [계획](https://github.com/jjh212/SoundDevice/blob/035dfd224871e893a1958906c123de88b3d76726/docs/development/STEP05/HQ02A_FRAME_SCREEN_KO.md). 
Source e0b9e9ebbd33460e63fedf8132e70c8dba7345f7; runner 035dfd224871e893a1958906c123de88b3d76726. ZIP STEP07_HQ02A_FrameScreen_20261211-145948_25841a6b.zip, 96697686 bytes, SHA256 641C1A32C20802FD61293F0FA288386EC79873158E2AB5298616CC842068128D. Manifest E8ACF19CD3A3069541242469990275BB9494326132E16A8FFEB8668157656F0B, 122/122 size/hash match, only manifest extra. BuildIdentity D2B429FA3F6BC482873451B88C53A4127D17A0D313A60B16B7A1A3456DA17E76; RunStatus F38B8E9BF2B9DC665DB5392D89ECBA72DC1B5273BE0A7F5F26FFFE876491A550; Context 885EFF3BC7674555CFDC3D4BBE3EEF357DE34D73AC0F9EABB1FBF415573AAE10; SourceBlobs C768AA3D644F3271678E85AB50AF1334FE66634255DB06811229513721304643; TesterSourceBlobs D23AD3990407ED96AD714F3D68EEC9A412493C3105E4AF3B93ABF04AA92F3FE1; Trials 999E5D5C8CB83250EEAB5B02627BDE4BA480D0EA59F228B9EB2EFEA9B2812DEB. Signed SYS 25C14EE58EDF839F812F8C433360E8F92C858C53C11BB19A53E3AADA182C4BA8; unsigned SYS (build identity) A30FFF6608CB1753B6EBEF4225AB49F754F4E3DD180B1D0FB643EFF4FAC26FFC; INF 81ECDD6869F092D1133A837FAADC5A7373060B632CCE631F9970799F93A22765; CAT 070CF88A4ECD79EC2361FFC8954CF4B9B91221ADD18FC1BE6D4927472B9BBAA7; tester 563C61DD8F60FF3DB6E595DF955EB4C287979D62FDB5F333F58513D50F30E345.

48k PCM16 stereo exclusive/event, 60s×4, NORMAL/7 credits/worker0. 1ms 선언 Device.cpp blob 3bb580dbe5bd34df10be5646dadb0342dda017b7 동일, StreamEngine.cpp 65bc9dbd8e0b8dd21dae006647834a20384e57d1 동일. PcmDelivery 및 tester allowlist만 변경. 기존 16KiB 계약 유지. 원제품 파일/live endpoint 복구 보고, loaded-memory attestation 아님. 독립 ZIP P2 전수 token 11527296/11527296 (각 2880000 signal + 384/768/1536/4608 zero frames), seq/first_frame 및 P1/P2 QPC와 CSV 동일. 현장 P1/P2/synthetic gate 4/4; 모든 modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap/ETW loss/malformed/P0 mismatch/status missing/pending/inflight 0; terminal5/3, accepted=published. 독립 P1 ETL decode 미수행. B13/53/54/55/56/57/58 모두0.

| Frames | Exact frames | Records | Full-signal intervals | Effective Hz | Drift ms | ppm | Phase P-P ms | Jitter P50/P95/P99/Max ms | >2T |
|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
|384|2880384|7501|7499|47999.7713306|.285800|-4.76394583382|1.428300|.165700/.478900/.667500/1.402300|0|
|768|2880768|3751|3749|47999.9139772|.107500|-1.79214136009|1.151700|.171800/.509000/.678000/1.147700|0|
|1536|2881536|1876|1874|48000.2804712|-.350400|5.84315047103|.971100|.188300/.493400/.638100/.829100|0|
|3072|2884608|939|936|47999.9354969|.080500|-1.34381496764|1.067600|.174800/.529400/.717300/.843400|0|

|Frames|T01 P50/P99/Max ms|T12 P50/P99/Max ms|T02 P50/P99/Max ms|Tester CPU % one-core|System busy %|Peak WS B|Max observed private B|
|---:|---|---|---|---:|---:|---:|---:|
|384|15.926900/16.497600/17.122300|.048200/.451200/.590400|15.986100/16.591200/17.401000|1.013689987|9.969588272|23703552|14548992|
|768|31.915800/32.557400/32.827100|.054600/.433300/.796400|31.980700/32.659600/33.084800|.675554699|8.627858628|23265280|14102528|
|1536|63.893800/64.554500/64.830900|.060300/.433500/.599900|63.973700/64.595700/64.901300|.571522021|8.021869562|23023616|13971456|
|3072|127.887200/128.509500/128.768000|.064100/.442100/.480800|127.959400/128.638000/129.147900|.233561502|9.477043629|22970368|14053376|

QPC 10MHz; phase는 완전 신호 packet 기준 nominal 대비 P1 위상 범위. T01/T02 signal frame weighted, T12 all records, higher percentile. 6자리 ms 표기는 표현 형식이며 물리 ns 정확도 아님. CPU tester process one-core equivalent, driver 단독 아님. 실제 전체 thread wake count 미측정. 외부 부하 비통제 및 고정 순차 1회, 표본수 차이; DSD512 동시 미시험. Digital residual0은 합성 PCM 값 일치이며 물리 DAC noise/jitter 아님.

판정: 1536은 P99/max/phase 가장 양호, 3072는 절대 drift/ppm 및 tester CPU 가장 양호. 1536→3072에서 P99/max/phase 개선 미재현; 1차 수렴 후보1536, 클럭/자원 우수 후보3072. 모든 P99가 구현자 선별 지향값 .6ms를 초과. 384/768은 max1ms도 초과. PCM PASS를 성능 승인으로 확대 금지. 단일60초와 endpoint drift만으로 확정 불가. 4800 탐색 승인 유지, HQ02-B에서 1ms 선언 유지하고 19200B payload 필요, 16KiB 용량 확장 및 retained output budget/수신/ETW 경계 검토. 같은 확장 계약에서 3072 비교군 +4800을 각60초 제안; 필요시1536 비교. HQ03은 HQ02 완료 후 동일 실제 frames/동일 payload/credits/동일 시험 조건에서 선언 최소 주기만 상향, live GetDevicePeriod/협상 기록. 180초 및 DSD512 부하 이후 최종 선택. 미디어 보류, Ultra/Low Latency FIX 불변. HQ02-B/HQ03 구현 및 실행 미수행. 기존 통합 승인 미완. 원자료는 현장 및 업로드 보존, 공개 저장소에는 식별 해시와 정규화 지표만 등록.
