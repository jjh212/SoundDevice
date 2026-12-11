# STEP05·06·07 — U01-R2 2차 저부하 실측 독립 검증 및 실행 승인
[English](STAGE2_U01_R2_LOW_LOAD_APPROVAL.md)

**독립 정적 검증 PASS. 2차 저부하 실측 1회 실행 승인.**

[수정 지시](https://github.com/jjh212/SoundDevice/blob/cb6b951e7b30a196fb1746e028ee5abb9b3ebbc6/docs/development/STEP05/STAGE2_U01_R2_LOAD_DIRECTIVE_KO.md) 및 [제출](STAGE2_U01_R2_LOW_LOAD_HANDOFF_KO.md) @ 17591b0ae626293ce76407cc4d3f7ba65cca7f82.

## 독립 확인
- 실제 제출 HEAD 17591b0ae626293ce76407cc4d3f7ba65cca7f82, 연구 HEAD 4928a8f135ff8ed27a0f4427d29ddd605bf57448. 수정 지시 cb6b951e→제출 변경은 S2 실행기 및 한영 제출서 3개 추가뿐. 제품 개발 tree product/e02 44/44 동일; 연구 HEAD와 동결 driver1cc792f2c234e2e0985143571127f1b17b3d6677 tree44/44 동일.
- [1차 실행기](https://github.com/jjh212/SoundDevice/blob/5c88d9926d3e34f20dfd7761648fd9168cee5504/docs/development/STEP05/Run_Integrated_U01_R2_Long.ps1) 원본 blob601a423c2aa9c4e97604a31200c0b7a944729a1d, 실제 base64 원본 바이트 SHA256 34803623A4C8BE24800FB674B0EAEFC8FA139B2272CBE3019DD1F01446F5DF16 (63199B).
- [2차 실행기](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1) blob c1d21c1611d9bb807b70174251f309c199346889, 실제 원본 바이트 63688B, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93. 전체 라인 차이 직접 확인: Stage2 식별, 승인/실행기 hash 입력, 환경 문구, 기존 기록 경로, 별도 1회 marker 및 dormant 회귀분기 비활성, 상태 메타데이터만 변경. A/B/C 시험 및 gate, 측정기 호출, 원본 60s 보존본을 통한 동일 signed package/tester 재사용, 12GiB·서명 60분·신원·복구 조건 동일. Stage1/3 실행 차단, Stage1 HOLD 및 전체 HOLD 보존. 승인 SHA는 외부 기록이며 진위 자체를 검증하는 장치가 아님.
- Windows parser 독립 실행 미수행. 기존 실제 실행 전 parser0 및 모든 기존 preflight 조건 충족이 승인 조건. 실제 실행/측정 결과는 아직 미검증.

## 구현자 실행 지시
설계자가 저부하용 프로그램을 실행한다. PCM 캡처와 무관하며 시스템에 저부하만 준다. 기존 1차와 동일한 실험(A4 각180초, 보완 최대180초, 정상45/제어3) 1회만 실시한다. 별도 부하 감시·입증·측정·제어 없음. 기존 제품/시험기/원본 실행기 변경, 재빌드/재서명 금지.
위 고정 2차 실행기 사용, -Stage 2, -IndependentReview 본 승인 문서 등록 커밋 SHA, -ReviewedRunnerSHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93, 기존 격리·복구 및 업데이트 확인 파라미터 사용. 동일 directive 기반 marker 재사용 금지. 실제 parser/preflight 실패 시 기존대로 안전 중단. 기존 목표 및 판정 유지, ValidBits 결함은 Context 기준 해석. 결과 및 원자료 제출. 3차 잠금, 전체 HOLD 유지. 검증자 실행/소스 변경 없음.
