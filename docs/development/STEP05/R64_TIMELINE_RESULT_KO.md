# R6.4 시간축 분석 — T12 지연 집중 구간 확인
[English](R64_TIMELINE_RESULT.md)

2026-12-11 KST. 기존 추적과 PCM 원자료 사용. 새 시험 없음. Bit-perfect 480064 frames 기존 PASS 유지.

R6.4 selected timeline ZIP 1421927 bytes, SHA256 AF4E4C631DB1CC166CC649A82F6EFD9A8D18DFD14BD24AD64A710D953BD104C8, CRC verified, member Timeline_PCM_Threads.txt 12689353 bytes. CSwitch 35513 data rows, ReadyThread 19096 data rows, each one header. R6.4 PCM ZIP SHA256 E4CA7B1B5D0B2F26C005BF5A6DC71B61A6DAE6339CEA1EB94C37C8ABE3719D68; P2_observations and Submissions. Only PID16652 and exact TID fields used. TID8424: 9424 switch-in/out each, 9412 target-ready rows, 9234 switch-outs Waiting/WrQueue, main thread begins first. TID18084: 9238 switch-in/out each, 9236 target-ready rows, 9232 Waiting/UserRequest switch-outs; later thread begins. Receiver/producer inferred from code and time alignment, not explicit role labels.

Clock alignment: ETL dumper TimeStamp microseconds. Use relative time t = QPC/10 - 5381054002.8 + shift_us, based on first UTC/QPC bracket for initial origin; after-bracket difference ~6.23ms, not exact. Scan shifts -1000..9000us step10 for fraction of P2 timestamps falling inside TID8424 switch-in/out intervals and submission timestamps inside TID18084 intervals. Shift7060 gives both 100%; same 9232 unique receiver and 9233 producer switch-in intervals. Fixed assignment common feasible shift range [7053.4,7061.2]us; use 7057us (effective origin 5381046945.8us). This is empirical alignment, not independent ETL clock calibration. Associate most recent target ReadyThread no later than matched switch-in; require it follows previous switch-out and P1, and P2 is within run. 9231/9232 valid; record3366 excluded because latest ready precedes previous switch-out (preemption/dispatch pattern not unambiguous). All 1842 T12>300us include this one excluded. Percentiles below linear interpolation.

|Subset|Count|Mean T12 us|Mean P1→Ready us|Mean Ready→switch-in us|Mean switch-in→P2 us|
|---|---:|---:|---:|---:|---:|
|T12≤50us|3889|22.3132|3.1727|11.1540|7.9866|
|50<T12≤300us|3501|133.9760|7.9362|101.5318|24.5079|
|T12>300us|1841|433.7259|7.9563|376.7322|49.0373|

All valid Ready→switch-in P50/P95/P99/max 38/407/431.7/680us. Pearson T12 vs Ready→switch-in .994937 (part-whole association, not causal proof). Slow subset 1841/1841 dominated by Ready→switch-in, mean share86.86%, all target-ready events attributed to Idle PID0, 1753/1841 switch in from Idle (95.22%), PrevCState code2 1745/1841 (94.79%) vs 3037/3889 (78.09%) fast. These are context fields, not physical C-state residency/exit latency or proof of CPU starvation. Ready event CPU is emitting CPU, not necessarily target; do not infer migration. CSwitch WaitTime field is not substituted for computed interval. Selected data lack full other-thread/DPC/ISR/idle/clock events, stacks and exact I/O-completion marker. Ready→switch-in interval is observed event-to-event latency, not guaranteed pure runnable queue duration; may include deferred-ready/dispatch, interrupt/DPC, idle wake and other OS costs. No exact causal attribution. WPR perturbation possible. References https://learn.microsoft.com/en-us/windows-hardware/test/wpt/cpu-analysis and https://learn.microsoft.com/en-us/windows/win32/etw/readythread .

판정: 수신 ReadyThread→switch-in 구간에서 고지연의 약87% 발생. PCM 복사 및 커널 완료 자체를 최적화하거나 HIGH/인위적 CPU 부하를 적용할 근거 부족. Idle 관련성은 확인되나 C-state 인과 미확정. 사용자 현장 추가 추출/반복 시험 및 드라이버 재빌드 없이 이번 분석 종료. 구현자 판단으로 R5.2, 52frames, NORMAL, 7 credits, 기존 보호 유지. 추가 원인 연구는 실제 통합 요구 검증에 필요한 경우에 한해 제한; 기존 제품 소스 불변, 통합 승인 미완. 개인 프로세스 원자료 공개 등록하지 않음.
