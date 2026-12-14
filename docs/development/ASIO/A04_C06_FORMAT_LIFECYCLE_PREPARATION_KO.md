# ASIO A04 — C06 실제 PCM 포맷·수명주기 및 오류 복구 회귀 시험 준비
[English](A04_C06_FORMAT_LIFECYCLE_PREPARATION.md)

2026-12-14 KST · 구현자 · 기준 3982a410d353a9a334f94b5c4da1079d31e14f6f · [A04 승인](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE_KO.md) · [8 rate 실측](A04_C05_RATE_MATRIX_RESULT_KO.md). 신규 제품 수정/빌드 없음. 동결 C03, 기존 H68 대표 및 S 매핑, A03 C05 IPC v2/data schema v1, WASAPI SYS/ABI v1 보존. 이번 준비는 실측 PASS 또는 A04 완료 아님.

## 재사용 및 잔여
A04 8/8 rate 각180초 P01~06, C04 H32 FAIL/H64/H68 PASS, A03 C05 동일 동기 완료 계약 및 IPC/오류 증거 재사용. 새 rate 장기 반복 없음. C03 NativeDriver.cpp getChannelInfo는 두 출력 채널 ASIOSTInt32LSB(enum18), 32-bit little-endian signed integer만 노출; 별도 ASIOSTInt16LSB/Int24LSB, Int32LSB16/24, float, big-endian, mono/input 실제 협상 미지원(현재 코드 계약). 16/24-bit의 P0에서 이미 32-bit 정수 스케일로 표현된 신호 보존과 실제 별도 sample-type 협상은 구분한다. 제품에 가짜 padding, 수치 변환, SRC/DSP 추가 없음. 별도 형식 추가가 필요하면 실제 host 계약과 설계 범위 검토. 8개 rate의 기존 32-bit 전량 exact 증거 유지.

## EXP-ASIO-A04-C06
기존 MeasureHost/Consumer 계측 기반의 별도 LifecycleHost/FormatConsumer만 신규 빌드. 10개 짧은 정상 세션, 각2초(총20초 순수 목표): 48k H/S68 시작, 48k 동일 prepared buffers stop/start, 44.1/88.2/96/176.4/192/352.8/384k 순차 dispose 및 같은 IASIO 객체에서 setSampleRate/createBuffers, 마지막 객체 Release 후 COM 재생성 및 48k 복귀. 8 rate 동일 H=S, 44.1k legacy bufferSwitch 나머지 time-info callback. 실제 channel/type/rate/H/latency 반환 및 min/max/preferred/granularity 확인. InvalidMode/InvalidParameter/NoClock 계약, 미준비 start, idle stop, duplicate/mono/input 거부, prepared/running rate 변경 및 running dispose 거부, inactive sample position, 정상 stop 및 dispose buffer pointer 해제. 드라이버 기원의 kAsioResetRequest는 현재 노출·발생 시험 없음; host-driven COM 재생성은 그 증거와 구분.
P0 fixture는 f%3=0/1/2에 따라 16/24/32-bit signed 값의 32bit left-aligned 표현을 직접 생성하며 0/최대양수/최소음수/-1 포함, 채널별·세션별 다른 seed. 원본 포맷은 항상 실제 PCM32LE. 제품에 비트 처리 없음. 기존 observer P1 raw와 독립 process P2 raw 전량 reference 및 byte comparison, epoch/generation/position/half/proof/frame/sequence/span/terminal, 2초 실제 QPC 및 정상 종료 증거. 첫 lifecycle failure에서 다음 종속 세션은 미실행으로 보존, 경계 회귀는 별도로 실행. P01 100%가 관문; 짧은 기능시험을 180초 성능시험으로 표시하지 않는다.
기존 A03 C05 BoundaryTest.exe/ConsumerTest.exe 재사용, C03 DLL 대상 4개 기존 기대 동작: partial-write 미완료 미게시/duplicate/offlane 명시적 실패, 정상 복구 exact. H128은 기존 회귀 fixture(48k/S68)일 뿐 새 대표 프레임 경쟁 아님. 기대 오류 결과와 정상 공급 PASS 구분. 기존 TransportTest 보안 결과는 재사용, 변경 없는 IPC 중복 시험 없음. 별도 다른 계정/remote ACL, 실제 앱 호환/optional ready/async 지원 및 실제 사용 부하·물리 출력/전환 팝·틱은 현재 새 시험으로 입증하지 않음; 기존 WASAPI 부하 증거를 ASIO PASS로 대체하지 않고 A04 잔여 또는 A05/A06 유효 실제 앱 증거로 확인. 추가 외부 부하·수동 타이밍·시스템 설정 변경 없음.

## 실행기 및 자체검수
Run_ASIO_A04_C06.ps1 관리자 PowerShell 한 번. 기존 C03 DLL/소스6, C02/C01 계측소스5/EXE2, C05 소스13/경계 EXE2, 기존 SDK header hash 실제 확인. 4 embedded 신규 측정 소스의 바이트 및 SHA256 정적 검증. 기존 SDK/빌드 환경/등록 및 정리 흐름 재사용, 신규 제품 build 없음. GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror 및 Clang C++20 -O1 동일 경고/ASan/UBSan에서 fixture 값 2,000,000개, mask/endpoint/channel/seed 검사 각각 PASS. Windows host/consumer 실제 컴파일·PowerShell parser/실측은 이 환경에서 미실행. 실패 원자료 보존 및 종료. 원본 PCM 포함 native 7z -t7z -v400m/test, SHA256 파일 manifest 및 분할 해시, 이전 성공 원자료 유지, 압축 실패 시 압축만 재시도. 작은 자료이므로 별도 Review 생성 불필요. 제한 SDK 연동 소스 및 바이너리/PCM 비공개. 새 결과 후 실제 미측정/미지원 항목을 구분하고 잔여 판단 및 통합 검증 요청.

## 신원
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C06.ps1 | e5607258f0549b6cf3ebd099ef100e69457f175bfc5a8f2a4824045ff613be3f |
| CMakeLists.txt (test only) | 25813c1421d976e3f26d875a36b28cc61d89835058cc79ecf51f3a8e45bb274c |
| FormatConsumer.cpp | b54312a81febb88bd8988ee1829fbca22983d509e1eb1e099c9cd7c57e41a4cf |
| FormatFixture.h | 6ac86991c2bad42f66f00e3b9f7cd87c2a51df3baa986d90d59bcb09cd56fb13 |
| LifecycleHost.cpp | 9a53bb2d861ffc2601ac5b9b0620542e72c2684f4ddc3f66c7abcc0181ce571c |
| Frozen C03 DLL | 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8 |
| Reused A03 C05 BoundaryTest.exe | ef34b570b0a7c4a9a8b25120270fabab49f05479d07e3c918445967e3bf30215 |
| Reused A03 C05 ConsumerTest.exe | fca42006382c6222beb327daeFA5c27c04c77e0796b23c405115211daec6d6c7 |
