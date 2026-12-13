# STEP08 — FirstRelease15 실측: 최초 준비부터 48kHz68f 정상 공급 복구·P01 PASS
[English](T01_FIRST_RELEASE15_FIELD_RESULT.md)

2026-12-13 KST. 개정 지시 6128d06ef55b17818e75beb1a722a5a61e0b5622, 구현 c20fac29036def8f34005fdcd161e5e2f825ca96. 실험 20261213-230646_8d64a62f/run20261213-230646_dd9064c3. **48kHz68f 정상 공급 복구 성공, P01 epoch PASS.** 전체 T01 FAIL_OR_UNPROVEN(전환/최종 mixer/초기 slot0 미확증), T02 보류.

## 실행 신원
제품/관측기 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, 실행기 9916293433e666177b7b0adb05932b49db33860d/blob a441826b26c023527fb55aafea1732ea1939141e. Windows 증분 빌드/기존 signer 서명/설치/mock/15초 관측/복구/7z 완료. observer C4101 경고1건. signed SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC, INF 63D5D164013BA557A983195D7F71164A20E1CF43193B83309F4503336B689082, CAT BA991E8720677EEE2F7E714C2833385D4338F736A44FD073324CA7833AD3F61F, observer EXE 3FAC9CA101C27681FC6F5FB93E999A53B2E2B457FC295FFE94370FD8BB6EF1BE. 기존 인증서 0E68E3B06A37FF62454387597B7BB463242015CB 재사용. runner/observer exit0, COLLECTION_COMPLETE. 복구 144072/144072 exact, SELF_RECOVERY=PASS, 저널 없음. 상태 FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING, 후보 독점 회귀 미수행.

## 정상 공급 및 시작 경계
- 실제 48kHz PCM24/24 stereo, 두408B ACX packet=68f. 준비 시작 QPC343013535646, 최초 ready343055449752(4.1914106초), Enter343208653850, cutoff343358653850, 10MHz, 15.000초. 준비 confirmed1, 1 epoch/1 PASS/0 failed; format notices0, generation0, requester_failed0, 정상 공급이 최초 준비부터 유지됨. WASAPI init/start/stop 성공, submitted1553212 frames, 22839 events, timeout0; 앱 제출량은 kernel 공급량과 별개.
- P1/P2 22842 records/1553256 frames 전수 일치, 준비832660/관측719984/드레인612, 변형/누락/추가/metadata/sequence 오류0, B11/B13/B31=0. 관측 packet10588/경계, 전 범위68f. terminal reason2, PASS.
- 최초 B1/B2 raw1/current0/running1 slot1 등록, B32 packet0/slot0 invalid 별도 기록1건. SourceLifecycle seq7 kind13 QPC343035176691, accepted0/fault0. seq8 packet1 valid, seq9 accepted QPC343035195016, 첫 실제 P1/P2 acx_packet1/record_seq0/first_frame0. 연속 acx_packet1..22842 확인. 최초 slot0에 유효 PCM이 없었다는 독립 증거는 없음; B32가 PCM 전체 보존 증명 아님. 등록된 유효 구간만 무손실 입증.
- SourceLifecycle727행, maxRUN1, fault0 전행, 관측330행 모두 source1/running1/48000/408B. ETW loss/malformed/sequence gap0. ARM 준비1/관측0. SharedEngine 32 snapshots: 2 current480/no active, 10 current68/requester1/Chrome0, 20 current68/Chrome1/requester1; 관측 내13/13 current68/Chrome1/requester1. 실제 요청 marker 및 더 큰 residual RMS와 두 세션 활성은 믹스 보조 증거; 독립 Chrome 원본 기여/최종 믹서 신원 확증 아님. 실제 포맷 전환0, 성공→성공 전환0, 가청 pop/tick 전환 미입증.
- Clock P1/P2 mean1.41667848305/1.4166777274ms, jitter P99 0.743833/0.834033ms, >2T 0/1, P2 2.9468ms gap 5.5419ms 내 회복, unrecovered0/0. rate error ppm -8.3409035/-7.8075166, phase pp2.556267/2.598167ms. T12 P50/P99/max0.0451/0.4632/0.7829ms; T01/T02 지연 no P0. CPU1265.62ms/one-core3.67263%, peak WS13627392/private4272128B. P02~06 비교 자료 보존, 별도 개선 목표 아님.

## 무결성/별도 PCM 교차검증
실제 추출 raw219/Review216/CaptureReview188 파일. raw manifest218/218, Review 존재213/213 size/SHA256 일치, raw audio 관련5개 의도 제외. raw15886509B SHA256 25AAFC526EC4A0003A74A5BFC2F831FA48EFD7D8715E50F7EDB486E26D214132; Review1207067B 4F406245557DC27A28410AB44E05E3293BBB7D627C726B632572BF0C2C9E5604; CaptureReview1151983B 6D07101AC0581930BE2E5E6C64567E181BA93252B137F9EB94AF0EE6F447CFF2. 전달 해시 전부 일치.
Python 별도 raw byte-level 비교: P2 512B records(8B timestamp+96B Record+408B PCM), P1 ETL에서 session1/version1/header96/frequency10MHz/rate48000/frame68/offset0/count408 chunk 검색. unique22842, duplicate0/extra0, seq별 metadata96B+PCM408B 전수 일치, seq/first_frame/acx_packet 연속 오류0. 물리 ETL buffer 순서 역전333회는 seq 기준 재구성. 공식 Windows ProcessTrace 재실행이 아닌 제한된 raw 검수이며 ETW loss/metadata 상태는 기존 측정기 결과. 원음 및 전체 archive/ETL Git 공개 없음.
공개 원본9개는 experiments/STEP08/T01/20261213-230646_dd9064c3/original/ 아래 실제 Git blob 일치 확인하여 등록. 추가 원본 SHA256: SourceLifecycle.csv b1eaff2783d6759dab7fe06f4c876a7e1c38f9c5b8b2343ed135f7243a8b9f90, epoch_1/Boundary.csv 3466a190e8d8e62502ec024b047fe09ef4691ac8a54eb12a2e766ea2c3c1640a, Request_1/Request.log af8a63788acf4b6aced95da9fe9658254a3008d5410beac97e97c3c591cb24ec, SupervisorEvents.csv 0d338b7b70dba7c5e4db1bcf349c13a94d7ba81faf55ee99138938722ed11551. derived/FirstReleaseTimeline.csv는 실제 원본의 시작 경계 발췌 정리, 원본 아님.

## 계속 방향
FirstRelease 성공 소스 보존. 동일 48kHz 성공 반복이나 별도 jitter 개선 불필요. 선택한 다른 주파수의 자동 준비 및 실제 정상→정상 전환·최종 혼합 확인에 집중. 초기 slot0 유효성 미확증과 제품 독점 호환성은 숨기지 않음. 공급 전환 해결 후 정식180초. 이번 결과 기록 외 제품 변경/신규 시험 없음. 독립 검증 요청.
