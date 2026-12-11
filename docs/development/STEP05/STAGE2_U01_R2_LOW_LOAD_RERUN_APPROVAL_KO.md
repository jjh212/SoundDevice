# STEP05·06·07 — 동결 바이너리 확보 및 2차 저부하 실측 재실행 승인
[English](STAGE2_U01_R2_LOW_LOAD_RERUN_APPROVAL.md)

**설계자 지시에 따라 동일 동결 바이너리의 2차 저부하 실측 1회 재실행 승인.** [재감사](STAGE2_U01_R2_SOURCE_IDENTITY_REAUDIT_KO.md)의 보류를 본 지시로 대체한다. 새 제품/시험기/실험 구현 없음.

## 확보 및 실행
기존 승인 실행기 [Run_Integrated_U01_R2_Long_S2.ps1](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1) blob c1d21c1611d9bb807b70174251f309c199346889, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93. 실제 L280–319 및 L411–416에 기존 확보 로직 존재.
원본 경로: %USERPROFILE%\Downloads\SoundDeviceLab\STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0 또는 동일 이름 .zip. ZIP 380663693 bytes / SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB. 원본 folder 또는 검증 ZIP 자동 추출, manifest994개 전수 및 source map 검사 후 Diagnostic\AudioCodec.sys/.inf/.cat, PcmStep04Test.exe 복사. 1차 장기 시험과 동일한 60초 성공 보존본이다. 로컬 존재 여부는 미확인. 둘 다 없으면 Library에 존재하는 정확한 이름의 기존 ZIP을 복원해 위 위치에 배치하고 기존 검사 통과 후 진행. 접근 불가 또는 해시 불일치 시 다른 파일로 대체하지 않고 구현자가 확보 실패 원인을 보고. 신규 빌드/서명 금지.
Driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. 현재 개발 HEAD 소스를 사용하지 않는다. SYS/INF/CAT/EXE 4개 기존 고정 SHA 및 기존 parser/서명/신원/복구 gate 그대로.
이전 실행 종료 및 정상 복구 확인 후 진행. 기존 1회 marker가 없다면 그대로 실행. 이미 소비되었다면 기존 marker U01_R2_Long_S2_cb6b951e7b30a196fb1746e028ee5abb9b3ebbc6.used 및 이전 결과를 원본 바이트 보존하여 별도 보관하고 이전/신규 승인 연결 기록 후 이번 승인으로 1회 실행. 삭제/위조/반복 초기화 금지. 이전 상태 불명확 시 기존 복구 절차로 정상 상태 확보. 실행기 수정 없음.
-Stage 2, -IndependentReview 본 승인 등록 커밋 SHA, -ReviewedRunnerSHA256 위 해시, 기존 격리/복구 및 업데이트 확인 인수. 설계자 저부하 프로그램은 PCM 캡처와 무관하며 저부하만 제공. 1차 장기와 동일 A4×180s, 보완 최대180s, 정상45/제어3, 모든 기존 시험과 판정 유지. 추가 확인/시험 없음. 실행 후 기존 원자료 BuildIdentity/RunStatus/설치·복구 기록으로 실제 동일성 검증. 3차 잠금 및 전체 HOLD 유지. 검증자는 문서만 추가.
