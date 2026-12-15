# SH02 — 공유 H32 공급 안정성 고도화 구현지시서
[English](SH02_H32_STABILITY_REFINEMENT_DIRECTIVE.md) · [H32 성공 기준](SH01_H32_BASELINE_REVIEW_KO.md) · [ASIO 성공 정책](../ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md)

2026-12-16 KST · 독립 검증자 · 설계자 진행 승인. 목표 H32/0.5ms/S=H 고정. 기존 8/8 P01 성공 정책 및 68f/독점 Golden 보호. 적응형 x/H 신규 연구는 아직 착수하지 않는다.

## 1. 고정 기준 및 목표
rc.5 제품 0ba791e890bb8932166fc3f109b17d88a3dcabab 기반. SH01 누적 성공 관측 rc.2 6조건, rc.3 88200/59, rc.5 44100/29. 각 30초의 합산 P1/P2 >2T 4325/9468, P2 short8951, P2 jitter P99 .740566~.789300ms, 최종 내부 부채 전 조건0. 모든 기존 신원과 실패 이력 보존. P01 exact/정상 연속 공급 절대조건, P02~06 전수 실측·비교. >2T/short 개선 우선, 지터·시간축·T12·CPU/메모리 종합 판단. 새 수치 합격 관문 없음. 기존 관측은 세 바이너리이며 동일 최종 바이너리 결과 아님.

## 2. 기존 자료 분석과 후보 선정
검증자 실제 소스 감사(2026-12-16, 위 rc.5): StreamEngine.cpp L764–835 R3 rational nominal, overdue B53, B54 temporary extension, safe floor, healthy repayment T/8 및 88200/59 T/4, EWMA cap min(T/2,500us), 실제 lead 추가 cap T/8 및 slack/2. L580–650 refill 보호 및 one-defer/slot generation, guard 제외 EWMA 학습. PcmDelivery.cpp L869–1035 실제 P1 QPC는 승인된 record에서 P1 ETW trace/credit retrieval/mapped copy/CompleteOwned 이전, P2는 소비자 관측 경계. P2 gap-P1 gap은 동일 인접 record의 T12 변화량이다. 단순 gap 건수 차이는 병목 구간이나 인과를 확정하지 않는다.
구현자는 기존 Full/Review 원자료에서 동일 epoch/record_seq/frame의 P1/P2 QPC를 대응, P1 >2T가 P2에 전달된 건수/추가 P2 >2T/상쇄 및 short 분리, T12 변화·ETW/copy/completion·receiver dequeue/credit·스풀 기록·timer wake/notify/refill/debt 관계를 실제 증거로 분석한다. 관측 가능한 구간과 미측정 구간 구별. 전체 raw 재제출/동일 기준 재실행 금지. 기존 ASIO v1.1.0 정책: 44100/29 preventive500us/T/4, 192000/128 및384000/256 debt-only500us/T/8 성공, 48/88.2 preventive 확대 미채택. ASIO와 ACX callback 계약 차이를 존중하며 수치/코드를 무조건 이식하지 않는다.
우선 검토할 단일 안정성 후보: 현재 R3의 건강한 nonoverdue/returned/lead-enabled 조건에서 부채가 남아 있는 경우에만 기존 EWMA 범위와 안전 slack/2 내에서 실제 lead의 추가 T/8 상한을 완화(최대 기존 min(T/2,500us)); 부채 없는 경우 기존 T/8. 실제 코드 및 원자료가 타이머 선행량 제한의 병목을 지지할 때만 채택한다. 기존 T/x, 안전 floor, refill/one-defer, debt 계산, EWMA 학습·guard, notify/slot 보호 변경 금지. 근거가 P2 전달 지연에 집중되면 이 wake 후보 대신 기존 검증된 전달 기술에서 직접 근거 있는 최소 수정 1개를 선정한다. 증거가 없으면 임의 수정/실측 대신 분석 결과와 가장 작은 검증 필요 범위를 보고한다. 단일 후보 선정 이유·제외 이유·예상 목적함수와 실제 변경 경계를 명시. P1/P2 경로를 동시에 추측 수정하거나 P2 관측시각/측정 경계를 이동하여 개선을 가장하지 않는다. 소비자 재생 버퍼, PCM 가공, H 확대·rechunk·새 queue 구조 금지. 공유/독점의 실제 분리 가능 여부를 소스로 확인; RAW를 공유 판별자로 사용 금지. 동일 R3 코드의 독점 영향 가능 시 별도 후보로만 격리하고 독점 Golden 승격 금지.

## 3. FIFO 성공 계약 제품 반영
rc.5의 FIFO0/Delay0은 synthetic-trace override 내부의 검증된 nonoffload RAW PCM16 stereo44100/H29/2×116B 및 MDL/source 조건에만 존재한다. 최소 변경으로 해당 실제 형식/할당/RAW 조건을 trace/nontrace 공통 반환 경로로 옮기고 진단만 조건부로 유지한다. 현재 DescribeDelivery/diagMode가 trace 전용이므로 필요 시 실제 stream creation에서 RAW 여부를 작은 공통 상태로 보존하며 진단 필드 의존 금지. GetHWLatency 선언/정의의 빌드 조건, 실제 allocation 후 source 상태 및 m_H32Source 유효성, lifecycle 및 capture/offload 보호 확인. 일반 빌드와 계측 빌드의 동일 판정 코드 증명, 두 빌드 컴파일 확인(현장 서명·설치는 계측 후보 1회). 기존 rc.5 predicate 확대, 공통 base128 반환 일괄 수정 금지. FIFO 변경과 안정성 후보의 diff/근거는 구분하고 44100 성능 개선을 단일 원인으로 단정하지 않는다. 일반 제품 런타임/최종 통합 검증은 별도 유지. 제품 변경은 구현자가 수행.

## 4. 통합 실측
선정된 안정성 수정이 H32 공통 분기를 변경하면 새로운 후보 8개 주파수(44100/29 PCM16 explicit MATCH_FORMAT=1, 나머지 기존 실제 float32 stereo, 48000/32·88200/59·96000/64·176400/118·192000/128·352800/235·384000/256), 각 정상30초, 총240초 관측을 한 실행기에서 자동 순차 실행. 범위가 실제로 일부 조건에만 한정되면 그 조건 및 FIFO 제품 반영 확인에 필요한 44100만, 나머지 기존 증거 재사용. 후보가 동일 기존 소스라면 반복하지 않는다. 한 후보, 명령1회, 필요한 빌드·기존 인증서 서명·설치1회, 동일 host/tester/credit/priority/측정 경계·자극, 자동 종료/복구/압축. 44.1 actual B85/format/H 및 나머지 기존 형식 일치 확인. P01 exact/연속·terminal·복구, 실제 H=S, B63/B67/B68, P1/P2 P02~06 및 원인 분석 집계. P0 미입증 T01/T02 NOT_MEASURED. 실패·회귀를 보존하고 P01 미달 후보 미채택, 기존 성공 조건 유지. 개선 없는 조건을 강제 채택하지 않는다. 동일 성공 실험 반복, 48/64계열, 독점 반복, 외부 부하, 사용자 타이밍/중간 승인/새 합격관문 금지.
한영 결과서와 실제 diff·후보/기준 신원, 실측 및 복구 기록, native7z -t7z -v400m Full/Review SHA256. 원자료 비공개. 검증자 접근 제한은 실제 확인 범위에 명시. Golden 및 적응형 x/H 착수는 독립 판정 이후.
