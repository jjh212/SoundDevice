# R6.3 — 52 frames 시스템 부하 가설 선별
[English](R63_LOAD52.md) | 한국어

2026-12-11 KST. 52 frames, Bit-perfect 절대조건. R6.1/R6.2 현장 ZIP (SHA256 07FA9E71F1DD71FEFBAEE2C2B92BAD9009A7FDE4AE10A5E749FD8DC43583FF53 / 3497FCD7BCAA7468D272025AEA4A096B54B1A89CC0270B0DB79468D0D29BCAA3) 재분석. 각 첫 P1 QPC를 t=0, 0≤t<60 구간 P2_observations의 T12=(p2_qpc−p1_qpc)/freq, P50/P99 선형 보간, B58 Boundary QPC 결합, Resources 연속 차분 (process CPU / elapsed, system busy=1−idle/(kernel+user)), 해당 구간 끝 시각 기준 표본 산술평균. 5초 48구간 Pearson: T12>.3ms 비율 vs B58/record +.976545, test CPU +.801702, system busy −.849619. 표는 30초 구간. CPU는 커널 단독 비용 아님.
|Trial|First 30s T12 P50/P99 ms|T12>.3ms %|B58 count|Test CPU one core %|System CPU %|
|---|---|---:|---:|---:|---:|
|R6.1 NORMAL #1|.0746/.468316|31.8817|7267|7.3778|4.4886|
|R6.1 HIGH #2|.0364/.373008|1.3686|1198|1.5073|7.9023|
|R6.2 HIGH #1|.0817/.498008|33.2322|7716|7.2158|3.9311|
|R6.2 NORMAL #2|.0347/.0848|0|1573|1.8306|9.6692|

|Trial|Last 30s T12 P50/P99 ms|T12>.3ms %|B58 count|Test CPU one core %|System CPU %|
|---|---|---:|---:|---:|---:|
|R6.1 NORMAL #1|.0786/.46415|33.1480|7347|6.7664|4.1369|
|R6.1 HIGH #2|.053/.5136|26.6864|6181|5.2576|5.1020|
|R6.2 HIGH #1|.0834/.509027|34.5443|8026|6.4026|4.0679|
|R6.2 NORMAL #2|.0369/.4583|18.3873|5285|4.2161|6.6198|

상관은 인과가 아님. Windows 균형 조정, i9-10900K 10C20T, OS26300, 실제 C-state/코어 스케줄링/타이머 due-to-callback 및 외부 부하 증거 미수집. CPU idle exit 가설은 https://learn.microsoft.com/en-us/windows-hardware/test/wpt/cpu-analysis 참고. 첫/두번째 차이의 원인 단정 금지.

후보: tester 517c6722aa15cd9c2731ca085bd98c90263e6b01에서 기존 load worker의 52-frame 진단 옵션 허용 조건 한 곳 수정. 기존 load worker 1개 일반 우선순위, 종료 시 join, 기존 0/1 범위 유지. 신규 부하 구현, 제품 busy loop, 전원/BIOS/affinity/전역 우선순위 변경 금지. 드라이버 R5.2 정확 바이너리 재사용, user build 1회, driver build/sign 0회. 48k PCM16 stereo exclusive/event, 52 frames, NORMAL/Pro Audio, credits7. 0→1→0 worker, 각10초, 최초 gate 실패 즉시 중단. 동일 영상 별도 출력 연속 재생 요청, 외부 부하 통제 불가. 실제 load_threads 및 resource_counters_valid 확인. PCM/metadata/sequence exact, 변형/누락/추가/중복/역순/slot collision/ETW loss 0, 정상 종료 및 clock 증거 필수. 기존 원제품 복구 유지. 1 worker에서 두 0 worker 조건 모두 대비 T12 P99/late fraction/B58 개선 및 실제 system CPU 상승 여부 확인, drift/phase/jitter/T01/T02 회귀 기록. 부하 포함 process CPU는 비용 직접 비교 불가. 10초 단일 ABA는 선별뿐, 60초 목표 합격·C-state 인과·제품 채택 증거 아님. 부하 인위적 유지 자체는 제품 개선으로 채택 금지. 양 기준이 이미 저지연이거나 부하 차이 불충분하면 HOLD, 반복 파라미터 변경 금지. 실측 미완.
