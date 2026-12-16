# 일반 A06-03 원복 완료 및 예약·재생 시작 경계 검토

[English](STEP08_A06_03_OFFLINE_RESERVATION_RECOVERY_AND_START_REVIEW.md) | 한국어

실행 `A06-03_20261216-204125_ff50eace`의 **원복 RECOVERED**를 확인했다. 시험 포터블 푸바의 정확한 경로, PID 7976, Windows 세션을 대조한 뒤 정상 종료했고 ASIO 예약이 해제됐다. 첫 Recover는 앞선 자동 원복의 `RecoveryCandidateEndpoint` 출력 경로가 이미 있어 드라이버 교체 전에 중단했다. 해당 디렉터리와 로그·시도 상태를 같은 실행의 Full에 보존했다. 엔드포인트 원자료 SHA-256 `868DAA0475FB6723108FB14970BA1D6D381CBBD801052A2D282995777E3983BB`를 이동 전후 대조했다. 그 뒤 동일한 고정 `Recover`를 기존 저널로 재개했다. [첫 Recover HOLD Full](https://github.com/jjh212/SoundDevice-Evidence/tree/2bc229e30207214fb4821f3d9ae5d68905ab89cd/step08/a06-03/results/A06-03_20261216-204125_ff50eace/4b814763623a3586) · [고정 Recover 소스](https://github.com/jjh212/SoundDevice/blob/a025c1c2d094597eb05a34bcd2daf4dfd2522e2c/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1)

원복 전 주기 조회는 100,000/5,215(100ns), D3는 `Devices=1, Online=1, Running=0, Active=0, LastGeneration=0, Revoked=0`이었다. 원래 SYS·INF·CAT 바인딩과 기본 역할·포맷을 확인했다. 복구 합성 PCM의 P1/P2 144,072프레임이 모두 일치했고 terminal은 정상 종료로 기록됐다(`state=5, reason=3`). 임시 ASIO 등록과 활성 저널은 해제됐다. `Recover` 종료 코드 0, 비공개 Full 1분할과 부속 3개를 기존 게시기가 원격에서 재해시했다. Full은 1,292,621바이트, SHA-256 `69E74C383D8C3DEA4852B5AD92F692B15713C184C05D9FE4900589DBF8F684E2`다. 실제 앱 라우팅과 독점 우선순위는 PENDING이다. [원복 완료 Full](https://github.com/jjh212/SoundDevice-Evidence/tree/5f15562f7e394d7b270559ea6413d08c0b7cc74d/step08/a06-03/results/A06-03_20261216-204125_ff50eace/a40747fff75da136)

## 지정 출력에서 재생이 시작되지 않은 구간

설계자 설명에 따르면 같은 WAV는 SMSL 출력으로 재생되지만 `ASIO+DSD : DSDPCM (Sound-Device)`에서는 Play 단계에서 재생이 시작되지 않았다. 버튼이 비활성인지, 클릭이 전달된 뒤 앱 시작이 실패했는지는 미확인이다. 첫 출력 Enter 이후 두 번째 Enter 이전에 실행기가 중단됐으며 후보 세션·프레임은 0이다. 해당 표본은 장치 한 대, 오프라인, Active/Running/Generation/Revoked 0이었다. 예약 여부는 거부 분기에서 추론되며, 동일 앱이 남아 있던 뒤의 읽기 전용 검사에서만 이벤트 존재를 확인했다. [갱신된 독립 판정](https://github.com/jjh212/SoundDevice/blob/10123590135a5ab2713a4af703e76db910b43065/docs/development/STEP08/STEP08_A06_03_TWO_ENTER_FIELD_OFFLINE_RESERVATION_HOLD_KO.md)

고정 ASIO 소스에서 `init()`이 사용자 세션의 예약 이벤트를 만들고 드라이버 객체 소멸 때 닫는다. `setSampleRate()`와 `createBuffers()`는 별도 포맷·버퍼 관문이다. `start()`에서 처음 커널 D3 lease를 획득하고, 성공한 뒤에도 관찰기 접속과 버퍼 시작이 끝나야 P2가 나온다. 일반 R3의 D3 acquire는 장치가 오프라인이면 `STATUS_DEVICE_NOT_READY`를 반환한다. 이 조합은 예약만 존재하고 커널 세대·PCM이 없을 수 있음을 설명한다. 당시 `start()` 호출과 반환 코드는 미확인이라 실제 재생 실패 원인은 미확정이다. [ASIO 예약·포맷·시작 소스](https://github.com/jjh212/SoundDevice-Evidence/blob/673b95817cc1512c1aec3f3ca0f73aea0223e145/step08/asio-v110-d3/source/NativeDriver.cpp#L267) · [R3 D3 acquire](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L639)

| 후속 관측 경계 | 최소 판정 근거 |
| --- | --- |
| 출력 적용과 Play | 지정 앱 전체 경로·PID, 실제 선택된 출력, Play 활성·클릭 전달 여부, 경고·앱 Console의 원문을 각각 기록한다. SMSL 대비는 WAV를 열 수 있었다는 현장 정보로 사용한다. |
| ASIO 초기화와 협상 | 예약 조회 결과와 UTC/QPC를 D3 표본에 함께 저장한다. `init`, 샘플레이트 요청·반환, 버퍼 요청·반환을 분리한다. 예약-only, 유효 경로, 한 장치, 커널 세대·PCM·경쟁 없음은 관측 대기 상태로 제한해 평가한다. 이벤트 존재만으로 소유 PID를 증명할 수 없다. |
| 실제 시작과 공급 | `start` 진입·반환, D3 acquire 반환 코드와 당시 Online/Generation, 동일 세션의 첫 신선한 48 kHz P2를 연결한다. 오프라인과 커널 점유·PCM의 모순, 경쟁, 회수, 호출 오류는 중단 근거로 삼는다. 예약-only 대기는 실측 진입이나 원복 허용 근거에 포함하지 않는다. |

새 후보 시험은 실행하지 않았다. 위 단계 분리는 후속 계측·시작 판정 검토 범위다. 실제 30초 진입의 온라인·PID·DLL·동일 세션/P2와 기존 원복의 예약 해제·온라인·유휴 관문은 각각 유지한다.
