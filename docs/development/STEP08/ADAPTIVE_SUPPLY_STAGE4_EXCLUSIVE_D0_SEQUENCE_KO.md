# STEP 08 독점 설치 후 D0·D3 비교 및 사전 진단 제안

[English](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE.md) | 한국어

**R3와 이번 후보는 장치 전원 처리 소스가 바이트 단위로 같다. 두 실행기의 진입 조건은 다르다.** R3는 44.1 kHz 시험 직후 `Online=0`을 기록하고 이후 48 kHz/32f 시험에서 P01을 통과했다. 이번 실행기는 같은 온라인 값에서 재생 전에 거부했다. 이 차이는 실행기 조건으로 설명된다. 이번 재실행에서 `Online=0`이 된 전원 전이는 현재 자료로 확정할 수 없다. [독립 구현지시](https://github.com/jjh212/SoundDevice/blob/f861cd81943ca89aa11ed5d74be745d2473c811c/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D3_RETRY_INDEPENDENT_REVIEW.md) · [R3와 Windows 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/3bdb70a702447c823f1b29623b37187e580bfa4d/step08/adaptive-stage4/r3-d0-reference) · [재실행 Full 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/84cd6346dfbfca578de6bee755a02148a4412595/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-183811_37d766f9/307f71d13ee2c7fc)

| 순서 | 고정 R3 | 적응 후보 재실행 |
|---|---|---|
| 설치 | SetupAPI 성공 10:34:50.128 UTC. 대상 어댑터 시작 410과 자식 엔드포인트 구성 400이 기록됐다. | SetupAPI 성공 09:39:07.700 UTC. 동일 어댑터에 시작 410과 이번 엔드포인트 구성 400이 기록됐다. |
| 엔드포인트 확인 | 설치 바인딩 → `--identify-only` → 패킷 계약 조회. 계약 조회는 같은 엔드포인트에 `IAudioClient.Activate`와 `GetDevicePeriod`를 호출하고 해제한다. | 설치 바인딩 → `--identify-only` → D3. 이 순서에는 별도 장치 주기 조회가 없다. |
| 시험 전 D3 | 첫 `BeforeMatrix`는 `Online=1`. 첫 시험 시작 기록과 순서상 설치 완료 약 27.9초 뒤다. | 설치 완료 약 25.23초 뒤 `Devices=1, Online=0, Running=0, Active=0, Revoked=0`. 기존 `Online=1` 조건이 실패했다. |
| 후속 표본 | 44.1 kHz 종료 후와 48 kHz 종료 후 모두 `Online=0`. 44.1 kHz 종료 후 표본에서 48 kHz의 관측 창 시작까지 같은 QPC 기준 58.878ms였다. | 30초 시험 미호출. 후보 실제 H/S·PCM·공급 지표는 미측정이다. |

[기존 R3 실행기](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/docs/development/ASIO/Run_A06_02_R3_H32_Recovery30.ps1#L523) · [4단계 실행기](https://github.com/jjh212/SoundDevice/blob/f308882b30832504f3a146b07e1920efa06ec586/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L798) · [오프라인 대조 결과](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D0_SEQUENCE_EVIDENCE.json)

`Device.cpp`와 `PcmDelivery.cpp`의 Git blob은 기준·후보에서 일치한다. 등록 시 장치 항목과 제어 장치가 생긴다. D0 진입은 온라인으로 갱신하고, D0 이탈과 하드웨어 해제는 오프라인으로 갱신한다. D3 제어 큐는 `PowerManaged=WdfFalse`이며 D3 조회는 현재 등록 항목과 소유권의 스냅샷을 반환한다. Windows 장치 시작·엔드포인트 구성 이벤트는 설치 순서를 고정하지만, 이 제품의 온라인 값 갱신을 타임스탬프로 기록하지 않는다. R3의 `Online=1 → 0` 이동도 두 표본 사이에서만 확인된다. [장치 전원 콜백](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp#L318) · [제어 큐 및 상태 갱신](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L699)

저장 표본 4개에 실제 두 실행기의 조건식을 오프라인으로 적용했다. R3의 유휴 조건은 네 표본을 모두 수락하고, 4단계 온라인 관문은 `Online=0`인 세 표본을 거부한다. 비공개 근거 17개를 새 체크아웃에서 재해시했다. WPR 설치 프로필의 Power 설정도 읽기 전용으로 확인했다. 장치 설치, D3 라이브 조회, 추적 시작 및 재생은 실행하지 않았다.

## 추가 승인이 필요한 최소 진단

1. 격리 호스트에서 후보 설치 전에 WPR Power 파일 추적을 시작하고, 기존 패키지 확인·복구 저널을 사용하는 **재생 전 전용 절차**로 후보 설치 한 번의 순서를 기록한다. SetupAPI 완료, PnP 시작, 설치 바인딩, 엔드포인트 일치 확인 및 기존 D3 관문 조회의 UTC·QPC를 남긴다. Power 추적과 QPC 표식은 동일 시간축으로 맞추고, 장치 인스턴스·서비스·INF/SYS 및 엔드포인트 토폴로지로 필터링한다. 동일 장치로 귀속 가능한 D-state 이벤트가 설치부터 D3 조회까지 있는지 확인한다. [WPR 명령](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/wpr-command-line-options) · [WPA 장치 전원 분석](https://learn.microsoft.com/en-us/windows-hardware/design/device-experiences/audio-subsystem-power-management-for-modern-standby-platforms)
2. 기존 `Devices=1`, `Online=1`, `Running=0`, `Active=0`, `Revoked=0` 조건을 적용하고 값과 판정을 저장한다. 어느 판정이든 재생·ASIO 등록·PCM 수신을 호출하기 전에 진단을 끝낸다. 기존 원복 및 바인딩·라우팅·포맷·합성 PCM 확인을 수행하고 Full 원자료로 게시한다. 설치가 예상 시간을 넘거나 추적이 유실되면 판정을 보류하고 기존 복구 절차를 진행한다.
3. 장치 식별이 일치하고 유실 없는 추적에서 D0 진입 후 이탈이 관측되면 이탈 시점을 D3 조회와 대조한다. 최초 진입이 조회 뒤면 해당 조회 시점의 진입 지연을 기록한다. OS 상태와 D3 값이 어긋나거나 추적에 대상이 없으면 제품 상태 갱신 경로는 미확정이다. 그 경우에만 별도 승인된 계측 빌드의 D0 진입·이탈·하드웨어 해제 및 `PcmDevicePower` 상태 갱신 표식이 필요하다. 해당 표식은 장치와 QPC 및 이전·새 온라인 값을 대응해야 한다. [WDF 콜백 추적의 조건](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-the-windows-performance-toolkit--wpt--with-wdf)

장치 대기, 전원 참조 또는 오디오 클라이언트 활성화를 진입 조건에 추가할 근거는 아직 없다. R3의 주기 조회는 정황 차이로 남긴다. 그 효과를 시험할 경우 별도 승인 아래 동일 엔드포인트 활성화·`GetDevicePeriod`·즉시 해제 한 번의 앞뒤만 대조하고, 재생·라우팅·점유 변화와 원복을 별도로 확인한다.
