# SUB06 — 기존 SUB05 원자료 추가 분석
[English](SUB06_OFFLINE_ANALYSIS.md)

2026-12-11 KST. 신규 현장 시험 없음. 원본 STEP07_SUB05_PCM_20261211-124301_a9d1d6b8.zip, SHA256 828F7ED8C6C75821B79A1EDB617521FCFC49DD4976F4896BE1C1B51683EF580C. 각 F44/F40/F36의 Submissions.csv와 P2_observations.csv를 first_signal_frame=first_frame으로 결합하고 signal_frames>0만 사용. 2-slot ring의 재충전 관측 대리지표 = P0(n+2) 제출 QPC − P1(n) 취득 QPC, 10MHz 기준 ms. 실제 NotifyPacketComplete 반환 및 다음 slot 등록 경계와 동일하지 않으며 변경된 floor의 안전성 증명 아님.

|frames|samples|P50 ms|P99 ms|max ms|>0.65ms|
|---:|---:|---:|---:|---:|---:|
|44|10908|.0082|.062593|.4887|0|
|40|11998|.0081|.10872|.6947|1|
|36|13332|.0166|.4313|.5570|0|

Boundary.csv B58 잔여 HNS = flags + eos_bytes*2^32. 44: 4321 rows, median .2452ms, max .2696ms, <=.1ms 17 rows. 40: 4757 rows, median .2453ms. 36: 5182 rows, median .2445ms. 단순 0.1ms floor 단축이 재예약을 모두 제거하거나 실시간 clock을 복구한다고 주장할 수 없음. 44 단일 후보 유지; 추가 파라미터 변경 없음. 실제 build/runtime 미확인, 실행 스크립트 등록 제한 유지. 기존 제품 및 SUB05 소스 변경 없음.
