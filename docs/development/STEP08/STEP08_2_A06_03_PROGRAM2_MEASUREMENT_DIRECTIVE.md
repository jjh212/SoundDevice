# STEP 08.2 A06-03 프로그램 2 측정 / Program 2 measurement

프로그램 1 설치 검증 PASS 이후 설계자가 승인한 최신 현장 순서는 **측정기 설치 완료 → 푸바 출력 사전설정·WAV 재생 → 별도 프로그램 2 명령 입력 → 측정 시작 10초 후 푸바 Stop 한 번 → 종료**다. 앞선 Enter 방식은 이 흐름으로 대체한다. 프로그램 1의 설치 후 즉시 종료 계약을 지킨다. 기존 48 kHz 32f 연결과 30초 PCM 전량 일치 PASS를 계승한다. [프로그램 1 독립 판정](https://github.com/jjh212/SoundDevice/blob/7107a1e864b9bb2331cda7ac3594d77928c8f3ba/docs/development/STEP08/STEP08_2_A06_03_PROGRAM1_METER_INSTALL_VERDICT.md)

- 프로그램 2는 재생 중 입력한 명령으로 즉시 수신·추적을 시작한다. 첫 48 kHz `H=S=32f` PCM을 받은 시점을 측정 시작으로 표시한다. 콘솔 입력, 재생·정지 자동 감지, 푸바 제어, 자동 10초 종료를 넣지 않는다. 실제 공급 프로토콜의 terminal과 같은 세션의 활성 ASIO `stop()` 결과를 수신하면 저장·반환한다. 플레이어 프로세스 종료나 고정 관측 창 완료로 이를 대신하지 않는다. 설계자의 추가 Enter는 없다.
- 명령은 재생 후에 실행되므로 현재 세션의 H/S와 신원은 그 명령으로 받은 P2와 해당 활성 DLL/호스트 신원을 연결해 확인한다. 명령 전에 발생한 시작 ETW 이벤트나 프로그램 1에서 연 추적에 의존하지 않는다. 같은 PID·인스턴스·epoch를 이어서 10초 이상의 연속 P1/P2, 원시 시각, 실제 공급 terminal, 활성 Stop 결과 및 스케줄러 종료 부채를 보존한다. 원본 재생과 캡처의 종료 시간이 같다고 가정하지 않는다.
- 기존 32f DLL `69986038c10e650b687e7f1f7deb63a7a7fddb2e`의 baseline은 `RecoveryStats.finalDebt` 갱신 밖에 있다. 실제 `schedule_.stats().debt`를 해당 세션 종료에서 기록한다. 수신 종료는 해당 스트림의 실제 terminal에 연결한다. 기존 수신의 고정 30초 terminal과 시간 제한을 그대로 쓰지 않는다. SYS·INF·CAT 및 공급 정책을 유지한다. 필요한 경우 위 계측만 포함한 사용자 모드 DLL 및 수신·판독 패키지를 준비하고 어떤 파일을 재생 전에 설치해야 하는지 명시한다. 재생 중인 DLL은 교체하지 않는다. 프로그램 1에 반영이 필요하면 설치 산출물 호환에 한정하고 입력·대기·측정을 추가하지 않는다.
- 현장 전 사전 시험에서 **재생 이후 명령 실행 → 10초 이상 관측 → 실제 Stop 한 번 → 추가 입력 없이 반환**을 하나의 연속 경로로 입증한다. 입력을 열린 채로 둔 시험에서 종료를 확인한다. Stop 지연, 10초 미만, 정상·비정상 terminal, 부채 누락·양수, 잘못된 호스트/epoch, 마지막 2T 미회복을 구별한다. 공급 terminal과 Stop 결과의 기록 순서나 근접 시각 때문에 증거가 유실되지 않는지 확인한다. Qt/UI 자동제어 및 현장 재생 없이 배포할 명령·해시·사전시험 로그를 검증자에게 제출한다.

검증자가 같은 세션의 연속 공급, 마지막 2T 초과 이후 상태, 종료 부채 0, 정상 terminal과 실제 활성 Stop을 확인한 뒤 08.2를 판정한다. 이 지시는 구현·사전검증 범위다.

## English

The approved field flow is **installer finishes → configure output and play the WAV → enter the separate Program 2 command → press foobar Stop once after ten seconds of measurement → finish**. The previous Enter gates are superseded. Preserve the Program 1 install-and-exit contract and carry forward the existing 48 kHz 32-frame connection and exact 30-second PCM result.

- Program 2 starts capture and tracing from the command entered while playback is in progress and reports measurement start after the first 48 kHz `H=S=32f` PCM arrives. It takes no further console input, does not poll for player actions or control foobar, and does not stop at ten seconds. It saves and exits in response to the real producer terminal and the active ASIO Stop result for that stream, without relying on process exit or a fixed capture window.
- Correlate the active DLL and verified host with the PID, instance, epoch and H/S of the P2 records collected after command launch. Do not rely on earlier startup ETW records or an installer-started trace. Preserve ten or more seconds of continuous P1/P2 and raw timestamps, the real producer terminal, active stop and terminal scheduler debt for that same stream.
- The pinned baseline at 48 kHz/32f does not populate the recovery-target-only `RecoveryStats.finalDebt`. Record the actual value from `schedule_.stats().debt` at stream exit and retain the current scheduling policy and installed SYS, INF and CAT. Use the actual producer terminal, with no fixed thirty-second synthetic terminal or inherited capture deadline. If an instrumented user-mode DLL and receiver/reader kit are needed, identify the files to stage before playback. Do not replace a loaded DLL. Any corresponding Program 1 change is limited to installation artifacts.
- Before field use, prove the entire approved workflow and exit with standard input held open. Cover delayed and early Stop, normal and abnormal terminal, missing and positive debt, wrong host or epoch, and unresolved final gaps over 2T. Check that near-simultaneous shutdown records are retained. Provide pinned commands, binary hashes and preflight evidence for independent review. No field run is authorized by this implementation directive.

The verifier decides closure using continuity, the state after the final gap over 2T, measured zero terminal debt, a normal producer terminal and successful active ASIO Stop in the same session.
