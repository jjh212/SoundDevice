# STEP08 — T02 Reference180 사전 안전 차단 기록 및 동일 실행기 재사용
[English](T02_REFERENCE180_PREFLIGHT_RESULT.md)

2026-12-14 KST. [시험 승인](T02_REFERENCE180_INDEPENDENT_APPROVAL_KO.md) 8c83bdd96ba60f2539267bfaaa452254880a19d7. 실험 20261214-001336_38618f56 / run 20261214-001336_820a5071. **PRECHECK_BLOCKED; 180초 실측 미실행, 제품 성능 미판정.**

## 실제 결과
- 승인 실행기 8e2e4d4dee4d64e4462b0772ca2a426ba6fbd41b/blob0108ccaf9ed96d35d6ec4cd1d172475dbb212130. 사용자 콘솔에서 신규 user-mode observer 컴파일 완료(C4101 경고1건), mock 실행 후 사전검사 진행. 기존 FirstRelease 서명 패키지 및 rollback SYS/CAT/INF의 서명 검증 성공. SYS_VERSION_MATCH=P01Signed. 신규 제품 빌드/서명 없음.
- DRIVER_PREFLIGHT에서 “Game/anti-cheat process observed; no test driver update. Close the game normally before the independent reference.” 출력. 기존 프로세스 이름 검사와 일치. 구체적인 프로세스명은 콘솔에 없어 실제 게임 실행 또는 안티치트 활성 여부를 단정하지 않는다.
- 설치 전 중단. T02_REFERENCE_EXIT=2, OBSERVER_EXIT/P01 값 없음, RECOVERY=NOT_NEEDED. 따라서 P01 및 P02~06 미측정, 포맷 전환·호환성 미검증. DJMAX NOT_TESTED_ANTICHEAT 유지. 기존 성공 제품과 승인 실행기는 변경하지 않는다.

## 증거
사용자가 제출한 콘솔 텍스트 10536B, SHA256 8df9b163e0fe6bfb47f484e66b6fea25bfb2975e1b90707e8a44e5d84af2d41a, Git blob14ac1458c5905e6c27effa894cacc0aed9994ce5(로컬 계산). 공개 가능한 핵심 출력만 derived/ConsoleExcerpt.txt에 발췌, 전체 콘솔 원본은 별도 보존. 콘솔상 native7z 생성 및 검사 성공, FailureReview 904320B/54 files, SHA256 9E033BCF75A5CB977411CA8D2DF4BEF8E76EEC026FE65CD07615657407183EA9. 경로 D:\SoundDeviceLab\STEP08_T02_Reference180\20261214-001336_38618f56_20261214-001336_820a5071_FailureReview.7z. 압축파일 자체는 제출되지 않아 독립 무결성 확인 미수행.

## 계속 진행
게임을 정상 UI로 종료하고, 관련 프로세스가 정상 종료된 경우에만 동일 승인 명령으로 재실행한다. 안티치트 서비스 강제 중지, 보안 설정 변경, 감지 우회 및 실제 게임 시험 금지. 정상 종료 후에도 차단되면 시험 보류. 별도 승인, 제품 수정, 재빌드·재서명, 중복 준비 명령 없음. 이는 사전 차단 이력이며 통합 실측 검증은 후속 실제 시험 결과로 요청한다.
