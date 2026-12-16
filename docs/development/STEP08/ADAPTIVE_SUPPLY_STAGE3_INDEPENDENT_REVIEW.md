# STEP 08 3단계 적응형 공급 독립 검증 및 4단계 준비 지시

## 판정

**소스 정적 검토 통과. 4단계 시험 준비 진행. 서명·설치·현장 시험 실행 승인 대기.** 제출된 공개 및 비공개 Git 소스를 고정 기준과 비교했다. 제출서의 오프라인 검사 결과는 구현자 수행 근거이며 실제 후보의 PCM 정확성·연속 공급·복구 및 개선 효과는 현장 시험에서 판정한다. [3단계 검증요청 및 결과](https://github.com/jjh212/SoundDevice/blob/dac453ba7c893c5a331eb7106eabf9b20eb8aeac/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE3_RESULT_KO.md)

네 모드의 기준은 48 kHz 최소 32f, 주파수 비례 증감 및 실제 공급 `H`에 대한 `S=H`다. 목표 주기를 유도할 수 있으면 요청하고, 호스트가 다른 주기를 공급하면 실제 `H` 그대로 취득·전달한다. 현장 시험에서는 요청값과 실제 협상값을 기록하고 `S=H`를 검증한다. 채택 판단은 공급 안정성을 우선하며 프레임 축소를 효과 판정에 사용하지 않는다. [확정 목적함수](https://github.com/jjh212/SoundDevice/blob/49d469cb339b0c776047479f307c77f737a0cb95/README_KO.md#목적함수-및-우선순위)

## 독립 확인 범위

- **공유·독점.** 공유 `27757377 → af974039`, 독점 `40c1af25 → 1882a64c`는 각 기준에서 1커밋, 파일 6개 변경으로 확인했다. 네 트리의 공개 PCM 계약 blob은 `4635c4f17110a094595bc2a0a93dab2aa759f5d4`다. 두 후보의 적응 제어기 blob `9f08da7f7c052e44d5a91ede0a1c22b2cad2c2db`가 일치했다. 작은 회수·선행 예약 상한을 기존 부채·slack·안전 floor 안에서 사용하고, 4번째 연속 적격 관찰과 부적격 관찰에서 고정 상한을 쓴다. 공유 88.2 kHz/59f의 T/4 기본 회수와 독점 T/8 기본 회수를 각각 유지한다. 빌드 플래그를 끄면 분모 배수는 1이다. [공유 후보 변경](https://github.com/jjh212/SoundDevice/commit/af974039c17d4f8d83240c7a182f3317be138324) · [독점 후보 변경](https://github.com/jjh212/SoundDevice/commit/1882a64cc357c39b05aa04cc6e0fd31883b06577)
- **ASIO.** 비공개 Git의 기준에서 후보까지 1커밋이다. 기존 안전 floor와 콜백 기한을 보존하는 경로에 조건부 회수 상한과 선행 예약 예산을 연결했다. 초기화에 제어 상태를 재설정하고, 후보 전용 통계 조회는 스트림 종료 후 허용한다. 비공개 빌드 입력 blob과 ON/OFF DLL 해시를 공개 매니페스트와 대조했다. [비공개 후보 변경](https://github.com/jjh212/SoundDevice-Evidence/commit/6134f8cb579a71529cd42beccc936a80dd11c0be) · [제출 신원](https://github.com/jjh212/SoundDevice/blob/dac453ba7c893c5a331eb7106eabf9b20eb8aeac/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE3_EVIDENCE.json)
- **바이너리 검증 범위.** 제출된 SYS/DLL·로그 해시는 매니페스트에 고정돼 있다. 해당 바이너리와 빌드 로그의 원본 바이트를 읽을 승인된 원격 참조 및 후보용 고정 현장 명령은 이번 제출에 확인되지 않았다. 위 판정은 Git 소스 변경과 제출 기록의 대조 결과다.

## 4단계 준비 지시서

1. **원격 입력과 결과 경로를 고정한다.** 실제 시험 후보와 대조 근거를 모드별로 명시하고 원격 커밋 또는 승인된 원격 자산의 SYS/DLL·실행기·로그·SHA-256을 연결한다. 이전 성공 자료는 시험 조건과 빌드를 명시하고 계승한다. 기준과 후보의 조건이 달라 직접 비교할 수 있는 범위는 따로 기록한다. 시험 호스트가 입력을 준비하고 증거를 원격에 남기는 명령을 제출한다. [기존 A06 원격 근거 검토](https://github.com/jjh212/SoundDevice/blob/54ffde663d2d03320335c28435003d9eaea76108/docs/development/STEP08/STEP08_A06_REMOTE_EVIDENCE_PREFLIGHT_REVIEW.md)
2. **적응과 복귀의 순서를 입증할 증거를 준비한다.** 현행 WASAPI B90은 초기 8패킷 미만 및 이후 1,024패킷마다 기록되는 블록 안에 있다. 분모 1은 정상 상한과 부적격 복귀 모두에 사용된다. ASIO 종료 조회는 마지막 분모와 합산 카운터를 반환한다. 이 자료만으로 후기의 적응·복귀 순서와 원인을 구별할 수 없다. 현장 준비에서는 최소한 첫 적격 3회 제한, 4번째 상한 복귀, 부적격 후 재시작 및 epoch 초기화를 구별할 수 있도록 작은 전환 표식 또는 고정 시나리오·스냅샷을 지정한다. 구동 중 전체 계측을 늘릴 필요는 없다. WASAPI는 실제 B55 회수·B62 예약 및 같은 generation을 연결하고 ASIO는 후보 통계의 대상 스트림을 고정한다. [WASAPI B90 샘플링](https://github.com/jjh212/SoundDevice/blob/af974039c17d4f8d83240c7a182f3317be138324/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L843) · [ASIO 상태와 카운터](https://github.com/jjh212/SoundDevice-Evidence/blob/6134f8cb579a71529cd42beccc936a80dd11c0be/step08/asio-v110-d3/source/R3Schedule.h)
3. **실행 판정 범위를 고정한다.** 후보의 전체 P1→P2 PCM 일치, 포맷·순서·연속성, 정상 terminal 및 내부 종료 부채를 결합해 P01을 판정한다. 실제 `H`에 대응하는 공급 간격, 긴 공백과 짧은 간격, 지터, CPU·메모리, 시작·전환·복귀 중 PCM 이상 여부를 기존 근거와 비교한다. 별도 지연 축소 목표나 기존 합격 조건의 불필요한 재시험은 추가하지 않는다. 해당 후보·계측으로 확인 가능한 근거를 식별하고, 고정 명령과 증거 준비가 완료되면 검증자에게 인계한다.

## English disposition

The public and private candidate diffs passed static review. Stage 4 test preparation may proceed. Field execution authorization awaits remotely verifiable candidate artifacts, a pinned field command, and evidence that can distinguish qualification, fallback and epoch reset. The platform-supplied `H` determines the delivered `S`. Maintain lossless, ordered and continuous delivery and judge improvements on delivery stability.
