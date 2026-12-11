# STEP05·06·07 — 1차 제한 실측 실행 인계
[English](STAGE1_FIELD_COLLECTION_HANDOFF.md)

승인 [독립 검토](STAGE1_REUSE_BOUNDARY_COMPLETION_REVIEW_KO.md) @ 01abe09e26e143e8384b15e15101d9dc4c67d75a. [실행기 고정 SHA](https://github.com/jjh212/SoundDevice/blob/328624d1e6ae041f04bc3368060633b8246ceffa/docs/development/STEP05/Run_Integrated_60_180_180.ps1) blob 989b29efdf2fd17524ba22913dd188a6c0aafbc6. [변경 비교](https://github.com/jjh212/SoundDevice/compare/18944c56bccd691977ca93ff7f54dd7bc594ea30...328624d1e6ae041f04bc3368060633b8246ceffa): runner +37/-13 단일 파일, product/e02 44개 source map 일치, B39 동일. driver/tester/analysis 변경 없음. Source/tester 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7 유지.

Stage1 전용 허용, stage2/3 진입 금지. 기존 확인·12GiB·signer60min·원본 identity·서명·복구 유지. Windows PowerShell 실제 parser는 현장 명령이 실행 전에 ParseFile 오류0을 확인하고, runner도 build/update 전 ParserPreflight.json에 기록한다. 이 환경에서는 실제 Windows parser/build/sign/install 미수행. 무부하 외부 재생/게임/웹 활동 중단 확인, Preflight/BeforeA/AfterSupplement read-only process snapshots와 기존 Resources.csv 및 UTC 수집. 실제 무부하의 독립 판정은 검증자 소관; process 목록만으로 무음 증명하지 않는다.

A4×60s, B39×3s, C01 2×3s, 세 기존 control 호출. 정상45회, 기본 신호363초(240+123), 보완 max240s, 시험 구간 max480s 계획, build/install/recovery/archive 별도. 안전 종료 우선, 초과 HOLD. 성능 비교 기준은 승인 문서 그대로, 제품 채택 아님. 수집 정상 종료 COLLECTED_REVIEW_PENDING/exit0/StageState HOLD, 실패/복구/압축 HOLD exit2. C02~04/in-flight/C08/C09/과거 raw는 HOLD, 전체 PASS/단계2·3 금지. ZIP/SHA/raw/AllCaseResults/manifest 반환. 실행 후 독립 검증자 비교 및 설계자 선택. 신규 실험/측정기 금지.
