# HQ02-B 결과 — 4800 frames 탐색 상한 PCM PASS
[English](HQ02B_FRAME_SCREEN_RESULT.md)

2026-12-11 KST. [실험계획](https://github.com/jjh212/SoundDevice/blob/bd914a1f575016afc13b55a63bb2a4fc3e8cff18/docs/development/STEP05/HQ02B_FRAME_SCREEN_KO.md).
Source 685165646f13aa9c183a16daf8805594ee697f46; runner bd914a1f575016afc13b55a63bb2a4fc3e8cff18. ZIP STEP07_HQ02B_FrameScreen_20261211-151508_cc2e11f5.zip, 47602407 bytes, SHA256 7F898BF457FB496176CE770C0BF33D568551A227F1E6BAA93F7F85DBC22E1815. FileHashes.csv 79EEBC116AFC04DFD16943981DA93942574549C925B4082398467EE35FE9E44C (88/88 size/hash, manifest only extra). BuildIdentity B7A139EF51F8B1CCB21D6221A4374170FA680CA8E8609193BA97B17FD9154F1D; RunStatus 6B5F070ED36C8C15AC8F36BAE7259878C4EC8189D2B1C165A62C81F1EDE32F94; SourceBlobs F8DC3217239032B8984EA182B160B0594D82004CF36D7E26CC4644BC5FF909DE; TesterSourceBlobs 7FF1FC0163EAD3871B9DE862BC2BFA2A702C628075B51965C4BAF2CBB561B908; Trials 95D30279DD84AC14F5EA8E0EDB81BCB234BAFDB055244B6E4AAD1A0DAB8E2FF1; Context 99CD079FE053F679C54D895585482F6D6516273AB604BEDB4CF8B72200134576. BuildIdentity reports signed SYS 70718AE1DF6C889358077D4617E437E3D427C79AC356F9222467302404FAF1CC; unsigned SYS F5DE669989B851F8BD090AFA54F1784DB68C9FF34709A92CD7510E9945554552; INF D1BD8CD079346BAC22DE963C7523F636639D110AA35D3DA5D99F211BB036E401; CAT D69ACB7E3EB205343BDBFE90CD27C0DF80160D4942C4E22E4D9BC5FF62D7BE4A; tester 77EEF026515ED888F38E625379462E59B1D96A79D695530287B00247AC0F06CC.

48k PCM16 stereo exclusive/event, 1ms 선언, 19200B payload, NORMAL/7 credits/worker0, 각60초. 업로드 ZIP manifest 전수 검사 및 P2.bin 독립 합성 token 비교: 5769408/5769408 frames exact (각2880000 signal +4608/4800 zero tail); record_seq/first_frame 연속, P1/P2 QPC CSV 일치. 현장 P1/P2/synthetic gate2/2, 변형/누락/추가/metadata/sequence/중복/역순/gap/ETW loss/malformed/P0 mismatch/status missing/pending/inflight 모두0; terminal5/3, accepted=published. BoundaryStatus 각24 events, malformed/lost0, B13/53/54/55/56/57/58 모두0. P1 ETL 독립 decode 미수행. Device.cpp/StreamEngine.cpp 불변 보고, source map44 중 PcmDelivery.cpp/tester2 변경. 현장 build/sign/install 및 원제품 file/live endpoint recovery 성공 보고(loaded-memory attestation 아님).

|Frames|Records|Exact frames|Full signal intervals|Effective Hz|Drift ms|Error ppm|Phase P-P ms|Jitter P50/P95/P99/max ms|>2T|
|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
|3072|939|2884608|936|48000.1162663|-.145100|2.42221473457|.910000|.188600/.557300/.787800/.873900|0|
|4800|601|2884800|599|47999.9615359|.048000|-.8013349172|.782800|.161900/.474100/.587800/.659500|0|

|Frames|T01 P50/P99/max ms|T12 P50/P99/max ms|T02 P50/P99/max ms|Tester CPU% one-core|System busy%|Peak WS bytes|Max observed private bytes|
|---:|---|---|---|---:|---:|---:|---:|
|3072|127.887800/128.562100/128.703300|.061300/.444500/.648700|127.954400/128.616200/128.745500|.285448707|6.015701032|22994944|14086144|
|4800|199.871400/200.429500/200.512600|.068700/.210700/.455800|199.946100/200.503900/200.582100|.960141197|6.173047731|22933504|14266368|

T01/T02 signal-frame weighted, T12 all records, higher percentile. Phase full-signal packet P1 relative nominal. QPC10MHz; 소수점6자리 표현은 물리 ns 정확도 아님. 4800이 동일 용량 3072 대비 P99/max/phase/abs drift에서 우위, 지터 P99 .6/max1ms 선별 지향값 최초 동시 충족(60초 프레임 확대). CPU는 오히려 .285449→.960141%로 증가; 실제 thread wake 미계측, 패킷 횟수 감소를 CPU 감소로 대체 금지. 서로 다른 표본수936/599, 외부 부하 비통제, 순차 단일 시행, 진단 영향, 실제 DSD512 동시 미시험. Digital residual0은 PCM 값 일치, 물리 DAC jitter/noise 아님. 탐색 상한4800까지 성공, 추가 확대 금지(설계자 범위). 4800 유력 품질 후보, 1536/3072는 비용 대비 대안. 고음질 frame 확정 및 제품 승인 미완.

다음 HQ03: 4800 frames 고정, 19200B/8-credit cap/7 actual, 동일 clock/PCM/format/load/duration, 1ms 선언 기준과 상향 선언 비교. 10ms/50ms는 구현자 예비 후보(미확정); 실제 GetDevicePeriod 및 정확한 4800 협상 가능성 확인 후 선택, 계약 변경만의 영향 평가. 동일 frame 불가시 호환성 결과 분리. 1ms source 유지. 새로운 driver/build/실행 없음. 180초 및 실제 DSD512 부하 확인 후 결정. 울트라·저지연 FIX, 미디어 보류 유지.
