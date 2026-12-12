# STEP05·06·07 — B01 A52 180초 실측 결과 및 기술 채택 보류

[English](U01_B01_A52_FIELD_RESULT.md)

2026-12-12 KST. [검증자 부분 실험 지시](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW_KO.md).

B01 product 6453b2a1876d1ed5f639b869f18f1edad36ec951; runner 35825dc1f25104baa7e315b33c68890c89c09565, runner SHA256 8C942F5E314AC2CAC9AE66F9B1E500656AC53E88221A90C629470DDDFAC586F7. ZIP STEP07_PhaseB01_A52_20261212-202217_d8066c29.zip, 94024726 bytes, SHA256 0BA371290D69E3449DA59CFF09053DCC8C8F18A50E176AC6F567E9828DE7B77F; manifest SHA256 3476B0F727BCD6F741745B2B2E9AC8C63630359F8BA213E46FB77BF060DCB429.

## 실측 및 무결성
실제 제출 ZIP 106개 항목, manifest 105/105 크기·SHA256 일치. A52 48k16 stereo exclusive/event 180초, 52f 협상, 1ms 선언, 최소 HNS10204, 요청10833, Pro Audio NORMAL/7 credits, 내부 부하0. 외부 저부하는 설계자 설정이며 완전히 통제된 동등부하 실험으로 보지 않는다. 실제 166155 P1/P2 records, 8640060 frames (8640000 synthetic signal + 60 zero tail), tester P1/P2 exact PASS, 누락/중복/변조/순서/trace loss 0, terminal 5/3, accepted=published, pending/inflight0. P2.bin 직접 파싱 및 모든 관측 CSV QPC/시퀀스/프레임 일치 확인, token(i,seed)=((i+1)*0x9e3779b1)^seed 32bit 기준과 전체 P2 signal 및 zero tail 직접 대조 오류0. P1 ETL 별도 재디코딩은 하지 않았으므로 P1 equality는 frozen tester 판정에 근거. 166152 full-signal intervals jitter P50/P95/P99/max와 phase p-p 직접 재산출 Clock.csv 일치. 기존 180초 비교 원본 ZIP의 A52 Clock/Delay/Resources/Boundary도 직접 읽음(기준 SHA F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061). 2차 전체 아님.

|Metric|Target|Prior A52 180s|B01 A52 180s|B01 vs target|
|---|---:|---:|---:|---|
|PCM exact|100%|100%|100%|PASS|
|Gaps >2T|0|3|3|FAIL|
|T01 P50 ms|2.04|2.0172|2.0053|PASS|
|T01 P99 ms|2.66|2.6844|2.7103|FAIL|
|T01 max ms|3.48|3.3791|3.8326|FAIL|
|T12 P50 ms|.036|.0395|.0506|FAIL|
|T12 P99 ms|.451|.4649|.4797|FAIL|
|T12 max ms|.758|.8114|.8054|FAIL|
|T02 P50 ms|2.09|2.0897|2.1007|FAIL|
|T02 P99 ms|2.78|2.8251|2.8528|FAIL|
|T02 max ms|3.51|3.8120|3.8969|FAIL|
|Jitter P50 ms|—|.077833|.077933|Observation|
|Jitter P95 ms|—|.423267|.394767|Observation|
|Jitter P99 ms|.486|.486167|.488967|FAIL|
|Jitter max ms|.953|1.145767|1.219467|FAIL|
|Absolute ppm|9.25|.417227|1.081122|PASS|
|Phase p-p ms|4.02|5.1173|5.4094|FAIL|
|Drift ms (signed)|—|.0751|.1946|Observation|
|B54 spacing count|—|44275|53722|Observation|
|B55 repayment count|—|14579|21744|Observation|
|B56 overdue recovery count|—|1093|1665|Observation|
|B58 guard rearm count|—|29367|33974|Observation|
|Tester CPU % of one core|—|5.4481|6.9402|Observation|
|System CPU utilization %|—|8.0394|5.0267|Observation|
|Tester peak sampled working set MiB|—|64.6523|64.6641|Observation|
|Tester peak sampled private MiB|—|56.0039|56.0000|Observation|

T01 P50 개선 및 jitter P95 감소는 실제 관측이나 P99/max, phase, T02 및 여러 전달 지표 악화. 3건의 2T 초과 그대로, 지터 max 기준 대비 증가 .0737ms, phase p-p 증가 .2921ms. B54/55/56/58 모두 증가. 기존 실측 조건에서 개선 불성립; 추가 advance 적용 횟수는 별도 계측하지 않아 효과의 인과 단정 불가. CPU는 Resources.csv 처음/마지막 차분으로 tester 단일 코어 대비 %, system 전체 CPU 계산; driver CPU 분리 수치 아님. 사용자 실제 부하 차이와 단일 표본 한계.

## 공급 간격 3건
|Record sequence|P1 interval ms|T01 ms|T12 ms|T02 ms|P0 submit vs previous P1 ms|Debt prior/current ms|
|---:|---:|---:|---:|---:|---:|---|
|14658|2.2816|3.2166|.0471|3.2637|-.9350|0/0|
|126995|2.2190|3.2631|.0512|3.3143|-1.0441|0/0|
|137996|2.3028|3.8326|.0643|3.8969|-1.5298|0/.8591|

P0는 모두 이전 P1보다 먼저 제출됨. T12는 .0471/.0512/.0643ms로 해당 긴 간격을 설명하지 않는다. 첫 두 간격 사이 B53–58 없음, 직후 B54 extension .6458/.6769ms. 세 번째는 이전 P1 이후 B56 debt .8591ms, 해당 P1 직후 B56 1.2129ms. 전체 B53=0, B55 1468.8738ms 상환, B56 1469.0459ms 추가, 관측 peak debt4.396ms, 최종 .1721ms. 원인 timer expiry/feedback 직접 계측 없음. 추가 B01 보정 사용 여부/횟수와 인과 미확정. 기존 지표만으로 동일 후보 자동 반복 또는 추가 추적을 요청하지 않는다.

## 복구 및 판정
실험 설치·180초 수집·자동 rollback 성공. recovery 2001 records/144072 frames(144000+72 zero tail), tester P1/P2 exact PASS 및 P2 직접 대조 오류0. AfterFunctionalPCM 파일 신원 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, ROOT/MEDIA/0002, oem104.inf, Running. Before/after DeviceFormatBase64 및 default role 일치, endpoint 변경은 정상 기능 복구 기준. 앱 라우팅·exclusive 우선순위·loaded-memory 확인 아님.

EXIT0=수집 완료, 합격 아님. PCM/정상 종료 PASS, 공급 안정성/목표 FAIL. B01 기술 채택 보류 및 동결, 기존 E02/R5.2 기준 보존. D01 실패 동결. 2차 FAIL, 3차/STEP08 금지. 추가 현장 작업 없음. 독립 검증 요청: 기존 목표 유지, 결과 및 기술 채택 여부 검토. 원본 ZIP은 현장과 본 대화 제출 파일에 보존; 대용량 ZIP 자체는 Git에 올리지 않았으며 보고서 및 핵심 CSV/영수증을 evidence/PhaseB01_A52_20261212-202217_d8066c29/에 등록한다.
