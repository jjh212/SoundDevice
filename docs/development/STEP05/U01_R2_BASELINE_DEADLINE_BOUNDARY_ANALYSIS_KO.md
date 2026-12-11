# STEP05·06·07 — 기준본 P1 불연속의 명목 기한 역산 증거
[English](U01_R2_BASELINE_DEADLINE_BOUNDARY_ANALYSIS.md) | 한국어

2026-12-12 KST. [검증 및 계속 구현](U01_R2_SUPPLY_OBJECTIVE_EXPERIMENT_PLAN_REVIEW_KO.md). 구현 중 증거 보존이며 새로운 승인 요청/실험/성과 선언 아님. 제품 작업 브랜치 b2ee48e8961e70b76d09c2f97a2229941b98542e(1cc792f2 동일 44/44) 유지.

## 실제 취득 증거
Library 루트 U01_R2_Long_Verifier_Trace.zip 57,818,631 bytes, 실제 SHA256 11035EDBC9D31FED2C2C506E20D1803DD8E0E0B9040E07BB818A5952CA9337CF, 기존 [독립 확인](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW_KO.md) 일치. 직접 읽은 180s/A_52, B05, A_72의 P2_observations/Boundary/Submissions CSV. QPC 10MHz, 정상 signal full packet만 필터 (flags=0, frame_count=frames, first_frame+frames<=rate*seconds), 인접 간격 및 branch.current==acx_packet 결합. P99 선형보간, 기존 판정 정의를 바꾸지 않음. [불연속 역산 CSV](evidence/U01_R2_Baseline_DeadlineBounds.csv), [B58 분리 CSV](evidence/U01_R2_Baseline_B58Groups.csv). 3차 원본은 현재 raw 접근 권한 거부, 2차 원본도 현재 작업에서 직접 열지 않음. 기존 검증 및 고정 파생표로 구분.

## 새 분석 결과
A52 166152 full-signal intervals, B58 39175개 중 >2T0, 나머지126977개 중2. B05 2755개, B58 607개 중0, 나머지2148개 중1. B58 그룹 P99 jitter A52 .404619ms/B05 .407039ms, 미관측 그룹 .496415/.487209ms. 그룹 선택과 시간상관이 있어 인과 추정 금지. 세 >2T gap 및 그 직전 인접 P1 interval 안에 B53~58 기록0(실제 Boundary CSV 전체 이벤트0); 문제 P1 직후 B54 각각43.5/7.5/10.1us 후 발생. B54는 원인이 아니라 이미 늦은 P1 이후 다음 예약에 대한 보호 extension. B58 제거, guard/lead/repayment 변경 근거 아님.

### 명목 기한 역산
[기준 코드](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L606-L800): ProcessPacket P1→notify 반환→floor 및 B54. B54의 extension= safeDeadline−nextPacketTime; 해당 세 사건은 B54가 P1 뒤 43.5/7.5/10.1us 이내라 750us floor보다 빠르게 기록됨. 정상 render callback 순서 및 QPC/HNS 동일 시간축 전제에서 safeDeadline=lastNotify+750us (now+1보다 미래). lastNotify는 해당 P1과 B54 사이. 두 인접 간격에서 B53/54/55/56/58 미기록으로 전수 기록 대상 보정 이벤트 없음; debt 변화 없음 및 정상 nominal deadline 선택. 누적 정수 HNS T increment는 floor/ceil(frame*10^7/rate). 따라서 해당 P1 − 명목 deadline의 보수적 구간은 [floor(T)−7500+extension−(B54qpc−P1qpc), ceil(T)−7500+extension] HNS. 직전 P1은 gap과 한 주기를 이용해 역산, 정수 반올림 포함. 예약 실제 arm 및 callback entry 시각을 직접 관측한 것은 아니다.
|case|P1 interval ms|직전 P1 명목기한 대비 ms|문제 P1 명목기한 대비 ms|
|---|---:|---:|---:|
|A52/22360|2.1762|-.2578~-.2141|+.8351~+.8787|
|A52/33736|2.2863|-.2027~-.1950|+1.0003~+1.0079|
|B05/897|2.2211|-.2853~-.2750|+.8474~+.8576|

선행 P1과 실제 지연 P1의 급격한 변동이 결합되어 >2T 발생. P0 pre-release는 각각 직전 P1보다 .9295/.9822/.9560ms 선행; B02 전수 기록 없음. 실제 dispatch 지연, ACX/WDF 직렬화, gLock 및 P1 진입 비용을 구분할 근거는 부족. 세 사례의 P1 이후 B54 경계까지 시간은 짧으므로 그 이후 보호 연산을 최초 원인으로 볼 수 없다. A72 max gap2.5039ms(2T 미초과), B53 1건 별도. 
## 직접 기술 선정의 다음 최소 근거
기존 R6.4 CPU+Power ETL에서 큰 P1 interval 주변의 전체 이벤트(수집된 DPC/ISR/CSwitch/ReadyThread 등)와 인접 정상 대조 구간을 기존 xperf dumper로 오프라인 추출. [원래 추적](R64_TRACE52_RESULT_KO.md), [기존 시간축](R64_TIMELINE_RESULT_KO.md). R6.4는 같은 R5.2 성공 기술이지만 기준 1cc792f2 180s 및 실패 사건 자체의 ETL이 아님. 유사 high-jitter 구간의 직접 원인 후보 분리에 한정하며 event coverage/clock alignment/관측 한계 확인. 별도 계측기, 새 시험, 드라이버 설치 없이 이미 확보한 ETL 사용. [오프라인 추출](Export_R64_Existing_TimingWindows.ps1)은 기존 xperf 호출 자동화이며 측정기 아님. Windows 실행/출력 미확인, 개인정보 검토 후 선택 공유. 실제 직접 원인이 확인되지 않은 WDF 직렬화 변경/락 제거/guard 변경/고부하 handoff 수정은 보류. 이전 복구 HOLD 유지, 3차 금지. 기존 목표와 성공 기술 그대로.
