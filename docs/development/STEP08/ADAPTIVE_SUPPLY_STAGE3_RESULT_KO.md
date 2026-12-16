# STEP 08 3단계 적응형 공급 구현 결과

[English](ADAPTIVE_SUPPLY_STAGE3_RESULT.md) | 한국어

빌드 옵션으로 활성화하는 후보를 구현하고 아래 오프라인 검사를 통과했다. 네 모드 모두 48 kHz 최소 32f, 주파수별 비례 환산과 실제 호스트 주기 기준 S=H를 유지한다. 기존 8주파수 합격 자료는 계승한다. [고정 설계](https://github.com/jjh212/SoundDevice/blob/0d0e7aff65a1985f9281af9372a9c9dcab66445b/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE3_DESIGN_KO.md) · [기존 합격 근거](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md)

| 모드 | 고정 기준 | 후보 소스와 실제 변경 |
|---|---|---|
| WASAPI 앱 공유 및 Windows 기본 출력 공유 | [공유 공통 엔진](https://github.com/jjh212/SoundDevice/commit/277573779fe0a0fab1560ccfd28f4319241c65ad) | [소스와 실제 diff](https://github.com/jjh212/SoundDevice/commit/af974039c17d4f8d83240c7a182f3317be138324) |
| WASAPI 독점 | [독점 R3](https://github.com/jjh212/SoundDevice/commit/40c1af2506a141348081195d11a6f4a7741f7967) | [소스와 실제 diff](https://github.com/jjh212/SoundDevice/commit/1882a64cc357c39b05aa04cc6e0fd31883b06577) |
| ASIO | [승인된 비공개 기준](https://github.com/jjh212/SoundDevice-Evidence/commit/673b95817cc1512c1aec3f3ca0f73aea0223e145) | [비공개 소스와 실제 diff](https://github.com/jjh212/SoundDevice-Evidence/commit/6134f8cb579a71529cd42beccc936a80dd11c0be) · [고정 SDK 입력 및 빌드 옵션](https://github.com/jjh212/SoundDevice-Evidence/blob/6134f8cb579a71529cd42beccc936a80dd11c0be/step08/asio-v110-d3/AdaptiveBuildInputs.json) |

연속 세 번째 적격 generation까지 승인된 회수량 및 선행 예약 예산을 절반으로 줄인다. 네 번째 적격 generation에서 승인 상한으로 복귀한다. 관찰이 없거나 부적격이면 고정 정책으로 복귀하고 연속 횟수를 초기화한다. 새 epoch에서도 상태를 초기화한다. 기존 안전 floor, PCM 판정, 소유권 처리는 현재 경로를 사용한다. 네 generation은 4단계 비교를 위한 초기 설정값이다.

## 빌드 및 오프라인 검사

- WDK Release x64에서 WASAPI 공유·독점 후보와 독점 고정 대조군의 컴파일·링크를 완료했다. 공유 64개, 독점 68개 원본 blob을 반출본과 대조했다. 계측 후보는 `/p:SdpcmAdaptiveSupply=true /p:SdpcmSyntheticTrace=true`를 사용하고 고정 대조군은 `SdpcmAdaptiveSupply=false`를 사용한다. 공유 고정 기준은 이전 승인 자료를 계승한다.
- 공통 제어기 검사에서 1,000회 초기화, 적격 연속 관찰, 복귀, 정수 계산 상한을 확인했다. 두 WASAPI 소스의 PCM 계약 blob이 고정 기준과 일치한다.
- ASIO Release x64는 승인된 SDK 2.3.5 파일 해시를 대조한 후 `-DSoundDeviceAdaptiveSupply=ON`과 `OFF`로 빌드했다. ON에만 후보 진단 export가 있다. 실제 스케줄러의 T/8·T/4 검사와 기존 오프라인 검사 네 개가 통과했다. [비공개 빌드 기록](https://github.com/jjh212/SoundDevice-Evidence/blob/6134f8cb579a71529cd42beccc936a80dd11c0be/step08/asio-v110-d3/AsioBuildResults.json) · [비공개 검사 기록](https://github.com/jjh212/SoundDevice-Evidence/blob/6134f8cb579a71529cd42beccc936a80dd11c0be/step08/asio-v110-d3/AsioTestResults.json)

[빌드 근거](ADAPTIVE_SUPPLY_STAGE3_EVIDENCE.json)에 미서명 SYS·DLL의 SHA-256 신원과 반출본 및 로그 해시를 기록했다. 모드별 후보의 제품 통합은 후속 과제다. 서명, 설치, 현장 재생은 미실행이다. 실제 P01, 공급 타이밍, CPU·메모리는 `NOT_MEASURED`다.

## 4단계 인계

새 적응 분기를 기존 고정 근거와 비교한다. WASAPI는 B90과 실회수 B55, 선행 예약 B62를 함께 확인한다. ASIO는 기존 스케줄러 증거를 유지하고 스트림 정지 후 `SdAdaptiveSupplyStats`를 조회한다. 실제 H=S, 공급 연속성과 정상 종료를 포함한 전체 P01, 관측 가능한 P02–P06, 종료 시 스케줄링 부채, CPU·메모리를 기록한다. P0가 없는 관련 지표는 `NOT_MEASURED`로 남긴다. 기존 합격 조건은 계승한다. 현장 실행은 독립 사전검토 이후 진행한다. [별도 A06 준비](STEP08_A06_FIELD_PREPARATION_KO.md)
