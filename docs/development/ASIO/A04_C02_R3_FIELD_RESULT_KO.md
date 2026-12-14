# ASIO A04 — C02 R3 클럭 회복 180초 실측 결과
[English](A04_C02_R3_FIELD_RESULT.md)

2026-12-14 KST · 구현자 · 기준 4bba20faf41cd4378f1a7c8fbb92606ec4ab2a6a · [C02 준비](A04_C02_R3_PREPARATION_KO.md) · [C01 결과](A04_C01_FIELD_RESULT_KO.md).
P01 PASS, R3 작동 확인, 성능 개선/회귀 혼재. 공급 안정성 우선 원칙으로 후속 rate 검증의 잠정 C02 후보 선택, 최종 채택·A04 승인 아님. C05 원본 및 A02/C03/WASAPI SYS/ABI v1 보존. 이번 원자료 검수에서 제품 변경 없음.

## 신원 및 증거
ASIO_A04_C02_20261214-173052_318b24a4.7z.001~003, 총141428496B, 제출 manifest 3/3 실제 SHA256 일치. 연결 archive libarchive 전체 추출: 1dir/27files(4 empty)/163855499B. 실제 보존 소스 C02 6/6, C01 4/4, C05 13/13 직접 재해시 일치. runner 63626791756024cf221b594c6d05a62d0b162a32810fa1922a736a0448d53066 일치. 바이너리 자체 미제출, 해시는 실행 기록; C01 consumer 재사용 기록 일치. SDK/제한 소스/바이너리/원 PCM 비공개. Windows 10.0.26300.0, VS18/MSVC19.51.36260.0/SDK10.0.28000.0, i9-10900K 10C/20T, Balanced, 추가 외부 부하 지정 없음/배경 부하 미통제. 17:30:52.1125671~17:34:08.6031433 KST. configure/build/R3ScheduleTest/H68 exit0, 오류0, warning20(14 C4324/4 C4996/2 LNK4104), 40 synthetic schedule test PASS. 등록 정리 확인 기록(직접 레지스트리 재조회 아님).

## P01 및 계측
48kHz PCM32LE stereo, actual H68/S68, sample type18, min32/max4096/preferred128/granularity1, createBuffers0, logical latency68, QPF10MHz, host PID8864/consumer16824, stop0/child0/normal terminal1/data write map denied1/fault0. 모든 127063 P0 generation/P1 block/P2 record/span의 연속성, half/position/frame/seq/epoch/proof/QPC 대응 및 순서 검증. 8640284f=69122272B P1/P2 raw 각각 500000f chunk로 전체 기준 token(uint32(frame*2654435761) XOR 0x62ed149b/0x93bde741) 대조 오류0, P1/P2 전량 byte exact, 변형/누락/중복/역순/비정상 중단0. 정상 180.0049716s, short tail 없음. C01과 같은 분석 코드 재사용: actual frame counts, P1 prefill/P2 prefill 및 short 제외 steady percentile, all gap >2T 및 max, jitter abs(gap-T), least squares cadence, phase relative first steady, weighted span latency excluding prefill, CPU QPC 차분/20 logical, 182 valid samples each. P1/P2 >2T indexed overlap C01 1/16, C02 4/12; P2-only 초과 15→8이나 worker/consumer 원인 분리는 아님. P1 steady 최소 gap .7347ms vs C01 .0008ms, T/2 미만205→0; prefill→first gap .1493ms는 steady 제외. T01 prefill 16.1463ms vs14.635ms. P2 최대 gap 이후 위상 복귀는 C01 .1327ms/5 subsequent intervals, C02 51.4651ms/40 subsequent intervals (최대 gap 직후 record 이후 경과, 이전 phase±.1ms; 추가 gate 아님). R3 counters는 보고된 실제 post-join 집계이며 packet별 debt trace는 없음. 최종 debt0은 순간 위상/지터0과 다름.

## 판단
P2 2T 초과16→12(-25%), 총 초과분 38.023867→12.273200ms(-67.7%), steady T/2 미만252→41(-83.7%), max8.435→6.5203ms(-22.7%), T02 max7.5047→5.4312ms(-27.6%). P1 2T1→4, P1 max phase1.989367→3.628867ms, 최대 P2 gap 후 위상 회복은 더 느림. P2 jitter p99 .573333→.645047ms(+12.5%), T02 p99 .0822→.0994ms(+20.9%), CPU .085934→.150603% (+.064669 percentage points; 전체 측정기 비용 포함). 클럭 회귀 ppm 개선, 명목 시각 보장 아님. C02 실제 R3 overdue211, repayment2357, peak3.3046ms, end0. 보호 및 장기 tail 개선과 P99/CPU/회복 시간 악화가 공존한다. 단일 관측/배경 부하 및 호스트 계측 변경의 교란 때문에 알고리즘 인과 및 일반 호스트 개선 확정 불가. P01만 성능 관문, P02~06 별도 수치 gate 없음. 후속 7 rate 대표 H=S(rate)에는 P2 심한 공급 간격·burst 감소를 우선하여 C02를 잠정 비교 기준으로 선택하되 최종 동결은 전 rate 및 수명주기 증거 후 판단. 기존 C01 48k 결과 보존, 불필요한 반복 없음; C05 원복 가능. 실제 일반 앱/A05, 교차점유/A06, 다른 계정/remote ACL, 포맷/부하/라이선스/배포 OPEN. A04 전체 승인 요청 전 잔여 시험 필요.

## 수치 및 신원
| Metric | C01 H68 (C05) | C02 R3 H68 |
|---|---:|---:|
| Acquisition s |180.0083439|180.0049716|
| P1/P2 frames each |8640488|8640284|
| P1 blocks/P2 records/spans each |127066|127063|
| P1/P2 steady gaps each |127064|127061|
| P01 |PASS|PASS|
| P1 >2T |1|4|
| P2 >2T |16|12|
| P1 sum excess over 2T ms |.094467|.556367|
| P2 sum excess over 2T ms |38.023867|12.273200|
| P1 steady gap <T/2 |205|0|
| P2 steady gap <T/2 |252|41|
| P1 gap p50/p95/p99/max ms |1.5373/1.6978/1.948737/2.9278|1.5080/1.8435/2.048340/3.0721|
| P2 gap p50/p95/p99/max ms |1.5349/1.7002/1.9501/8.4350|1.5068/1.8444/2.055340/6.5203|
| P1 absolute jitter p50/p95/p99/max ms |.182633/.418767/.564633/1.511133|.240433/.463733/.634633/1.655433|
| P2 absolute jitter p50/p95/p99/max ms |.184433/.420267/.573333/7.018333|.240133/.471733/.645047/5.103633|
| P1 fitted Hz / ppm |47999.952999/-.979193|47999.983541/-.342893|
| P2 fitted Hz / ppm |47999.942437/-1.199232|47999.981982/-.375378|
| P1 end / max absolute phase ms |.901267/1.989367|.781867/3.628867|
| P2 end / max absolute phase ms |.934367/7.798400|.787467/5.844733|
| P2 largest gap recovery to prior phase ±.1ms, elapsed / subsequent intervals |.1327ms/5|51.4651ms/40|
| T01 p50/p95/p99/max ms |.0001/.0006/.0009/.1258|.0002/.0009/.0012/.1087|
| T12 p50/p95/p99/max ms |.0096/.0686/.0816/7.5043|.0176/.0723/.0985/5.4304|
| T02 p50/p95/p99/max ms |.0097/.0691/.0822/7.5047|.0179/.0731/.0994/5.4312|
| Reblock residence proxy ms |0|0|
| Host CPU s |2.421875|4.453125|
| Consumer CPU s |.671875|.968750|
| Host CPU % all 20 logical |.067271|.123695|
| Consumer CPU % all 20 logical |.018662|.026909|
| Combined CPU % |.085934|.150603|
| Host WS/private sampled max MiB |105.84375/98.29297|106.53906/98.35938|
| Consumer WS/private sampled max MiB |95.73438/91.63672|95.76172/91.62891|

| R3 post-join counter | C02 |
|---|---:|
| planned/entries |127062/127062|
| overdue |211|
| extensions |18509|
| repayments |2357|
| repaid ticks / ms |3334669 / 333.4669|
| peak debt ticks / ms |33046 / 3.3046|
| end debt ticks / ms |0 / 0|
| max wake late ticks / ms |21510 / 2.1510|
| QPF |10000000|

| Evidence | SHA256 |
|---|---|
| .001 |e8e2a775e2ab5079ff46b6aa79c9033045019891ff6ae2d3e0a6fcbf21a50fca|
| .002 |79fb4227fb14aa6b805eab494dc9e0dc37efc80ce676af201e06b0fe099669c1|
| .003 |423e370f45c4e3c5745854d783420e1d08602ff5a858c3016a59a9b7fedea06e|
| Concatenated archive |aa55ca4770edb9cd28489107cf964f3da519cbf9af2a98c324fad96d6fe9ae1c|
| Context.txt |2ed6d71ca87926cecd1c7895236f69e26c984c82a873c05c0b6daf464469a261|
| Matrix.csv |ff14bf7c2f4e2f9c0249c7c697ea71f2484d6b7328fabada8551790e79cf28b5|
| SourceHashes.txt |c3bab6db6912819bd9bf05242213733dd09644138b5114c5ea3ed771abf39c74|
| BinaryHashes.txt |2055b5bc2def119d41285f681666608163050042cfdd10a06e4bf4d675979cb3|
| FrozenC01Hashes.txt |038702592195abac03f76681137a20b04c87e3603f45a39f753e4ea6bc406f0d|
| FrozenC05Hashes.txt |305f7634b896cc28cae7552ef7e3e344ed7703d4c77e0843e0c16a72a41b9051|
| R3Stats.txt |4cf0b90132b8cd88926bec6ffb79dfbbdc665e5ebcc94a452f20a76e40a0f572|
| P1.pcm/P2.pcm (identical) |51befa4a06b2a38e2e2eca519e48525c2a4e35ed89e83290d04a178e27bda9e2|
| P1.csv |aaf456e5e4c87ab54bd2429c6123a9d40500ce392a793e00184b9b5d90dbcafd|
| P2.csv |87fac3afb7965b581b24fe27cbbc3c9410b64fd07106496b3d061b4701985c47|
| SoundDeviceAsio.dll (reported) |870db04ced6973134354b31cc23fb62bb60d987e68b05163c54735f04db469bb|
| MeasureHost.exe (reported) |dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97|
| MeasureConsumer.exe (reported, C01 reused) |0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b|
| R3ScheduleTest.exe (reported) |f65bcf4b10f6424e158ac96b6df54d56016f0e4a696305e7c264bbf39be9c3e3|
