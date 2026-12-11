# STEP05·06·07 — 제한 범위 통합 실행기 구현 진행 보고
[English](STAGE1_INTEGRATED_RUNNER_PROGRESS.md)

인수: [독립 재사용 검토 및 제한 승인](STAGE1_MEASUREMENT_REUSE_REVIEW_KO.md) @ 612e3fe8dc4d99af7942995df242694c81ed1288. 연구 branch codex/e02-unified-four-mode-load @ b259e27e224beb8c8bd7a1b21db6fbfd95fc8759. [통합 실행기](https://github.com/jjh212/SoundDevice/blob/b259e27e224beb8c8bd7a1b21db6fbfd95fc8759/docs/development/STEP05/Run_Integrated_60_180_180.ps1), blob dec58d419c157425a0e692d7835493b8df5c94ca. 앞선 1차 단독 초안 ae76cb7819ddbeef760f0ebc7d85221b3ddd1d0f는 이 통합 실행기로 대체(보존된 과거 후보, 실행 금지).

## 실제 구현 범위
- 성공 HQ04 runner 37fc13e596cae752efaa8b1546295fb0ac8142ff / blob 0be732b9c0a8b810766822dafa85cd85760d6c55 기반. 기존 source/blob/cache/빌드/서명/INF·CAT·SYS/설치 신원/endpoint/복구/manifest/ZIP 절차 재사용. 연구 코드 23cb2db62b1b3050189684434ecc3b778bc15911의 44개 제품 blob과 실행기 44개 source map 대조 일치, 44/44 제품 blob 변경 없음. 신규 측정·분석·드라이버 코드 0.
- 1차 신규 통합 build 1회(/t:Rebuild), 2/3차 동결 signed SYS/INF/CAT 및 tester exact copy/hash/서명/앞선 단계 PASS/복구 상태 검사를 위한 분기 연결. 2/3차 분기는 build/sign 명령을 호출하지 않는다. 실제 독립 채택/승인 문서 연계 및 부하 증거는 아직 미완; 임의 local JSON/해시 입력만으로 승인하지 않도록 실행 잠금.
- A 52/72/480/4800, 1차 60초/모드, 2·3차 180초/모드. 기존 HQ04 정상 실행 루프를 format parameterized 함수로 유지. 39개 B(검증자 확인된 기존 매트릭스 그대로, ID 중복0,117초)와 이미 승인된 tester idle control/no-credit C 경로 연결. 정상 gate: 기존 결과 및 exact negotiation, actual format/cap, 새 session, raw file 존재, 기존 diagnostic, resource_valid, device period, >2T0/MEASURED, branch13=0. T01/T12/T02/phase/ppm의 R2 제안 수치 연결(아직 승인된 최종 기준 아님). 새 percentile 함수/측정 로직 없음.
- 240초 stopwatch, 다음 시나리오 시작 전 budget check, 정상 완료 시 실제 시간 기록, 초과/HOLD 중단 및 기존 안전 복구. 안전 종료는 강제 process kill보다 우선. 실제 scenario별 실행 시간 및 전체 240초 충족 미검증; 실행 중 deadline 강제 중단 구현 아님.
- 실행기 상단에 unconditional REVIEW HOLD, 후속 부하/전체 mandatory remainder HOLD 포함. 현재 이 파일은 현장 실행 명령으로 제공하지 않는다. 결함/미실행을 전체 PASS로 표시하지 않는다.
- 후보 안전 preflight: 기존 6GiB를 12GiB로 보수적으로 확대, signer 여유 30분→60분으로 확대, 그룹 경계에 설치 신원 대조(짧은 B마다 PnP 조회 비용 감소), tester hash 각 trial 보존. 위 수치는 구현자 보수 제안이며 실제 적정성 미검증, 승인 전 현장 실행 금지.

## 잔여 및 제한
|ID|현재|
|---|---|
|A4/B39/C01|연결 완료 후보, Windows compile/실행 미검증|
|C05/C06 idle/C07/no-credit|기존 승인 범위 시험 호출 연결, 실측 및 active-cancel 별도 미검증|
|C02~04 실제 full/partial/zero EOS|기존 WASAPI normal STOP/zero tail은 EOS 증거 아님. 실제 지원 경로/원자료 미확보, HOLD|
|C06 active cancel, C08 power/release, C09 이전 결함|실제 경계/안전 조건/근거 미완, HOLD|
|F-04|R2 제안 임계값 연결, 최종 사전 기준 승인 및 상대 회귀·자원 판정 미완|
|F-05|기존 raw/manifest 보존, 독립 원자료 재현 및 전체 증거 대응 미완|
|2/3 실제 부하|동결 artifact 재사용 분기 연결, 실제 YouTube/DSD512 출력 및 연속 부하 증거·승인 연계 미완|
|실행기|원본 script 변환 후 Git blob 및 구조 재확인. Windows PowerShell parser/WDK/C++ compile/설치/실측 미실행. 자동 실행 가능성 및 240초 검증 필요.|

다음 작업은 승인된 실제 미충족 C 범위 및 부하/판정/증거 연결에 한정. 기존 성공 로직과 후보 보존, 신규 연구/프레임 탐색/측정기 재구현 금지. 이 보고는 부분 구현 진척이며 완성 source/runner 또는 현장 승인 요청이 아니다.
