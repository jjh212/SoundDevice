# E74-E01 — 74 frames 실측 결과 FAIL
[English](E01_RESULT.md) | 한국어 | [계획](E01_PLAN_KO.md)

2026-12-10 KST, 실행 PCM_E01_74_20261210-141710, [실행 커밋](https://github.com/jjh212/SoundDevice/commit/7247897592cf193a0a5bcf17e9fe63825cdc4276). 최초 실행은 DoNotCreateDataFiles 값 없음으로 HOLD, 변경/재생 없음. 설계자가 승인 스위치로 재실행. 기존 E01 패키지/설치 파일 SHA256 48B3DAF4F25A38D379ABAB3A712B647BAE55243574C186E2C1489A7A1CEBA60C 일치(로드 이미지 증명 아님). VS 18.10.3 시험기 빌드 PASS, 기존 10000/100000 hns min/default, 74 frames 실제 할당, E01만 임시 계측 활성화 및 재시작. 종료 후 E01_RESTORE=RESTORED_CHECKED, TEST_EXIT=1. E02 변경 보고 없음. 전원은 스크립트 Balanced gate 통과, 현재 Optimal overlay/부하는 독립 확인 안 됨.

## 실측
10초 첫 회에서 70/480000 정확 일치(0.014583333%), 실제 취득 387792(80.79%), 끝 부족 92208(19.21%), 위치 불일치 387722, outside/seq gaps/malformed/loss/flagged 모두 0, 이벤트 6490. 마커 offset 0, 원본 고유 토큰 384660, 미관측 95340, 반복 2988, 외래 비영 토큰 0, 예상 밖 zero word 144, 이전 인덱스 토큰(현재 창 위치보다 작은 ID) 0, 위치 오류 연속 구간 2. 이는 토큰 관측량으로 실제 변형·누락·중복의 인과 분류가 아니다. 이전 패킷 재출현 및 무음 삽입의 시점/원인은 원자료 미수령으로 미확정. PCM gate FAIL, clock HOLD, 2/3차 및 60초 미실행.

명목 1.541667ms, P1 블록 min/P50/max 48/48/96, 공급 간격 min/mean/P50/P95/P99/max 0.0384/1.244912/1.1864/1.6516/1.9283/2.1275ms, SD 0.219983ms, 절대 명목 지터 P95/P99/max 0.521067/0.531167/1.503267ms, >2T 공백 0. 관측 span 387744 frames/8078.2321ms, 실효 47998.620886Hz, -28.731534ppm, drift +0.2321ms. 이는 약 8.078초 관측 창 기준이며 10초 전체 송신량 충족을 입증하지 않는다. 최초 1.1694ms, 위치 기반 T01 min/mean/P50/P95/P99/max 1.1694/776.187723/776.932/1465.0526/1519.1833/1534.4682ms, 표본 387792. PCM 불일치 때문에 유효 프레임 매칭 지연이 아니며 성능 비교 금지.

## 소스 근거 및 한계
고정 [minwavertstream.cpp UpdatePosition 1302~1379](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/simpleaudiosample/Source/Main/minwavertstream.cpp#L1302-L1379)는 경과 시간을 정수 ms로 나누고 DMA byte displacement를 계산한다. 48kHz PCM16 stereo 192000 bytes/s에서 1ms=192 bytes=48 frames, 2ms=96 frames. [ReadBytes](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/simpleaudiosample/Source/Main/minwavertstream.cpp#L1425-L1452)는 해당 displacement의 DMA 데이터를 읽는다. [기존 Prepare_1ms](../../E01_E02/20261210/scripts/Prepare_1ms.ps1)는 ReadBytes의 실제 읽기 바이트/QPC를 ETW에 연결한다. 실제 48/96 블록의 소스 설명과 일치하지만, 정수 ms 처리와 74 frames 송신/취득 불일치가 PCM 손상의 직접 원인인지, 파일저장/계측/송신 영향인지 미확정. 원본/실험 드라이버 바이트 독립 확인 없음. E02 72 frames는 참고만(블록/기간 차이), E01 성능 비교 부적격. 물리 DAC 및 아날로그 팝 미측정.

## 증거 및 다음 단계
[결과 전사](E01_results.csv), [클럭 전사](E01_clock.csv), [무결성 전사](E01_integrity.csv), [해시 전사](E01_file_hashes.csv), [증거 대장](EVIDENCE_INDEX_KO.md), [비교표](CANDIDATE_COMPARISON.csv). 실제 로컬 ETL/PCM/CSV/실행기/바이너리 원본 미수령; 사용자 제공 콘솔 수치 및 19개 해시 전사, 독립 재해시 미수행. E01 실측 종료, 재시험 및 소스 개조 금지. 독립 검증 요청 상태; 설계자 확인 전 E03 설치/시험 금지.
