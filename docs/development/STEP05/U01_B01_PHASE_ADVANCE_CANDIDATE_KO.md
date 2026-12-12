# STEP05·06·07 — B01 E02 기반 A52 위상 선행 보정 실험 후보
[English](U01_B01_PHASE_ADVANCE_CANDIDATE.md)

2026-12-12 KST. [독립 실험 지시](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW_KO.md). 출발점 fb2bb4f2e0ea51d685c3187a4f7b645b0694fe92 (E02). 기준 및 D01 실패 브랜치 동결, 신규 연구 브랜치 codex/step05-07-phase-b01. D01 worker/EX_TIMER/APC 코드 전혀 재사용하지 않음.

## 구현
정상 WDF timer DPC/ACX 실행 문맥, 실제 notify 후 750us callback floor, 기존 EWMA 1/8/cap4000HNS, T/8 debt repayment, 누적 bytes→HNS 산식 유지. 변경은 StreamEngine.cpp/h의 A52 실험용 예약 보정 및 두 내부 상태뿐.
- 검증된 MDL/협상 geometry, PCM16 stereo 48k, 52 frames, 2 packets 및 live E02 cache 일치 조건만 선택. 다른 모든 모드/포맷 기존 lead.
- Run/Allocate/Free에서 이전 nominal 상태 초기화. 다음 예약 전 원래 누적 절대 nominal deadline을 저장할 후보로 사용(부채가 진입/종료 모두 0인 경우만 유효). B54 extension과 arm due는 nominal로 사용하지 않는다.
- 직전 실제 completion QPC(m_CurrentPacketStart, P1 이후, ACX notify 이전)를 기존 QPC→HNS로 변환한다. P1 직접 시각이 아니며, 이전 trace screen의 역산값을 제품에 사용하지 않는다. 직전 nominal보다 이른 경우에만 추가량=min(early/2, period/8, 4000−EWMA lead). 직전/현재 예약 debt=0, completion이 현재 RUN 내부이고 실제 notify 반환 이전인 경우만 적용. 첫 RUN에는 보정 없음.
- 기존 R5.2 상대 예약 계산을 유지하고, 추가량을 전부 적용해도 양의 상대시간 및 실제 notify 반환+7500HNS floor를 만족할 때만 적용. 나머지는 기존 예약 그대로(기존 선행 예약 자체를 floor로 clamp하지 않음). 추가량은 EWMA 상태나 명목/부채에 직접 더하지 않는다. 기존 callback은 실제 적용된 due를 관측하며 feedback/재예약 효과는 실측 대상.
- PCM 등록/검증/공급, ABI, 1ms, 기존 측정·소비자, 우선순위, timer API, 동기화 및 수명주기 함수 계약 보존. 새 대기/스레드/락/계측 없음.

## 시험
기존 A52 48k16 stereo exclusive/event 180초 단 1회, 기존 시험기/복구 패키지/인증서 및 현장 흐름 재사용. 전체 2차 반복 아님. PCM100%, 공급중단/2T 초과0, jitter P99/max .486/.953ms, abs ppm9.25, phase p-p4.02ms, T01 2.04/2.66/3.48, T12 .036/.451/.758, T02 2.09/2.78/3.51ms 및 자원 기록 유지. 기준/이전 screen은 비교 참고이고 성능 예측 또는 합격 증거 아님. B31/non-Ultra 및 전달 개선 미해결, 2차 FAIL, 3차/STEP08 금지. Windows 빌드/서명/설치/실측 전.

## 자체검수 및 증분 빌드
제품 고정 SHA 6453b2a1876d1ed5f639b869f18f1edad36ec951. E02 출발점 대비 제품 44개 중 StreamEngine.cpp/h만 변경; 42개 blob 동일. 기존 timer callback 및 StreamPassCallback 구간, 기존 B53–56 부채·회수·간격 보호 수식, SetRenderPacket/ProcessPacket 구간, 누적 absolute byte deadline 구간 4개 byte-identical 확인. 160개 매핑 중 A52 1개만 대상. 실제 코드의 분기 산술에 대응하는 추상 모델에서 eligibility, 전후 debt, 이전 nominal, completion, lead, remaining, floor 조합 72,576건: 추가 선행 118건, 기존 예약 유지 72,458건. 추가량<=1354HNS, 전체 lead<=4000HNS, wait>=1, 추가 선행 시 실제 floor 준수, debt/invalid/late/다른 geometry에서는 추가 선행 없음. 이는 추상 산술 검사이며 실제 C++ 실행/Windows 실측·동시성·성능 입증 아님. 
기존 [증분 빌드 실행기](Build_R2_MappedArmCandidate.ps1) 재사용, 후보 SHA/두 blob 및 별도 캐시·출력 명칭만 변경. 기존 frozen R2 cache 및 D01 실패 cache 불변. 기존 4항목 unsigned ZIP 계약 유지. 실제 빌드 후 기존 서명 및 A52 180초 단일 시험 흐름으로 진행. 현재 Windows 빌드 및 실측 미수행.
