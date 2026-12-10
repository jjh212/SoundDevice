# STEP01 — 실제 산출물 및 공유 상태
[English](EVIDENCE.md) | 한국어

| 자료 | 실제 보존·공유 |
|---|---|
| 제품 기반 파일 36개 | [Git 소스](../../../product/e02/) |
| 실제 E02 패치 | [원본 구간](../../../product/e02/provenance/E02_Acquisition_1ms.patch) 및 [Blob 대장](../../../product/e02/provenance/source_blobs.csv) |
| R20 원본 5개 | [실제 파일](../../../experiments/E01_E02/20261210/R20_originals/) — Results, Clock, DriverIdentity, FileHashes, SdLabTest.cpp; 제출 Blob 동일 |
| R20 원본 23개 | [해시 대장](../../../experiments/E01_E02/20261210/R20_originals/FileHashes.csv)과 23/23 일치. ETL 4개, timing CSV 8개 등 나머지 실파일 GitHub 등록 미완료 |
| SYS/INF/CAT, 전체 패치, 빌드 로그 | 제출 ZIP 원본, [수령 해시](received_artifacts.csv); 실제 패키지 GitHub 등록 미완료 |
| timing CSV 8개 ZIP | R20_original_timing_CSVs.zip, 1,486,094 bytes, SHA256 654970da9a591432847ed03b447c2f5bc64e582673b29aeb0e34190836b4351b; 대화 제공본, 안정적 GitHub 링크 없음 |

원본 ZIP은 설계자 보존 및 대화 첨부. 해시·크기 [수령 대장](received_artifacts.csv). 개인 경로 포함 원본은 공개 적합성 검토 전 게시하지 않는다. 대형 파일 업로드 도구 제한은 잔여 결함으로 기록. 원본 재생성 금지. 기존 성공/실패 증거는 [기존 대장](../../../experiments/E01_E02/20261210/EVIDENCE_INDEX_KO.md) 유지.

## 독립 재검증 02 이후 산출물 보존 조치 (2026-12-10)
[재검증 02](REVIEW_02_KO.md), [단계 진행 승인](PROGRESSION_KO.md) 기준. 개발 기반 PASS 및 STEP02 착수 승인을 보존한다. 산출물 보존은 별도 OPEN.

- 제출 원본 ZIP 22,821,392 bytes, SHA256 df0b07ff634ebb06710dee808473b0190c0d0b67dfb073f1f5522ebead83ac6c, CRC PASS. R20 원자료 23/23 길이·SHA256 일치, 기존 SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C 일치. 구현자 확인이며 독립 재해시를 대행하지 않는다.
- 실제 원본 [build.cmd](../../../experiments/E01_E02/20261210/R20_originals/build.cmd), [Build.log](../../../experiments/E01_E02/20261210/R20_originals/Build.log), [PowerCondition.txt](../../../experiments/E01_E02/20261210/R20_originals/PowerCondition.txt) 추가 등록. 원본 바이트와 Git Blob SHA 일치. 기존 5개 포함 Git 실파일 8개(23개 대장 대상 7/23 및 대장 자체).
- 기존 timing ZIP 1,486,094 bytes, SHA256 654970da9a591432847ed03b447c2f5bc64e582673b29aeb0e34190836b4351b. CRC PASS, 내부 8/8 원본과 바이트 일치, 120,002개 데이터 행 숫자 필드 확인. 공개 적합한 기존 ZIP을 그대로 제공하나 GitHub 업로드 미완료. 업로드 시 대장 대상 15/23 공개 접근 가능.
- 실제 SYS, ETL 4개, Console.txt, SdLabTest.obj, E02_build.log에 개인 로컬 경로 존재. Endpoints.txt에 장치별 식별자 존재. 원본 수정·공개 금지. SYS/INF/CAT 및 전체 원자료는 원본 ZIP 그대로 설계자 및 대화 첨부 보존. 안정적 제한 접근 저장 및 검증자 원본 접근 미완료.
- 현재 GitHub 커넥터는 파일/릴리스 대용량 업로드 미지원. 공개 timing ZIP은 설계자 UI 업로드, 전체 원본은 제한 접근 저장 및 검증자에게 기존 ZIP 직접 전달 필요. 원자료 재생성·신규 실험·빌드·설치·제품 소스 변경 0건.
