# STEP05·06·07 — 한정 원인 계측 A52 실측 결과 및 지연 경계 확정
[English](U01_R2_R64_BOUNDED_CAUSAL_RESULT.md)

2026-12-12 KST. 계측 승인 cff1527b7b2dd31c3384f073bcd17c41aa2673c8, 실행기 74fedd7385b06c394ec9f268d8d4c7d6747da6f4, 기존 e2a0cb67 서명 후보·FF7E0396… 시험기. A52 예약 경로는 1cc792f2와 동일. E02 미설치. 개정 헌법 제4-1조(48b1702196a5b9dc7d77929a064c739f37d987dc) 적용. 기존 자료만 분석하고 추가 현장 작업 없음.

## 원자료와 결과
STEP07_R64_BoundedCause_20261212-180656_51504125.zip, 44027917 bytes, 실제 SHA256 C44F31E47439758915ABF2FB27A4C7647A9CC7FAB1EE42BCB9ACC940B8BDDD51 콘솔 일치. 97 ZIP 항목, manifest 96/96 길이/SHA256 일치, manifest SHA256 364BE59CC43A42B76C7E8AA354FE36CC4658999E681318AF771738CF8816D542. [증거 인덱스](evidence/U01_R2_R64_Bounded_20261212-180656/ArtifactIndex.csv). 원시 주소/개인정보 포함 ETL 및 CSV 공개 등록하지 않는다.

A52 48k16 stereo exclusive/event, 60초, 55386 records, 2880072 frames, P1/P2 시험기 exact PASS; 직접 P2 원시 104B header 포함 고정 stride를 읽어 합성 token 2880000 및 zero tail 72 전수 대조, mismatch 0. 독립 P1 ETL decode 미수행. producer/receiver/stop 오류 NONE, terminal 5/3, accepted=published, ETW loss=0. 55383 full-signal intervals, 2T 초과 0. jitter P99/max .5011667/1.0329667ms, drift 5.578ms, -92.9607358ppm, phase P-P 32.6325667ms; T01 P50/P99/max 1.9895/2.6725/3.2529ms, T12 .0832/.5186/.8632ms, T02 2.0933/2.8517/3.4097ms. 진단용 WPR filemode 오버헤드 및 부하 차이로 기존 성능 시험과 직접 순위 비교 금지.

**실행기 결함:** RunStatus A52 TestExit=null, PCMExact=false(검사에 도달하기 전 중단), Failure.txt 'PCM tester failed at A_52; stop and restore'. 실제 tester Results/Clock/ExecutionErrors 및 P2 raw는 성공. Start-Process -PassThru 후 WaitForExit/ExitCode 수집 경계에서 null 발생, 구체적 프로세스 핸들 수명 원인은 미확정. A72/A480/A4800 미실행. 상태 INCOMPLETE_HOLD 원본 유지, 1회 계측 권한 소비. 기존 결과로 판단하며 추가 현장 시험/실행기 신설 없음. 2차 합격 아님.

## 타이머 경계 (실제 관측)
원본 system ETL 현장 보고 1652555776B, SHA256 58FBE198F4F33666D369EB7BF1010FD44FD9502FD25711EFD140FA2B565E5370, ETL 원본 미수령. Exported 907015 rows (580934 PerfInfo, 214425 CSwitch, 111636 ReadyThread, 20 lifecycle), raw QPC 10MHz, 양 pass ProcessTrace/CloseTrace 성공 및 loss0, xperf stats loss0, trace span 83.4073192s. 기존 R6.4 x64 v2 0x68/0x69, 56/64B, flag9, period0, 동일 객체/callback/context에 근거. 69642 set, 69641 expire, due/latest 고유 exact pair 69641 및 set QPC < expiry leading QPC 전수. expire 선두 QPC 이후 가장 가까운 P1 또는 B58 표식에 69641/69641 1:1 대응: P1 55386 (median 1.0us, max66.6us), B58 14255 (median .5us,max23us). 객체·선두 필드 해석은 기존 R6.4 관측 검증 기반이며 콜백 진입 직접 표식은 아니다. ETW 헤더는 모든 만료 선두 이후. ClockInterrupt 0x4f second=25의 QPC−interrupt time 중앙 1494760 ticks를 due 변환에 사용(79515행; 범위1494756~1497619, 변동/오프셋 근사). 양의 긴 간격 명목+486us 초과 639건, 616건 사이 B58 없음. 긴 구간 due→expiry 근사 median1061.2us, P99 1397.584us, max1587.4us; expiry→P1 median1.2us,P99 17.724us,max19.6us. 나머지 54744 interval due→expiry median452.9us, P1 median1.0us. 긴 간격 지연은 P1 이전 타이머 만료 경계가 지배; OS 내부 원인 또는 2T 초과 사례 재현은 미확정. B58 제거 또는 P2 우선순위 변경으로 개선된다는 근거 없음.

## 클럭/전달 경계
B54 25739,B55 12464(794.6064ms 회수),B56 899(800.3152ms 추가),B58 14255. B56−B55 관측 누계 최대32.0193ms. 첫 P1 기준 위상 최대31.8497667ms(seq33088), 당시 관측 부채31.6833ms, 최소−.7828ms(seq50175), 부채0. P-P 32.6325667ms. 보상 누계는 기록 기반이며 메모리 독립 관측 아님. 순간 만료 지연과 위상 부채 별개로 개선 필요. 기존 회복/보호를 제거하거나 clamp를 반복하지 않는다.

PID17828 lifecycle 10 TID 중 TID13328의 switch-in/out 구간에 P2 55386/55386 포함되어 receiver로 식별(역할 추론). 직전 switch-out 및 P1 이후 ready→switch-in→P2 순서로 55385/55386 대응. T12>.451ms 6997건 모두 대응. 느린 집단 평균 P1→Ready 21.2574us, Ready→switch-in 406.6617us, switch-in→P2 63.5279us, Ready→switch-in 개별 비율 평균82.66%. 이는 이벤트 간 시간이며 실제 runnable queue/C-state 또는 WDF completion 직접 관측 아님. 후속 수정은 consumer/OS dispatch 경계를 고려하되 global resolution/priority/power 변경, PCM/ABI 보호 완화 근거 아님.

## 복구 및 결정
원래 rollback 설치 파일/바인딩 정상 복귀, GUID 4190cc45…→bca5e38b…→f0fe2304…, 기본 출력 3역할 및 DeviceFormatBase64 전후 동일. 기존 STEP04 recovery 144072/144072 P2 직접 token/tail exact, tester P1/P2 PASS, terminal5/3. 앱별 라우팅/독점 우선순위 미측정 유지. 역사 GUID 일치 요구 금지, 기능 복구 core evidence 수집. 앞선 181247 재진입 HOLD의 새로운 GUID 근거도 이 원자료로 확인. 독립 검증 요청: A52 실제 만료·부채·receiver scheduling 경계 근거, 실행기 false failure 및 복구 core 판정. 비울트라/고부하 B31은 미확인 유지. E02 소스 보존, 신규 제품 변경 없음. 이번 원인 계측 추가 실행 없이 기존 기술을 우선 검토하여 제품 개선안을 선정; 2차 FAIL 및 3차/STEP08 금지.
