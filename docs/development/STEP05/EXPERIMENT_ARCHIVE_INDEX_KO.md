# STEP04~07 실험·산출물 통합 인덱스 (2026-12-11)
[English](EXPERIMENT_ARCHIVE_INDEX.md)

현 대화에서 확보한 개별 원본 ZIP 13개, 내부 manifest 635/635 파일 크기 및 SHA-256 전수 검증. [전체 ZIP 및 manifest 신원·소스·결과](evidence/20261210_ArchiveIndex.csv). 이전 STEP04 묶음 ZIP은 중복 자료이므로 별도 실행으로 중복 집계하지 않음. 이전 E01/E02/E03 기록은 기존 experiments/ 디렉터리를 보존하며 본 인덱스는 STEP04~07 범위다. 성공·실패·설치 전 중단 모두 기록. 원본은 현장 Downloads/SoundDeviceLab에 해당 파일명으로 유지; 공개 저장소에는 호스트 개인정보 포함 가능성이 있는 원본 ZIP/ETL/로그/시험서명 바이너리 실물 업로드하지 않음. 전체 manifest 및 결과/경계 CSV 원본 발췌의 별도 전달용 인덱스 ZIP SoundDevice_STEP04_07_20261210_Evidence_Index.zip, SHA256 A1F0471EE2F43EDF5B2C6681BE4906EEF9F153020334F0F1DB2687DD362563CB, 51619 bytes; 이 파일은 사용자 전달본이며 GitHub binary 등록 미완. 원본 대체 아님. 공개 가능한 전체 원자료/대형 산출물의 안전한 저장 위치 추가 확보는 OPEN. 개인정보 및 서명 비밀정보를 공개하지 않는다.

## 결과·절차
- [STEP04 최종 결과 및 검증 요청](../STEP04/FINAL_REVIEW_REQUEST_KO.md) — 성공·실패·기존 설치 보존.
- [통합 05~07 조건](INTEGRATED_05_07_KO.md), [A 실패](A_FAILURE_20261210_KO.md), [연속 완료 분석](BURST_COMPLETION_ANALYSIS_KO.md).
- [진단 계획](BURST_DIAGNOSTIC_KO.md), [빌드 검사 정정](BURST_RESUME_KO.md), [60초 성공](BURST_RESULT_KO.md).
- [180초×3 설계](EXTENDED_180S_X3_KO.md), [무부하 결과](EXTENDED_180S_X3_RESULT_KO.md), [동적 실사용 실패](YOUTUBE_180S_X3_RESULT_KO.md).
- [수정 후보 R1](https://github.com/jjh212/SoundDevice/blob/8c3fa0a2c42a5cf39a1148670e74a40ae3c61664/docs/development/STEP05/CLOCK_RECOVERY_R1_KO.md): 별도 브랜치 codex/e02-step07-render-clock-recovery. 정상 취득/전달 제품 및 성공 진단 소스 동결. 후보의 실제 Windows 빌드/실행/검증 없음. 원래 제품 및 진단 패키지 해시 아래 유지.

## 핵심 패키지 신원
| artifact | STEP04 success SHA256 | diagnostic SHA256 |
|---|---|---|
| SYS | 3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E | F615680C1E3A11D7F37EF44840EE4B2C6F296CD8C865EE8081D7C59869B28936 |
| INF | 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0 | E075F24033783A75AB1A76E05D994D4D76634071CA6F3D3E8E8481B6E9DAFE70 |
| CAT | 9441B52FB2036F9918FEF9E7A5EF211E3B5B17ACBFFE15CC3DA953DBE8C95325 | 22D3DB26F12CE3E1F0D2248A85B9D3A68683051C5B884B1AAECC39EC2982786A |
180초 비교기 SHA256 7D34AF2BC2E7AAF99307AD5648944DB92A85CFFFAEFEAE6977F0B0A1F813D9CA. 60초 비교기 B4827531696DFDFB87CC1A2110B39CEE11077991B768EDF92A9A3154ACA3C008. 공개 기록은 시험 결과·소스·스크립트·수치 CSV와 산출물 신원 추적을 제공하며 비공개 원본의 바이너리 보관을 대신하지 않는다.
