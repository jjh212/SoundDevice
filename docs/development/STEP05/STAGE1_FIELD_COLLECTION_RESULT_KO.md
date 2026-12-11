# STEP05·06·07 — 1차 제한 실측 결과 및 독립 검증 요청
[English](STAGE1_FIELD_COLLECTION_RESULT.md)

인수 승인 01abe09e26e143e8384b15e15101d9dc4c67d75a, runner 328624d1e6ae041f04bc3368060633b8246ceffa / blob 989b29efdf2fd17524ba22913dd188a6c0aafbc6. Source/tester 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7. 2026-12-11 19:41 KST 시작, 제출 ZIP STEP07_Integrated_S1_20261211-194121_cdeded6c.zip (378602534B), SHA256 D9DBA1A166ADEE10616A40467528EB470A8A4B18F09870D5B6A4E2A9C2064767. 실제 ZIP bytes 해시 콘솔 일치, manifest 1014/1014 size/hash 일치, 자체 manifest 외 추가 파일 없음. 원자료는 사용자 제출 ZIP 보존, Git에 대용량 원자료 업로드 안 함. 별도 독립 ETL decode 미수행.

## 실행/신원
Parser PASS, tester/build/sign/install PASS. 실제 SYS 50DC2071B6645C659411121F9A5C3F10EB71F889D9529766A3083FA4FDFD6CD5, tester 926D6998CC2CD061061D841EB498909BF01F4A30C558D9456EBC177541D4DD9C, INF AB4553CFE130966DF5B91F8838F5F42AF371AD420981C6217F0CC9507A26D599, CAT 5D6D297F2F872DE1A08710EF6E76647B9B8AE02E6814A647E93A4C7C5E32B661, runner SHA256 DD8831D840F82329E3DD4C94E7A0E9CD8691200702F70E6F71AD1313425F78E5. 정상45/45 실행, 자동 normal screen38/45, PCM/integrity/cleanup45/45, branch13=0 전수. B39 협상/PCM39/39, 연속성33/39, C01 2/2, control2/3. 보완161.6010784s/240s. A~C01 UTC 10:42:07.363~10:49:02.623. 원본 복구 ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED. Exit2/INCOMPLETE_HOLD/StageState HOLD. 실제 P2 raw 45개 기존 token 규칙/순번/주요 metadata/zero tail 전수 대조 45/45, 32601751 frames/189112780 payload bytes 일치. P1 ETL와 P2 비교는 기존 현장 tester 보고 PASS; 구현자가 여기서 독립 ETL decode까지 수행한 것은 아님.

## A4 실측 (ms, ppm)
|mode|T01 P50/P99/max|T12 P50/P99/max|T02 P50/P99/max|Jitter P99/max|ppm|phase P-P|>2T|비교|
|---|---|---|---|---|---:|---:|---:|---|
|52|2.0378/2.7099/3.3464|.0400/.5139/.7426|2.0896/2.7988/3.3840|.482267/1.107267|14.752315|5.976333|1|연속성 실패; T12 P99/.5, jitter max/1 초과|
|72|3.0142/3.1392/3.6298|.0370/.0998/.4648|3.0306/3.1837/3.7862|.5011/.6698|-.780019|.9705|0|사전 비교 기준 충족|
|480|19.9579/20.3878/20.7008|.0396/.0947/.1854|19.9874/20.4297/20.7691|.4644/.7836|1.670281|.9615|0|사전 비교 기준 충족|
|4800|199.8920/200.3923/200.5594|.0485/.1874/.4817|199.9591/200.4491/200.8299|.5576/.6805|5.834759|.8682|0|abs ppm5 초과; 나머지 충족|

기존 Resources.csv 첫/끝 process CPU/QPC 기준 한 코어 대비 5.771/1.741/.468/0% (HQ0 delta 미관측), sampled WS max30.016/28.270/24.426/23.785 MiB, private max21.293/19.527/15.680/15.578 MiB. 시험 프로세스 전체이지 driver-only 아님. kernel MDL/pool 및 leak 독립 실증 없음. 외부 무부하 operator 확인/Preflight/BeforeA process snapshot 및 Resources 존재, 실제 무부하 독립 판정 보류.

## B 연속성 실패 (모두 Ultra)
|ID|rate|frames|format|effective Hz|drift ms|>2T|branch53|
|---|---:|---:|---|---:|---:|---:|---:|
|B01|44100|48|16|41638.571|177.262|2|152|
|B20|176400|191|16|164513.264|216.630|2|212|
|B24|176400|191|float32|162680.598|252.847|2|229|
|B28|192000|208|PCM32|178120.620|233.660|1|225|
|B32|352800|382|24-in-32|337979.851|131.468|2|115|
|B35|384000|416|16|355589.154|239.587|2|227|

PCM 손실 아님, 실제 공급 속도 저하. B 39/39 정확 협상 및 PCM, 384k 32-bit int/float HQ38400/307200B 포함. 실패 여섯 B와 A52는 별도; 160조합/장기 성능 승인 아님. StreamEngine.cpp673~675 lowFrameCandidate는 bytesPerSecond192000 + packet208/196/192에 특화; 다른 포맷에서 일반 경로 branch53 증가 및 느린 클럭 관측. 상관 및 조사 가설, 근본 원인 확정 아님. 검증자/설계자 판단 전 일반화/프레임 재탐색 금지.

## C06_ACTIVE_CANCEL 결함
실제 RUNNING queued CancelIoEx: error995, bytes0, actual_running_queued_cancel=1. 이후 terminal6/6 (ReasonSubmissionInvalid), accepted=published 1 record/4800 frames, pending/inflight0, first missing 및 missing Unknown. P2 first success19296B, second aborted995. Boundary: branch30 packet0 정상, 이후 branch40/41 현재 packet1/slot1 invalid, branch2 packet2 등록, branch31 packet1 invalid (STATUS_DATA_ERROR). Submissions.csv 2회만 제출. runNoCredit(activeCancel) first.complete() 후 취소를 수행하고서야 기존 render event loop 진입; 정상 producer는 Start 이후 곧바로 wait/packet 반복. 실제 packet1 미등록이 fault의 직접 원인. 시험기 공급 순서가 유력 원인, 제품 취소 결함으로 단정하지 않음. 의도한 no-credit과 다른 terminal이므로 전체 gate FAIL. 별도 C06_NO_CREDIT 정상 PASS terminal6/4, accepted3/published2, missing frame960/480, drain0. C05/C06_IDLE/C07 PASS. 향후 기존 정상 producer/event 흐름 재사용하며 취소 측을 분리하는 최소 시험기 수정 제안만 제출; 추가 소스 수정/현장 실행 없음.

## 독립 검증 요청
A 72/480은 비교 기준 충족, HQ ppm 초과, Ultra 연속성 실패. 384k native 지원 단기 증거 확보. 위 결과 및 실제 raw 검증 후 설계자에게 채택/고도화 브리핑. EOS C02~04/in-flight/C08/C09/과거 raw 여전히 HOLD. 기존 결함 branch13=0만으로 종결 금지. 2/3 잠금. 현 결과에 대한 제품/runner 변경 0, 추가 빌드/시험 없음. 독립 검증 요청이지 STEP 승인 요청 아님.
