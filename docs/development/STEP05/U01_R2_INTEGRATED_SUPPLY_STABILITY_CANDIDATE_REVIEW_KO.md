# STEP05·06·07 — 공급 안정성 통합 수정 후보 독립 성능 영향 검토
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_CANDIDATE_REVIEW.md)

## 판정
C01/C02의 정적 수정 근거 적합, 기존 성공 기술 보존 확인. **통합 결함 해소 및 기존 성능 보존의 실측 판정 HOLD.** C01/C02는 통합 수정 후보로 유지하며 추정 추가 변경 금지. G04(B31) 직접 해결 미구현이므로 전체 해소 또는 무조건 3단계 재시험 승인 아님. [제출](https://github.com/jjh212/SoundDevice/blob/f4aeed9a055d5c8e96be52bdca382d199235f5ce/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_CANDIDATE_KO.md).

## 실제 독립 소스 대조
동결 driver1cc792f2c234e2e0985143571127f1b17b3d6677→후보f4aeed9a055d5c8e96be52bdca382d199235f5ce 직접 비교: 1 commit ahead, 제품 tree 양쪽44개, nontruncated, 43/44 동일. StreamEngine.cpp만 +26/-5, blob72687caad42fb6980bbd19eb1e9237b4088641b8→6472e7b95dbf3bf0d62eade8242005594b3086bc. 전체 소스 LCS 1577→1598 lines(끝 빈 줄 포함), 1572 동일. 실제 변경 두 곳. 개발 브랜치와 연구 후보의 공통 조상이 다르므로 개발 HEAD 대비 diff를 수정 범위로 오인 금지. PcmDelivery/헤더/RenderCircuit/ABI/동결 driver tree의 tester 소스 등 동일. 실제 시험기 EXE는 별도 f9db0a61 source 및 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 재사용 요구; 후보 tree tester 동일과 실제 EXE 독립 재해시를 구별한다.

## 성능 영향
C01 후보 L582–605: 기존 early-wake 관측/trace 및 arm QPC 동일. arm>=floor인 경우만 1HNS 추가 WdfTimerStart/return 제거, 즉시 기존 ProcessPacket. arm<floor이면 기존 재예약. 750us floor, 400us wake cap, EWMA1/8, T/8 debt, notify 순서 및 slot admission 보존. R5.2 guard 사용 경로 전반(48k16 A52 및 일반화 B05 등) 영향을 받는다. 불필요한 dispatch 제거로 T01/T02 tail, 공급 gap/지터 및 CPU 감소 가능. 기존 추가 timer dispatch가 우연히 제공한 제출 여유도 감소하므로 late/B31 악화 가능. 예시 보고 .1us B58→P1 517.3us는 arm 미기록이라 517.3us 전부 제거 또는 해당 gap 해결로 해석 금지. B58은 early observation count이고 실제 rearm count와 동일하지 않으므로 기존 측정 의미 보존, B58 개수만으로 절감 효과 판정 금지.
C02 후보 L804–821: 기존 m_DeferRenderCatchup && !lowFrameCandidate && bytesPerSecond192000 && packet288/1920/19200 && valid notify && delay<0 에서만 target=currentTime+(-delay), arm QPC 재조회, relative=max(1,target-arm). 기존 target 선택/overdue B53/debt/spacing 보호 유지. 기존 48k16 A72/A480/A4800에서 계산 경과 중복 제거(다른 포맷 일반화 아님). 실제 타이머 목표를 앞당길 수 있어 T01/T02/클럭 개선 가능, wake 지연/short interval 및 제출 여유 감소로 지터·late·B31 악화 가능. 새 QPC 비용은 해당 예약당1회, 실제 비용 미측정. C02에 새 callback floor는 없으며 선택 deadline과 WDF 실제 wake 구별. 새 DSP/copy/lock/ABI/포맷/frames 변경 없음. P1→P2 로직 동일하지만 P1 발생 시각과 시스템 스케줄링 변화로 T12 분포 또한 달라질 수 있다. 실제 지연 개선량/CPU/메모리/클럭은 실측 전 단정 금지.
정확성 보호·오류 처리/종료 코드는 불변, 정상 100% 무손실 공급은 미검증. 타이밍 변경은 payload 변형을 의도하지 않으나 중단/누락 위험과 별개다. 기존 WDK 빌드/현장 실행 없음.

## 통합 범위 및 다음 조치
G01/G02 C01, G03 C02, G05 C01/C02 간접 대응이며 실제 관측 gap/B53/지터 원인 직접 입증 아님. G04 C-S3-01 기각 및 C-S3-02 미적용; 공급 중단 원인 미확정. 별도 계측기나 추정 슬롯 수정/무한 유예 금지. 전체 목표(정확성100%, 중단/late/>2T0, 기존 R2/R6.2 수치, 정상 종료/복구) 유지.
검증자는 두 수정의 정적 적합성 인정, 현 후보를 통합 실측 후보로 유지한다. 구현자는 한 번에 기존 시험기 재사용·동결 소스맵·증분 빌드/서명/실행기 신원과 1→2→3차 최소 검증 계획을 제출; G04는 기존 자료로 추가 원인 확정이 불가능한 한계를 명시하고, 재발 시 기존 WPR로 분리 가능한 실제 이벤트/구분 기준만 제시. 전체 성능 기준시험에 WPR를 기본 동시 실행하여 비교조건을 바꾸지 않는다. WPR의 수집 overhead 및 ACX callback 진입/lock/generation 관측 가능성 미확인; 필요시 한정 진단을 별도 판단, 진단 성능을 기준성능으로 대체 금지. 후보의 1차 검증부터 기존 동일 조건 및 기준, 변경 영향 A52/B05/A72/A480/A4800, 다른 포맷 회귀 및 정상 종료 확인; 기존 유효 동등 증거 재사용. 불필요한 결함별 반복 빌드 금지. 실제 빌드/실측 승인 전 유효한 서명 및 기존60분 안전여유 확인(기존 보고 만료 2026-12-12 03:20:06 KST; 현재 사용가능한 서명 미확인). 별도 보안 우회 금지. 새 현장 실행은 본 검토로 승인하지 않는다. G04 미해결 및 전체 HOLD를 유지하며 다음 실행 준비를 한 번에 제출하도록 한다. 검증자 문서만 등록.
