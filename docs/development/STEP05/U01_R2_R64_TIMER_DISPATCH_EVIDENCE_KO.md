# STEP05·06·07 — 기존 R6.4 시간축 직접 분석: 타이머 해상도 전환과 공급 지연의 연관성
[English](U01_R2_R64_TIMER_DISPATCH_EVIDENCE.md)

2026-12-12 KST. [계속 구현 지시](U01_R2_SUPPLY_OBJECTIVE_EXPERIMENT_PLAN_REVIEW_KO.md), [기준본 불연속 역산](U01_R2_BASELINE_DEADLINE_BOUNDARY_ANALYSIS_KO.md). 기존 R6.4 ETL 오프라인 추출 분석이다. 신규 실험/빌드/설치 없음. 원인 연구 기록이며 고도화 완료 또는 추가 승인 요청 아님.

## 원자료 직접 검증
제출 ZIP R64_Offline_Windows_20261212-040641_e98fe627.zip 1918732 bytes, SHA256 19599622A9EAB17833213A8B5E5BF912F1910B0580F749BAC943693CE495BB75. ZIP CRC 전체 정상, ExportHashes.csv 15/15 실제 length/SHA256 일치, manifest 자체 외 추가0. 원래 R64 manifest SHA256 28E239A13472F13EA420FA60487CE0C9AD608F8896283F884E77D5FB9475860F와 P2_observations/Boundary/Submissions/Clock/QpcBrackets 5/5 직접 일치. TraceStats 실제 파일 993 bytes, SHA256 기존 기록 일치, ETL lost buffers/events0 기록. 원본 ETL 및 PCM ZIP 전체는 이번 직접 재해시 대상 아님(ExportIdentity의 원본 신원 사용). 추출 실행기 e60bd330 및 manifest 생성 결함 수정97518102. 실제 추출 구간 6개(최대 gap 4, nominal 2). [산출물 인덱스](evidence/U01_R2_R64_OfflineArtifactIndex.csv), [파생 수치](evidence/U01_R2_R64_DispatchWindows.csv). 시스템 원자료에 개인 프로세스/경로/주소 포함되어 공개 Git에 raw 업로드하지 않음; 제출 ZIP 원본 유지.

## 실제 관측
기존 R6.4 10초 R5.2 52frames(1cc792f2 180초 기준본과는 별개), 전체 clock의 max gap2.0468ms, >2T0, rate47985.8430624Hz, jitter P99 .5116667ms. 최악 4개 gap도 2T 초과 아님. 실제 1·2·3차 실패의 직접 ETL은 아님.
기존 R6.4 empirical origin 5381046945.8us, QPC/10-origin으로 대조. 기존 feasible shift 범위7053.4~7061.2us로 근사 정렬 오차 존재. ReadyThread TID8424/18084는 기존 역할 추론(수신/producer), 양 ReadyThread event의 스택에 동일 AudioCodec/Wdf01000 callback chain 및 I/O/Acx 경계 확인. 정확한 symbol 및 callback entry timestamp 미확보. Ready 발행 CPU는 target thread CPU와 구별. DPC/ISR 집계는 해당 CPU에서 P1 간격 내 event timestamp를 가진 기록의 duration 합, overlap 보정 또는 전체 IRQL 점유 아님. CSwitch idle context는 그동안 DPC 실행이 없었다는 뜻이 아님.

|seq|P1 gap us|Ready 발행 CPU|P1→receiver Ready us|receiver Ready→run us|해당 CPU DPC/ISR 기록 합/최대 us|kernel resolution 요청 HNS (직전 P1 기준)|
|---|---:|---:|---:|---:|---:|---|
|1617|2046.8|2|3.8|9|7/7|15000 @+471.6us|
|194|2014.3|2|4.5|7|47/14|15000 @+497.8us|
|1462|2008.0|2|4.0|7|5/5|15000 @+443.0us|
|5577|1961.4|1|17.4|56|122/48|10000 @+415.8us|
|4277|1083.3|18|3.1|37|4/4|10000 @+67.4us; 5013 @+578.4us|
|8978|1083.4|10|2.4|5|0/0|5013 @+45.8us; 5000 @+46.8us|

네 high-gap의 문제 packet P0 pre-release는 직전 P1보다 각각979.0/961.2/976.4/986.7us 선행. P0 실제 callback/slot 등록 시각 아님. 네 건 모두 P1→receiver Ready 약2~18us 및 Ready→switch-in 7~56us, producer Ready→switch-in 5~42us. 이미 P1에서 gap 발생. P2 scheduler 지연을 P1 지터 원인으로 채택하지 않음. 세 high-gap(1617/194/1462)은 interval 내 기존 보정 branch 없음, 문제 P1 직후 B54 각각15.4/14.5/12.1us. 5577은 이전 P1 직후 B54, 다음 P1 이후 B56. 정상 두 비교는 interval 내부 B58. 타이머 guard/recovery 제거 근거 없음. 동일 CPU에서 장시간 DPC/ISR가 전체 ~0.88~0.96ms 명목 초과분을 직접 점유했다는 증거 없음. 다른 CPU/미관측 kernel path/ISR nesting 등 배제 못함.

## 유력 시간축 단서 및 기술 선택 제한
SystemTimeResolutionKernelChangeInternal의 RequestedResolution(HNS, tag 0x534f5248)은 실제 clock tick 또는 특정 WDF timer의 요청으로 확인된 값이 아니다. 직전 P1 부근 0.5013ms 요청 이후 상위 세 gap에서 같은 Ready 발행 CPU의 1.5039→1.5000ms 요청(거의 동시), 그 뒤 문제 P1까지 동일 CPU의 fine 요청 미관측. 5577은 1.0026→1.0000ms 요청 후 fine 미관측. 정상 4277에서는 0.5013ms 재요청과 B58, 8978에서는 0.5ms 요청과 B58. 표본 선정된 6개에 한정한 시간상관으로, 실제 timer due/expiration→DPC entry의 직접 측정이나 인과 증명이 아니다. Trace에는 타이머별 식별자/예약·만료 쌍이 해석되어 있지 않고 unknown classic events 및 미해석 stack 존재. C-state/전력 정책 또는 WDF serialization/lock 병목 확정 금지.
공식 기술 문서 https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers 및 https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exsettimerresolution : high-resolution timer도 시스템 clock 지원 해상도에 의해 제한되며 OS가 해상도를 동적으로 조정; ExSetTimerResolution은 시스템 clock interrupt 빈도를 바꾸고 power request에서 호출하면 deadlock 위험이 있다. 현재 StreamEngine은 이미 WDF high-resolution one-shot을 사용한다. 단순 high-resolution flag 추가, WDM EX_TIMER 교체만으로 개선 보장 없음.
직접 기술 후보는 실제 타이머 해상도 전환/dispatch 변동을 감소시키는 active-stream timing 경로로 좁힘. 해상도 전역 lease/인위적 tick 발생, CPU 고정, 전원 변경은 범위 및 부작용이 있으므로 자동 적용하지 않는다. 입증되지 않은 guard/lead/debt 수정 또는 gLock 제거도 미적용. 기존 진단에서 timer set/expire의 직접 구분이 가능한지 먼저 확인; 기존 권한 밖 시스템 설정 변경은 금지. 기존 1cc792f2 제품 트리 b2ee48e8 유지. 고부하 B31의 실제 미등록 원인은 이 R64 자료로 해결되지 않음. 네 목적함수 중 A/B/C의 타이머 시간축 단서 진전, D 미확정. 신규 소스/성능 개선 미완, 기존 복구 HOLD, 3차 금지. 새 시험 요청 없음.
