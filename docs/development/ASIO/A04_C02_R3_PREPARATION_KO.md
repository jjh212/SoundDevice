# ASIO A04 — C02 P01-R3 클럭 회복 이식 및 H68 재시험 준비
[English](A04_C02_R3_PREPARATION.md)

2026-12-14 KST · 구현자 · 기준 99a683bb83691d0b9d1997fce81d6c1babd56923 · 설계자 지시 "고도화 해서 다시 테스트해보자." [A04 승인](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE_KO.md), [C01 결과](A04_C01_FIELD_RESULT_KO.md). 신규 성능 실측 전, A04 진행 중. 기존 성공 C05/A02/C03/WASAPI product/e02/SYS/ABI v1 보존. ASIO 68f mapping, PCM, 완료 소유권, IPC v2, data schema v1, reblock/credit/drain 변경 없음.

## 기술 근거·가설
P01 채택 소스 1cc792f2c234e2e0985143571127f1b17b3d6677의 [StreamEngine.cpp](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp) 666~777행 직접 확인: nextPacketTime=nominal+GlitchAdjust, overdue 시 now+period로 재예약하며 차이를 부채에 가산, 실제 notify 후 half-period/650us 보호, 보호 연장은 부채에 미가산, 회수량 min(T/8, debt, slack). 750us 및 R5.2 lead는 특정 low-frame 분기이며 WASAPI 68f 채택 경로에 해당하지 않음. [이전 결과](../STEP05/PROBLEM_REFINEMENT/P01_PERIOD_SELECTION_30S_RESULT_KO.md)에서 P01 원본 및 68f R3_ONE_SHOT, C01/C02/C03 미적용. P02-C02 native WDF periodic은 미채택. C05 NativeDriver.cpp 실제 run()은 absolute nominal scheduling, whole-block late fault, 회수 부채 및 최소 간격 별도 보호 없음. P1 >2T 1건/P2 16건, P2 지터 P99 .573333ms, T02 P99 .0822ms, CPU .085934% C01 H68 baseline. R3로 순간 지연 후 burst와 중단을 줄이고 명목 위상 회복 가능성 검증; P2 스레드/IPC 독립 지연 해결 보장 없음. 실제 앱 지연과 호환성은 A05.

## EXP-ASIO-A04-C02 최소 변경
별도 NativeDriver.cpp run()에 SDK 비의존 R3Schedule.h 적용. 동일 QPC, floor rational nominal offset, period=floor(H*QPF/rate), floor=max(ceil(H*QPF/(2*rate)), ceil(650us*QPF), 단 650us는 T>=1ms). 48k H68/QPF10MHz에서 T=14166 ticks floor(정확 nominal은 rational), spacing floor7084 ticks, 최대 회수1770 ticks/예약. Callback return 시각은 explicit completion 이후의 보수적 spacing anchor일 뿐 ownership 증거가 아님. 기존 same-lane explicit ready 및 미확정 half 거부 그대로. overdue nominal+debt<=now이면 now+T로 재예약하고 차이를 debt에 누적; 다른 경우 safeDeadline=max(completion+floor, now+1); 필요 시 일시 연장, 가능한 여유 내 최대 T/8 회수. 실제 QPC가 selected 이상일 때만 다음 callback; 타이머 조기 반환 시 재대기, stop 취소 유지. 기존 whole-block lateness 자체의 즉시 중단을 recovery reservation으로 바꾸되 callback/PCM sequence 건너뛰기·복제·무음 삽입 없음. 장기 OS stall에서 부채·지연이 누적될 수 있으며 회복/정상 cadence 보장 아님; P02~06 및 실제 frame/time 관측으로 평가, fault/overflow/소유권·transport 오류는 계속 중단. 타이머 API/우선순위/전원/해상도 불변, R5.2 선행 보정/periodic 미적용. 초기 prefill 기존과 동일. Scheduler counters는 worker 단독 갱신, stop join 이후 SdA04R3Stats로 복사; 측정 host의 기존 acquisition/P01~06 원자료·판정 unchanged, 종료 후 R3Stats.txt 출력만 추가. 기존 C01 MeasureConsumer.exe 그대로 재사용. 카운터 및 추가 QPC 호출의 비용 포함, 측정 host 재빌드 신원 기록.

## 자체검수
GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror, Clang C++20 -O1 -g -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined: 최초 혼합 initializer list 타입 컴파일 오류 수정 후 두 빌드/실행 exit0. 정상 기한/overdue rebase/부채 회수/guard/early wake/overflow, 8 rate×5 H 선택(48k H68 중복 포함, 40 synthetic executions), 각 가상 180초 sparse 3T late 주입; 실제 Windows scheduling 실측 아님. 기존 ownership, supply, queue 실행파일 재실행 PASS(48 synthetic rate/H 3603680f, POSIX128000f exact, fault/credit/epoch). 6개 embedded source byte/hash 직접 검증. 실제 Windows 컴파일/PowerShell 구문/실행 미검증, 현재 toolchain 없음.

## 현장 시험
Run_ASIO_A04_C02.ps1 관리자 PowerShell 1회, 기존 C05 13 source/6 binary, C01 4 source/2 binary 실제 해시 확인. 별도 후보 DLL/MeasureHost/R3ScheduleTest 빌드, portable unit 실행, 임시 등록/정리, 원래 C01 consumer EXE 재사용. 48k stereo PCM32LE H68/S68 180초 동일 기준 신호·조건(추가 외부 부하 지정 없음, background 미통제). 기존 C01 H68 180초 대조 자료 재사용; H32/64/72 재시험 없음. P01 100%/정상 공급 필수, P02~06 동일 계산·P1/P2 각각 2T/phase recovery/latency/resources 비교, stats debt peak/end/repaid/wake. 비교는 단일 trial 및 환경/계측 오버헤드 한계 명시. 성능 개선 미확정; 무손실 실패 또는 종합 열세 시 C05 기준 보존/최소 복구, 나머지 rate는 결과 이후 기준 선택. native 7z -v64m 분할/test/SHA256, 실패 증거 보존 및 압축만 재시도 가능. 기존 성공 산출물 불변. SDK 통합 소스/바이너리/raw PCM 비공개.
## 후보 신원
| File | SHA256 |
|---|---|
| CMakeLists.txt | d509fc7b1174a551de48f7a8d40e8d607c08558d7f815912e894cd3161b0d349 |
| Measure.h (unchanged) | 19832f7e6812209fd9d7e813d103746f5cd1e37e6520dc469a9d5bcf62fd745e |
| MeasureHost.cpp | ea1beabe9888a0013de75e85147d238e03e7d56b5265cdad93dedf97c6e72b09 |
| NativeDriver.cpp | b5bb81ce26435821439d92d9e57ddd4ac229009cf50c4edcc2c2b6797f87bfa2 |
| R3Schedule.h | 2b9a82f0aaa4085c3b09f4b811bbd39468498038ee3f19b46778b83214f1419f |
| R3ScheduleTest.cpp | 9c68f52bfe39a2292b4f2f8a377f71c37ad443aa32451c530bb1fbb88c696e00 |
| Run_ASIO_A04_C02.ps1 | 63626791756024cf221b594c6d05a62d0b162a32810fa1922a736a0448d53066 |
