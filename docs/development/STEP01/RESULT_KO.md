# STEP 01 — 실제 개발 기반 인수 결과 및 재검증 요청
[English](RESULT.md) | 한국어

2026-12-10 KST. 인수 main 8283c144175595870567e6b5ca8a51adfeb9f86b, 제품 브랜치 codex/e02-product-development. [지시서](DIRECTIVE_KO.md), [최초 독립 HOLD](REVIEW_KO.md) 보존. 구현자 자체검수이며 독립 승인 아님.

- 제출 ZIP 29 파일 CRC PASS, R20 실제 원본 23/23 길이·SHA256 일치. 기존 SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C 일치, INF/CAT 및 빌드 로그 수령. Windows 서명 체인·로드 이미지 재검증 아님.
- [실제 Results.csv](../../../experiments/E01_E02/20261210/R20_originals/Results.csv): 48kHz PCM16 stereo exclusive 72 frames/1.500ms, 4/4 PASS, 4,320,000/4,320,000 정확 일치. 60초 T01 P50/P99/max 3.0421/3.4749/4.0785ms, 공급 지터 P99 0.5522ms. 공유 및 P1→P2 미검증.
- Microsoft upstream bc620750290b6bd463a8168ade5e54255ab9cac7, R20 실행 ed31851209b8510d23b9042e39fb852799a97c33. 실제 원본 패치 중 E02 부분만 추출·적용, hunk 문맥 및 결과 SHA 접두사 5/5 일치, 나머지 31/31 upstream Blob 일치. 총 36개 기반 파일. [MS-PL](../../../product/e02/LICENSE) 및 저작자 표시 유지. E01 도입 없음.
- [소스](../../../product/e02/) · [실제 패치](../../../product/e02/provenance/E02_Acquisition_1ms.patch) · [Blob 대장](../../../product/e02/provenance/source_blobs.csv). STEP02 솔루션 product/e02/audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln. 기존 VS2026 x64/SDK·WDK 10.0.28000.0 환경과 시험기 재사용. 새 빌드로 동일 SYS 재현 입증하지 않음.
- 신규 성능 실험·빌드·설치·시스템 변경·STEP02 구현 0건. 사용자 원본 제출 1회. 전체 실제 경과시간 미계측.

실제 성공 소스·패키지·R20 원본 인수 완료, 일부 산출물의 안정적 GitHub 공개 링크 미완료. [증거 대장](EVIDENCE_KO.md) · [결함 대장](../ISSUES_KO.md). 독립 검증자에게 고정 커밋, 원본/해시, 5개 패치 결과와 31개 원본 Blob, 라이선스, R20 실측 결과 및 보존 상태 재검증 요청. 기존 HOLD는 보존하며 STEP02는 독립 승인 전 미착수.
