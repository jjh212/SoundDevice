# Sound Device — STEP 04 계속·수정 구현지시서
[English](CONTINUE.md) | 한국어

## 목적함수
**P1에서 취득한 PCM을 P2 독립 소비 프로그램까지 무손실·최저지연으로 전달하는 기능을 완결한다.**
저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development. 인수 제품 8be6e8fa9f1d207958ee165fccac5e8acff19c70, 구현자 보고 3c2b58c02580d9cb01fa2057fcab8a4c44c30018. 검증 기록 등록 HEAD를 확인하고 인수한다. [기존 지시서](DIRECTIVE_KO.md) · [승인 계약](../STEP03/CONTRACT_KO.md) · [독립 검증](REVIEW_KO.md) · [헌법](../../../AGENTS_KO.md).

## 수행 범위
1. D-STEP04-02: OPEN 상태의 사전 등록 요청을 포함하여 실제 D0 손실 시 승인 계약의 FAULT/종료/자원 정리 및 이전 epoch 재사용 금지를 적용한다. 기존 정상 RUN 경로와 기존 전원 정책 보존.
2. D-STEP04-03: 실제 framework 취소, pending/driver-owned/registration 및 drain worker의 종료 순서를 확인하고 terminal 공개·STOP 반환·새 epoch가 정리 완료 전에 발생하지 않도록 필요한 최소 수정. 정상 RT 경로 대기 금지.
3. D-STEP04-01: 변경된 고정 제품으로 실제 Windows Release x64 WDK/MSVC 빌드 및 독립 수신기/기존 PcmStep04Test 빌드 준비. 기존 승인 빌드·설치·복구 절차 활용. 한 번의 통합 실행 절차로 설계자 필수 현장 조치를 최소화한다. 검증자에게 고정 SHA, 단일 실행 명령, 대상 장치/패키지 신원 검사, 실행 전제, 실패 중단/복구 및 산출물 수집 방법을 먼저 제공한다. 승인 없이 실제 설치/시스템 설정 변경/서명 변경 금지.
4. 정상 48kHz PCM16 stereo 72 frames 실제 전달 및 정상 제어를 승인된 격리 환경에서 확인한다. 기존 합성 시험을 재사용하고 실제 P1/P2 전체 시퀀스·메타데이터·QPC·terminal 상태·실행 오류를 보존. partial/zero EOS, wrap, 보호, 취소, power/removal은 소스 계약 확인 및 이 단계에 필요한 직접 안전 확인으로 한정하고 불필요한 전수 장기·부하/전환 시험은 STEP07에 남긴다. 검증되지 않은 항목은 명시한다.
5. D-STEP02-01/02/03의 지정 조치 및 기존 정상 제품, 동결 원본, 계약 ABI 보존. 확인된 직접 결함 외 신규 설계/후속 기능 변경 금지.

## 완료 조건
실제 독립 수신기에서 PCM 읽기, P1→P2 전체 시퀀스 100% 일치, 변형·누락·중복·역순 0, 정상 스트림 제어, 기존 계약 및 지정 조치 준수. 실제 Windows 빌드·실행·원자료 및 패키지 신원 확인 없이 PASS 금지. 실제 미확인 사항은 HOLD, 원자료 부족 시 재생성 금지. 구현자 결과·증거·잔여 결함을 한·영으로 GitHub에 등록하고 독립 검증을 요청한다. STEP05 착수는 검증자만 승인한다.
