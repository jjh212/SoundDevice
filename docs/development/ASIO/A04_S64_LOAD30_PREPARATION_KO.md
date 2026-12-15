# ASIO A04 — 잔여 실사용 부하 시험 30초 변경
[English](A04_S64_LOAD30_PREPARATION.md)

2026-12-15 KST · 설계자 지시: "테스트 30초로 줄여. 180초 너무 길다." [8rate 결과](A04_S64_RATE_MATRIX_RESULT_KO.md). 완료된 8rate 각180초 결과 그대로 보존. 이번 잔여 고부하 성능 관측만 48kHz H64/S64 30초로 단축, 정상 공급 P01 및 P02~06 측정 항목 유지. 짧은 관측을 180초 부하 시험으로 표시하지 않는다. 기존 짧은 기능 회귀 범위는 유지.

기존 Load 실행기의 실제 SHA256 확인. 동결 180초 측정기 두 소스의 sec!=180 guard만 (sec!=30&&sec!=180)으로 변경, C07 기록된 소스 해시와 각각 일치. 성공 S64 제품 DLL은 재빌드/수정 없이 그대로 사용. 기존 private-source 14개 복사 및 해시 확인 후 별도 작업 디렉터리에서 MeasureHost/MeasureConsumer target만 빌드; 원래 CMake, SDK, 후보 헤더 및 계측 알고리즘 보존. 실제 빌드 및 신규 Windows PowerShell 구문/실행 미확인. 기존 DLL 및 자료 덮어쓰기 없음. 명목 1,440,000f, 실제 생성·취득·소비 프레임 및 30초 종료/시간축 증거로 판정. 별도 물리 DAC foobar DSD512 부하 시작 후 1회 실행, 타이밍 동기화 요구 없음. 기존 임시 등록/정리, 실패 보존, 400MiB native 7z, full/review 유지. 원자료 비공개. 신규 부하 시험 결과 전 PASS 또는 A04 완료 주장 없음. 이전 180초 부하 실행기는 보존하되 이번 실행에는 사용하지 않는다. 별도 승인 요구 없음.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_S64_Load30.ps1 | b29ef7f629ac8e65cd60f0016fd9570691b60a27a0918e358f197f31e92ae845 |
| Frozen S64 DLL | c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e |
| 30/180s MeasureHost.cpp | 90674e5f358e3dcb2fc943eed142ffc070d9336aaaf5e10af257da33fe30ea9a |
| 30/180s MeasureConsumer.cpp | 86b000c44c892e56dfd3bf59e52d7c5a9d98d8b97c74659fe90c0eb137c620ed |
