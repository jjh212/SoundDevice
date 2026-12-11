# STEP05·06·07 — 제한 구현 결과 및 기존 방식의 실증 한계·실행 대안 제출
[English](STAGE1_REUSE_BOUNDARY_COMPLETION_SUBMISSION.md)

인수 [독립 재검증 및 잔여 지시](STAGE1_INTEGRATED_RUNNER_R01_R06_REVIEW_KO.md) @ 1d69fd60e4c3bb80dab6b75b52fb79d28a3bfac0. 연구 HEAD 18944c56bccd691977ca93ff7f54dd7bc594ea30. [통합 runner](https://github.com/jjh212/SoundDevice/blob/18944c56bccd691977ca93ff7f54dd7bc594ea30/docs/development/STEP05/Run_Integrated_60_180_180.ps1), blob 3e25d536b4b06db18597e8ba7c4c69b16bedb834. 인수 ee751a67819b14e3bf75992ccefe1519ea43a548 대비 runner만 +58/-9, product/e02 44개 전체 변경 없음, source map44/44, B39 유지. 신규 드라이버/측정기/분석 함수 없음. Windows parser/compile/sign/install/실측 미실행.

## 1. 잔여 중 구현 가능한 부분
- R01: 기존 tester의 정확한 요청 frame/HNS 기록, 정상 GetDevicePeriod(min>0, default>=min), 실제 요청<min, 명시적 pre-ARM failure, caps/ETL/terminal 미생성, topology endpoint 일치 조건으로 안전한 최소 주기 거부를 분리. unsupported HRESULT 및 실제 양의 frame 불일치도 요청/period/endpoint와 함께 확인. 무효 period/불명 종료/신원은 중단. 정상 종료의 first_missing_frame=Unknown도 확인. 실제 Windows 동작 미검증.
- R02/F04: 기존 측정 CSV의 jitter P50/P95/P99/max, rate/drift/span/phase/interval, T01/T12/T02 및 Resources.csv 경로를 Trials에 연결. Stage2/3의 동결 A4 Trials.csv hash/size를 기존 manifest와 대조하고 R2 상대 회귀 제안 비교만 추가. 성능 비교는 자동 채택이 아님. 60/180초 관측 길이 차이를 검증자가 고려; 최종 승인·자원 기준 미확정.
- R05/F05: 정상/제어 시험 실제 시작·끝 UTC 기록으로 기존 외부 부하 자료와 시간 대응 가능. 기존 원자료/manifest/AllCaseResults 보존. 이 UTC 기록만으로 실제 YouTube/DSD512 부하를 증명하지 않는다. 동결 승인 및 외부 부하 증거 연계, 최종 stage PASS 발급은 미완.

## 2. 기존 방식의 실증 한계 (무기한 탐색 금지)
아래 소스는 [고정 tester/driver source 2c55c4da](https://github.com/jjh212/SoundDevice/tree/2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7/product/e02) 기준. 새 측정기/새 KS producer/강제 장애 유발을 하지 않았다.
|필수|기존 실제 경로 및 보존된 증거|미충족 및 대안|
|---|---|---|
|C02~04 actual EOS|tester PcmStep04Test.cpp 993 ReleaseBuffer(o.n,0); RenderCircuit.cpp 792,834~850 EvtAcxStreamSetRenderPacket → StreamEngine.cpp 1027~1052 → PcmDelivery.cpp 723~744 flags=0x200, valid eosBytes → publish 805,836~|WASAPI 정상 제출/무음 tail/STOP은 실제 ACX EOS flag 및 유효 길이 제출 아님. 기존 tester에서 full/partial/zero를 통제하는 실제 API 없음. 기존 실제 EOS raw 확보 시 재사용; 아니면 별도 승인된 기존 호환 producer의 실제 WaveRT 제출 증거 필요. 가짜 callback/직접 PcmSubmit 금지. 현재 HOLD.|
|C06 in-flight cancel|PcmDelivery.cpp PostReceive 222~273, DrainWork 141~161, CompleteOwned 127~140, PcmPublish 827~829. 기존 idle/active queued CancelIoEx 및 실제 no-credit prefix 시험 후보|queue 소유 취소와 이미 driver-owned in-flight 취소는 별개. timing race 관측 보장 없음. 실제 취소가 인수 후 발생한 기존 원자료가 없으면 HOLD; 지연 삽입/강제 race 금지.|
|C08 power/release|Device.cpp 318/336/352/447, PcmDelivery.cpp 562~598 D0/Detach terminal latch/drain, StreamEngine.cpp 922/933/962/1007 release, 986/997 pause/stop, PcmClient.h 252~271 stopAndDrain/exactNormal|정상 STOP/drain과 복구 identity 확인은 별개 증거. 실제 D0 loss/장치 제거/active release terminal reason 및 resource reclaim 증명 아님. 기존 안전 실물 전원/해제 raw 우선. 강제 제거/전원 장애 금지. 별도 안전 절차 검토 필요. HOLD.|
|C09 prior defects|[STEP04 독립 최종 검토](../STEP04/FINAL_INDEPENDENT_REVIEW_KO.md) 기존 성공2001 records와 실패1846 records/132912 exact prefix/terminal6/6/branch13. [STEP02 독립 검토](../STEP02/REVIEW_KO.md) D-STEP02-01 Flags/EosPacketLength 미사용 지적 및 현행 전달 코드의 소스 조치.|D-STEP04-09 branch13 정상 시험 gate, D-STEP04-02/03 전원/종료 race, D-STEP02-01 EOS/전환 각각 OPEN/HOLD. 새 시험 성공만으로 과거 결함 종결 금지. 기존 원본 raw 미접근 HOLD 유지.|
|Stage1/2/3 부하|기존 Resources.csv 및 trial UTC. 별도 실제 출력 관측은 R2 계획에 이미 정의.|무부하: 시작/끝 앱·출력 상태와 실제 resource 증거. 2: 별도 Acer X34 P DP 출력 YouTube 실제 연속 재생 및 웹 활동. 3: 동일 곡/engine 설정 foobar→oxmuseEngine DSD512 D2R 표시 및 연속 출력, web 활동. 실제 자료를 run UTC와 매핑·독립 확인. 단순 process 존재/CPU/사용자 선언만으로 PASS 금지. 지금 미확보.|

## 3. 사전 성능 기준 제출 (기존 R2/F04 유지, 미승인 수치는 제안)
|모드|T01 P50/P99/MAX ms|T12 P50/P99/MAX ms|T02 P50/P99/MAX ms|jitter P99/MAX ms|abs ppm 제안|phase P-P 제안 ms|
|---|---|---|---|---|---:|---:|
|52/72|3.1/3.5/4.1|.10/.50/1.0|3.2/4.0/5.1|.6/1.0|20|6|
|480|20.1/20.5/21.1|.10/.50/1.0|20.2/21/22.1|.6/1.0|5|2|
|4800|200.1/200.5/201.1|.10/.50/1.0|200.2/201/202.1|.6/1.0|5|2|

R2 상대 회귀 조사 제안 P99 jitter+.10ms/max+.26ms/T12 P99+.10ms, phase+1 U/L 또는+.25 M/HQ, abs ppm+10 U/L 또는+2 M/HQ. HQ04 480/4800 jitter P99 .6393/.6770 >.6 기록 유지. 실제 nominal span과 rate/drift 연동, 60/180초 길이 차이 검토; 기존 관측 기준을 임의 완화하지 않음. CPU time 0 delta는 미관측, WS/private 및 가능한 pinned pool/MDL, 정상 RT copy1/no allocation/I/O/wait 보존, 누수/회수 증거 필수. CPU/메모리 절대 합격 예산은 아직 확정되지 않았으며 임의 수치 채택 금지. 기존 [R2 계획](FINAL_05_07_EXECUTION_PLAN_R2_KO.md)과 F04에서 검증자 기준 승인 필요. B short screen은 협상/전수 무결성/단기 연속성, 장기 성능 PASS 아님. 40/32/1ms/4모드/60·180·180/240초 변경 없음.

## 4. 실행 가능 근거 및 범위 분리 대안 — 독립 검증자 판단 요청
현재 A4+B39+C01 two repeats+기존 C05/C06/C07 세 호출이 연결되어 있다. B117+C01 6=123초 신호, 117초에 전환/계측/정리/제어 및 나머지 실제 C 포함. 기존 동기 실행기 비용 실측 없이 240초 이내 완결 보장 불가. 기본 A240/720/720초. 단일 build, 원본 package 복구, 2/3 동일 signed artifact, no rebuild/sign 유지. 기존 12GiB/60min 사전 여유는 보수 제안이며 실제 비용 검증 필요. 안전 복구 우선.

전역 REVIEW HOLD 및 부하/잔여 HOLD와 StageState HOLD 고정은 유지한다. 현재 코드 그대로는 현장 실행 불가. 승인된 field screen 범위를 별도로 명시하는 대안을 제출한다: 독립 검증자가 실제 실행 가능 부분(위 A/B/C)만의 증거 수집을 허용할지 판단하고, 실제 EOS/in-flight/power/release 및 C09는 OPEN/HOLD로 분리 추적한다. 승인 시에만 승인 범위에 맞는 entry gate 변경, 미충족 항목/비교 수치 보존, stage PASS 및 2/3 진입은 독립 기준 및 설계자 채택 전 금지. 필수 C 면제·STEP08 이관·전체 PASS 주장이 아님. 이 대안이 허용되지 않으면 기존 실제 원자료 또는 승인된 지원 경로가 확보되기까지 HOLD가 정직한 결과다.

현재 제출은 실행 가능한 범위를 최대한 연결한 제한 구현 및 남은 제약의 일괄 제출이며 전체 완료/현장 승인 아님. 신규 연구나 측정기 재작성으로 범위를 확대하지 않는다.
