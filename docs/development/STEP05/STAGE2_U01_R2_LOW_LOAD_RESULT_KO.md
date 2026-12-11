# STEP05·06·07 — U01-R2 2차 저부하 실측 결과 및 독립 검증 요청
[English](STAGE2_U01_R2_LOW_LOAD_RESULT.md)

2026-12-11 KST. [확정 지시](STAGE2_U01_R2_LOW_LOAD_EXPERIMENT_DIRECTIVE_KO.md). **수집 완료, PCM45/45, 정상 screen44/45, 제어3/3, 연속성 초과1건, 전체 HOLD.** 설계자 제공 저부하 조건; 별도 부하 감시·입증 없음. 1회 재실행 승인 소진.

## 신원·원자료
- Approval 981dbab53649867c9c0d4118741f11cdbd95356c; runner 17591b0ae626293ce76407cc4d3f7ba65cca7f82, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93.
- ZIP STEP07_Integrated_U01_R2_Long_S2_20261211-233251_564ce6da.zip, 589779284 bytes, SHA256 47154D60F0E35F0FBB0BA4EDF269C3BBD4B871E811AB06C6702ADA9A965FE534; 7z stored volumes 314572800 + 275206710 bytes.
- Driver 1cc792f2c234e2e0985143571127f1b17b3d6677; tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.
분할 저장 payload를 원본 ZIP으로 복원, 콘솔 SHA 정확 일치. ZIP manifest 991/991 파일 길이/SHA256 일치, manifest 자체 외 추가0. 4개 바이너리 및 실행기 실제 SHA256 일치. PS5.1 parser0, build/sign false, reuse true, 원본60s manifest994/source map44+3 확인은 현장 기록. 설치 및 원본 파일/live endpoint 복구 성공 기록; Before/Restored endpoint GUID는 다르므로 라우팅/GUID 복구 또는 loaded-memory attestation 주장 금지. 저부하는 설계자 제공 화면/기록에 근거하며 정량 또는 인과 입증 아님.

## 정상·제어
A4×180s, B39×3s, C01×2×3s 모두 실행; 목표 신호843s, screen PASS 신호663s, 보완140.6532394/180s(1차145.6422622s). 정상45개 Results 합358971 records/55641739 frames P1=P2=matched; 변형·누락·중복·순서·metadata·P0 signal/tail·ETW lost·pending/inflight 오류0 보고. B11/B13=0, cleanup45/45. A52 P2.bin 51840360B, 166155×312, seed2762450592 기준 8640000 signal uint32 token 및60 zero tail 직접 전수 비교 오류0. 나머지44 payload 및 P1 ETL 독립 decode 미수행. C05/C06_IDLE/C07, NO_CREDIT, ACTIVE_QUEUED_CANCEL 결과 파일 PASS; in-flight/EOS 별도 HOLD. A52만 continuity/screen false, 나머지44 true; 수집 Exit0은 제품 PASS가 아니다. 11개 Ultra Trials ValidBits=1 보고 결함 재현, 기존 지시대로 Context 기준 해석.

## 1차 장기 → 2차 저부하 (각180초)
1차 비교 출처: [1차 결과](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT_KO.md).
| Frames | T01 P50/P99/max ms | T12 P50/P99/max ms | T02 P50/P99/max ms | Jitter P99/max ms | abs ppm | Phase P-P ms | >2T |
|---:|---|---|---|---|---|---|---|
|52|1.9962/2.6753/3.442 → 2.0021/2.6252/3.4631|.0651/.4648/.7863 → .0471/.4607/.7737|2.1101/2.8426/3.79 → 2.0946/2.7982/3.9179|.483867/1.202967 → .480067/1.109167|1.522792→1.812801|5.994467→4.4598|2→1|
|72|2.9971/3.2853/4.1 → 3.0058/3.274/3.9893|.0395/.1452/.544 → .0391/.1757/.6611|3.0328/3.3613/4.1714 → 3.0338/3.3716/4.0699|.5009/1.0039 → .5011/.9531|1.002785→.717783|1.9321→1.2802|0→0|
|480|19.9337/20.4733/21.0779 → 19.9484/20.447/20.9097|.0444/.2311/.5953 → .0422/.4452/.9215|19.9917/20.5549/21.3536 → 19.9972/20.549/21.1227|.5989/.9661 → .5929/1.0427|.460581→1.157285|1.2738→1.11|0→0|
|4800|199.8448/200.4161/200.7045 → 199.893/200.4163/200.7895|.0796/.2984/.4764 → .053/.4663/.6731|199.946/200.5258/200.9723 → 199.9683/200.5658/201.002|.6749/.9382 → .6299/1.1022|.751528→1.269040|.9579→1.1466|0→0|
장기 성능 proposal 기준1/4(72). A52 R2 max jitter 및 continuity 초과, 480 max jitter1.0427ms, 4800 P99 .6299ms 및 max1.1022ms, T02 max201.002ms 관측. 10개 Ultra 단기 중 R2 내1(B06), 초과9; 장기 승인 아님. T02 P50/P99 차이 작음. A52 P1 seq110268→110269 gap2.1925ms 직접 재계산(2T=2.1666667ms, +25.833us, 첫 P1에서119.4585344s, 해당 P1→P2 .0554ms); 기존 1차 A52 두 건 및 B05 한 건 대비 총3→1. A52 B54 60941→47115, B55 21468→15754, B56 1621→1172, 보정량1418.213→1034.1431ms, B58 39175→30391. tester CPU 단일코어 A52 7.7211→6.77547%, A72 2.2294→2.26421%, 2차 A480 .74604%, A4800 .15606%. A52 peak WS67776512B, private58736640B. 연속성 개선 관측이나 저부하 인과 단정 금지; PCM 손실/아날로그 팝 직접 증거 없음.

전체 HOLD, C02/03/04 EOS, C06 in-flight, C08/C09, 과거 raw 및 기존 독립 검증 잔여 조건 유지. 3차 잠금. 제품/시험기/실행기 변경 및 추가 실측 없음. 원자료 사용자 제공 파일에 보존; Git에는 결과 보고만 등록. 독립 검증 요청.
