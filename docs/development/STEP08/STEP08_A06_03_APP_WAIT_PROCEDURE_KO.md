# 일반 A06-03 앱 대기 및 재생 진입 절차 검토

[English](STEP08_A06_03_APP_WAIT_PROCEDURE.md) | 한국어

복구는 `RECOVERED/PASS`다. 원래 바인딩·기본 역할·포맷이 복원됐고 복구 합성 PCM 144,072프레임이 일치했으며 저널이 해제됐다. 후보 ASIO의 30초 공급과 실제 H/S는 미측정이다. 실제 앱 라우팅과 독점 우선순위는 별도 대기 항목이다. [독립 복구 판정](https://github.com/jjh212/SoundDevice/blob/a5ae480f37bfafcdba5e95a90fb0286d8abbda40/docs/development/STEP08/STEP08_A06_03_ORDINARY_RECOVERY_PASS_KO.md)

재시도는 설치 직후 주기 조회와 단일 온라인 D3를 통과했다. ASIO 임시 등록 후 앱 대기에서 기존 공통 `Sample → Query-D3`가 온라인 조건으로 중단됐고, 거부 표본의 상세 값은 남지 않았다. 결과는 관찰 세션·프레임 모두 0이다. 보고된 1,536,000 Hz 요청 오류와 D3 거부의 인과관계는 미확정이다. 현재 실행기는 앱 대기와 30초 중 모두 엄격한 `Query-D3`를 호출하고, 그 함수는 오프라인 값을 반환하기 전에 거부한다. [현장 독립 판정](https://github.com/jjh212/SoundDevice/blob/8574a5c1b68da240fa6522a1cfd4930446881c5e/docs/development/STEP08/STEP08_A06_03_ENDPOINT_PERIOD_FIELD_RECOVERY_HOLD_KO.md) · [D3 관문](https://github.com/jjh212/SoundDevice/blob/4fe392751cb6fd1273f277ca855cc3ee7584b921/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L86) · [대기 표본 및 시작 관문](https://github.com/jjh212/SoundDevice/blob/4fe392751cb6fd1273f277ca855cc3ee7584b921/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L183)

## 후속 실행기에 적용할 판정

| 구간 | 필요한 근거와 처리 |
| --- | --- |
| 설치 후 등록 전 | 검증된 대상 엔드포인트를 한 번 조회·해제한다. 기존 단일 온라인·유휴·점유·회수 관문, 패키지 신원·서명·저널 확인을 유지한다. 기존 관문을 통과한 뒤에만 등록한다. |
| 앱 선택 대기 | 일반 A06-03에만 대기 전용 원자료 읽기를 적용한다. 매 표본에 UTC/QPC, D3 전체 필드, 대상 경로·예약·관찰기 상태, ASIO 프레임 신선도와 판정을 남긴다. 조회 성공, 장치 한 대, `Online=0, Active=Running=Revoked=0`, 예약·프레임·대상 활성 세션 없음이 함께 확인되면 `WAIT_IDLE_OFFLINE`으로 계속 기다린다. 온라인 유휴도 계속 기다린다. |
| 앱 시작 중 | 단일 온라인 상태에서 예약 또는 ASIO 세대가 먼저 보이고 신선한 P2가 아직 없으면 준비 중으로 기록한다. 대기 중 실제 세대가 생긴 뒤 종료되거나 바뀌면 원인을 남기고 중단한다. 최초 관측을 자동으로 다시 시작하지 않는다. D3 호출 오류, 장치 수 불일치, 회수, 경쟁 WASAPI, 오프라인과 점유·프레임의 모순, 확인된 잘못된 앱·DLL·포맷은 근거를 저장하고 중단한다. |
| 30초 시작 | 단일 온라인, 비회수 ASIO 소유 세대, WASAPI 비실행, 지정 x64 foobar2000-DarkOne의 PID·실제 로드된 고정 DLL, 동일 epoch/session의 신선한 P2, 관찰기의 실제 48 kHz를 함께 확인해 `GateQpc`를 한 번 기록한다. 32f는 제공되는 호스트 제어에서만 요청한다. 요청 근거가 없으면 미관측으로 남기고 실제 H/S를 기록한다. |
| 30초 관측 및 종료 | 시작 후에는 기존 엄격한 D3 검사와 같은 세대·PID·epoch/session·P2 연속성 조건을 적용한다. 상태가 깨지면 중단한다. 연속성, 시퀀스, 완료 표식, 정상 terminal과 복구를 확인한다. 호스트 P0 전량 근거가 없으면 후보 전체 PCM 일치 판정은 미측정으로 둔다. |
| 원복 | 설치 저널·소유권·예약·경로 유휴 관문을 유지한다. 일반 경로가 다시 막히면 해당 실행의 Full을 남기고 원복 전용 승인으로 넘긴다. 이전 실행 ID에 한정된 승인 명령은 재사용하지 않는다. |

최종 절차는 출력 선택 후 Enter, 60초 WAV 1회 재생 후 Enter의 두 단계다. 이후 자동 관측·시험 재생 정지·원복을 수행한다. [최종 한글 구현·고정 명령](STEP08_A06_03_APP_WAIT_IMPLEMENTATION_KO.md)
