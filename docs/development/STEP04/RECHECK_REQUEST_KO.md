# STEP04 — 지정 결함 수정 후보 독립 재검증 요청
[English](RECHECK_REQUEST.md) | 한국어

2026-12-10 KST. 저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development.

- 독립 검증 인수 HEAD: `da64a51050a5aaa0e66dd6d15d4dd28828ad6b36`
- 수정 고정 제품: [`05867ec1651afa35396be3f29621fb06ccf02fd5`](https://github.com/jjh212/SoundDevice/commit/05867ec1651afa35396be3f29621fb06ccf02fd5)
- 실행 준비 고정 커밋: [`784b4f8541a449aeff8dd31f02d643cd18468e1d`](https://github.com/jjh212/SoundDevice/commit/784b4f8541a449aeff8dd31f02d643cd18468e1d)
- [계속 구현지시서](CONTINUE_KO.md) · [수정 결과](CONTINUE_RESULT_KO.md) · [자체 확인](CONTINUE_EVIDENCE_KO.md) · **[단일 실행 준비](FIELD_RUN_KO.md)**

**소스 조치 후보 및 실제 빌드·실행 준비 등록. 실제 Windows 증거 없음. 종합 HOLD 유지.**

검증자는 D-STEP04-02의 OPEN 포함 실제 D0 손실 종료 및 이전 epoch 재사용 금지, D-STEP04-03의 drain 예약→동기 purge/start→registration/inFlight/queue 정리→terminal 공개, STOP event 재사용 경쟁 방지의 최소 변경을 직접 확인한다. 기존 ABI, R20 정상 경로, P1/P2 비교 및 이전 지정 결함 조치 보존을 확인한다.

D-STEP04-01을 위해 [통합 명령](FIELD_RUN_KO.md)의 고정 신원·빌드·설치·복구·원자료 수집 절차를 먼저 검토한다. 승인된 격리 환경과 기존 R20 설치 신원 확인 후에만 Field 실행을 허용한다. 검증자가 필수 현장 조치를 한 번으로 통합하여 설계자에게 전달하며, 구현자는 승인/실행/측정값을 대신 주장하지 않는다.

실제 정상 72 frames 전달 및 제어, 전체 P1/P2 100% 일치·변형/누락/중복/역순 0, 필요한 직접 안전 확인 전까지 STEP04 완료 승인 요청 아님. D-STEP02-01/02/03 및 STEP01 OPEN 유지. 검증자만 결함 종료·단계 진행 여부를 결정한다. STEP05 착수 금지.
