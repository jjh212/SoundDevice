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

## 설계자 추가 확정 — 고음질 우선 연구, 미디어 결정 보류 (2026-12-11)

미디어는 업샘플링 OFF이므로 별도 취득 프레임 선정을 보류하고 고음질 연구에서 확보한 지표를 바탕으로 후속 결정한다. 미디어의 DSP 조합은 확정 상태 유지. 울트라·저지연 FIX 변경 금지.

고음질 목적함수: 지연시간보다 지터·디지털 노이즈·클럭 정확도/안정성을 우선한다. Bit-perfect 및 공급 연속성은 절대조건. P0/P1/P2 해당 경계의 전체 PCM 및 metadata/sequence 일치, 변형/누락/추가/중복/역순/디지털 공급 결함 0. 디지털 잔차는 비교 가능한 동일 PCM에서 0이어야 하며, 팝노이즈는 디지털 공급 결함에 한정한다. 공급 지터 P99/max, phase P-P, drift/ppm, 공급률, >2T 간격 및 장기 안정성을 실측 비교한다. CPU/메모리와 T01/T12/T02는 후순위 비용 지표로 보존. 동일 PCM의 공급 지터를 물리 DAC 샘플 클럭 지터 또는 아날로그 음질 차이로 해석하지 않는다. 기존 통합 승인 조건/전체 지연 상한을 임의 완화하지 않으며 고음질의 개별 수치 목표는 새로 확정하지 않았다.

## 고음질 후보 선별 (구현자 제안, 미확정)
| 후보 | frames@48k | 명목 주기 | 근거 |
|---|---:|---:|---|
| FIX 비교 기준 | 52 | 1.083333ms | 기존 R5.2/R6.x 실측 |
| A | 72 | 1.5ms | R3 72 60s drift .0618ms, phase1.3521ms, jitter .5619/.9807ms, >2T0 |
| B | 144 | 3ms | 초기 E02 180s P1 8640000/8640000 exact, T01 P50/P99/max5.9408/6.4603/7.0633ms; 현재 P1/P2 증거 아님 |
| C | 384 | 8ms | 기존 인수인계 탐색 범위 상단, 미실측 |

근거 [R3](R3_DESCENT_RESULT_KO.md), [누적 지표](evidence/FRAME_AXIS_60S.csv), [기존 3ms 실험](../../../experiments/E01_E02/20261210/3ms_results.csv), [인수인계](HANDOVER_20261211_KO.md). 동일 R5.2 기반/48k PCM16 stereo exclusive/event/NORMAL/credits7/worker0에서 72/144/384 각10초 선별 제안, 유망점만 60초 및 필요한 장기/실제 부하 확인. 기존 52 증거 재사용; 동등 비교에 필요할 때만 추가. 첫 필수 gate 실패 중단, exact negotiation, 전수 PCM/metadata/sequence/terminal/ETW/clock 확인. tester의 명시 프레임 허용목록과 driver의 synthetic slot observation 지원범위에 144/384가 없으므로 별도 연구 브랜치에서 최소 진단 연결 검토 선행; 진단 누락을 PASS로 바꾸지 않는다. 기존 16KiB payload/8-credit 계약 유지. 384 이후 확대는 품질 개선 추세가 실측되고 실제 계약·포맷 범위 내 가능할 때만 검토. 버퍼를 늘려도 품질이 개선되지 않으면 추가 확대 중단. 품질이 동등하면 낮은 자원 비용·지연 후보 우선. 10초는 선별이지 승인 아님. 미디어 프레임은 고음질 결과 후 결정. 신규 runner/빌드/현장 실측 없음.
