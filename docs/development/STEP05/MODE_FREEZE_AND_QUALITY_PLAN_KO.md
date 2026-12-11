# 울트라·저지연 FIX 및 4모드 확정 (2026-12-11)
[English](MODE_FREEZE_AND_QUALITY_PLAN.md) | 한국어

설계자 지시: 울트라·저지연 FIX, 미디어·고음질 모드 결정 및 고도화. 아래 DSP ON/OFF는 설계자 확정값이다. 모드별 활성화 정책은 SoundEngine/SoundProcessor 처리 영역이며 SoundDevice는 모든 모드에서 정의된 경계의 Bit-perfect PCM 공급만 담당한다. DSP/SRC/게인/물리 출력 신규 구현 금지. 기존 공유/독점 경로의 정확성 경계 유지. 모드 이름의 최종 표기는 고음질(High Quality).

| Mode / 모드 | Upsampling processing | EQ | Filter | Sound field | 48k frame reference |
|---|---|---|---|---|---|
| Ultra / 울트라 | OFF | OFF | OFF | OFF | 52 FIX |
| Low Latency / 저지연 | OFF | OFF | OFF | ON | 52 FIX |
| Media / 미디어 | OFF | ON | ON | ON | TBD |
| High Quality / 고음질 | ON | ON | ON | ON | TBD |

Frozen driver: 7b933bdb447f37055ef82d9d49b01ed0c0976ecb (R5.2), branch codex/fix-ultra-lowlatency-52-r52. SHA authoritative; do not advance frozen branch. Signed SYS B6ADACA3407A8CF8A8976F9DA960BE8646A0B5E03D89FEDE7C0892AFB420FE70, INF 96B9636CE745EA313A8572F1648F62357FF12711A12FA2D39B499DB98CDADF95, CAT BD24A7C65E11EA20D4FC677905538108DE2C73433DF99D6A4507BAB9832C6D43. R6.3 tester 517c6722aa15cd9c2731ca085bd98c90263e6b01 SHA256 35E525C96967A8636B6D7E326CF155637661C8FFEC776758AB1CDEDC8870976C, explicit NORMAL, worker0. 52 frames @48k PCM16 stereo = 1.083333ms nominal; guard 7500HNS, wake estimator cap4000HNS, EWMA1/8, T/8 debt repayment, 7 credits, Pro Audio/NORMAL, no artificial load.

R5.2 52 60s drift -.3846ms, phase4.9397ms, jitter P99/max .4839/1.2799ms, >2T2. R6.2 NORMAL 60s drift -.5546ms, phase4.0193ms, jitter .4859/.9529ms, >2T0, T02 P50/P99/max2.0832/2.7738/3.5080ms. R6.3 A1 10s T12 P50/P99/max .0058/.0384/.5323ms. R6.4 slow packets ReadyThread→switch-in mean376.73us (~86.9% of T12), empirical alignment, physical C-state cause unconfirmed. References R52_CLOCK_RESULT, R62_RECEIVER_RESULT, R63_LOAD52_RESULT, R64_TIMELINE_RESULT.

연구 기준 동결이며 원제품 f766e19df9a11219de8543c4594bd9d0513e76e5 변경, 제품 통합 승인, 릴리스가 아니다. 48k 이외 포맷에 52 frames 강제 금지. 다포맷/수명주기/DSD512 동시 부하 및 기존 통합 목표 미충족 항목은 별도 검증. 기존 독립 승인 규칙 유지. 52 하향/미세조정 연구 종료; HIGH 및 인위적 부하 채택 금지.

## 미디어·고음질 후보 선별 (구현자 제안, 미확정)
| 용도 | frames@48k | 명목 주기 | 근거 |
|---|---:|---:|---|
| 미디어 기준 후보 | 72 | 1.5ms | R3 72 60s drift .0618ms, phase1.3521ms, jitter .5619/.9807ms, >2T0 |
| 고음질 A | 144 | 3ms | 초기 E02 180s P1 8640000/8640000 exact, T01 P50/P99/max5.9408/6.4603/7.0633ms; 현재 P1/P2 증거 아님 |
| 고음질 B | 384 | 8ms | 기존 인수인계 탐색 범위 상단, 미실측 |

근거 [R3](R3_DESCENT_RESULT_KO.md), [누적 지표](evidence/FRAME_AXIS_60S.csv), [기존 3ms 실험](../../../experiments/E01_E02/20261210/3ms_results.csv), [인수인계](HANDOVER_20261211_KO.md). 상위 DSDPCM 2026-12-09 운용 정의의 Media 전체 지연 <100ms, Music 전체 지연 <1000ms와 SoundDevice 명목 주기/실측 T02를 구분. DSP 변경만으로 취득 frame 증가가 필수인 것은 아니다. 52 기준도 비교하며 개선 근거 없으면 더 큰 frame 채택 금지. 우선 동일 R5.2 driver/48k PCM16 stereo exclusive/event/NORMAL/credits7/worker0, 72/144/384 각10초 선별, 이후 유망 후보만 60초. 52 기존 증거 활용; 동등 비교 필요시 포함. 첫 필수 gate 실패 중단, 실측 exact negotiation, 전체 PCM/metadata/sequence/terminal/ETW/clock 확인. tester의 명시 프레임 허용목록과 driver의 synthetic slot observation 지원범위에 144/384가 없으므로 실행 준비 전 증거 gate 연결 검토 필수; 진단 누락을 PASS로 변경하지 않는다. 동결 브랜치 수정 금지, 필요한 변경만 별도 연구 브랜치에서 검토. 현재 실행 스크립트 미작성, 빌드/실측 미수행.

미디어 기존 통합 T01/T12/T02/지터 목표 유지. 고음질은 동일 Bit-perfect에서 지터 P99/max(.6/1ms 이하 지향), 위상 P-P, drift(ppm), 장기 연속성, >2T0, CPU/memory 및 실측 지연 비용 비교. 큰 프레임의 음질 개선이나 DAC 아날로그 지터 개선을 전제하지 않는다. 더 큰 후보의 실질적 안정성 우위 없으면 짧은 후보 우선. 기존 16KiB payload/8-credit 계약 유지. 10초는 선별이며 승인 아님. 신규 모드 프레임은 결과로 결정, 기존 승인 절차 유지.
