# STEP08 — T01 공유 68f 직접 요청 통제 실험 구현 및 실측 준비
[English](T01_SHARED_68F_REQUEST_IMPLEMENTATION.md)

2026-12-13 KST. [검증 승인](T01_SHARED_68F_REQUEST_APPROVAL_KO.md) 2dd6ca4196515927718da6fed7653bf086771d89. 기존 8rate capability LEGAL, current 10ms 결과 보존. 이번 실험은 48kHz 요청 가능성 확인이며 원 T01의 규격 합격이나 제품 채택이 아니다. T02 보류.
## 신원
제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0, signed SYS 5E1EEF88CBF9CF3EFEB6C913E0CAC6CC96E4ED37701CE1F2B4EA3ADB3EDDF380, INF 0A358EEE6ADFFAFB3E4481C90B7BCA60A138C5C78357900D8CCB746C4976CA85, CAT 2FACF6D34A0C773A0E31A40561105174D98428DB5D279AEB1F82C6C9B218E206 재사용. 제품/ABI/기존 공급 알고리즘/기존 관측기 변경 없음. 새 관측기 product/e02/tools/PcmAppObserveRequest68fTest.cpp commit fa959926061ff57ec93391ae18c79a3a613497c4 blob ea767330d0d4fd8e96a49abbbb4ed006731337f6; [실행기](Run_STEP08_T01_Request68f.ps1) blob 2f5ab49fe17c3d22d4c5d598b36506688483d741. 새 루트 D:/SoundDeviceLab/STEP08_T01_Request68f, 제품 빌드/재서명 경로 없음. 기존 설치/복구 및 서명 검증 유지. 승인 HEAD 대비 신규 관측기/실행기만 변경(이 보고서 제외).
## 실험 절차
단일 최대 180초 QPC 관측. 초기 기본 출력 Sound Device, 48kHz 지원 비트 심도, Chrome 비보호 영상 일시정지, 다른 해당 장치 오디오 정지. 준비 시간 제한 없음. Enter 후:
| 관측 시간 | 시험 요청 | 사용자 |
|---|---|---|
|0~30초|2초 시점 요청 시작, 단독|YouTube 일시정지 유지|
|30~65초|첫 요청 유지|PLAY YOUTUBE NOW에 재생|
|65~95초|첫 요청 정지/해제|YouTube 재생 유지|
|95~130초|두 번째 요청(Chrome 선행 여부 확인)|재생 유지|
|130~180초|요청 해제|자유 재생/포맷 변경|
시간 구간은 구현자 제안 실행 스케줄이며 합격 한도 아님. ESC 언제든 부분 관측 종료, 요청 중지/해제. 사용자가 달리 조작해도 180초 독립 유지, 실제 관측 상태로만 순서·동시사용 분류. 요청은 48kHz stereo float32 실제 믹스 형식인 경우만 실행; 다른 포맷, capability 실패, 다른 활성 앱 확인 시 요청 생략 및 근거 기록. 요청 실패 후 관측 지속; 두 번째 시도 별도. 저지연 요청을 계속 제품에 적용하지 않음.
## 구현 및 결과 근거
- 관측 supervisor 별도 스레드의 시험용 IAudioClient3, 현재 믹스 포맷 그대로 GetSharedModeEnginePeriod 조회, min/max/fundamental 확인 후 InitializeSharedAudioStream(EVENTCALLBACK,68,actual mix,nullptr). 실제 HRESULT와 시작/정지/해제 QPC, GetBufferSize, 렌더 event/padding/누적 제출 frames, before/init-fail/release 직후 및 1초 후 engine snapshot 기록. 저레벨 비제로 식별 가능한 997Hz L/1499Hz R, peak 0.003, 첫480f 선형 ramp의 float32 PCM; 별도 WASAPI render client가 제출한 시험 음원으로 제품 DSP/무음 dummy 아님. 장치 실제 포맷 변환은 Windows 공유 엔진의 정상 동작이며 시험기에서 PCM 강제 변환 없음. 요청 생성/Start/Stop 실패와 정리 불확실은 별도 기록, 실제 처리 지연 및 deadline 이후 정리는 구분. 기존 P1→P2 무손실 판정은 믹서 결과에 대해서만 수행. 앱별 원본 동일·미혼입 주장은 하지 않는다.
- 기존 수신 worker/7 credits NORMAL/Pro Audio 및 안전 제한 유지. 180초/ESC/취득 실패 기록 및 재시도/팝틱/전환/7-Zip 유지. Chrome·정확한 requester PID·그 외 active session을 CSV에서 구분, request order 및 실제 현재 엔진 주기와 QPC 대응. 다른 앱 활성은 경로 미입증으로 기록. request thread 자원은 supervisor 카운터에 포함(단독 분리 미계측). NO_PCM 화면의 unsigned subtraction은 단일 last tick snapshot으로 수정.
- Request_1/2/Request.log, RenderStats.csv, SessionsBefore.csv, SharedEngine_N.txt, Epoch별 ObservedPacketCounts.csv, 실제 P1/P2 원시 자료 및 기존 Clock/DelayMetrics/Resources/PopTick를 연계. 요청 성공만으로 판정 금지. current 48kHz/68 및 동일 시간대 실제 P1/P2 68f, 시간 간격, PCM100%, 비정상 공급 실패0 확인 필요. 실제 혼합/Chrome 선행 또는 해제 후 복귀 미관측이면 해당 항목 미입증. 전체 결과의 request verdict는 REVIEW 필요로 남김. 원래 T01 68f 정합 성공과 분리.
- 실제 다른 active source 및 보호/독점 계약은 드라이버에서 기존대로 적용. OS/registry/property 변경, 사후 패킷 분할, 타이머 가속 없음. 신규 요청은 최대 두 번, 130초 이후 상시 스트림 없음. 7z.exe로 원본 직접 400MiB 분할, CaptureReview/Review ZIP도 7-Zip 및 7z t 검사. 원음 로컬 보존.
## 검수 상태/한계
Git diff 및 pin, 68f API 호출, 7-Zip 경로 정적 점검. 실제 Windows 컴파일 및 모의시험, 68f 초기화/Start/current/P1/P2, 실제 Chrome 동시 사용과 반환 주기는 아직 미실측. 기존 모의시험은 감독/ESC/deadline/PCM16 decode/spool/매핑을 검증하며 실제 저지연 요청은 검증하지 않는다. 스레드 COM/OS hang은 cleanup hold로 남을 수 있으며, supervisor 종료시 프로세스 자원 해제는 별도 확인 필요. KS interface exact identity 미확정은 유지. 다른 mix 표현은 이번 통제 요청에서 미검증. 실제 시험 자료로 판정 후 8rate 및 원 T01 운용 검토; 상시 requester 채택 승인 없음.
