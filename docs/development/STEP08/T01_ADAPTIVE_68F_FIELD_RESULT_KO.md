# STEP08 — T01 Adaptive68f 실측 실패: 68f 실제 할당 성공, 최초 B31 및 이중 RUN 분리
[English](T01_ADAPTIVE_68F_FIELD_RESULT.md)

2026-12-13 KST. Run 20261213-214306_f5e23a3c, experiment 20261213-214306_eaaaa77f. 실험 당시 180초 runner e8e9852fe6d36106ad9c3b27c87b031ebfb273b5, observer c4b32191a896ccd983fa68a1dd6f2a3d6dd973ad/blob d2df462ad53d4bae59793a3f27d05d802736e462, EXE SHA256 D765E3A91A2CB3C5B10F6C45CC62ADD1725A8923D2517C4E1FAA4BFD8F7EE355. 기존 진단 제품 1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d/SYS F03FEC08AF3D1FEA60CE9726D6119AFDBDC7FBF6F8095EAA8B665792A039B7B9, build/sign false. Windows observer compile 및 mock PASS, C4101 경고 1건.

## 실측 판정
P01 FAIL_OR_UNPROVEN, 223 epoch/223 실패/0 PASS, P1/P2 0 frames. 준비 구간 28 epochs, 180초 관측 구간 195 epochs. 포맷 변경 통지 0, 요청 generation0; 초기 실제 mix 48kHz이므로 이번 run은 44.1kHz나 주파수 변경 자동 대응의 실증이 아니다. 준비 29.3220895s, Enter QPC 292802217078, cutoff 294602217078(10MHz). 
1. 초기 active 세션 0, zero-RUN ARM 확인. 48kHz target68 legal, InitializeSharedAudioStream=0x0, Start=0x0. source1 48kHz24/24 stereo 408B/6B=68f, 2 packets. 9,944,128 render frames 제출/146235 events/timeout0. OS 요청 및 실제 ACX 할당 성공; 소비자 공급 성공 아님.
2. 최초 source1 RUN QPC292530770907, bind kind10 QPC292530771069. epoch1 Boundary.csv: B20/B21 attach, B1/B2 packet1 current0 next0 running1 slot1 accepted(408B), 이후 B31 packet0 current0 next0 slot0 invalid, STATUS_DATA_ERROR 0xc000003e, accepted_records0. source diag first packet0 QPC292530785983 detail0/status0xc000003e, 다음 packet1 QPC292530801228 submission_fault1. epoch2 B31 packet335/current335/next335 slot1 valid, submission_fault1. epoch1~15 reason6, 단일 source 반복 fault. 최초 packet0 미접수 및 slot generation 정확한 원인은 아직 미확정; 후속 14회는 기존 fault 유지와 분리. 
3. Chrome 활성 전환 후 source2 RUN QPC292680317625, 48kHz24/24 stereo 2880B/6B=480f. 동일 RAW pin1/codec0/offload0. source1 68f와 source2 480f 동시 RUN 약192.213s(첫 source1 stop kind4 QPC294602445404). epoch16~223: 208 ARM failures running_count2/detail16/STATUS_INVALID_DEVICE_STATE(0xc0000184), Win32=22, B31=0; terminal_reason2는 실패 후 STOP 결과이지 정상 공급 아님. SourceLifecycleStatus explicit_multisource_rejects=0은 kind 기반 별도 카운터이며 ARM reject mask16 208건과 모순 아님. shared engine query snapshots 225개: 480f/앱0/requester0 2개, 68f/requester만 15개, 68f/Chrome+requester 208개. current68은 최종 단일 PCM 경계 증거 아님. ETW lost/malformed/discontinuity0, live pending0.
4. 기능 복구 FUNCTIONAL_CORE_PASS_ROUTING_DIFFERENCE_RECORDED. observer_exit1/runner_exit0/collection complete. 기능 복구와 시험 합격 구분.

## 자료 무결성 및 제한
제출 Review.7z SHA256 2A241886621E42E14505339D1F56F3E768B46E60FCF302C17F183E95E2069472. libarchive 읽기 전용 추출 6588 files. FileHashes.csv 7034 entries: review 포함6585 size/hash 전부 일치, 449 누락은 원음 제외 P1.etl/P2.bin/MockSpool.bin, 불일치0. Review-only3는 manifest 및 snapshot/identity. 원본 분할 2108736B SHA256 A4B9C4E3D1DB56AA6B42F1037A3DAD5BD783F2DF996F092A5894D5BAD0592ADD는 포함된 identity 선언만 확인, 실제 원본 미제출. raw ETL/PCM 독립 재디코딩 미수행. 공개 보고서에 수치와 핵심 해시만 등록, 전체 archive/raw evidence 미전송.
- Results.txt SHA256 d529f48fbbff6cf3db7b871a968fdd2a52c84489d615d6ad6e825fb3befd9e11
- Request_1/Request.log SHA256 d7defe91d15d31eaf313e8636ab94baea2e981878b9e8b91d44eaba4682e5e13
- Epochs.csv SHA256 7e26c45e1910cbd70464312fd87fb58d6da4622893ddb09107de0d2f77122963
- epoch_1/Boundary.csv SHA256 6612d28ddb883f284e428c0f7bd5ce761bc3e0d23f2c3b5d3fe900aacd5d370d
- epoch_2/Boundary.csv SHA256 5c331a94b837b17500bc753a32cba21d21a996b1f0798d2334a9f6eaea658bdf

## 후속 구현 방향
이미 입증된 API 요청 및 동시 RUN 실패를 반복 확인하기 위한 15초 실행 금지. 우선 기존 P01 성공 startup과 RUN 후 packet1 선행 제출/B31 최초 오류를 비교하여 실제 slot/generation 및 소유권 원인 해결. 별도로 test-only requester와 Chrome의 독립 ACX source 문제 해결; arbitrary source selection, running guard 제거, PCM 분할/재생성 금지. 동일 fault generation의 무의미한 재ARM 반복을 제거하되 실제 source/format 변화에 자동 복귀하고 관측 및 증거 수집 유지. 최신 개정 ab7521566b5c83f7f12603a2040faa39bbddcb12: 신속 자동 준비, 15초 개발 실험, 기존 6단계 유지. 이번 기록은 실측 결과 분석이며 코드 수정/신규 실측 없음. T01 미완결/T02 보류.
