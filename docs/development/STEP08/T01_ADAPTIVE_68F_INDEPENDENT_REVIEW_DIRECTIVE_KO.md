# STEP08 — T01 Adaptive68f 독립 검증 및 최초 B31·최종 PCM 경계 해결 지시
[English](T01_ADAPTIVE_68F_INDEPENDENT_REVIEW_DIRECTIVE.md)

2026-12-13 KST. 인수 HEAD 78b37fc9da24ae066f789eb71e3f1b388c5bf518. [실측 보고](T01_ADAPTIVE_68F_FIELD_RESULT_KO.md), [현행 지시](T01_NEW_IMPLEMENTER_HANDOVER_DIRECTIVE_KO.md) ab7521566b5c83f7f12603a2040faa39bbddcb12.

## 판정
48kHz 실제 ACX68f 할당 성공(구현자 실측 보고), P1/P2 0 frames, 전체 T01 FAIL_OR_UNPROVEN, T02 보류. 68f 선행 요청 자체를 재개발하거나 이미 입증된 요청/실패를 반복 재현하지 않는다. 최초 B31과 별도 480f/68f RUN 문제를 분리 해결한다. 이번 실제 초기 포맷은48kHz, 주파수 변경0건이므로 adaptive 8rate/전환 실증 아님. 180초 기록은 과거 실행 그대로 유지하며 앞으로 공급 전환 해결 전15초 적용.

## 독립 소스 확인 및 증거
Run20261213-214306_f5e23a3c: 보고상223 epochs/223 실패, 준비28/관측195, 최초15 reason6(최초 B31+동일 source fault 유지14), 나머지208 ARM running2/mask16/0xc0000184. 첫 source1 408B/6B=68f, 후속 source2 2880B/6B=480f, 동일 RAW/pin, 동시 RUN 약192.213s. Current68은 실제 최종 믹서 PCM 증거가 아니다. 두 요청 가설 실패의 원인은 별도 경계 문제이지 사용자 재생 타이밍 아님.
진단 제품 1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d의 PcmDelivery.cpp blob b8234751d68bc9ba34c1e5d6aee5c5270e37a2eb L754–901 직접 검토: initialPrime(L792–798)은 !running/current0/next0/packet1/2slots/정상 full packet/빈 슬롯 조건에서 generation0으로 등록. RUN 이후 packet1은 generation1, PcmPublish(L841–844)는 nextPacket/slot.valid/slot.packet 일치 요구. 보고된 RUN→packet1 accepted→packet0 invalid 순서는 이 분기와 부합한다. 최초 packet0의 실제 제출/초기화/소유권 원인은 미확정. StreamEngine.cpp blob 9e3d834c48d0a729a15a66ec621fd1a4b9bf7d47 L1020–1030 RUN 등록 후 base RUN, L1069–1097 SetRenderPacket 승인 및 PcmSubmit, L1100–1110 ProcessPacket ring index/PcmPublish 확인. 이후 fault 유지와 최초 원인은 구분.
보고 커밋 변경은 한영 보고서2개뿐이며 원본 Boundary/Request/Epoch/ETL/PCM 및 Review archive는 본 검토에서 직접 확보하지 못했다. 위 실측 수치/해시/복구는 구현자 보고에 귀속. 소스 기전과 실측 보고의 정합성 확인이며 전체 원자료 독립 재검증 아님.

## 구현지시
1. P01 성공 원본 1cc792f2c234e2e0985143571127f1b17b3d6677과 실제 성공 startup 증거를 비교하여 최초 B31 원인 해결. ACX 계약상 실제 유효한 첫 packet/slot/generation 및 payload 소유권과 RUN/submit/consume 순서를 확인하고 필요한 최소 수정. 기존 initialPrime 특례의 조건과 적용 근거를 검토하되 무조건 RUN 이후 packet1을 packet0으로 재해석하거나 invalid slot 허용/PCM 생성·중복/오류 은폐 금지. 실제 제출/소유권에 맞는 정상 취득을 복구한다. 기존 정상 독점 경로 및 PCM 무손실 보존. 가능하면 기존 시험 증거와 자체검수로 후보 축소, 필요한 실제 검증만 수행.
2. 별도 이중 RUN에 대해서는 Windows가 공유 최종 믹서 PCM을 단일 경계로 공급할 지원 구조/계약을 기존 소스 및 공식 ACX/WASAPI 문서에 근거해 검토하고 실제 가능한 최소 해결안 구현. 선행 요청 단독으로 Chrome 합류를 해결하지 못한 기존 증거를 활용. 단일 경계가 없거나 지원 제약이 확인되면 객관적 근거와 대안을 보고한다. 개별 앱 관리/자체 믹싱/임의 source 선택/running guard 일괄 삭제/사후 splitting/OS 강제 설정/상시 requester 임의 채택 금지. 보호·독점·단일 소비자 계약 유지.
3. 같은 fault generation 또는 동일하게 거부되는 RUN 상태에 대한 무의미한 재ARM 반복을 관측기에서 제거. 실제 source/format/lifecycle 변화 시 정상 자동 복귀, ESC/15초 독립 deadline 및 실패 관측/원자료 보존. 오류를 숨기거나 정상 종료로 계산 금지. 새로운 복잡한 실행기/승인 절차 금지.
4. 설계자 확정 6단계 유지: YouTube 이미 재생→명령→드라이버→기본 장치/주파수 안내→변경 후 Enter→15초 측정. 선택 주파수에 맞춰 자동 선행 준비(62/68/125/136/250/272/500/544f), 사용자 재생 시작/재시작 타이밍 요구·추가 Enter·주파수 강제 금지. 신속 자동 준비. 실제 최종 PCM P1/P2의 목표 프레임/시간, 무손실100%, 정상 공급, 전환/복귀 확인. 기존 P02~P06/전환/팝틱 계측 재사용. 공급 전환 해결 후180초 정식 안정성 검증. B31 및 이중 RUN 해결을 위한 필요한 실측은 승인하되 이미 입증된 실패의 반복 확인만 위한 시험 금지. 추가 중간 승인 없이 헌법에 따른 자체검수/복구/계속 구현.
5. 실제 변경/결과/실패·복구 및 신원 한영 Git 기록, 기존7-Zip native -t7z/원자료 보호 유지. 원본이 없으면 해당 한계 표시. 제품 소스는 검증자가 변경하지 않음.
