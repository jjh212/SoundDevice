# STEP08 — T01 180초 독립 관측·자유 포맷 전환·팝/틱 검증 통합 실험 설계안
[English](T01_LIVE180_STABILITY_PLAN.md)

2026-12-13 KST. 구현자 제출안(제품/시험기 구현 변경 없음, 실측 승인 또는 PASS 아님).
근거: [검증자 개정 지시서](https://github.com/jjh212/SoundDevice/blob/ea17b00e615aae1b4611bfa531aae5ebc5a35bf0/docs/development/STEP08/START_T01_DIRECTIVE_KO.md), 설계자 직접 요구(재생 유무 무관 180초 유지, ESC 종료 및 부분 결과 보존, 취득 실패 기록 후 계속), [기존 결과](T01_RESULT_KO.md). T01 우선; T02~T08 기존 승인 범위 유지. 별도 전수 조합/추가 승인 관문 없음.

## 1. 인수 실측 및 해결 우선순위
원본 ZIP STEP08_T01_Live180_20261213-181009_21ed5c97.zip SHA256 6F7213772CFD969AD602AB834C2B99FC712148ED5941E6F6A6E06EC41A516E1A, Review SHA256 5E7EBA8DFF644B94FD488FB90D131A1A0A4C0159422E842EF8163E246E37B21A: Transfer와 일치. 원본 190 entries, manifest 189/189 크기·해시 일치. Review 183 entries, 공통 182/182 바이트 일치; Review 전용 RawArchiveIdentity.txt, 원본 전용 P1.etl/P2.bin 8개. 원음 및 원자료는 GitHub에 올리지 않는다. 본 검사는 아카이브 무결성과 기존 계측 결과 확인이며 ETL 독립 재디코딩/팝 분석은 아직 수행하지 않았다.
제품 후보 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0, 실제 파일 SHA256 5E1EEF88CBF9CF3EFEB6C913E0CAC6CC96E4ED37701CE1F2B4EA3ADB3EDDF380 (SigningIdentity), 관측기 ced3ed981454858709c72c882553478f482d381a, EXE SHA256 8C8040C7570CFA108D6478A1A52CD9BBFE71D670935936192626D1AB1824A35E. 기존 독점 68f 기준 1cc792f2c234e2e0985143571127f1b17b3d6677 유지.

| epoch | 실제 P1/P2 PCM | 실제 packet | 일치 프레임 | P01 | P2 jitter P99 | T12 P99 |
|---|---|---:|---:|---|---:|---:|
| 1 | 16/48 stereo integer | 480f | 816960 | PASS | 0.6669ms | 0.296ms |
| 2 | 24/48 stereo integer | 480f | 578880 | PASS | 0.7559ms | 0.4459ms |
| 3 | 미수신; 사용자 32/48 선택 | P1 미발행, 경계 3840B/8B align | 0 | FAIL_OR_UNPROVEN | 미측정 | 미측정 |

epoch1/2 P1/P2 >2T 0. 실제 480f=10ms(68f=1.416667ms 기준과 다름); Windows GetMixFormat은 두 epoch 모두 32bit float/48kHz, default period 10ms. 공유 엔진/ACX 실제 협상 차이 조사, 68f 달성 주장 금지, 강제 변환/협상 금지. 첫 전환 QPC 주파수 10MHz, 통지→이전 마지막 P2 -15.0059ms, 통지→새 첫 P2 164.0051ms, P2 간격 179.0110ms, P1 간격 179.0429ms, 새 ARM→첫 P2 1.4118ms. 부호 유지, 실제 STOP 실행 시각이나 가청 무음 길이 아님. 두 번째 통지 29.2952s, 새 PCM 없음; 32/48 실제 협상은 미입증. epoch3 reason=6(ReasonSubmissionInvalid), B31=1, STATUS_DATA_ERROR 0xC000003E, slot0 invalid/packet0, 앞선 slot1 제출 기록. 제출/소비 generation 및 초기 slot 순서 추적 필요; 32bit 자체 결함 또는 정확한 원인으로 확정하지 않는다. 전체 관측 29.5194s/180s, 관측기 오류 종료가 별도 결함. 이후 24/384 변경은 관측 밖. 복구 기존 INF/SYS 확인 및 144072/144072 PCM PASS, 저널 해제, 재부팅/장치 restart 없이 복구 성공, 기본 포맷/라우팅 차이 기록; 재부팅 요청 자체 해소/로드 메모리 신원 미입증. 전체 T01 FAIL_OR_UNPROVEN.

우선순위: (1) 관측기 독립 시간·오류 지속·저장 안정화, (2) 동일 서명 후보로 실제 B31 경계 재현/원인 분리, (3) 증거로 필요한 경우만 제품 최소 수정, 기존 독점 성공 경로 회귀 확인. 측정기 개선만으로 제품 PASS 처리 금지. 팝/틱 사후 분석은 같은 관측에서 수행.

## 2. 단일 현장 실험
T01 한 번 최대 180초 wall-clock, 준비 무제한. 기존 후보 서명 패키지/인증서 재사용, 제품 재빌드/재서명 없음(실제 제품 수정 필요 시 별도 해당 후보만). 사용자 작업: 단일 관리자 PowerShell 명령 → 필요한 경우 기본 출력 Sound Device, Chrome 기본 상속 및 초기 포맷 선택 → 재생 여부와 무관 Enter → 180초 자유 조작 또는 콘솔에 포커스 두고 ESC → 현재까지 자동 저장/압축, 필요한 복구. 시험 내내 앱 재생/일시정지/정지/재개 및 비트 심도·샘플레이트 개별/동시/연속 변경 허용. 시각/순서/횟수/간격 강제 없음. 실패했던 32/48 및 24/384 재확인은 권장일 뿐 필수 순서 아님. 실제 미발생 변경·미지원·미적용 별도 표시. 시험 중 드라이버 재설치 금지. 안전상 실제 장치 장애나 보호 콘텐츠에서 PCM 취득은 차단하되 관측/로그는 지속 가능한 한 유지.

## 3. 관측기 구조 및 종료 계약
독립 supervisor monotonic QPC timer + ESC input, worker 취득 + writer/후처리 분리. 시간축 t0=Enter 후 관측 개시, deadline=t0+180s; 공급 시작/재연결과 무관. ESC는 정상 사용자 종료(EARLY_STOP), ESC QPC까지의 관측 기록 보존; 취득 worker의 정상 STOP/drain 및 종료 이후 레코드는 tail로 분리, 관측 범위를 늘리지 않음. ESC/시간 종료는 시험 완료 상태와 별개로 P01/호환성 판정을 보존한다. 치명적 프로세스/시스템 장애만 예외, 부분 증거 보존, ABORTED/UNPROVEN; 장치/취득 오류로 supervisor를 종료하지 않는다.
- 상태: WAIT_SOURCE / ARMING / CAPTURING / TRANSITION / NO_PCM / CAPTURE_FAULT / RECONNECTING / STOPPING / SAVED. 1초 단위 콘솔 갱신(제안 구현값, 합격 기준 아님): 경과/잔여, 실제 포맷(미수신은 UNKNOWN, 직전값 별도), 실제 frames, 누적 P1/P2, 오류/재연결 횟수, 최근 전환 및 공급 공백, ESC 안내. 실시간 P01 검증 전에는 PENDING 표시.
- worker: 동일 시간축으로 epoch/attempt 번호, ARM/첫 패킷/마지막 패킷/정상 terminal/drain/QPC 기록. 정상 정지/전환·ARM 실패·공급 오류·timeout·B31·0 frame도 기록하고 해당 시도 종료/정리 후 자동 재연결. 소스 미공급은 상태 유지; 실제 정상 source stop 증거 없는 무공급은 UNKNOWN/실패 원인 미확인. 동일 오류 재시도에는 짧은 제한된 backoff(예: 100ms~1s 제안, 성능 판정 아님), 알림/정상 복귀에 즉시 반응. no busy-spin, 중복 소비기 금지, 기존 7 credits/NORMAL/Pro Audio 유지. 보호/다중 소스 제한 유지. STOP/drain이 막히면 supervisor 독립 유지, 기존 취득 worker 격리/종료 안전 확인 후에만 새 소비기; 정리 불확실 구간은 명시적으로 unobserved, 안전 확인 전 중복 ARM 금지. 오류 및 재시도를 성공값으로 덮지 않음.
- writer: 각 epoch/오류의 원시 로그 및 파일을 점진 저장, 종료 시 flush/manifest. 큰 PCM 메모리 누적/ETL 후처리/압축이 수신 및 시간/ESC 루프를 막지 않도록 분리. 저장 큐 포화/원자료 유실 명시, P01 PASS 금지. 실시간 부담을 측정하고 기존 계측 수치 왜곡 여부 확인.
- 측정 결과/원본 로컬 저장 및 Review 압축과 드라이버 원복 독립. 복구 HOLD여도 자료 제출 가능. 정상 복구 필요 시 기존 binding 및 PCM 확인 재사용, DevCon exit1은 상태 확인 우선; 자동 시스템 재부팅 금지. 동일 후보 반복 사용 시 불필요한 설치/서명/빌드 금지.

## 4. 전환 및 성능 측정
공통 QPC로 OS 실제 포맷 통지, 가능 시 변경 요청/STOP/START 사건, 이전 P1/P2 마지막, 이전 epoch 종료/drain, 새 epoch 시작/ARM, 새 P1/P2 첫 패킷, 통지 전후 실제 포맷 및 상태. 전환별 CSV에 old/new rate·container/valid bits·encoding·channels·frame mapping, 원시 QPC, signed ms, 시도 수, 실패 이유, 미취득 구간, 정상 복귀 여부. 적용/재시작=새 첫 P2−통지, 멈춤=이전 마지막 P2−통지, 공급 공백=새 첫 P2−이전 마지막 P2, 재연결=새 첫 P2−새 ARM, P1 간격 별도. 실제 STOP/START 확보 못하면 미측정(마지막/첫 패킷으로 대체해 주장 금지). 복수/누락 통지, 전환 중 추가 변경, 미적용, 무중단 전환 별도; 대응 불명은 통지 기반 지연 미측정. 새 공급 없음은 미복귀/우측 검열, 종료까지 미공급 시간 기록. UI 클릭 시각 아님. 정상 정지와 결함은 실측 근거로 판별.
P01~P06 기존 정의 재사용: P01 전체 활성 epoch 원본 P1↔P2 헤더/바이트/시퀀스·정상 종료 및 비정상 공급 실패, P02 클럭/ppm/phase/drift, P03 실제 packet T/2T/초과 및 위상 회복, P04 jitter P99/MAX 등, P05 T12 실측, P0 없는 T01/T02 미측정, P06 CPU/메모리. epoch별·포맷별 기록; 동일 조건만 이전 180초 독점 기준 직접 비교. 명목 68f와 실제 협상 단위 별도. 정상 전환 미취득 구간과 손실 구간을 분리해 누적 시간도 제공. P02~06 신규 한도 없음.

## 5. 팝·틱 노이즈 (사후 디지털 분석)
같은 180초 모든 실제 전환의 마지막/첫 P1 및 P2와 인접 구간을 분석. 구현 제안: 각 경계 전후 확보 가능한 20ms, 비교용 동일 epoch 내부 최대 100ms, 짧은 epoch는 실제 길이와 한계 명시. per-channel 실제 integer/float, endian, container/valid bits로 각각 해석, 분석용 정규화만. 경계 Δsample(서로 다른 rate는 연속 시퀀스로 가정하지 않음), peak abs/Δpeak, local RMS/peak, 급변·짧은 spike/impulse 후보, 비정상 무음/누락/중복/역순/잘못된 포맷 해석 후보의 QPC/epoch/frame 위치, 검출법/후보 기준/비교구간 기록. 후보 탐지의 수치 또는 자연 음악 타격음만으로 실패 금지. 동일 epoch/frame P1↔P2 바이트 비교를 통해 P1 기존/Device 추가 결함/귀속 미확인으로 분리, 동일 PCM이어도 공급 공백 별도 분석. 실패 epoch 원자료 없으면 미측정. 전환별 후보 건수/위치/측정량/귀속/한계를 지연 CSV와 연결. 팝 억제 DSP/페이드/무음 삽입 금지, DAC 아날로그 또는 청감 무소음 보증 금지. 원음 로컬, 비음원 통계/로그만 Review.

## 6. 판정·제출
측정기 검수: 180초 유지, ESC 즉시 종료 요청 및 부분 저장, 무음/정지/재생 및 취득 실패 후 자동 재연결, 오류 이력과 원자료 무결성, 복구와 압축 독립. 구현자 자체검수는 mock/fault injection으로 우선 수행하여 설계자 추가 작업 없음. 별도 현장 합격 관문 추가 금지. 제품 판정: 실제 활성 epoch P01 100%, 비정상 공급 실패 0 및 관측된 전환의 정상 복귀 필수. ESC는 관측 범위만 판정, 미수행 항목 미검증; 무PCM 180초는 측정기 관측 완료이지 제품 PASS 아님. 미측정/근거 부족/재연결 중 실제 결함 숨김 금지. P02~06, 전환 지연·팝 후보는 관측량, 신규 숫자 게이트 없음. 제품 결함으로 확인된 디지털 변형·누락·비정상 중단은 기존 P01/호환성 실패. 결과에 독립 시간 종료 이유, 전환/시도 로그, P01~P06, 팝/틱 귀속, 실패 원인, 실제 SHA, 복구 상태 및 원자료 hash, 한영 보고서 및 고정 링크. 이후 T02~T08 각각 동일 180초/ESC/실패 지속 공통 관측 구조 적용, 각 시나리오의 앱/독점/라우팅 조건 유지. 본 설계안은 구현자 제안이며 시험기 구현·빌드·현장 재시험은 미수행.
