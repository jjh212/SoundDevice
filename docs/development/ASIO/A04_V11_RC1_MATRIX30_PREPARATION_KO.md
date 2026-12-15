# ASIO v1.1.0-rc.1 — 주파수별 가변 협상 및 32조건 단일 실측 준비
[English](A04_V11_RC1_MATRIX30_PREPARATION.md) · [구현지시서](A04_V11_RATE_ADAPTIVE_MATRIX_DIRECTIVE_KO.md)

2026-12-15 KST · 구현자 · 후보 브랜치 codex/asio-v1.1.0-rc.1 · 공개 소스 고정 27b2419ad937dab9d1fa4150f29a2a7d2ed081c6. 기존 Golden 관리대장 변경 없음.

## 구현 및 자체검수
기존 사용자가 제공한 실제 Run_ASIO_A04_SH_Adaptive30.ps1 SHA256 917ed1b14f9c3e6af028827404d4eb3192cfa2e5ccc8941c5c72e833a49602ad 재해시 일치. 내장 5개 소스 SHA256 전수 일치. NativeDriver.cpp 실제 getter min32/max4096/preferred128/granularity1 및 createBuffers의 고정 하한을 확인. 기존 MeasureHost.cpp는 rate 설정 전에 getter 조회, H<32 차단, frameCap/32 할당. 수정: actual rate 설정 후 재조회, Hmin=round-half-up(32*Fs/48000), max4096, preferred=max(128,Hmin), granularity1; 실제 H에 따른 기록 용량. 기존 NativeDriver의 R3/AdaptiveWake/PCM/전송 루프 변경 없음. 공개 CaptureCore/AsioSupply의 공통 validHostFrames 정책과 schema2 레이아웃 보존. 기존 독립 소비자 중 고정 32f 하한 사용 버전은 44.1kHz 29f와 호환되지 않으며 새 정책으로 재빌드 필요.

공개 소스 실제 git blob 대조 완료. GCC C++20 O2 및 Clang C++20 O1 ASan/UBSan, -DNDEBUG -Wall -Wextra -Wpedantic -Werror: 각 48/48 synthetic cases, 142536f exact. 32 matrix + 16 intermediate/4096, 8rate 하한 미만/상한 초과 거부, epoch 재사용 거부, P1→S=H single-span→Validator byte exact, terminal. Release에서도 assert 활성. Windows SDK 빌드/실측 및 Windows PowerShell parser는 현 환경에서 미실행. 비공개 Golden CaptureCore/adapter/consumer의 실파일은 현장에만 있어 원래 17개 source hashes와 DLL/측정기/SDK 신원을 확인한 뒤 분리 경로에서 동일 정책을 적용하고 실제 diff와 hashes를 기록. 원문 미접근 범위를 사전검수 완료로 표시하지 않음. 기존 DirectSupplyTest의 이전 허용 범위 대신 신규 계약 테스트 실행, R3ScheduleTest/AdaptiveWakeTest 재사용. Golden 파일 덮어쓰기 없음.

## 단일 실행기
Run_ASIO_A04_V11_RC1_Matrix30.ps1 SHA256 523184fe35d08861182b491be19269ae31175a15594e473a9e42a949cd999144. 첨부 방식 전달(비공개 Native/측정기 소스 내장, GitHub 미게시). 5개 신규 내장 소스 해시 재대조 및 정적 delimiter 검사 완료; 실제 PowerShell AST는 현장 명령에서 확인. 기존 성공 현장 경로 ASIO_A04_SH_ADAPTIVE30_20261215-145507_a7775412. Golden 17개 source, DLL/host/consumer 및 SDK 2 headers 확인, 별도 후보 한 번 빌드/임시 등록. 8rate×4 H32/64/128/256 비례계열, 각30초, 순수960초. 최소 계열에서 실제 getter 및 Hmin-1/4097 거부, Hmin/비정형 Hmin+1/4096 수용/해제, prepared 상태 rate 변경 거부. 첫 44.1k 29f와 48k 32f를 동일 COM driver에서 정상 stop/drain/dispose 후 rate 변경 및 epoch 1→2 실측; 첫 실패로 미착수한 두 번째만 fresh host에서 최초 실행, 전환 미입증 별도 기록, 자동 재시험 없음. 32조건 순차 실행, 개별 성능 실패 복구 확인 후 계속, 실제 미복구 시 중단. 원본 PCM 예상 2.65GB(P1+P2), 아카이브 공간 포함 6GiB 여유 필요. 외부 부하/수동 타이밍/중간 승인 없음. 기존 보호/임시 등록 정리 및 native 7z -v400m Full/Review, 각 볼륨 SHA256. 비공개 원자료/소스 diff는 private Review/Full 또는 로컬 보존, 공개 금지. Matrix.csv 32행 실제 rate/H/S/format/epoch/관측시간/frames/오류/terminal 및 raw P0/P1/P2 QPC·PCM/Resources/R3/Wake. PCM/terminal exit는 실제 시간축 P01 판정과 분리. P02~06 최종 지표와 P01 연속 공급은 제출 원자료로 분석하여 통합 독립 검증 요청 예정. 아직 Windows 실측 PASS나 Golden 승격 없음.

| 파일 | SHA256 |
|---|---|
| Runner | 523184fe35d08861182b491be19269ae31175a15594e473a9e42a949cd999144 |
| NativeDriver.cpp candidate | 7342251b831f447478740f83aa8bf652d5d354ac66c7adb8efd60cdc2e9e79a5 |
| MeasureHost.cpp candidate | 9f1aeb6191659d198a3d58d28443b0090001e5d8d21fef45514061133304ee5c |
| AsioSupply.h | c4b55a4b7f9cb7635306752e938ec6683a4cd467d607161d326e78dbada5286d |
| RateAdaptiveContractTest.cpp | 79887598c4a0367168a3835cd3e86a0ad205064f2e22d62c6412146931c082ec |
| CMakeLists.txt candidate | ca7bf641ce0f32a4ba2ab0c6fc5bba9968237f9e12f7035eaf6cf4cf04fe5bda |
| Unchanged Golden AdaptiveWake.h | 1c555997941c8950054f9256a172cd1fd064d4e7313e085c1c43514a5c40b38e |
| Unchanged Golden R3Schedule.h | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
