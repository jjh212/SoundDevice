# 일반 A06-03 앱 대기 절차 독립 판정 및 구현 지시

**절차 검토 통과, 구현 진행 승인.** 제출 커밋은 한영 절차 문서 두 개를 추가했다. 기존 실행기에서 앱 대기와 관측이 공통 `Sample → Query-D3`를 사용하며, 거부된 온라인 검사 표본은 공통 CSV 기록에 도달하기 전에 예외가 발생하는 순서를 확인했다. 이전 현장 실행에서 첫 온라인 검사 통과 후 앱 대기 중 해당 오류가 발생했고 ASIO 관찰은 세션·프레임 0이었다. 마지막 거부 시점의 D3 개별값과 1,536,000 Hz 앱 오류의 인과관계는 미확정이다. [제출 절차](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/STEP08_A06_03_APP_WAIT_PROCEDURE_KO.md) · [현재 표본 처리](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L183)

1. 일반 A06-03의 앱 대기에서만 D3 원자료 읽기와 관측 진입을 나눈다. 토폴로지에 대응한 장치 한 대이며, 오프라인이고 점유·WASAPI 동작·회수·현재 예약·대상 활성 세션·신선한 PCM이 모두 없는 표본에 한해 기록하고 대기를 계속한다. 조회 오류, 유효하지 않은 라우팅·소유 증거, 장치 수 불일치, 회수, 경쟁 및 모순은 원자료를 남기고 중단한다. 저장된 이전 세션의 표식은 현재 공급과 혼동하지 않도록 시각·세션을 대응한다.
2. 실제 30초 시작은 단일 온라인·유효 ASIO 세대·WASAPI 비실행·정확한 foobar2000 프로세스 경로와 PID·로드된 고정 DLL·동일 세션/epoch의 신선한 48 kHz P2를 모두 확인한 뒤 한 번만 한다. 기존 실행기의 파일명 비교를 실제 지정 앱 경로 증거로 보강한다. 관측 후 세대나 세션이 바뀌면 종료한다. 32f 요청 근거가 없으면 미관측을 유지하며 실제 H/S를 기록한다. [현재 시작 및 관측](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L191)
3. 취소·오류·정상 종료 모두 원래 바인딩으로 복구 결과를 확인한다. 앱을 정상 정지하고 기존 서명·등록 소유권·예약·경로 유휴·단일 온라인 D3·저널 조건을 유지한다. 앱 대기 중 유휴 오프라인에서 멈춘 새 실행도 어떤 안전한 원복 경로를 사용하는지 제출한다. 이전 실행의 저널과 해시에 묶인 일회용 복구 명령을 재사용하지 않는다. 관문을 충족할 수 없으면 저널을 보존하고 그 근거를 기록한다. [원복 관문](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L603)
4. 설계자가 조작하는 **모든 단계는 명시적인 Enter 확인을 기다린다.** 자동 관측과 상태 검사는 각 확인과 독립적으로 수행한다. 아래 조작 순서와 예외 안내를 실행기에 표시하고 한영 고정 명령 문서에도 적는다.

## 설계자 안내와 Enter 확인

명령을 실행하면 먼저 시험 대상과 이번 실행이 설치·재생·원복 중 어느 단계인지 표시한다. 모든 조작 안내에는 사용할 앱과 화면 위치, 지정 출력이나 파일, 준비가 끝났다고 판단할 기준, Enter를 누를 콘솔을 포함한다.

1. **시험 전 준비 확인.** 격리 시험 PC, 관리자 PowerShell, 푸바 및 기존 Sound Device 재생 정지 상태를 안내한다. 변경할 준비가 되면 Enter를 받는다. 그 뒤 설치 직전 상태와 기존 패키지 관문을 적용한다.
2. **출력·WAV 준비 확인.** ASIO 임시 등록과 사용자 안내 뒤 `D:\11.Music\foobar2000-DarkOne\foobar2000.exe`의 `Preferences → Playback → Output`에서 `ASIO+DSD : DSDPCM (Sound-Device)`를 선택하고, Downloads의 동일 해시 WAV가 목록에 있으며 업샘플링·PCM 변환 DSP가 꺼져 있고 재생이 정지돼 있는지 안내한다. 모든 준비가 끝났을 때 Enter를 받는다. 이때 측정 타이머는 시작하지 않는다.
3. **재생 확인.** 목록의 60초 시험 WAV를 처음부터 **한 번만** 재생하고 콘솔로 돌아와 Enter를 누르게 안내한다. 반복 재생은 끈다. Enter보다 먼저 재생되더라도 측정 창에 포함하지 않는다. 확인 뒤 실제 지정 앱·PID·로드 DLL·온라인 ASIO 소유권·동일 세션 48 kHz P2를 확인하여 `GateQpc`를 한 번 기록하고 30초를 시작한다. 파일 끝이나 공급 중단으로 같은 재생에서 30초를 채우지 못하면 미완료를 기록하고 자동 반복이나 재시작 없이 종료 절차로 넘어간다. 재생 오류가 표시된 경우 성공 확인으로 Enter를 누르지 않도록 안내하고, 현재 단계에서 취소하는 키와 원복 결과 확인 방법을 보여준다.
4. **정지·원복 전 확인.** 30초 관측 완료 또는 조작이 필요한 중단 상황에서 재생을 정상 정지하고 필요한 경우 푸바를 정상 종료하라고 안내한다. 설계자가 조작을 마치고 Enter를 눌러야 다음 단계로 넘어간다. Enter를 받은 후 유휴·소유권·등록·예약·경로와 기존 원복 관문을 별도로 확인한다. 시험 중 다른 사용자 조작이 추가될 경우에도 화면 안내와 해당 단계의 Enter를 요구한다.

Enter는 표시된 단계에서만 소비한다. 이전부터 입력된 Enter나 자동으로 도달한 상태가 다음 조작의 승인으로 이어지지 않도록 단계별로 처리한다. 화면 대기 동안 기존 안전 관측, 오류 처리, 취소 및 저널 조건을 유지한다. Enter 입력만으로 관측을 합격시키거나 드라이버 교체 관문을 통과시키지 않는다. 무설치 검증에는 단계별 무입력 대기, 이전 입력의 재사용 방지, Enter 이후 기존 관문 거부, 관측 뒤 정지 확인을 포함한다.

이 기록은 절차와 구현 범위 승인이다. 새 실행기와 현장 명령은 제출 후 별도 독립 판정 대상이다. 복구 PASS는 계승하고 후보 A06-03 재생은 미측정으로 유지한다.

## English summary

The procedure is approved for implementation. Only ordinary A06-03 app waiting may continue on a verified idle-offline sample. Strict entry, observation and restoration gates remain. The field run requires a separate approval of the pinned implementation and no-install evidence. Every operator action requires an explicit Enter in its own stage. The detailed cues cover preparation, output and fixture setup, one pass of the 60-second WAV, and stopping. Enter alone cannot open the measurement or rollback gate.
