# ASIO A04 — H64/S64 비례 매핑: SDK 비의존 구현 진행 기록
[English](A04_H64_S64_CORE_PROGRESS.md)

구현자, 2026-12-15. [지시서](A04_H64_S64_DIRECTIVE_KO.md); 기준 38ce79b53f86385859310a120e25fcf1cadafd8b. 부분 구현 기록이며 Windows 후보 또는 독립 검증요청서가 아니다.

- SDK 비의존 ASIO supplyFrames 매핑만 round-half-up(rate*64/48000)으로 수정; 59/64/118/128/235/256/470/512f. 실제 호스트 H는 S와 독립 유지.
- Record 레이아웃(maxSupply=544, maxSpans=19, sizeof Record=5024), schema v1, 취득 및 reblock/validator/queue 알고리즘 보존. H=32..4096 및 8개 rate에서 보수적 ceil((S+H-1)/H)의 최대17로 기존 용량 충족. 산술 확인이며 시간축 실측 아님.
- CaptureCoreTest, AsioSupplyTest, AsioSharedQueueTest를 새 매핑, 8개 H=S 단일 span 직접 공급, H!=S tail, backpressure 유효 prefix, abort, sequence 및 별도 POSIX 소비자 검증에 맞게 수정. 테스트 소스 변경이며 이번 세션 C++ 컴파일/실행 미수행.
- C03 H68/S68 기존 DLL·소스, WASAPI SYS/ABI v1, 승인·증거 불변. 공개 SDK 비의존 소스와 비공개 C05 헤더의 기록된 신원이 다르므로 공개 파일로 비공개 헤더 덮어쓰기 및 동일성 추정 금지. 현재 환경에서 실제 C03 Native DLL 연동 소스, 비공개 C05 헤더 및 이전 실행기 원본 미확보. Windows 제품/측정기 빌드, 등록, 180초 실측, PASS 없음.
- 기존 비공개 C03/C07/C05 실행기 및 정확한 동결 입력을 확보하여 별도 후보로 복제하고 공급 매핑과 영향 있는 계측 계약만 최소 변경. C03 스케줄·IPC·소유권 및 레이아웃 보존. 48kHz H64/S64 180초 먼저, 첫 목표 충족 후 잔여 7rate 진행. 후보군 재탐색 및 기존 S68의 88.2/96kHz 확증 불필요. 제한 SDK/비공개 소스 공개 금지. 실제 구현·현장시험 완료 후 한영 통합 검증요청서 제출.
