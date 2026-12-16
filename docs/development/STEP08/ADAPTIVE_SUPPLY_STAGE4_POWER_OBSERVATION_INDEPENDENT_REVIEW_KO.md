# STEP 08 WPR Power 진단 실행기 — 독립 검토 및 수정 지시

[English](ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_INDEPENDENT_REVIEW.md) | 한국어

**현장 승인 보류.** 고정 실행기·진단 도우미·모의 시험의 네 Git blob을 원격에서 확인했다. `D0-Diagnostic`은 기존 Exclusive 후보로 연결되고, 진단 분기는 `Register-Candidate`, `ActivationEnabled=true`, `Capture-Trial` 전용 분기와 분리되어 있다. 기존 D3 조건과 설치 뒤 `finally`에서 원복을 시도하는 경로도 확인했다. WPR의 인스턴스 옵션은 시작·표식·상태·종료·취소 호출 마지막에 붙고, 기존 세션 확인은 읽기 전용이다. 실행 호스트에서 WPR 상태와 Power 프로필 및 ETW 목록을 읽기 전용으로 확인했다. 실제 추적 시작, 후보 설치·재생, 원복 실측은 시행하지 않았다. [디스패치](https://github.com/jjh212/SoundDevice/blob/a8f192951f031a86a88b9fc6847799af0c29d00c/docs/development/STEP08/Invoke_STEP08_AdaptiveStage4Preflight.ps1#L272) · [현장 분기](https://github.com/jjh212/SoundDevice/blob/a8f192951f031a86a88b9fc6847799af0c29d00c/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L829) · [WPR 인스턴스 규칙](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/wpr-command-line-options#instancename)

1. **추적 준비 후 설치 직전 상태가 검사되지 않는다.** 기존 바인딩·포맷·기본 출력·활성 세션·ASIO 점유 검사가 먼저 실행된다. 그다음 WPR/ETW 조회, WPR 시작, 시작 표식이 진행된다. 이후에는 시간 상한만 확인한 뒤 원복 저널을 만들고 드라이버를 교체한다. 추적 준비 중 대상 재생이나 바인딩이 바뀌면 과거 상태로 설치를 결정할 수 있다. 진단 모드에서 추적 시작 뒤에도 기존 설치 직전 검사를 적용한다. 상태가 변경되었거나 미확인인 모의에서는 설치 호출이 0회이고 이 실행의 추적만 정리되는지 확인한다. [현재 설치 순서](https://github.com/jjh212/SoundDevice/blob/a8f192951f031a86a88b9fc6847799af0c29d00c/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L791)
2. **ETL 저장과 검증 가능한 추적을 구분해야 한다.** 고정 도우미를 실제 함수 그대로 사용한 메모리 모의에서 마지막 표식 실패(`END_MARKER_FAILED`), WPR 수집기 상태 조회 실패(`COLLECTOR_STATUS_UNVERIFIED`)가 각각 기록되더라도 최종 헤더의 손실 수가 0이면 둘 다 `Trace=CAPTURED`가 나왔다. 저장된 ETL은 보존하되 표식 또는 유실 확인의 미확인을 결과에 구분한다. 유실 수가 0이어도 필수 상관 증거가 빠진 표본은 원인 판정에 쓰지 않는다. 두 경우 모두 설치 이후라면 기존 원복 경로와 Full 증거 게시가 유지되는지 확인한다. [추적 종료·분류](https://github.com/jjh212/SoundDevice/blob/a8f192951f031a86a88b9fc6847799af0c29d00c/docs/development/STEP08/Stage4PowerObservation.ps1#L74)

두 보완과 오프라인 재현을 완료하면 실제 diff, 고정 실행기와 1회 재생 전 진단 명령으로 다시 제출한다. 이 검토로 실제 WPR 또는 현장 설치·재생을 실행하지 않는다.
