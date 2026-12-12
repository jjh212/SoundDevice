# STEP05·06·07 — 기능 복구 계약 독립 검증 및 설계자 결정 요청
[English](U01_R2_FUNCTIONAL_RECOVERY_CONTRACT_INDEPENDENT_REVIEW.md)

2026-12-12 KST. [제출](U01_R2_FUNCTIONAL_RECOVERY_CONTRACT_PROPOSAL_KO.md) @ 0849e5cf31f64e98a588b72e92c5659b5c9fa3ad. 제안 적합, 설계 승인 대기. 시험 2 FAIL, 복구/현장 설치 HOLD, 시험 3 및 STEP08 금지 유지.

## 독립 검증
028dbd1a 대비 한영 문서 두 개만 추가됨. PcmStep04Test.cpp 255–333행에서 active render 열거, 단일 topology connector, 연결 filter의 adapter instance ID 대조, 표시명 및 일치 endpoint 유일성 검사를 확인. GUID는 기록값이며 선택 기준이 아니다. 이 소스는 기본 출력 역할이나 앱 라우팅 확인을 대체하지 않는다. StreamEngine.cpp 549–815행에서 R5.2 wake lead와 callback floor, 비울트라 상대 예약 보정을 확인. PcmDelivery.cpp 674–775행에서 동일 lock 하의 등록/소비 검사와 B01이 lock 및 synthetic 관측 이후임을 확인. StreamEngine.cpp 1077–1118행에서 currentPacket을 PcmSubmit 전에 읽고 ProcessPacket에서 PcmPublish를 호출함을 확인. 기존 기록만으로 A52 만료 지연 및 B31의 원인을 확정하거나 추가 수정의 효과를 입증할 수 없다. 비울트라 후보 e2a0cb67의 빌드·서명 기록을 유지한다. 현장 원자료, 실제 설정/라우팅 및 복구 기능을 이번 검토에서 직접 확인하지 않았다.

## 권고 및 설계 승인 경계
엄격한 과거 GUID 일치 gate를 기능 복구 계약으로 대체하도록 설계자에게 권고한다. 승인 전 gate 변경/현장 설치 금지. 변경된 ID는 모두 기록하고 원래와 동일하다고 주장하지 않는다. 승인된 rollback SYS/INF/CAT와 서명, published INF/바인딩/서비스, 유일한 동일 어댑터 topology, 시험 전 기록된 기본 출력 세 역할·시험 관련 앱 라우팅·Sound Device 기본 포맷·독점 허용 상태, 실제 PCM 전수 일치 및 정상 종료를 확인한다. 과거 라우팅 원본이 없어 과거 상태는 미입증이다. 설계자가 허용하면 현재 의도한 정상 설정을 시험 직전 기준으로 기록하되 과거 복구 PASS와 혼동하지 않는다. 외부 부하용 물리 DAC는 분리 유지. 지원되는 Windows/앱 설정만 사용하며 비공개 PolicyConfig/registry write 금지. 기존 격리/권한/서명/60분/공간/일회용 marker 및 중단/복구 조건 유지. 필수 근거 부족 또는 복구 실패 HOLD. 성능 기준 불변.

## 구현자 지시
기존 일괄 수행 권한 유지. 설계 승인 후에만 해당 gate의 최소 수정과 기존 tester/서명 패키지 재사용, ValidBits 수정 검토 및 안전 조건 충족 시 2차 실행을 일괄 수행한다. 기존 4모드 각180초 및 B/C 계약, 모든 기존 정확성·지연·지터·공급률·위상 기준 유지. 승인 전에는 기존 증거를 활용한 소스 작업만 계속 가능하며 추정 수정, 반복 검사/설치, 불필요한 빌드/서명 금지. 새 기술 근거가 없는 한 e2a0cb67 유지; A52와 B31 미해결로 기록하고 실패를 합격으로 바꾸지 않는다. 결과 일괄 제출, 2차 독립 PASS 및 명시 승인 후 동일 바이너리 3차. 검증자는 제품/시험기/runner 수정하지 않는다.
