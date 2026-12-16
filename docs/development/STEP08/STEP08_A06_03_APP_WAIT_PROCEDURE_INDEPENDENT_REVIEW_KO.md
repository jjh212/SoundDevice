# 일반 A06-03 앱 대기 절차 독립 판정 및 구현 지시

**절차 검토 통과, 구현 진행 승인.** 제출 커밋은 한영 절차 문서 두 개를 추가했다. 기존 실행기에서 앱 대기와 관측이 공통 `Sample → Query-D3`를 사용하며, 거부된 온라인 검사 표본은 공통 CSV 기록에 도달하기 전에 예외가 발생하는 순서를 확인했다. 이전 현장 실행에서 첫 온라인 검사 통과 후 앱 대기 중 해당 오류가 발생했고 ASIO 관찰은 세션·프레임 0이었다. 마지막 거부 시점의 D3 개별값과 1,536,000 Hz 앱 오류의 인과관계는 미확정이다. [제출 절차](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/STEP08_A06_03_APP_WAIT_PROCEDURE_KO.md) · [현재 표본 처리](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L183)

1. 일반 A06-03의 앱 대기에서만 D3 원자료 읽기와 관측 진입을 나눈다. 토폴로지에 대응한 장치 한 대이며, 오프라인이고 점유·WASAPI 동작·회수·현재 예약·대상 활성 세션·신선한 PCM이 모두 없는 표본에 한해 기록하고 대기를 계속한다. 조회 오류, 유효하지 않은 라우팅·소유 증거, 장치 수 불일치, 회수, 경쟁 및 모순은 원자료를 남기고 중단한다. 저장된 이전 세션의 표식은 현재 공급과 혼동하지 않도록 시각·세션을 대응한다.
2. 실제 30초 시작은 단일 온라인·유효 ASIO 세대·WASAPI 비실행·정확한 foobar2000 프로세스 경로와 PID·로드된 고정 DLL·동일 세션/epoch의 신선한 48 kHz P2를 모두 확인한 뒤 한 번만 한다. 기존 실행기의 파일명 비교를 실제 지정 앱 경로 증거로 보강한다. 관측 후 세대나 세션이 바뀌면 종료한다. 32f 요청 근거가 없으면 미관측을 유지하며 실제 H/S를 기록한다. [현재 시작 및 관측](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L191)
3. 취소·오류·정상 종료 모두 원래 바인딩으로 복구 결과를 확인한다. 앱을 정상 정지하고 기존 서명·등록 소유권·예약·경로 유휴·단일 온라인 D3·저널 조건을 유지한다. 앱 대기 중 유휴 오프라인에서 멈춘 새 실행도 어떤 안전한 원복 경로를 사용하는지 제출한다. 이전 실행의 저널과 해시에 묶인 일회용 복구 명령을 재사용하지 않는다. 관문을 충족할 수 없으면 저널을 보존하고 그 근거를 기록한다. [원복 관문](https://github.com/jjh212/SoundDevice/blob/7ebc9fb5f2996bbb8fe398489a5357c94a53da83/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L603)
4. 푸바에서 지정 ASIO 출력으로 이미 준비한 48 kHz WAV를 재생하고, 완료 안내 후 정지하면 된다. 확인 키나 수동 타이머를 추가하지 않는다. 무설치 검증에서 유휴 오프라인 대기 후 정상 진입 1회, 오류·모순·잘못된 포맷과 앱에서 진입 0회, 시작 후 소유권 상실과 대기 취소 시 종료·원복을 확인한다. 고정 diff, 명령, 무설치 결과를 원격 Git에 제출한다.

이 기록은 절차와 구현 범위 승인이다. 새 실행기와 현장 명령은 제출 후 별도 독립 판정 대상이다. 복구 PASS는 계승하고 후보 A06-03 재생은 미측정으로 유지한다.

## English summary

The procedure is approved for implementation. Only ordinary A06-03 app waiting may continue on a verified idle-offline sample. Strict entry, observation and restoration gates remain. The field run requires a separate approval of the pinned implementation and no-install evidence. The operator action stays at selecting the approved ASIO output, playing the prepared WAV, and stopping after the prompt.
