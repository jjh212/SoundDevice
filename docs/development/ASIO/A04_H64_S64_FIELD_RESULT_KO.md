# ASIO A04 — H64/S64 48kHz 180초 실측 결과 및 잔여 7rate 실행 준비
[English](A04_H64_S64_FIELD_RESULT.md)

2026-12-15 KST · 구현자 · [지시서](A04_H64_S64_DIRECTIVE_KO.md) · [시험 준비](A04_H64_S64_FIELD_PREPARATION_KO.md) · [C04 비교 기준](A04_C04_FINAL_COMPARISON_RESULT_KO.md).

## 1. 실제 증거 검수
ASIO_A04_H64_S64_20261215-124643_35c955a0: 양쪽 archive SHA256 직접 일치, libarchive 전량 추출 성공; full 31파일, manifest 30/30 크기·SHA256 일치, Review 공통 manifest 대상 파일 28/28 byte 동일. 후보 로컬 14개 소스 해시와 현장 기록 일치. 현장 NewTestBinaryHashes의 바이너리 신원은 현장 기록이며 바이너리 원본 미제출. Configure/BuildTests/R3ScheduleTest 모두 exit0, alignment/strcpy/export 경고 존재, 오류 없음. 임시 등록 정리 확인 기록. Windows10.0.26300.0, Balanced, 20 logical, 추가 외부 부하 없음(실제 배경 미통제). 48kHz 실제 H=S64, PCM32LE stereo sample type18, min32/max4096/preferred128/granularity1 유지, createBuffers0. 실제 취득180.0126235초, QPF10MHz.

P01 PASS: 실제 P0 generation/half/position, P1 generation/half/first_frame/proof/QPC 및 P2 seq/epoch/first_frame/flags, span generation/offset/frames/proof/QPC 전수 확인. 135011 blocks/records/spans; 모두 64f, 1 span, offset0, short tail 없음. P1/P2 raw 각각 69125632B 및 독립 결정적 token reference 전량 직접 대조 exact 8640704f, 누락/변조/중복/역순0, stop0/child0/fault0/terminal1/normal1, read-only data mapping 기록. P0 별도 raw 없음, 생성 메타 및 결정적 신호로 비교. P1 steady observed 47999.859076f/s(99.999706%), P2 47999.863849f/s. 시간축 미달 없음. Reblocking residence proxy 0은 한 span이므로 성립, worker/소비자 전달 지연 0 의미 아님.

## 2. P01~06 비교
기존 C04는 기록값 재사용(원자료 이번 재검수 아님). 동일 명시적 동기 호스트 소스, S64 변경으로 신규 DLL/측정기 재빌드. prefill 제외 steady jitter/phase/fit 및 latency, 전체 gap >2T/max. 각 H/S의 명목 주기 기준. CPU 측정기 포함, 182 valid samples/process. 단일 관측 및 배경 미통제.
| Metric | C04 H64/S68 | C04 H68/S68 | H64/S64 |
|---|---:|---:|---:|
| P01 | PASS | PASS | PASS |
| Acquisition s |180.0073601|180.0077401|180.0126235|
| P0/P1/P2 exact frames |8640448|8640420|8640704|
| P1/P2 blocks/records |135007/127066|127065/127065|135011/135011|
| P1 gaps >2T |13|6|3|
| P2 gaps >2T |1765|29|6|
| P1 max gap ms |2.8821|3.7342|2.8474|
| P2 max gap ms |10.2562|10.5689|3.9457|
| P1 abs jitter P99 ms |.536367|.535892|.658559|
| P2 abs jitter P99 ms |1.602033|.543871|.668267|
| P1 fitted Hz |47999.968989|47999.974650|47999.991026|
| P2 fitted Hz |47999.965167|47999.970233|47999.990566|
| P1 peak abs phase ms |3.225367|2.550267|3.296333|
| P2 peak abs phase ms |8.311500|9.242267|3.282433|
| T01 P99 ms |.0008|.0008|.0011|
| T12 P99 ms |1.8145|.0795|.0936|
| T02 P99 ms |1.8147|.0801|.0943|
| T02 max ms |10.2681|9.0705|2.8376|
| Reblock residence P99 ms |1.7856|0|0|
| Peak debt ms |2.5024|1.8456|2.4566|
| Final debt ms |0|0|0|
| Combined CPU % /20 logical |.072046|.067705|.138445|
| Host sampled WS/private max MiB |105.89453/98.33594|105.89063/98.30078|106.56641/98.36719|
| Consumer sampled WS/private max MiB |95.75781/91.62500|95.76172/91.63281|97.04297/92.43750|

신규 P2 >2T는 29→6(-79.3%), max gap 10.5689→3.9457ms(-62.7%), T02 max9.0705→2.8376ms; H64/S68 대비 reblock residence 제거. H68/S68 대비 jitter P99 .543871→.668267ms(+22.9%), T02 P99 .0801→.0943ms(+17.7%), CPU .067705→.138445%(+104.5%) 악화. P1 jitter도 악화. 공급 간격 tail 개선, 지터/자원 개선 주장 금지. P1/P2 <T/2 steady 0/58; >2T excess sum .2451/3.7452ms. P1/P2 end phase .5285/.5106ms. R3 planned/entries135010/135010, overdue683, extensions23706, repayments4590, repaid5263448ticks, peak24566/end0/max wake late19224ticks. P01 단일 성능 관문 충족, 다른 수치는 관측 비교. 원인 분리 없는 스케줄러 변경 금지.

## 3. 계속 진행
48kHz P01 통과로 신규 DLL 및 측정기 동결, 잔여 7rate 각180초 H=S 59/118/128/235/256/470/512. Run_ASIO_A04_S64_Rates.ps1은 실제 성공 후보 경로 및 3개 바이너리/14개 소스 해시 확인, 기존 시험기·임시 COM 등록·실패 보존·400MiB native 7z full/review 재사용, 새 빌드/48k 재시험 없음. Windows PowerShell 구문 및 새 실행 미확인; 이전 실행기 기반 정적 변경. 원자료 보존 및 OutputRoot 다른 볼륨 선택 가능. PCM 두 파일 합계 명목 3,840,480,000B; 원자료/압축/Review 포함 10GiB 여유 권장, 이전 여유 8,104,325,120B 기록. 추가 승인 관문 없음. 실제 부하 및 변경 영향 포맷/수명주기/H!=S/tail/fault 회귀 잔여. A04 완료 승인 아님. 기존 C03 H68 및 WASAPI 제품 보존. 원자료/제한 소스/바이너리 비공개.

| Artifact | SHA256 |
|---|---|
| Full .7z.001 (141644433 B) |8d37d8252398e1ed99997253762ef0b0471ca1b80854a77eb303654860ab4f03|
| Review .7z.001 (3340256 B) |97e0a7a894cfbd60222871b49c195f4135447f3f72cf6d7c90fb4e5a6420b722|
| P1.pcm = P2.pcm |973a5dd3b2d3ca523ef75cc671a05b7c5ee93ff2e34af52eae3ecd74e7fc68ee|
| Candidate DLL |c1c3b1e9f8e774e9ed98d631b82b23a8d2fbc17f83ee95cd88027a7c9848d16e|
| MeasureHost.exe |4bea299aea9a1182b3175b63363acd4df8af37f49fbe811e414182df8484db91|
| MeasureConsumer.exe |733852058cff2fafb3968c66ca63bfa9130c16cb02ef743456c794cda4069335|
| First runner |15a6b45e682fd0dd50fcc59c54a29caf4e847f357f731da5b17b6aa6295120b5|
| Remaining-rate runner |7fe863a8f90e47aa43b5150eff0347237e8764e9f1030e4752a47eaec8b89a38|
