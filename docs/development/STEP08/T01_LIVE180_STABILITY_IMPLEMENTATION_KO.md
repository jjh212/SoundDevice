# STEP08 — T01 독립 180초 관측기 안정화 구현 및 실측 준비 보고
[English](T01_LIVE180_STABILITY_IMPLEMENTATION.md)

2026-12-13. [검증자 승인](T01_LIVE180_STABILITY_APPROVAL_KO.md) b37f5e594290584c3daab26f180fcbf8d73f3bf9. [설계안](T01_LIVE180_STABILITY_PLAN_KO.md). 승인 HEAD 대비 Git compare 변경 파일은 관측기/실행기 2개뿐이다. 제품 드라이버/ABI/기존 측정기 동결. 기존 실패 원자료와 복구 성공 보존.

## 확정 신원
- 기존 서명 후보 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0, SYS 5E1EEF88CBF9CF3EFEB6C913E0CAC6CC96E4ED37701CE1F2B4EA3ADB3EDDF380, INF 0A358EEE6ADFFAFB3E4481C90B7BCA60A138C5C78357900D8CCB746C4976CA85, CAT 2FACF6D34A0C773A0E31A40561105174D98428DB5D279AEB1F82C6C9B218E206. 기존 서명 패키지 D:/SoundDeviceLab/STEP08_T01_Live180/SignedCandidate 읽기 전용 재사용. 드라이버 재빌드/재서명 경로 없음.
- 관측기 product/e02/tools/PcmAppObserveStable180Test.cpp, commit cbb1cd743b473cbc26933f0f6407e9a2b0736715, blob e496665141b334041288f35b5906bda86aaf6e8a.
- [실행기](Run_STEP08_T01_Stable180.ps1) commit 9196a51e813d44f26d2b0c06d5fba8483f55397f, blob 7a06e62774382d4018322a8fa3881220f447ab20. D:/SoundDeviceLab/STEP08_T01_Stable180 분리. 기존 복구 저널 확인, 기존 바이너리 검증, 측정기만 컴파일, 모의시험 자동 실행.

## 구현
1. 독립 supervisor QPC 180초/콘솔 ESC, 관측 개시 및 종료 원시 QPC 즉시 저장. 취득 worker 별도 프로세스, 정상 종료/ARM/공급 실패 후 자동 재시도, 무공급 대기. 활성 Chrome 연속 관측이나 RUNNING 상태에서 3초 무PCM은 시도 실패로 기록하고 재연결(합격 한도 아님). 100~800ms backoff. watchdog 10초 무응답은 worker 종료 요청/격리, 강제 종료 후 정리 불확실 시 중복 소비기 금지하고 180초 관측 유지, 정확한 ETW logger만 관측 후 정리. 치명적 종료/정리 불확실은 HOLD; 정상 PCM 실패와 구분. ESC는 콘솔 포커스 필요, 실제 키 동작 현장 확인 필요.
2. 32MiB 제한 큐와 별도 writer, P2.bin 점진 저장, queue overflow/쓰기 실패 기록. 원자료 유실 또는 불완전 spool PASS 금지. 수신 경로 7 credits NORMAL Pro Audio 유지. supervisor/worker 자원 및 queue peak 기록. COM 포맷 통지 별도 스레드, 상태 조회 1초, 통지 누락/실패 기록. 화면 1초 경과/포맷/실제 frames/누적 P2/실패/최근 공급 공백 및 P01 pending. 별도 audit로 P1/P2 원본 대조, 독립 P1/P2 시간축 P02~P05, P0 미측정, 관측 cutoff 뒤 drain tail 분리. 실제 P1/P2/ARM/source start(branch20 존재 시)/driver terminal/STOP 요청/관측 terminal QPC. 전환별 signed ms 및 미복귀 tail, 통지 대응 모호 또는 통지가 새 첫 수신 뒤라 대응 미확인인 경우 통지 기준 미측정. 전체 PASS 대신 PASS_EPOCHS_PENDING_TRANSITION_REVIEW 또는 FAIL_OR_UNPROVEN. 무PCM 전체 PASS 금지.
3. 동일 관측의 사후 디지털 분석: 20ms 경계, 최대 100ms 내부 baseline, 채널별 실제 PCM integer/float 정규화 분석 사본, abs delta/peak/RMS/zero count, 0.15 또는 baseline delta RMS의 6배 중 큰 값 후보, 연속 양방향 spike 후보; 판정 한도 아님. epoch frame·packet QPC, P1/P2 후보·귀속, cross-epoch 경계 delta와 P1/P2 정확 일치 근거. 실제 결함은 기존 P01/호환성 기준, 후보만 실패 금지. 포맷 차이 경계 연속 파형/아날로그 청감 주장 금지. PopTickCandidates.csv, PopTickEdgeSummary.csv, PopTickTransitions.csv, FormatTransitions.csv, Unrecovered.csv. 모든 알림 원시 시각 FormatNotifications.csv. 실패 epoch의 자료 부재 또는 디코드 불가 시 미측정/미확인.
4. 관측 수집/manifest 뒤 복구 전 CaptureReview 비음원 스냅샷(부분/열린 파일 표시), 정상 전체 Review 및 원본 ZIP은 복구 결과 포함; 복구 HOLD여도 검증된 수집자료 압축. 원본 P1.etl/P2.bin 로컬만. DevCon 1은 신원과 실제 기능 우선 확인, 재부팅 자동 실행 금지. 필요 시 정확한 롤백 장치 1회 restart, 실패 시 저널 유지. 기존 3초 PCM 복구 검증. 관측 종료 후 사용자 탭 닫기/Enter 강제 없음; 앱이 복구를 막으면 HOLD 및 증거 보존. 같은 명령 재실행은 이미 수집된 관측을 재측정하지 않고 복구/압축 재개.

## 검수 상태/남은 한계
Git compare 및 소스 blob·실행기 pin 정적 확인 완료. Windows SDK/실제 장치 접근 불가로 컴파일·실제 모의시험·ESC·현장 동작 미실측. 실행기에서 장치 갱신 전 observer 컴파일과 자동 mock 3초 deadline/2초 simulated ESC(첫 worker 실패 및 다음 worker 유지), spool 및 PCM16 decode 자체 시험을 수행한다. 실제 입력/실제 180초/ACX/ETW/팝 분석 결과는 현장 확인 대상이다. worker 강제 종료 시 커널 cleanup 미확인으로 관측만 유지하며 재ARM 금지; 실제 파일 I/O/OS 치명적 hang에는 부분 보존 한계 존재. 저장 큐/프로세스 시작/ETW 종료·재연결 및 관측 자체 오버헤드가 측정값에 포함되므로 실제 측정 후 비교. 실제 적용 지연·팝/틱 후보·B31 원인 및 480f 공유 협상 원인 아직 미확정. 기존 공급 실패를 삭제하지 않으며 제품 PASS 없음. 신규 제품 수정/독점 회귀는 실제 원인 확인 후 필요 범위만. T02~T08 미실측.

## 설계자 추가 확정 — 압축 도구 7-Zip 전용
실행기 1f71e295d55b7f0eec08176a9bba2b096929a601, blob f9ae01e6aa5d50b4fdae747c066857906102b330으로 교체. 모든 압축을 7z.exe로 수행한다. 원본 폴더에서 직접 400MiB 분할 .7z(.001, .002, …), 비음원 CaptureReview/Review ZIP도 7-Zip 생성. 각 아카이브 무결성 7z t 검사 및 분할 파일별 SHA256 기록, 이전 ZIP 재압축 제거. 원본 로컬 보존 정책 유지. 관측기/제품 변경 없음. 실제 Windows 압축 실행은 미확인.
