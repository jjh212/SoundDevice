# ASIO A04 — C03 최소 안전 기한 재예약 고도화 및 시험 순서 변경
[English](A04_C03_RECOVERY_PREPARATION.md)

2026-12-14 KST · 구현자 · 기준 decd2b7bdb85aa49a5df0bed2946913a6c186201. [C02 실측](A04_C02_R3_FIELD_RESULT_KO.md), [A04 승인](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE_KO.md). 설계자 추가 지시: 알고리즘 고도화 후 H32/64/68 비교. C03 신규 Windows 실측 전. 기존 C02/C05/A02/C03(A03) 성공 산출물 및 WASAPI 제품 보존. 48kHz 공급 S68 및 rate mapping, IPC v2, data schema v1, 완료 소유권, PCM 재분할·credit·drain 불변.

## 1. 순서
68f에서 고도화 후보를 선정하고 알고리즘 동결 후 48kHz H32/64/68, S68 각각 180초. H72 기존 C01 관측 보존, 새 최종 비교 대상 아님. 이후 대표 H와 S 정책 구분하여 나머지 7 rate 180초 및 포맷/수명주기/부하 검증. 일반 호스트/실제 앱 A05 및 교차 점유 A06 유지. 새 C03 성능 비교는 H68 하나만; 기존 C01/C02 결과 재사용. P01 단일 성능 gate, P02~06 별도 수치 관문 없음. 새 결과 전 최종 채택·단계 완료 주장 없음.

## 2. 실제 원자료 재분석 및 가설
동일 H=S68인 C01/C02의 P1/P2.csv를 frame index별로 직접 대조. C01 최대 P2 gap 8.435ms 시점 P1 gap1.996ms, 대응 이전/현재 P2-P1 지연 .0100/6.4490ms. C02 최대 P2 gap6.5203ms 시점 P1 gap1.5318ms, 이전/현재 P2-P1 .4419/5.4304ms. P2-only >2T 15→8. 최악 gap이 P1 스케줄러 원인이라는 가설 배제; worker/consumer/OS 원인은 이 관측만으로 분리 불가. C02 P1 >2T 4건 각각 3.0489/2.8688/2.8999/3.0721ms, P2 동일 경계 3.0265/2.8797/2.8989/3.1001ms. C02 지연 부채 최대3.3046ms/최종0, overdue211회, guard18509회. P1 T/2 미만0, P2 tail 개선, P1/P2 P99 및 CPU 악화. 단일 trial에서 원인 분리되지 않은 P2 스레드 변경은 보류. 새 가설: overdue 시 C02의 now+T 예약은 최소 간격 이상으로 불필요하게 부채를 증가시킬 수 있다. 실제 안전 간격은 그대로 유지하고 추가 전주기 대기를 제거하면 회수 부담·위상 편차가 줄어들 수 있다. P2-only 지연과 P99 개선 보장 없음.

## 3. EXP-ASIO-A04-C03 변경
C02 R3Schedule.h의 plan overdue 분기만 now+period→max(completion+floor,now+1)로 변경. base=nominal+existing debt<=now일 때 target-base만 부채에 추가. 일반 분기 및 guard extension을 부채에 미가산하는 정책, 최대 T/8 repayment, rational nominal schedule, early wake 재대기, overflow 검사 및 stop/ownership/transport fault 유지. 실제 NativeDriver는 completion=now인 같은 QPC anchor, H68/QPF10MHz에서 기존 rebase 추가14,166 ticks→7,084 ticks, 7,082 ticks(.7082ms) 차이. 안전 간격 floor 그대로이며 조기 callback/누락·복제·무음 삽입 없음. 이론적 선택 기한 차이이지 실제 지연 단축 측정 아님. NativeDriver.cpp 포함 나머지 C02 4개 파일 byte 동일; 제품 header 하나와 unit test만 변경. 기존 timer API, priority, power/resolution 변경 없음. R5.2/periodic 변경 없음.

## 4. 자체검수
GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror 및 Clang C++20 -O1 -g -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined 실제 build/run exit0. 정상 기한, 최소 안전 overdue rebase, T/8 회수, guard, early wake, overflow, completion<now 경계 및 8 rate×5 H 40개 가상 180초 조합 PASS. 별도 C02/C03 동일 합성 입력 비교: 48k/H68/QPF10MHz, 127058 예약, 매8191번째 42500 tick(4.25ms) 가상 wake delay, 나머지 delay0, completion=actual+10 ticks. C02 peak debt42510 ticks/repaid637640/end0/max phase42510; C03 peak35428/repaid531410/end0/max phase42500, 양측 overdue15/extension0. 이는 동일 합성 입력에서 부채량 차이를 보인 결과이지 실제 스케줄러/OS 개선이나 P99 개선 증거 아님. 기존 supply/queue 재실행 exit0: 48 rate/H 3603680f/28829440B exact, independent POSIX128000f/1024000B exact, stale nonce/full/prefix/abnormal/invalid credit. 실제 Windows build/PowerShell parser 미실행(도구 없음).

## 5. 실행
Run_ASIO_A04_C03.ps1 관리자 PowerShell 1회. 기존 C02 6소스/3산출물, C01/C05 및 SDK 신원 유지, 6 embedded files byte/hash 검증. 별도 후보 DLL 및 R3ScheduleTest만 빌드; C02 MeasureHost.exe DD451711A7C0D7F7A7DE68CB627037B63843AB7F65072F3697E3C1E61FBE6E97 및 C01 MeasureConsumer.exe 0A59B0ABCFD61B935F35751CCBDD4C95259D7FD8A015815BA77D29B872C0C55B 그대로 재사용하여 계측 교란 최소화. H68/S68/48k PCM32LE stereo 180초, 기존 측정기·신호·부하 규범, 동일 P01~06 및 R3Stats, native 7z -v64m/volume hashes, 실패 증거 보존, 임시 등록 정리. 단일 관측 및 외부 부하 미통제 한계 유지. 제품 개선 실패 시 C02/C05 보존 및 결과 분석 후 판단. SDK 연동 소스/바이너리/원 PCM 비공개. 후보 신원:
| File | SHA256 |
|---|---|
| R3Schedule.h (changed) | a0331ba5e8843bc0cf3d63076a55ccaf718c61dbb9c3afb5857a74c8cb4fa50b |
| R3ScheduleTest.cpp (changed) | 0679f96a236ef8d42fc13c595b52992b0066b4cb16a603382f12d5819af606e8 |
| NativeDriver.cpp (unchanged C02) | b5bb81ce26435821439d92d9e57ddd4ac229009cf50c4edcc2c2b6797f87bfa2 |
| MeasureHost.cpp (unchanged C02) | ea1beabe9888a0013de75e85147d238e03e7d56b5265cdad93dedf97c6e72b09 |
| Measure.h (unchanged C02) | 19832f7e6812209fd9d7e813d103746f5cd1e37e6520dc469a9d5bcf62fd745e |
| CMakeLists.txt (unchanged C02) | d509fc7b1174a551de48f7a8d40e8d607c08558d7f815912e894cd3161b0d349 |
| Run_ASIO_A04_C03.ps1 | b537151ef7623673d5952a4fd3d3982f517478ab341caf744bec00161ce0fd70 |
