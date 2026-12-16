# 일반 A06-03 자동 경로 독립 판정

**무설치 PASS / 현장 HOLD.** 실행기 `7fdace1d1da82f1f036a76794f124468455267be`의 원격 6 blob 및 한영 고정 명령 일치를 확인했다. 고정 코드로 자동 응답 5건, 기존 대기 14건, D3·원복 29건을 Windows 무설치 환경에서 독립 실행했다. 준비 응답 전 설치 방지, 잘못된·만료된 응답 거부, 앱·WAV·PID 검증, 기존 엄격한 PCM 진입·정지·원복을 대조했다. Downloads WAV와 지정 푸바 실행 파일이 고정 해시와 일치하고 활성 복구 저널이 없는 상태를 확인했다. [구현 제출](https://github.com/jjh212/SoundDevice/blob/dcc15aee1268c6cd35c9230b25c492db9faff471/docs/development/STEP08/STEP08_A06_03_AUTO_CONTROLLER_REVIEW_KO.md)

지정 앱을 변경하기 전에 화면 관찰을 검증했다. 앱 제어 도구는 설치형 foobar2000 v2.24.6 창을 열었다. 시험 파일을 재생하거나 설정을 바꾸기 전에 해당 창을 닫았다. 이후 직접 실행 파일 경로로 지정 포터블 `D:\11.Music\foobar2000-DarkOne\foobar2000.exe`를 시작하고 사용자 세션의 프로세스 경로와 v2.25.8 창을 확인했다. 앱 제어 도구는 포터블 창을 설치형 앱과 같은 등록 식별자로 나열했으며, 창 재선택 후에도 정확한 창 조회가 `window id 460218 no longer belongs to …; current owner is …`로 거부됐다. 실제 출력 이름이나 지정 WAV 재생을 독립 확인할 수 없으므로 자동 준비 응답을 보내지 않았다.

관리자 실행이나 후보 설치, 임시 ASIO 등록, 재생, 장치 원복은 시작하지 않았다. 이번 실행 ID나 Full은 생성되지 않았다. 포터블 창에서 실제 출력 선택과 WAV 1회 재생을 검증할 수 있는 앱 제어 경로가 확인된 뒤에만 관리자 시작을 요청한다. 기존 엄격한 기술 관문과 원복 조건을 유지한다.

## English summary

The automatic, manual regression, and D3 recovery fixtures passed independently. The pinned portable foobar2000 process launches, but the Windows UI controller rejects its enumerated window owner identity. Field execution is held before administrator elevation, driver replacement, or playback. No automatic readiness acknowledgement or field evidence was produced.
