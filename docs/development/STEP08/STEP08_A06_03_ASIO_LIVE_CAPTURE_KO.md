# STEP 08 A06-03 ASIO 재생 중 캡처

1번 PASS와 `A06-03_20261216-212517_dc0bd594`의 캡처 지원 DLL 준비 영수증을 인수합니다. 첫 2번은 수신기 시작 전에 0프레임으로 끝났습니다. 당시 명령은 지정 푸바 PID 하나에서만 DLL을 찾았고 모듈 목록을 저장하지 않았습니다. 그 실행의 실제 DLL 로드 주체는 미확정입니다. [독립 HOLD 판정](https://github.com/jjh212/SoundDevice/blob/97cf8fb34b6f80dc42f4dd7a247c747b8cbf217a/docs/development/STEP08/STEP08_A06_03_ASIO_LIVE_CAPTURE_APPROVAL_KO.md)

설치된 ASIO+DSD 0.4.3.0 구성 요소에 amd64 전용 호스트 `ASIOhost64.exe`가 있으며 그 경로와 SHA-256을 고정했습니다. 사후 읽기 전용 관찰에서는 지정 푸바만 있었고 해당 DLL은 로드되지 않았습니다. 전용 호스트가 당시 DLL을 소유했다는 판정은 이 자료만으로 내릴 수 없습니다. ASIO+DSD 문서는 별도 드라이버 호스트 방식도 설명합니다. [구성 요소 문서](https://www.foobar2000.org/components/view/foo_out_asio-dsd) · [무설치 확인 기록](STEP08_A06_03_ASIO_LIVE_CAPTURE_PRODUCER_OFFLINE.json)

## 승인 후 2번 명령

지정 푸바에서 **ASIO+DSD : DSDPCM (Sound-Device)** 로 Downloads의 60초 WAV를 처음부터 한 번 재생합니다. 재생이 진행 중일 때 같은 Windows 세션의 64비트 PowerShell에 공통 문서의 **단일 블록**을 붙여 넣습니다. 기존 설치와 캡처 지원 DLL을 사용합니다. [2번 단일 명령](STEP08_A06_03_ASIO_LIVE_CAPTURE_COMMAND.md)

명령은 같은 Windows 세션의 지정 푸바와 그 PID가 시작한 고정 `ASIOhost64.exe`에서 등록 DLL 경로를 조사합니다. 실행 파일 경로·해시·부모 PID·시작 시각과 모듈 경로를 대조해 유일한 로드 주체를 식별합니다. 수신 직전에 PID와 모듈을 재확인하고, 고정 수신기가 실제 파이프 서버 PID와 사용자·Windows 세션 및 PCM epoch를 검증합니다. 로드 주체가 없거나 여러 개이거나 경로가 불일치하면 실패입니다. [Windows 프로세스 조회](https://learn.microsoft.com/en-us/windows/win32/toolhelp/taking-a-snapshot-and-viewing-processes) · [고정 수신기 소스](https://github.com/jjh212/SoundDevice-Evidence/blob/a05192a37960883f0504f0b3661bce3aa234b553/step08/asio-v110-d3/source/WinTransport.h)

출력은 `CAPTURE=PASS/FAIL`, 수신한 `FRAMES`, `FILE` 경로 또는 `NONE`입니다. 실행 폴더가 생성되면 `RESULT_DIR`도 출력합니다. 30초 전에 정상 종료되면 `COMPLETE_AT_STREAM_END`와 실제 프레임 수를 보고합니다. 실행 폴더의 `ProducerIdentity.json`은 실패 시에도 조사 대상의 PID·부모·이미지·모듈 경로와 수신기 호출 여부를 기록합니다. 앱 정지·출력 변경·재설치 없이 종료합니다.

이번 확인 범위는 Windows 프로세스 조회와 PID 선택의 무설치 시험입니다. 수정 명령의 지정 푸바 재생 중 캡처는 독립 승인 대기입니다.
