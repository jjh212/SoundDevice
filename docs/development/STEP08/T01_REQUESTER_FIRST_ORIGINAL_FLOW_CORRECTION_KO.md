# STEP08 — T01 기존 6단계 실행 절차 고정 및 선행 준비 자동화 수정
[English](T01_REQUESTER_FIRST_ORIGINAL_FLOW_CORRECTION.md)

2026-12-13 KST. 설계자 확정 순서(변경 금지): 1. 명령 전 YouTube 이미 켜져 있음. 2. 명령 실행. 3. 드라이버 로딩. 4. 기본 재생장치와 주파수 교체 안내. 5. 교체 후 Enter. 6. 측정 시작. 기존 YouTube 재생 유지. 일시정지, 재생 재개 신호, Chrome 자동 실행, 새 페이지, 추가 Enter 금지. 실험 중 사용자가 맞춰야 하는 시점 없음. 기존 자동 복구와 모든 native 7z 압축 유지.

## 기존 실패 원인과 수정
설계자 현장 화면은 48kHz/24 valid/32 container, 480f P2 증가(14.2s까지), WAIT driver RUN=0 안내 반복. 기존 480f RUN 상태에서 무조건 선행 요청 대기한 구현자 설계 오류. 화면의 YouTube paused는 실제 세션 관측값이 아니었다. 이 오류를 사용자 조작 탓으로 기록하지 않는다. 기존 화면은 전체 원본/실측 보고서가 아니며 실제 중단/복구 결과는 미확인.
실시간 ETW schema v1의 accepted 판정도 기존 코드에서 잘못된 offset을 참조했다. 실제 word16 selected,17 running,18 protected,19 format_valid,20 submission_fault,21 rate,26 block_align,31 bytes,34 NTSTATUS; ARM word33 detail mask/34 NTSTATUS. 수정하여 실제 record와 일치시켰다.

## 구현
- 기존 진단 서명 패키지 1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d / SYS F03FEC08AF3D1FEA60CE9726D6119AFDBDC7FBF6F8095EAA8B665792A039B7B9 재사용. 제품 변경, 재빌드·재서명 없음.
- Observer 2c4c426017329f50a713b9fa2a06ec8fe44861c9, blob 83a85fc33f86c3cb1b7f557493b02ee80982091a; runner blob d03a08eaf2e769ffedb6387d06b58a5841dd1a20. 새 OriginalFlow root로 이전 자료/저널 보호. 기존 실행기의 단일 설치 및 해시/복구 경로 유지.
- 드라이버 로딩 직후 기존 default 변경 전에 지정 Sound Device endpoint에 기존 consumer 및 lifecycle ETW 연결. 준비 때 해당 endpoint가 기본 장치일 필요 없음. 실제 ARM 성공 RUN=0 및 target 48kHz stereo float32 mix, 다른 활성 세션 없음, 합법 68f 조건인 경우만 기존 test-only requester 시작. 실제 engine current/accepted P1 metadata/P2 68f 확인 뒤 통상 device/48kHz/Enter 안내. 내부 자동 준비 한도 8초(합격 기준이나 사용자 준비 시간 제한 아님); 준비 불충족이면 requester 정지·준비 미확인 기록 후 동일 설정 안내. 기존 RUN=0 대기를 측정 중에 계속하지 않음. 이 경우 실제 480f 관측은 진단 증거이며 68f 선행 성공으로 처리 금지. 초기 target이 이미 기본/활성 또는 48kHz가 아니면 선행 준비는 성립하지 않을 수 있음. 강제 stream 중단, OS/registry 변경, 임의 format 변경 없음.
- 설정 변경 준비는 무제한. Enter는 기존 콘솔 입력(필요시 CONIN$)에서 한 번 수신, 그 시각 QPC부터 정확히 180초 deadline. 준비/측정 원본을 연속 보존하고 ObservationStart/Scope, P1/P2 QPC로 분리. 측정 frame count, clock, observed packet counts, marker windows, pop edges는 Enter 이후 범위; 전체 P1/P2 equality는 준비 포함 전체 원본에 대한 비교. SourceLifecycle은 준비 포함, within_observation으로 구분. 이미 준비 중 생성된 ARM은 별도 preparation_arm_events. ESC 준비/관측 취소 및 부분 보존, requester 150초 자동 해제. 실제 해제 및 route/format 전환 확인 필요. 준비 실패를 P01 exactness와 혼동하지 않는다. 일반 YouTube에는 독립 통제 Chrome 신호 reference 없음; 최종 믹서 PCM 소유권은 불충분하면 미확인.
- 모든 출력 native 7-Zip (-t7z), raw .7z.001 direct 400MiB volumes, CaptureReview.7z/Review.7z, 7z t. 새 측정기는 정적 검토만 완료; 실제 Windows 컴파일, console Enter 전달, 선행 준비, 실제 장치 변경 후 동일 68f 소스 유지 및 현장 압축은 미검증. 승인 f2abb00a72deac7167ef2fba1204270d4b73af13의 목적/보호 규칙 유지. T01 정합 미달, T02 보류. 이전 자료 삭제하지 않음.
