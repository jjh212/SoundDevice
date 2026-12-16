# 일반 A06-03 복구 완료와 재생 시작 경계 독립 판정

**원복 PASS / RECOVERED. 후보 재생 미측정.** 실행 `A06-03_20261216-204125_ff50eace`의 원격 Full 분할과 부속 파일 3개의 길이·SHA-256을 독립 대조했다. Full은 1,292,621바이트, SHA-256 `69E74C383D8C3DEA4852B5AD92F692B15713C184C05D9FE4900589DBF8F684E2`다. 같은 해시의 아카이브에서 원복 직전 D3 온라인·무점유, 기존 SYS·INF·CAT 바인딩 일치, 기본 출력 역할·포맷 일치, 합성 PCM 144,072프레임 전량 일치와 정상 terminal을 확인했다. 활성 저널이 해제됐고 원격 상태도 `RECOVERED`다. 원복 뒤 실제 앱 경로와 독점 우선권은 대기다. [원복 Full](https://github.com/jjh212/SoundDevice-Evidence/tree/5f15562f7e394d7b270559ea6413d08c0b7cc74d/step08/a06-03/results/A06-03_20261216-204125_ff50eace/a40747fff75da136)

설계자 보고는 DSDPCM ASIO 출력으로 바꾸면 푸바 Play 단계에서 같은 WAV 재생이 시작되지 않는다는 것이다. 이전 실행은 두 번째 Enter와 첫 PCM 전에 종료됐다. 고정 ASIO 소스에서 사용자 예약은 `init()` 때 만들어지고, 실제 커널 lease는 `start()`에서 요청된다. R3는 오프라인 acquire에 `STATUS_DEVICE_NOT_READY`를 반환한다. 예약만 남았다는 증거로 실제 `start()` 호출이나 실패 코드를 확정할 수 없다. [구현자 경계 검토](https://github.com/jjh212/SoundDevice/blob/dcc9857eb78746baaf9e801265a1f6b249e1be63/docs/development/STEP08/STEP08_A06_03_OFFLINE_RESERVATION_RECOVERY_AND_START_REVIEW_KO.md)

후속 검토는 같은 30초 시험 반복보다 실패 지점 식별이 먼저다. 하나의 시간축에서 앱 출력 적용·Play 상태 또는 오류, ASIO 초기화 및 샘플레이트·버퍼의 요청과 결과, `start()`·D3 acquire 반환과 당시 Online/Generation, 첫 48 kHz P2를 대응한다. 다른 앱이나 세션을 섞지 않고 예약만 있는 상태와 실제 커널 점유를 구분한다. 기존 실측 진입·원복 관문을 유지한다. 이번 판정으로 추가 현장 실행을 승인하지 않는다.

## English summary

The original binding, output roles, and format were recovered. All 144,072 recovery PCM frames matched, and the active journal cleared. Candidate playback remains unmeasured. Establish where foobar2000 playback stops, separating application action, ASIO negotiation, kernel lease acquisition, and the first PCM frame before another 30-second field trial.
