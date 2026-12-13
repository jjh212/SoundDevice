# STEP08 — T01 ACX 이중 주기 독립 검증 및 68f 선행 요청 실측 승인
[English](T01_MIXER_BOUNDARY_REQUESTER_FIRST_APPROVAL.md)

2026-12-13 KST. 인수 HEAD 5d196b67312fcf4d8a084429aaac3ffd5e50b535. [실측 보고](T01_MIXER_BOUNDARY_DIAG_RESULT_KO.md), [목적함수](T01_SHARED_68F_REQUEST_INDEPENDENT_REVIEW_KO.md).

## 판정
다중 ACX RUN에 따른 공급 종료/ARM 거부 기전 실증. Chrome 선행 시 기존 480f 유지와 신규 68f 병존 실증. 최종 믹서 PCM 소유권 미확정, 이번 실행에서 68f P1/P2 공급 없음. T01 전체 FAIL_OR_UNPROVEN, T02 보류. 다음 단일 통제 시험으로 68f 요청 선행 후 Chrome 합류를 승인한다. 목적은 Windows가 단일 최종 믹서 68f 경로를 형성하는지 확인하는 것이지 제품에 소스 관리/믹서를 구현하는 것이 아니다.

## 독립 확인
Run 20261213-195654_e3066186의 original/Results.txt, SourceLifecycleStatus.txt, epoch_1/Results.txt, epoch_79/Results.txt와 derived/ArmSummary.csv, SourcePacketSummary.csv, SourceTimeline.csv 직접 확인. DEADLINE 180000ms, 79 epoch, 1 PASS, 78 실패. ARM 79건 중 running1/mask0/status0 2건, running2/mask16/status0xC0000184 77건. 30.1012497s reason10 종료 1건. source1 480f/282 sampled packets(109 overlap), source2 68f/774(773 valid, 774 overlap). source2 RUN 30.1012487~100.0010854s, overlap69.8998367s. 허용 P1 metadata173개 모두 source1, source2 P1/P2 없음. 두 활성 epoch 10916 records/5239680 matched frames, 수집 구간 데이터 오류0, epoch1 reason10, epoch79 정상 PASS. 70.8002053s P2 공급 공백은 보고서 수치. 동일 RAW/pin/format은 보고서 근거이며 스트림 PCM 내용/소유권을 증명하지 않는다. 이전 100 ARM 개별 실패에 소급하지 않는다. source2 최초 invalid sample은 허용된 P1 B31 판정과 구별한다.

## 승인된 다음 실험
- 기존 진단 서명 후보 1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d와 진단 관측기를 재사용한다. 이번에는 제품 변경/재빌드/재서명 없음. 기존 Chrome 선행 실패 실험 반복 금지.
- 준비 무제한. 해당 엔드포인트의 기존 재생이 실제 종료되고 기존 RUN이 없는 상태를 확인한다(앱 세션 상태만으로 단정하지 않는다). 48kHz에서 합법적 IAudioClient3 test-only 68f 공유 요청을 먼저 시작하고 실제 engine current 및 ACX 68f RUN/P1/P2를 확인한 다음 Chrome 공유 재생을 시작한다. 180초 관측 중 requester 유지, Chrome 합류/종료, 요청 해제 및 실제 복귀 기록. 순서 확인에 필요한 준비는 관측과 분리 가능. 시작 시점/결과가 확인되지 않으면 해당 조건 미입증으로 기록. 설계자에게 명확한 사전 절차 및 실제 인지 가능한 안내만 제공하고 불필요한 조작을 요구하지 않는다.
- 기존 source lifecycle 진단으로 ACX 생성/소멸, RUN count, packet size, current period, P1/P2 실제 공급과 시간축을 확인한다. 하나의 ACX 경로만 나타나더라도 최종 믹싱 PCM임을 자동 판정하지 않는다. 실제로 두 재생 신호가 동일 최종 PCM에 포함되는지 필요한 범위에서 식별 가능하고 비보호인 시험 신호 및 객관적 PCM 증거로 확인한다(예: Chrome에서 재생되는 통제 신호와 requester의 구별 가능한 신호). 시험 신호는 진단용으로만 사용, 일반 YouTube 음원의 원본 bit-perfect나 가청 소리를 근거로 소유권을 단정하지 않는다. 자료 부족 시 최종 믹서 경계 미확인으로 기록. 실제 YouTube 경로와 대체 통제 Chrome 경로는 구분한다.
- 성공 조건: 실제 단일 최종 믹서 경계의 68f P1/P2와 주기, 활성 구간 P01 100%, 비정상 공급 실패0, Chrome 합류/종료 및 requester 해제 결과 기록. P02~06, 전환/팝틱 등 기존 계측 재사용. 설계된 요청 해제 후 기본 480f 복귀는 실험 조건 변화이며 68f 유지 성공으로 합산하지 않는다. 별도 임의 수치 관문/전수 반복 없음.
- 두 ACX 경로가 다시 유지되거나 최종 PCM이 한 경계에 존재하지 않으면 실측 제약과 Windows 지원 구조를 보고한다. 임의 source1/source2 선택, running count 보호 삭제, 자체 믹싱, 패킷 분할, 상시 dummy/requester 제품 채택 금지. 제품의 앱별 소스 관리 금지. 독점·보호·단일 소비자 및 P01 성공 알고리즘 보존. 상시 requester 제품 적용은 이번 승인 아님.
- 7-Zip native -t7z 및 로컬 PCM 원자료 보호 유지. 실제 자료/실패 이력, 결과 한영 보고서와 고정 링크 제출.

## 검증 한계
직접 검토는 등록된 핵심 텍스트/파생 CSV에 한정. SourceLifecycle 원시 ETL, 전체 7z 및 PCM 독립 재디코딩/해시는 수행하지 않았다. 보고된 압축 검사와 복구 증거는 구현자 보고에 귀속. 제품 변경 또는 현장 시험 실행 없음. 진단 후보 독점 회귀 미수행 이력 보존; 기존 성공 경로를 변경할 경우 필요한 회귀 검증 수행.