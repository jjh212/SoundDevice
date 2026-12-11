# STEP05·06·07 — U01-R2 2차 저부하 실험지시서 (확정)
[English](STAGE2_U01_R2_LOW_LOAD_EXPERIMENT_DIRECTIVE.md)

## 1. 목적함수
**1차 장기 실험과 동일한 제품·시험기 바이너리 및 동일한 시험 로직으로 저부하 실험을 1회 수행하고 결과를 비교한다.**
설계자가 저부하용 프로그램을 실행한다. 해당 프로그램은 PCM 캡처와 아무 관련이 없으며 시스템에 저부하만 준다. 구현자는 해당 프로그램을 제어·분석·취득하지 않는다.

## 2. 동결 바이너리 확보
설계자 제공 Explorer 화면에서 다음 원본 ZIP의 존재와 파일명 및 표시 용량 363MB를 확인했다. 실제 SHA256은 기존 실행기가 검증한다.
- 경로: %USERPROFILE%\Downloads\SoundDeviceLab\STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip
- 원본 크기 380663693 bytes, SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB.
- 기존 실행기가 원본 ZIP을 검증·추출하고 manifest994개 및 source map을 확인한 뒤 Diagnostic\AudioCodec.sys/.inf/.cat 및 PcmStep04Test.exe를 재사용한다. 별도 다운로드·빌드·서명·제품 소스 변경 없음.
- driver 1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. 현재 개발 브랜치 소스로 대체 금지.
- SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

## 3. 실험 조건
| 모드 | 프레임 | 시간 |
|---|---:|---:|
| 울트라 | 52 | 180초 |
| 저지연 | 72 | 180초 |
| 미디어 | 480 | 180초 |
| 고음질 | 4800 | 180초 |
| 기존 보완 시험 | 정상41/제어3 | 최대180초 |

48kHz PCM16 stereo exclusive/event, NORMAL, 7 credits, 기존 다포맷 B39 및 C01×2, 총 정상45/제어3. 기본720초 + 보완 최대180초 = 시험 구성 최대900초(15분, 설치·복구 등 제외). 기존 1차 장기 시험의 순서·측정 방법·합격 기준·안전 종료·복구 절차 모두 유지. 기존 R6.2/R2 기준, PCM exact100%, late0, >2T0 유지. 별도 부하 감시·입증·측정·제어 기능 및 추가 실험 금지. 기존 ValidBits 보고 결함은 Context 기준 해석.

## 4. 실행
[기존 재실행 승인](STAGE2_U01_R2_LOW_LOAD_RERUN_APPROVAL_KO.md) @ 981dbab53649867c9c0d4118741f11cdbd95356c에 따라 1회 실행한다. [고정 실행기](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1), blob c1d21c1611d9bb807b70174251f309c199346889, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93. 실행기 수정 금지.
설계자 화면에는 이전 2차 결과 ZIP 2개와 소비된 marker가 존재한다. 이전 실행 종료 및 원본 장치 복구를 기존 기록으로 확인하고, 이전 결과와 marker U01_R2_Long_S2_cb6b951e7b30a196fb1746e028ee5abb9b3ebbc6.used를 원본 바이트 그대로 별도 보관하여 승인 연결을 기록한다. 기존 승인에 따른 1회 재실행에 한해 marker 경로를 비운다. 삭제·위조·반복 초기화 금지.
-Stage 2, -IndependentReview 981dbab53649867c9c0d4118741f11cdbd95356c, -ReviewedRunnerSHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93, 기존 ConfirmIsolatedTestHostAndRecovery 및 ConfirmExistingLabSignerAndDriverUpdate 인수 사용. 기존 parser/12GiB/signer60분/신원/복구 gate 유지. 기존 조건을 통과하면 추가 승인 요청 없이 즉시 실험한다. 실제 파일 해시·이전 복구·서명 유효성은 아직 미확인이며 기존 실행 전 절차로 확인한다.

## 5. 결과
[1차 장기 결과](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT_KO.md)와 동일 지표 비교, 실제 BuildIdentity/RunStatus/원자료 제출. 기존 미달·HOLD 보존. 3차 잠금 유지. 검증자는 문서만 등록한다.
