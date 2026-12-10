# 동결 성공 기술 인덱스 (2026-12-11)
소스 브랜치 유지, 원제품 복구 기준 f766e19df9a11219de8543c4594bd9d0513e76e5. 원제품 SYS 3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E.
| 후보 | 드라이버 SHA | 기록 | 보존 이유 |
|---|---|---|---|
| R1 | 41f846ec8770d63bb033d272453bf32135c2b81b | [결과](R1_DESCENT_RESULT_KO.md) | 72/68 |
| R2 | aa05ff5a9a7ef228bbd61ad2058dec2903354301 | [결과](R2_DESCENT_RESULT_KO.md) | 56~72 PCM |
| R3 | 7c3dbf2a37c40a2dcf0bdb79921767a6ad54f379 | [결과](R3_DESCENT_RESULT_KO.md) | 72 60s drift .0618ms |
| R3.1 | 057b907c4f9f431017ba1eee927199083c9dd5f2 | [결과](R31_DESCENT_RESULT_KO.md) | 56~64 PCM/terminal |
| R4 | 92530230541c729a2b836e88b392f93f8de43cc5 | [결과](R4_DESCENT_RESULT_KO.md) | 49/52 PCM |
| R5 | 9aeb1137adb39a4ef359967b0476783a2ff64ee5 | [결과](R5_CLOCK_RESULT_KO.md) | 기상 보상 기술, 단독 FAIL |
| R5.1 | 9aeb1137adb39a4ef359967b0476783a2ff64ee5 | [결과](R51_CLOCK_RESULT_KO.md) | 52 jitter P99 .4494667ms, 49/52 8/8 |
| R5.2 | 7b933bdb447f37055ef82d9d49b01ed0c0976ecb | [결과](R52_CLOCK_RESULT_KO.md) | 52 drift −.3846ms, phase4.9397ms, 49/52 8/8 |
R5.1/R5.2 tester c7957b34036a04395123fe29b1f2ed7ff64913f0. 각 보고서의 원자료 신원 유지. [누적 비교](evidence/FRAME_AXIS_60S.csv). 원자료 ZIP/바이너리 자체는 현장 보존 및 해시 등록, 공개 GitHub 업로드 아님. 제품 승인 아님. 이후 별도 실험 브랜치로만 진행.

## Sub-ms 연구 보존 (제품 승인 아님)
| 후보 | SHA | 기록 | 판정 |
|---|---|---|---|
| SUB01 | cd823a6ab37c3ca60fba4e5f122e4b097e2a93ac | [결과](SUB01_NEGOTIATION_RESULT_KO.md) | 36 exact 협상 |
| SUB02 | 동일 SUB01 driver | [결과](SUB02_NEGOTIATION_RESULT_KO.md) | 48/44/40/36 협상 재현 |
| SUB03 | 동일 SUB01 driver | [결과](SUB04_R52_REUSE_KO.md) | 48 PCM PASS, 44 중도 FAIL |
| SUB04 | 0455e173f7c88cb4b8063bb0a06977bf24ef57e1 | [결과](SUB04_PCM_RESULT_KO.md) | 48 PASS, 44 PCM PASS/진단 HOLD |
[2026-12-11 후임자 인수인계](HANDOVER_20261211_KO.md). 오늘 구현 종료.
