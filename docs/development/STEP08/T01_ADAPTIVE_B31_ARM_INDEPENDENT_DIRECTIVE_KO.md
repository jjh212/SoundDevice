# STEP08 — 최초 B31·반복 ARM 독립 검증 및 공급 정상화 계속 구현지시
[English](T01_ADAPTIVE_B31_ARM_INDEPENDENT_DIRECTIVE.md)

2026-12-13 KST. 인수 HEAD 5b18dd8e2a3b5bf65d44051bca1badce55c077de. [구현 보고](T01_ADAPTIVE_B31_ARM_REVIEW_KO.md), [이전 지시](T01_ADAPTIVE_68F_INDEPENDENT_REVIEW_DIRECTIVE_KO.md).

## 판정
최초 B31 성공 경로 비교 적정, 반복 ARM 억제 후보 방향 승인(실측 채택 미완료). 제품 B31 및 Windows 최종 혼합 PCM 경계 미해결. T01 미완결/T02 보류. 별도 ARM 억제 확인용 현장 시험 없이 실제 공급 정상화 작업 계속.

## 독립 확인
STEP04 FIELD_ATTEMPT08_RESULT_KO.md 직접 확인: 48kHz PCM16 stereo72f, RUN 전 raw1→gen0 B3, RUN 후 raw1→gen1 B2, 최초 publish0 valid,144072/144072 exact(과거 보고 결과). 최신 run20261213-214306_f5e23a3c 등록 원본 Results.txt, epoch_1/Boundary.csv, epoch_2/Boundary.csv 직접 확인:223 실패/0 PASS, epoch1 B20/B21 bind→B1/B2 packet1 current0 next0 running1 slot1 valid→B31 packet0 slot0 invalid status0xc000003e, accepted0. epoch2 packet335 slot1 valid/submission_fault1 B31. 기존 초기 gen0 등록 부재와 최초 오류의 관계 확인. 실제 초기 slot0 payload 소유권/ACX 제출 계약의 원인은 여전히 미확정.
관측기 변경26c2a6334236546b31395a628561309619984fea, product/e02/tools/PcmAppObserveAdaptive68f15Test.cpp 실제 diff 및 소스 확인. faultedRunning, 연속 ETW 기반 running count, hold/release, readiness 무효화, 초기 안내 앞당김 및15초 상수 확인. 진단 제품 PcmDelivery.cpp의 SourceDiag 필드/종류와 인덱스 대조. 정상적인 STOP/destroy/상태 변화 시 hold 해제 방향 적정. 다만 armHold 조건은 st.done/opened 등 실시간 trace 생존 및 최신 상태를 확인하지 않아 trace 종료/전달 유실 시 마지막 blocker로 고착될 가능성 있음. 실제 loss/trace 종료/불확실성에서 stale hold를 해제하여 기존 안전한 retry 경로로 복귀하도록 최소 보완. 임의 timeout 수치 관문이나 복잡한 상태기계 추가 금지; 기존 trace 상태/실제 변화 사용. 223건 오프라인 재생 결과는 구현자 보고이며 실제 Windows 동작 미검증. 전체 Review/SourceLifecycle.csv/ETL/PCM 및 과거 원본 ZIP은 직접 재검증하지 않음.

## 계속 구현
- 최우선은 실제 PCM 공급 정상화. 기존 성공 startup과 ACX 실제 최초 packet/slot/generation 소유권을 비교하여 B31 해결. 단순 RUN 이후 raw1→gen0 확대, 유효성 검사 삭제, 임의 초기 패킷 생성/누락/복제 금지. 필요한 최소 제품 변경만 수행하고 기존 독점 성공 및 무손실 경로 보존.
- 이중 RUN/Windows 최종 혼합 PCM 문제의 해결 경로를 병행 검토. 요청 순서만 변경하는 이미 실패한 실험 반복 금지. Windows 공식 지원 구조와 기존 코드로 실제 최종 PCM 단일 경계를 확보할 수 있는 해결안을 검토·구현. 불가능이 증명되면 제약과 대안 보고. 앱별 관리·자체 믹서·임의 스트림 선택·running guard 일괄 삭제·사후 분할·무단 상시 requester 채택 금지. 기존 설계 변경은 설계자 결정.
- ARM 억제 후보는 위 최소 보완 후 기존 시험기에 통합한다. 실제 공급 정상화 후보의 필요한 자체검수/빌드/실측으로 함께 확인하며 단독 반복 시험 금지. 구현자 자체 복구 및 계속 진행 원칙 유지. 제품 변경 없으면 기존 서명 재사용.
- 기존 6단계 및 15초 시험 유지. 사용자가 선택한 실제 주파수 매핑 자동 선행 준비, 재생 타이밍 조작 요구 금지, 신속 자동화, ESC/실패 관측 유지. 실제 최종 PCM P1/P2 무손실100%, 목표 주기 및 정상 공급, 전환 복귀 확인. 공급 전환 해결 후180초 정식 안정성 검증. 기존 검증 기준 외 추가 승인 관문 없음.
- 실제 변경/결과/한계 한영 Git 기록 및 제목·고정 링크 제출. 검증자는 제품·관측기 소스 변경 및 현장 실행하지 않음.
