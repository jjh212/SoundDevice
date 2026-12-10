# STEP 01 — 독립 재검증 02 (소스 인수 PASS / 종합 HOLD)
[English](REVIEW_02.md) | 한국어

2026-12-10 KST. 검증 대상 `e9f17440b470903353c3358d7d1b35f9d2e2d28f`. [최초 HOLD](REVIEW_KO.md) 및 [구현 결과](RESULT_KO.md), [산출물 대장](EVIDENCE_KO.md) 유지. 제품 소스 수정·빌드·설치·신규 실험 없음.

| 검증 항목 | 직접 확인 및 한계 | 판정 |
|---|---|---|
| 개발 기반 파일 36개 | Microsoft upstream bc620750290b6bd463a8168ade5e54255ab9cac7 Git 트리와 직접 대조, 원본 31/31 Blob 일치. 변경 5개 모두 원본에 등록 E02 패치 직접 적용, 9/9 hunk 문맥 일치, 결과 전체 텍스트 5/5 일치. LICENSE Blob 동일 | 소스 PASS |
| 패치 보존 | E02 추출 패치 Git blob bb18dc26f5c8fbde287ccf99444b8fc67bc56a18, 원본 전체 패치 ZIP 바이트 미접근 | E02 패치 PASS / 전체 원본 HOLD |
| 성공 패키지 신원 | 실제 등록 DriverIdentity.csv 및 수령 대장 SYS 해시 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C 일치. 실제 SYS/INF/CAT 바이트 미접근, 서명/로드 재검증 아님 | 기록 PASS / 바이너리 HOLD |
| 등록 측정 파일 5개 | Git에서 직접 가져온 내용의 SHA-256 및 길이 5/5 일치 (아래). Results/Clock 원본의 4/4 PASS, 합계 4,320,000/4,320,000, 오류 지표 0, 60초 T01 P50/P99/max 3.0421/3.4749/4.0785ms, 지터 P99 0.5522ms, 47999.992480Hz 확인 | 등록 파일 PASS |
| 미등록 원자료 | 23개 해시 대장과 기존 전사 행 일치. 대장 자체는 23개 목록 밖 파일이므로 목록에 속한 Git 등록 파일은 4/23, 나머지 19개 미등록. ZIP 2개의 라이브러리 파일명/크기는 확인했으나 원본 바이트 접근 제한으로 ZIP CRC·23/23·SYS 독립 재해시 불가 | HOLD |
| STEP02 기반 | AudioCodec.sln, 두 프로젝트 및 기반 소스 존재. 소스 기반 인수 적합. 기존 환경 재사용, 신규 빌드 검증은 STEP01 요구 아님; 공유 PCM 성능 및 실제 빌드 미검증 | 소스 적합 PASS |
| 기존 범위 | STEP02 구현 없음, 신규 실험/빌드/설치 0회는 구현자 보고; 실제 Git 차이 확인. Windows 실행 독립 관찰 아님 | 기록 확인 |

## 직접 재해시
| 파일 | bytes | SHA-256 |
|---|---:|---|
| Results.csv | 1640 | c5cdfb0bfb24f8576798f7a5ad5f4a8b072729e6d3ec423b4a8763da77be3a9d |
| Clock.csv | 610 | 8fe66c446bd979453ee9d9819a269681aadd25cfd91604ce899b65ef9139c522 |
| DriverIdentity.csv | 228 | 34e57130f1ca198a884c2a97eea71fce489726a4ad1e512e7096f478499fed13 |
| FileHashes.csv | 2236 | 800aaeb13a72a95382199367fc144a0b8922c369392af2a794779e81b7d522b0 |
| SdLabTest.cpp | 21566 | b49c61660975dc9ea29a5fdf9667980fa038d6b58a570ab929ea3607a152e30c |

[실제 등록 파일](../../../experiments/E01_E02/20261210/R20_originals/) · [패치](../../../product/e02/provenance/E02_Acquisition_1ms.patch). SHA-256 계산은 abc 알려진 테스트 벡터 일치 확인 후 수행. ETL PCM 전체 시퀀스 재분석은 하지 않았다.

## 검증자 코멘트 및 판정
소스 36/36 인수 검증 PASS. D-STEP01-01의 소스 부분 해소, 바이너리 독립 확인/공유 잔여. D-STEP01-02 부분 해소, D-STEP01-05 OPEN. 구현자 보고의 23/23 원본 수령/해시 일치를 독립 검증 완료로 표시하지 않는다. 기존 성공 ZIP SoundDevice_STEP01_E02_Originals.zip (22,821,392 bytes)의 실제 바이트를 검증자가 접근할 수 있게 제공하고, 공개 적합 산출물의 안정적 GitHub 보존을 마무리한다. 기존 실험·빌드·설치 반복 금지. 소스 개발 기반 PASS와 전체 산출물 보존 HOLD를 구분한다. STEP01 종합 HOLD; 설계자가 잔여 보존을 별도 추적하도록 승인할 경우 STEP02 소스 기반 개발 진행 가능하나 본 검증에서 설계자 승인을 대행하지 않는다. 테스트 서명 배포 프로그램 최종 완료 판정 아님.
