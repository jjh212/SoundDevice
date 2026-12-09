# R13 결과 — E02 96 frames 안정 후보 확보 (2026-12-10 KST)
[English](R13_RESULT.md) | 한국어 | [계획](R13_BASELINE_96_KO.md)

## 판정
설계자 선택 96 frames, R05 E02 ACX 1ms 패키지, 48kHz PCM16 stereo exclusive event-driven, P0→P1. 10초 3/3 및 60초 1/1 PCM 및 임시 클럭 스크린 PASS. 합계 4,320,000/4,320,000 정확 일치. missing tail/위치 오류/outside/sequence gaps/malformed/loss/flagged 전 시험 0. R13_SCREENED_FRAMES=96, TEST_EXIT=0, NOT_PRODUCT_APPROVAL. 안정 후보이며 전역 최소/장기 무오류/제품 승인 아님.

60초: 명목 2ms, 공급 간격 min/mean/P50/P99/max=0.8674/2.000003/2.0018/2.4649/3.0333ms, 지터 P99=0.4884ms, T01 min/P50/P99/max=2.1641/3.9503/4.4548/4.9966ms. 2T 초과 0. 실효 47999.922398Hz, 오차 -1.616718ppm, 드리프트 +0.097ms. 모든 시험 할당/취득 블록 96. 최종 지터/클럭 규격 미확정. R11 67, R12 68 실패와 달리 극단적 단간격 미관측; 서로 다른 시험 길이 및 독립 시행, 단조성 미확립.

## 취득 경계 재확인
설계자가 D2R이 기본 재생장치임을 확인했다. 시험기는 기본 재생장치가 아니라 활성 AudioCodec 가상 렌더 엔드포인트를 직접 지정해 독점 모드 합성 PCM을 송신하며 드라이버 ETW 취득을 비교한다. D2R 출력 및 물리 클럭은 시험 경로에 직접 포함되지 않는다. 간접 시스템 부하 영향 미배제. 일반 앱 취득 및 P1→P2 전달은 미검증.

## 후속 제안
96 안정 후보 보존. R14 88 frames 단일 조건 하향 시험 제안(10초×3+60초, 첫 비통과 중단, 최대 명목 90초). 성공 시 80 검토, 실패 시 88~96 사이 검토. 후속 시험 미승인/미실행.

## 증거 및 한계
실행 커밋 [cf29e560](https://github.com/jjh212/SoundDevice/commit/cf29e560e1988409b212745c6f2c59ddd47ed775), run PCM_R13_96_20261210-053615, VS Developer Command Prompt 18.10.3. 드라이버 파일 SHA-256 R12와 일치: E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C; 실행 중 메모리 이미지 검증 아님. [결과 CSV 전사](R13_results.csv), [클럭 CSV 전사](R13_clock.csv), [콘솔 전사](R13_console.txt), [드라이버 해시](R13_driver_identity.csv), [22개 원자료 해시 전사](R13_file_hashes.csv). 원본 ETL·CSV·빌드/콘솔·소스/EXE/OBJ 등 미수령, 원본 바이트/해시 독립 확인 미수행. 공개 적합성 검토 후 원본 등록 필요. R11/R12 원자료도 미등록. 독립 승인 아님.
