# 적응형 공급 개발의 기준 변수표

## 개발 순서와 Git 관리

설계자 확정 순서는 **① 네 모드의 32f 기준 시험 통과 근거 확인 → ② 기존 고도화 변수 정리 → ③ 정리한 변수를 바탕으로 적응형 T/x 및 자동 조절 로직 개발 → ④ 새 로직 시험**이다. 이 문서는 ②의 기준 기록이다.

개발 일정, 상태, 실험, 시험, 구현, 검증 및 판단 근거를 원격 Git에 기록한다. 검토와 인계에는 고정 커밋을 사용하고 사용자에게 로컬 경로나 파일 제출을 작업 전제로 요구하지 않는다. 비공개 ASIO 소스와 비공개 시험 자료는 승인된 비공개 원격 Git에 기록하고 공개 문서에는 공개가 허용된 신원과 결과를 연결한다.

32f 기준은 48 kHz에서 최소 32f, 주파수별 비례 증감, 실제 호스트 협상 H에 대해 S=H다. ASIO와 WASAPI 독점의 H32 성공, 두 공유 라우팅이 사용하는 SH01 공통 엔진 8주파수 누적 성공, SH03 48 kHz/32f 단일 성공을 계승한다. 기존 자료에서 Windows 기본 출력 상속 자체의 8주파수 개별 성적서는 확인되지 않았다. 공통 엔진 결과는 확인된 범위대로 인용한다. [32f 기존 통과 근거](https://github.com/jjh212/SoundDevice/blob/c4b970612d2f506cce5f0f76751f4cff90ffbaa2/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md)

## 모드별 적용값

| 모드 | 회수량 T/x | 선행 예약 기준 | 고정 근거 |
|---|---|---|---|
| ASIO | 기본 T/8. 실제 44.1 kHz/29f에 T/4 | 44.1/29 예방적 확대, 192/128 및 384/256은 부채가 있을 때 확대. 세 조건의 채택표에 500 µs 상한이 기록돼 있다. 나머지는 기존 기준 정책을 계승 | [ASIO v1.1.0 채택표와 시험 결과](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md) |
| WASAPI 독점 | R3 T/8. 실제 적용량은 남은 부채 및 안전 여유로 제한 | 건강한 notify, 반환 관측, 기한 초과 없음, 선행 활성 상태에서만 적용. EWMA, min(T/2, 500 µs), T/8, slack/2의 최솟값 | [R3 회수·예약 소스](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L764) · [R3 8/8 독립 검증](https://github.com/jjh212/SoundDevice/blob/15514966ed6ff2190f9ecb72d9768580bca343f4/docs/development/ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE_KO.md) |
| WASAPI 앱 공유 / Windows 기본 출력 공유 | 공통 공급 경로 기본 T/8. 실제 88.2 kHz/59f 회수 T/4 | 공통 기준의 lead 상한 T/8과 안전 여유를 유지한다. SH02의 384/256 확대 성공 관측은 이력에 있으며 R2 재현 결과를 반영해 채택 기준에서 제외됐다 | [공유 회수·예약 소스](https://github.com/jjh212/SoundDevice/blob/277573779fe0a0fab1560ccfd28f4319241c65ad/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L764) · [SH03 기준 정정](https://github.com/jjh212/SoundDevice/blob/d64e6c736bd0ad1fa8d218361290e67dcf264f7f/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_DIRECTIVE_KO.md) |

WASAPI에서 위 상한은 현재 코드의 회수 정수 산술을 설명한다. ASIO 표는 공개 GitHub의 채택·시험 문서에서 확인한 범위다. 새 ASIO 구현에서 참조하는 함수, 실제 적용 단위, SDK·빌드 입력은 승인된 비공개 원격 Git의 고정 커밋과 연결한다.

## 자동 조절 설계에 넘길 변수와 경계

| 구분 | 변수·상태 | 기존 코드 및 실제 의미 |
|---|---|---|
| 입력 | 실제 Fs, H, T=H/Fs, 이전 예정 및 실제 통지 시각 | 요청값과 협상값을 각각 기록한다. 계산 시간 단위와 반올림은 모드별 성공 코드 정의를 따른다. |
| 입력 | 실제 기한 초과, 내부 남은 부채, 일시 안전 연장 | WASAPI B53은 실제 overdue와 T를 부채로 적립한다. B54는 안전상 기한 연장이라 부채에 더하지 않는다. B55는 실회수, B67/B68은 종료/피크 증거다. |
| 입력 | notify 건강 여부, 정상 반환, refill 및 generation, 안전 slack | 유효한 반환과 같은 generation에서만 해당 제어를 평가한다. WASAPI refill 지연은 generation당 최대 1회인 기존 보호 경계를 계승한다. |
| 입력 | 타이머 초과 추정치 | WASAPI H32는 유효 표본에서 EWMA 기존값 7/8·새 표본 1/8, 상한 min(T/2, 500 µs), lead 활성 T/8 이상·비활성 T/16 이하를 사용한다. 실패 시 추정치와 lead 상태를 초기화하는 기존 분기를 계승한다. |
| 조절 후보 | 회수계수 x, lead 적용 및 상한 | 우선 조절 후보로 기록한다. 각 조절값의 적용 조건, 기존 고정 성공 정책으로 복귀하는 조건과 결과 기록을 설계에 포함한다. |
| 고정 제약 | S=H, P01 무손실·연속·정상 종료, 회수용 안전 여유, floor/guard, 소유권 및 ABI | WASAPI R3의 안전 간격과 unhealthy 재예약 보호를 유지한다. FIFO 선언의 정확성은 장치 계약에 속한다. |
| 비교 지표 | P02~P06, 피크·종료 부채, P1/P2 간격, short, T12, CPU·메모리 | 측정 지표를 회수계수와 혼동하지 않는다. P0 대응이 없는 T01/T02는 미측정으로 기록한다. SH03 전달 경계는 원인 분석 근거로 계승한다. |

[R3 타이머·refill 원본](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L574) · [R3 시간축·회수 원본](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L764) · [초기 고도화 요소 관리대장](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/SUPPLY_REFINEMENT_ELEMENT_REGISTRY_KO.md) · [SH03 독립 검증](https://github.com/jjh212/SoundDevice/blob/2ddfc92a69c9621b0715479323fec71580694f70/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md)

## ③·④ 인계 조건

③은 위 모드별 고정 기준을 대조군으로 삼는다. 구현 전에 관찰값, 조절 출력, 적용·중단·복귀 조건을 Git에 명시한다. 소스 범위와 실제 제어값은 고정 커밋에서 재현 가능해야 한다. ④는 기존 성공 자료를 대조 근거로 사용하고 적응형 구현이 추가한 동작을 검증한다. 별도의 성능 수치 합격 관문은 추가하지 않는다.
