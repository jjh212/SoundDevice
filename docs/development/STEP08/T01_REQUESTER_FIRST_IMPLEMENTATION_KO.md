# STEP08 — T01 68f 선행 요청 및 Chrome 합류 통제 실측 준비
[English](T01_REQUESTER_FIRST_IMPLEMENTATION.md)

2026-12-13 KST. [독립 검증 승인](T01_MIXER_BOUNDARY_REQUESTER_FIRST_APPROVAL_KO.md) f2abb00a72deac7167ef2fba1204270d4b73af13. 기존 Chrome 선행 결과와 실패 이력 보존. 목적: 실제 Windows 최종 믹서 단일 68f 경계 성립 여부. T01 정합 미달, T02 보류. 제품 수정 및 상시 requester 채택 없음.

## 신원 및 변경 범위
- 이전 진단 드라이버 1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d, signed SYS F03FEC08AF3D1FEA60CE9726D6119AFDBDC7FBF6F8095EAA8B665792A039B7B9, INF A532B041B249971C0A310A5597667BBCB7DF37BCCC4A7DEB4830141BEFE5F10F, CAT 4622E3157DB1C83FA998F8DC788D2686AC3DF6A5520FFBB21986A8BD5D1BC804 재사용. 이전 D:/SoundDeviceLab/STEP08_T01_MixerBoundary/SignedCandidate 및 signing/build receipt와 파일 해시 일치 필요. 재빌드·재서명 경로 없음. 기존 복구·기존 인증서 검증 유지.
- 기존 진단 관측기의 계측·공급 검증 코드 재사용, 새 시험 전용 변형 product/e02/tools/PcmAppObserveRequesterFirstTest.cpp commit b5436dbb0abff35f4e085d6c627239d6121c406d, blob 0a50a174b1092a73b07e41775a69843021ccd4d5. 실행기 [Run_STEP08_T01_RequesterFirst.ps1](Run_STEP08_T01_RequesterFirst.ps1) blob 45dcc7b205a48c47652407096b145d17dea13127. 새 루트 D:/SoundDeviceLab/STEP08_T01_RequesterFirst. 승인 HEAD 대비 신규 관측기·실행기만 변경(보고서 제외), 제품 소스·ABI·보호·공급 알고리즘 불변. 관측기만 /utf-8 컴파일.

## 절차
1. 준비 무제한. Sound Device 기본 출력, 48kHz. YouTube 및 Chrome의 모든 오디오/비디오 탭을 닫고 다른 해당 장치 재생을 종료. Chrome 브라우저 자체를 강제 종료하지 않는다. Enter 후 독립 180초 시작. 중간 시각에 맞추는 조작 없음.
2. 기존 소스 진단 provider를 file+real-time ETW로 열고 ARM 성공 시 실제 running_count=0/online/sole device/mask0/status0와 consumer session 일치 확인. RUN=0 관측 이후 requester 요청 허용, 요청 직전 Chrome/other/requester 활성 세션 재확인. 이 조건은 승인된 선행 순서 증거이지 성능 수치 관문이 아니다. 실제 순서는 원본 전체 QPC/sequence로 사후 대조. 실시간 ETW 순서 지연은 제한된 재정렬 버퍼로 처리하고 미해결/손실은 미입증. 세션 상태만으로 RUN=0 판단하지 않음.
3. 기존 test-only IAudioClient3 68f 요청(48kHz 실제 float32 stereo mix, requester 997/1499Hz L/R peak .003). 실제 current 68f/48kHz, requester active/Chrome·other inactive snapshot, 단일 RUN 및 허용된 P1 metadata(source/session/68f), 동일 consumer의 실제 P2 48kHz/68f 공급 확인 후 Chrome 시험 페이지 자동 실행. Live P1 metadata는 payload exact 판정이 아니며 사후 기존 P1/P2 대조 필요. 로그와 페이지 표시/가시성·실제 재생은 구분. Chrome 페이지가 열린 뒤 START 버튼 한 번 누름. 자동 실행 실패 시 준비 완료 시각에 정확한 로컬 HTML 경로 출력(Chrome으로만 열기). 실패 또는 조건 미확인이면 무리한 Chrome 재생을 요구하지 않고 180초 관측 유지.
4. Chrome 원본 비보호 로컬 WAV: 48kHz stereo PCM16 431/659Hz L/R peak .01, 시작/끝 480f ramp, 45초. HTML 버튼의 명시적 재생 동작, 자동 종료 및 src 제거. 150초 요청 해제 시각에 브라우저 시험 페이지 재생 만료(브라우저 벽시계 기반 타이머, 실제 해제는 세션/ACX 로그 확인). 이후 180초까지 복귀 관측. 시간 배분은 구현자 선정, 합격 기준 아님. ESC 언제든 관측 부분 종료; 페이지 재생 중 ESC면 페이지를 닫아 음원도 종료한다(브라우저 강제 종료 없음). 요청 스레드는 ESC/150초에 중지·해제. 실제 재생 순서/Chrome 종료/해제 미관측은 미입증. 이전 재생 메시지 누락 문제를 방지하기 위해 실행 전 절차를 제시하고 페이지에 명시적 START 버튼을 제공.
5. **YouTube 대신 통제 Chrome 로컬 음원 경로를 선택했다.** 실제 YouTube 경로와 구분하고 원 T01 합격으로 사용하지 않는다. 별도 사후 YouTube 시험이나 8rate 반복은 이번에 추가하지 않는다.

## 판정 근거
SourceLifecycle.etl/CSV/Status, LiveSourceStatus.txt, SupervisorEvents, Request.log, RenderStats, SharedEngine, Sessions, P1/P2 및 기존 Clock/Delay/Resources/PopTick. MixedSignalMarkers.csv: 48kHz 2ch의 연속 full 1초 프레임 창에서 requester 997/1499 및 Chrome 431/659의 정규화 상관 진폭·채널 RMS, 첫/마지막 P1/P2 QPC, 해당 packet 전체 P1/P2 bytes 동일 여부. 창별 임의 합격 문턱 없음. requester 단독 대비 Chrome 합류/종료 신호 변화와 실제 source/RUN/period/time 및 동일 PCM 비교를 결합. 2개 신호가 같은 허용 P1/P2에 포함되었는지 검토하고, 단일 source라는 사실만으로 최종 믹서 PCM이라 단정하지 않는다. 누락/불명확 자료 미입증. P01 100%, 비정상 공급 실패0, actual single final 68f P1/P2와 주기 및 합류/종료/해제 확인 필요. 설계된 요청 해제 이후 480f는 별도. 미선택/보호 PCM 읽기 없음, arbitrary source 선택·자체 믹싱·guard 제거·분할 금지.
원본 400MiB 직접 분할 .7z.001, CaptureReview.7z, Review.7z 전부 7-Zip native -t7z + 7z t. 원음 로컬 보존. 기존 자동 복구 및 부분 증거 보존.

## 상태와 한계
Git diff, pins, native 7z 및 no driver rebuild/sign 정적 점검. Windows 컴파일, live ETW/Chrome 창 실행/실제 68f 선행·두 신호·합류·복귀는 아직 미실측. live ETW loss/지연·순서 문제 또는 Chrome 가시성/클릭 실패는 조건 미입증, 사후 자료에서 구분. 180초 관측은 기존대로 유지. 기존 mock은 감독/ESC/deadline/PCM decode/spool/매핑용이고 새로운 실제 ETW/Chrome 경로는 검증하지 않는다. 원본 P1/P2 대조와 marker 분석은 현장 실행 후 생성. 진단 후보 독점 회귀 미수행 이력 유지. 제품 고도화 완료 및 T01 PASS 주장 없음.
