# STEP 08 R3·후보 D0/D3 순서 — 독립 판정 및 진단 구현지시서

[English](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE_INDEPENDENT_REVIEW.md) | 한국어

**소스·저장 표본 대조 PASS. 첫 독점 후보 현장 계측은 HOLD / NOT_MEASURED.** R3와 후보의 `Device.cpp`, `PcmDelivery.cpp` Git blob이 각각 일치한다. 두 실행기의 진입 순서와 조건 비교에서, R3는 같은 엔드포인트에 `IAudioClient.Activate`와 `GetDevicePeriod`를 호출하고 해제한 뒤 D3 유휴 상태를 확인한다. 적응 후보 실행기는 엔드포인트 식별 후 D3에서 `Online=1`도 요구한다. 이 차이는 두 관문의 수락·거부를 설명한다. 주기 조회가 장치를 깨웠는지는 현재 자료로 판정할 수 없다. [R3 설치 및 주기 조회](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/docs/development/ASIO/Run_A06_02_R3_H32_Recovery30.ps1#L523) · [후보 관문](https://github.com/jjh212/SoundDevice/blob/f308882b30832504f3a146b07e1920efa06ec586/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L798)

비공개 원격의 근거 17개를 목록의 길이·SHA-256 및 원격 Git blob과 독립 대조했다. 설치 로그 한 개는 조회 도구가 UTF-8로 변환했으며 UTF-16LE BOM으로 복원해 원격 blob과 목록 해시를 모두 확인했다. 저장 표본 네 개 중 R3 유휴 조건은 네 개 모두를 수락하고, 후보 관문은 `Online=0`인 세 개를 거부한다. R3는 44.1 kHz 종료 후 오프라인 표본을 남겼으며 뒤이은 48 kHz/32f에서 P01을 통과했다. 이는 관측 창 시작 시 온라인 상태를 확정하지 않는다. 후보 재실행의 설치 완료부터 D3 조회 시작까지 약 25.23초이며, PnP 설치·시작·자식 구성 이벤트로 해당 장치는 대응되지만 D0 진입·이탈 시점은 입증되지 않는다. [비공개 근거](https://github.com/jjh212/SoundDevice-Evidence/tree/3bdb70a702447c823f1b29623b37187e580bfa4d/step08/adaptive-stage4/r3-d0-reference) · [비교 결과](https://github.com/jjh212/SoundDevice/blob/25e063b5fc9ec8ea6588f8ba2ba2f1261274550f/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE_EVIDENCE.json)

## 다음 구현 지시

1. 동일 후보와 기존 복구 절차로 **후보 재생 전 설치 1회 관찰용** 실행기만 준비한다. 설치 전 WPR Power 기록을 시작하고 설치 완료, 바인딩, 대상 엔드포인트 확인, D3 조회와 판정의 UTC/QPC를 남긴다. 대상 인스턴스와 엔드포인트 토폴로지로 이벤트를 대응한다. 관찰 동안 기존 D3 온라인·유휴·소유권 조건을 유지한다. 관문 결과와 관계없이 후보 재생, ASIO 등록, PCM 세션 시작 전 관찰을 끝내고 기존 원복 절차를 실행한다. 원복 뒤 기존 패키지에서 수행하는 합성 PCM 확인은 후보 재생과 구분해 기록한다.
2. 기존 WPR 기록이 있으면 설치 전 멈추고 이 실행에서 시작한 추적만 종료한다. 추적 시작 실패, 이벤트 유실, 대상 식별 실패, 시간 상한 초과와 정상 수집을 구분한다. 설치를 시작한 경우 추적 오류가 원복을 막지 않도록 한다. 대상에 귀속 가능한 전원 이벤트가 없거나 OS 전원 상태와 D3가 어긋나면 근본 원인은 `INCONCLUSIVE`로 남긴다. 비공개 Full 원자료에 ETL·표식·조회값·상태·원복 증거를 포함한다. [WPR 기록 상태 및 수집기 정보](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/wpr-command-line-options#status)
3. 오프라인에서 후보 활성화 호출이 없음을 확인하고, 추적 실패·유실이 원복과 근거 보존에 미치는 경로를 모의 검증한다. 고정 실행기·실제 diff·검사 결과와 1회 진단 명령을 Git에 올린 후 검증요청서를 보낸다. 이번 지시는 실행기 준비 승인이다. 현장 설치·추적 실행, 재생 시험, 제품 전원 처리 수정 및 새로운 활성화 호출은 후속 독립 판정 범위다.
