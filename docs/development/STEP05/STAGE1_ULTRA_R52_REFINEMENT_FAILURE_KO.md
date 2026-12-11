# STEP05·06·07 — U01/C06 1차 고도화 실측 실패사례 및 독립 재시험 검토 요청
[English](STAGE1_ULTRA_R52_REFINEMENT_FAILURE.md)

## 1. 신원 및 시험 조건
- 독립 승인 51a0c333ff33b902065b7917cfc503d26b62be4c; 실행기 6b03449369357f2b77fe5f5b418cf4c1b65aab15 / blob 9e60c6b344728fc9cfddf8911ac7b06f2e06dfd0; 제품/tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- 실행 2026-12-11 20:21:53 KST. ZIP STEP07_Integrated_S1_20261211-202153_fdd762a6.zip, 19515679 bytes, SHA256 283342E7CAD7E07C37FAED9A091C287F1758C0F49E97CB5A3DFD971ED57AA0EE. 콘솔과 ZIP 실제 해시 일치, manifest 83/83 파일 크기/해시 일치, manifest 자체 외 추가 파일 없음. 사용자 제출 원본 보존; 대용량 ZIP Git 미등록.
- 설계자가 시험 후 “유튜브 켜놨는데 그것때문에 그랬을까?”라고 알림. 무부하 확인 플래그가 true였으나 YouTube가 켜져 있었으므로 무부하 조건 충족으로 인정하지 않는다. 실제 재생 여부, 출력 endpoint, 연속 부하/스케줄링 인과관계는 미확정. Preflight_Baseline.json의 chrome/audiodg 존재 및 누적 CPU는 재생이나 순간 부하의 독립 증거가 아님. Stage2 부하 시험으로 소급 인정 금지.

## 2. 실패 결과
- parser/build/sign/install 성공. A_52만 실행, 60초 목표 중 P1 관측 span 38.3154921초, 실행기 UTC 11:22:39.8365575~11:23:18.8972210. 정상 0/45(시도1), 제어0/3; 나머지44 정상 및 C06 미실행, 보완0초. Exit2, INCOMPLETE_HOLD, StageState HOLD, 원본 driver/live endpoint 복구 성공.
- A_52 Results.txt: P1/P2 35370 records, 1839240 frames 전수 일치, modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap=0 (실제 관측 prefix 내). 60초 목표 미완이므로 전체 PCM PASS 아님. 구현자 P2.bin의 기존 token 규칙으로 1839240 frames(7356960 payload bytes) 전수 재대조, mismatch0. 별도 독립 P1 ETL decode 미수행.
- TerminalStatus.bin: state6/reason6(ReasonSubmissionInvalid), accepted=published35370/1839240, first_missing_frame/missing_frames=Unknown, pending/inflight0, fault_acx_packet35370. ExecutionErrors.txt: producer=render event timeout or abort, receiver=NONE, stop_and_drain=NONE, terminal_status_valid=1. 실제 fault 상태이므로 normal cleanup gate 미충족; 후속 시험 중단 정당. 실제 terminal drain0과 normal success는 별개.
- Boundary.csv 마지막 seq238291~238298: packet35368 branch30/50, packet35369 branch30/50, packet35370 current=next=35370, slot0 invalid, branch1 직후 branch11 STATUS_DATA_LATE_ERROR(0xC000003D). 마지막 notify 관측 qpc280470948353(10MHz) 이후 4 tick(0.4us)에 branch11, terminal qpc280470948368. PcmDelivery.cpp PcmSubmit의 RUN ahead==0 거부 경로와 일치. 즉 공급 중단의 직접 관측 원인은 late submission에 따른 ReasonSubmissionInvalid. producer 오류 문구만으로 3초 실제 timeout인지 abort인지 구별 불가. Submissions.csv 35372 제출 행, 수용35370 records; 제출 호출과 실제 ACX 수용 구별. branch13=0, branch53=0, branch54=13050, branch55=4410/291.3538ms, branch56=333/291.3538ms, branch57=34/last lead .3404ms, branch58=8247. ETW lost/malformed/boundary malformed0.
- YouTube가 위 경계 경쟁을 유발했는지, 일반화 코드가 회귀 원인인지 아직 확정하지 않는다. 기존48k16 분류 동일성을 정적으로 확인한 것만으로 runtime 인과관계 부정 불가. 신규 소스 변경 금지.

## 3. 중단 전 관측치 (60초 성능 달성 판정 불가)
|항목|이번 중단 전|R6.2 목표|
|---|---:|---:|
|effective Hz|48001.1582573|48000 nominal|
|abs ppm|24.1303612714|9.25|
|drift ms|-.924566666661|동일 span 비교|
|jitter P99 ms|.476366666667|.486|
|jitter MAX ms|1.02066666667|.953|
|phase P-P ms|3.59036666667|4.02|
|>2T (관측 prefix)|0|0|
DelayMetrics.csv/DelayObservations.csv 미생성, T01/T12/T02 목표 평가 HOLD. UltraR62Goal=HOLD_EVIDENCE, UltraR2Observation=HOLD_EVIDENCE. >2T0은 중단 전 P1 interval에만 해당, 공급 중단을 상쇄하지 않는다.

## 4. 재시험 검토 요청 (승인 전 실행 금지)
동일 빌드 재사용 우선: 실제 ZIP/BuildIdentity/RunStatus 및 원본 package hash 대조. Signed SYS 936E93ED2F6B28881BD8C92E90069DCDABE49FA1047AEB1E45985434D311851C; INF A237BBAE686C38D136B97C8ACBCCF82EBD362B94F9DE657450B863F72A6E5E50; CAT 01BECD72A788A0C9DE3D06FCBB4FDDECF709F9FE4F4306BCACA8E881672E7C34; tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041; runner D2BB496239917B6E0C02F19021D56DCF1DFB75626E1327CA282535CD45B2E6F5. ZIP 내 bytes와 manifest 일치.
- 독립 검증자에게 실패 및 무부하 미충족 확인, 동일 산출물로 1차 승인 범위 재시험 1회 허용 여부 판단 요청. YouTube/외부 playback/게임/web 활동 중단 및 기존 baseline 증거 확보. 기존 Stage1 실행기는 rebuild 경로이므로 그대로 재실행하면 동일 binary 재사용이 아님. 재사용 실행 경로가 필요하면 독립 승인된 최소 runner 변경만 허용, 제품/시험기/측정/목표 변경 금지. 기존 안전/서명60분/12GiB/격리/원본 복구 조건 유지. 서명 만료 2026-12-12 03:20:06 KST, 기존 60분 gate 유지. 반복 build/추가 frame/파라미터 탐색 금지.
- 이번 승인 1회는 소진. 재시험 승인 없이 새 실행 금지. 기존 4×60s/B39×3s/C01/C3/240초 보완 상한 외 확대 금지. EOS/in-flight/C08/C09/과거 raw HOLD, Stage2/3 잠금, 통합 채택 보류. 본 등록은 문서만; 제품/tester/runner 수정 및 재시험 없음.
