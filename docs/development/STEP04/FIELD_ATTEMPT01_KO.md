# STEP04 — 현장 실행 01 중단 및 복구 조치
[English](FIELD_ATTEMPT01.md) | 한국어

2026-12-10 KST. 제품 519c78c05c3fd7150df8f7b303c9487e4e9e4275, 스크립트 blob fde5628c1e50bd0513f9b4f42191de6f4b7bbef1. 설계자 현장 실행 194856_f30fc904. 독립 검증자가 수령한 비공개 ZIP SHA256 EF514B310785D7CCDD837AC7F7C2DAC5C385670C65976FD19A3FDEEA30B515C1 및 내부 manifest 14/14 크기·SHA256 일치, 스크립트 blob 일치. 개인정보 포함 가능 원본은 공개하지 않음.

**HOLD / SOURCE 중단 / 빌드·설치·시험 미진입.** RunStatus: ExitCode=2, UpdateAttempted=false, Recovery=NOT_NEEDED, BuildDecision=NOT_REACHED. 기존 ROOT\\MEDIA\\0002 AudioCodec Running, SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C 및 게시 INF와 복구본 일치. 복구본 서명/카탈로그 확인 로그 성공.

D-STEP04-04 (현장 절차 결함): git archive/Expand-Archive 이후 product/e02/Directory.Build.props raw blob 불일치. 기대 blob 7687e392c1f72c2c94fc8edf59ebb6470cdfdddb. 실제 추출 바이트 미수령, 줄바꿈 변환 등 정확한 원인 미확정. 기존 스크립트가 신원 불일치로 안전 중단했으나 미완성 소스 캐시로 같은 명령 단독 재시도 불가.

검증자 지정 조치: 기존 정확한 FETCH_HEAD에서 product/e02 각 blob을 확인하고 불일치/누락 파일만 git cat-file blob의 바이너리 stdout으로 원본 복원한다. 모든 blob 일치 후에만 SourceReady marker를 기록한다. 기존 스크립트 blob과 구문 재확인 후 동일 Field 절차 재개. 소스 신원 검사 완화 금지. 제품 Git 소스 변경, 캐시 전체 삭제, 재다운로드, 드라이버 선제 교체 없음. 실패 원자료 보존. 조치 실제 실행 미확인, D-STEP04-04 OPEN 및 기존 HOLD 유지.
