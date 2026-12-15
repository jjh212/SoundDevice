# ASIO A04 — C03 H64/S64 48kHz 180초 현장시험 준비
[English](A04_H64_S64_FIELD_PREPARATION.md)

2026-12-15 KST · 구현자 · [지시서](A04_H64_S64_DIRECTIVE_KO.md) · [공개 코어 수정](A04_H64_S64_CORE_PROGRESS_KO.md).

설계자 제공 3개 실행기 압축 SHA256 일치, 실행기 각 SHA256 기존 기록 일치, 내장 파일 24개(13+6+5) 해시 일치. 실제 비공개 CaptureCore.h의 공급식 multiplier 68→64 한 곳만 수정. C03 NativeDriver/R3Schedule/R3ScheduleTest, A03 C05 Adapter/Queue/Supply/Identity/Transport byte 동일. 기존 C02 180초 Host 및 C01 180초 Consumer 원본 byte 동일(Consumer는 C07의 30초 허용 변경을 원복해 C01 해시 일치). 계측용 C02 R3Schedule.h 별도 디렉터리로 유지, 공통 C05 후보 헤더로 빌드. CMake는 4 target 통합 빌드 및 include 경로만 조정. 기존 DLL/SYS, WASAPI 68f, ABI v1, IPC v2/schema v1, H getter, PCM 및 점유 계약 변경 없음. 14개 후보 내장 파일 재해시 일치. 기존 성공본 덮어쓰기 없음.

자체검수: 실제 후보 비공개 SDK 비의존 헤더 기준 GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror 및 Clang C++20 -O1 -g 동일 경고 옵션 + ASan/UBSan 빌드/실행 모두 exit0. 56개 rate/H 조합, 3,788,914f / 30,311,312 bytes / 28,348 records exact, 8 rate H=S 단일 span 및 H!=S 잔여·순서·backpressure·abort·restart 검증, Record 5024B 유지. 동결 C03 R3ScheduleTest 40개 synthetic schedule 두 toolchain 통과(기존 S68 대표 조합 포함, 변경 없음). 합성 검증이지 Windows 실측 아님.

현장: 기존 C07 실행기 기반 별도 Run_ASIO_A04_H64_S64.ps1, 48kHz H64/S64 stereo PCM32LE 180초 단일 시험. 기존 SDK/소스/DLL 해시 확인, 신규 DLL/Host/Consumer/스케줄러 unit 빌드, 임시 COM 등록/복구, 기존 P01~06 계측과 동일 token/원본 전량 비교. 180초 정상 종료와 actual H/S 메타 확인. 7z -v400m full/review 및 해시, 원자료 현장 보존. Review 먼저 전달. 추가 외부 부하 강제 없음, 실제 배경 미통제. 이후 첫 결과에서 실시간 공급률, P01 및 P02~06 비교 분석 후 나머지 7rate 진행; 신규 수치 관문 없음. Windows 빌드/PowerShell parser/실측 미실행, 제품 채택 및 A04 승인 아님. 비공개 실행기와 제한 소스는 내부 채팅으로만 전달, GitHub에는 해시와 기록만 등록.

| File | SHA256 |
|---|---|
| Input archive | b2c2d57b8adc48d39eff87d149fe10fb35e2bad694afc3a3dc9b7f0bcad43569 |
| A03 C05 runner | c123c96f290acb93bdf4f67bb34a3ca294f4014b49b9ea7352ae8054087cc6cd |
| A04 C03 runner | b537151ef7623673d5952a4fd3d3982f517478ab341caf744bec00161ce0fd70 |
| A04 C07 runner | dc65e779ced0d1f8ef8a55f002525fae15132aaefa801692490888ce7c258a5e |
| Candidate CaptureCore.h | 10dcb778c973e1bd7e3ea10a2d304a136512c2f510fc78278cfe66e73cd95059 |
| NativeDriver.cpp | b5bb81ce26435821439d92d9e57ddd4ac229009cf50c4edcc2c2b6797f87bfa2 |
| C03 R3Schedule.h | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
| C02 MeasureHost.cpp | ea1beabe9888a0013de75e85147d238e03e7d56b5265cdad93dedf97c6e72b09 |
| C01 MeasureConsumer.cpp | 6d2da46dc6f64fc2a5e894da3413f7034e5ea7f4d048694f0b083a0ef838b8ec |
| CMakeLists.txt | fa4e33677b835fcd13b518ee55cc41f9cc512ce6c24fc2b7b2a16be85a2beb54 |
| Run_ASIO_A04_H64_S64.ps1 | 15a6b45e682fd0dd50fcc59c54a29caf4e847f357f731da5b17b6aa6295120b5 |
