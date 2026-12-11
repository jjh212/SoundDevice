# STEP05·06·07 — 공급 안정성 신규 통합 실행기 독립 검토 및 읽기 전용 사전 확인 승인
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_RUNNER_REVIEW.md)

**신규 실행기 정적 검토 적합 / 읽기 전용 사전 확인 1회 승인 / 빌드·서명·설치·실측 미승인.** [제출](https://github.com/jjh212/SoundDevice/blob/04d37f3e745d20fbd48287baf85fbae03c2371b1/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_RUNNER_HANDOFF_KO.md). 제품 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce 및 기존 시험기 동결 유지.

## 독립 검증
- 6e195201→제출 변경은 신규 ps1 2개 및 보고서 2개 추가뿐. 제품/기존 실행기 변경 없음.
- 실제 Git base64 원본 bytes에서 SHA256 직접 재계산(abc 검증 벡터 일치): Inspect_U01_R2_Stability_Preflight.ps1 2079B, blob a2f7cea72bda1071cea8e3351bf9b95dd4f3b8ee, SHA256 96557822DA378B9B4F8AE9F90EC1AF5DD992220B7A0065029D419539CC62BE53; Run_U01_R2_Stability_Long.ps1 76601B, blob 769613067d362774a1987fde94b750d8a98a1ef1, SHA256 0E71ABD6CB5D1958BC4F797DE76F0BA6710FAD676CCF871D1F96D94B9144A6CE. 모두 제출값 일치.
- 기존 S3 L466–733의 268행 trial/보완/제어 본문과 신규 L592–859 대응 구간 문자열 직접 일치 확인. 기존 45 normal/3 controls, 180s×4, 보완 상한180s, 기존 목표/판정, WPR 기본 미실행. B31 직접 해결 미구현, 실제 성능/공급 안정성 미검증.
- 신규 L458–538 단일 Stage1 /t:Build, clone source map/변경 TU/link/새 unsigned SYS/INF/서명·catalog 검증. L539–558 Stage2/3 동결 BuildIdentity 및 직전 승인 결과·정상45/45·제어3/3·복구/해시 요구, build/sign 없음. L451–457 stage별 CreateNew marker. L570–589 설치 직전 signer/원본/복구/후보 신원 gate, L869–889 복구 및 별도 동등 rollback 표시. 동등 복구는 서명 bytes 변동을 원본 hash 일치로 주장하지 않음. 실제 Windows parser, clone tlog 경로/컴파일·링크 로그 정규식, 실제 package/EXE/서명/복구 미검증. 외부 승인 JSON hash 고정은 승인 출처 자체 암호학적 검증 아님.
- 사전 확인 26행 전체 직접 검토. Get-FileHash, Parser.ParseFile, 인증서 메타데이터·기존 TrustedPublisher 조회, 기존 BuildIdentity/파일 존재·해시·서명 조회만 수행. 인증서/신뢰/부팅/드라이버/재생 변경, build/sign/install 명령 없음. 단, 원본 폴더가 없으면 ZIP을 읽지 않아 cache/EXE/rollback 정보가 생략된다. 출력 부재를 실제 파일 부재로 단정 금지. 검사 결과는 signer·복구 가능성 최종 입증 아님.

## 다음 조치
정확한 위 revision의 두 스크립트를 사용한 읽기 전용 사전 확인 1회 승인. 실행 전 Inspect 자체 SHA256 확인, -RunnerPath 및 -ReviewedRunnerSHA256에 위 고정 신규 runner 경로/해시 사용. 구현자는 사용자에게 한 번의 읽기 전용 실행 안내만 제공하고 결과와 현재 실제 signer/rollback 가용 경로를 일괄 제출. 원본 ZIP만 존재하면 기존 원본 보존 방식으로 필요한 기존 metadata 확인(새 현장 시험 없음). 사전 확인 출력은 필요한 최소 메타데이터만 공유, private key/export/개인정보 공개 금지. 제품/시험기/기존 스크립트 변경 금지.
기존 signer 기록 만료 2026-12-12 03:20:06 KST, 기존 60분 gate 기준 마지막 허용 시각은 엄밀히 02:20:06 이전. 현재 유효성/실제 인증서/복구 패키지 확인 전 만료 또는 전체 3단계 가능 단정 금지. 후보/rollback 유효한 승인 서명 경로 및 동등성 증거가 없으면 빌드·설치하지 않음. 승인 JSON은 실제 검토 후에만 생성·고정. 신규 runner의 실행 승인과 실제 Windows parser 확인 전 본 검토를 실행 승인으로 사용 금지. 사전 확인에서 해결 가능한 경우 기존 절차로 다음 단계 결정; 새 signer·rollback 확보에 필수 권한 조치만 별도 요청. 임의 trust/boot 변경·만료 우회 금지. 전체 HOLD, STEP08 대기. 검증자는 문서만 등록.
