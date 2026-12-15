# A06-02-R1 — 0.5ms 계약 H32 8rate 실측 결과 및 독립 검증 요청
[English](A06_02_R1_H32_FIELD_REVIEW_REQUEST.md) · [지시](A06_02_MATRIX_INDEPENDENT_REVIEW_H32_CONTRACT_DIRECTIVE_KO.md) · [구현](A06_02_R1_H32_IMPLEMENTATION_KO.md)
2026-12-15 KST · 구현자 · 실행 20261215-185024_909695eb · 제품/실행기 6475d34a3c3593d9eb542b81e4524b871b5d2473.

## 판정
**협상 8/8 성공, 실제 H=S 8/8 관측, P01 0/8 FAIL.** 0.5ms 최소 능력 후보로 API 주기 제한 해소, 실시간 연속 공급 실패. 0.5ms 제품 최종 채택 보류. 기존 1ms H64/128/256 성공 24조건 보존, 반복 없음. 추가 알고리즘 변경/재시험 없이 검증자에게 후속 지시 요청. A06-03 미착수.

## 증거 신원
Review 684752B, SHA256 B0992D43A98D81368D5FDDEECA9D45F43414D504125867A367DF914FA608344E 제출 목록과 직접 일치. libarchive 전량 추출 274파일 3263270B. 8개 Complete의 Row/manifest/contract SHA 검증 일치, 200 manifest 항목 중 제출 Review 포함 176/176 크기·SHA 일치, 제외24=P0.bin/P1.etl/P2.bin 각8. Full 18314918B 1볼륨은 콘솔 test OK 기록만 확인, 원본 미제출. 독립 PCM raw/ETL 재디코딩 및 바이너리 rehash 미실시. 기존 EXE 재사용 receipt 8E690A1B68A62C1005E7CE1122E13CA1ACDA9EA7ABDDB973A2702695F6A446A7. 실제 MSBuild 성공, 별도 cache 복제로 Common 포함 여러 TU 재컴파일 및 INF stamping 발생(한 TU만 컴파일했다는 주장 금지). 기존 인증서 서명 및 설치 1회, 원복 1회. 후보 receipt signed SYS 9526059A772CB137F1935D7E20A79B7CD5E20344308F087E62907F04804B4CD9, unsigned C2F5A44D1CAECFD0879EC280334767DCDA7ECFB08CFFE39E036764F1825AF7A1, INF D935CE1219DDE199C8182901BB6F15A90FF31FEB06040FF359158AF1087793BD, CAT 08B143A322E0D80DE540F7B174FD3B88A6EF3F64E3FCAF5F35BEDFAAE964CF30. SignTool Authenticode digest와 전체 파일 hash 구분. 제품 변경은 이전 고정 commit Device.cpp 3개 선언 값/주석뿐.

## 계약
GetDevicePeriod minimum 10204→5215→10204hns, default100000hns 유지. 모든 H32 IsFormatSupported/Initialize/GetBufferSize 성공, 실제 목표 H 일치. 실제 인터페이스 raw property read는 설치 전/후/원복 AUDIO/RENDER 모두 QueryCR37, bytes0, DECLARATION_OPEN; source 5000 및 API 5215 효과와 raw 속성 확인 분리. 캐시/레지스트리/다른 DAC 변경 없음. 원복 3초 144072/144072 exact PASS, 정상 terminal, journal false, exit0은 8개 처리 완료/원복이지 제품 합격 아님. 실제 앱 route/priority 및 raw property 비교 OPEN.

## P01~06
|Hz|H=S|P1=P2 exact frames (reported)|P0 successful submitted frames|Observed P2 seconds|P1/P2 >2T|P2 P99 jitter ms|P2 endpoint ppm|P2 phase pp ms|Boundary|
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
|44100|29|34568|34626|0.783450|1/27|.734604|-323.085|1.589992|B13|
|48000|32|18944|19008|0.393984|4/13|.750833|40.357|6.195900|B13|
|88200|59|9499|9617|0.106600|0/7|.736166|4032.646|1.402657|B13|
|96000|64|11200|11328|0.115845|0/3|.758133|1337.130|1.384833|B13|
|176400|118|35636|35872|0.201364|0/8|.718966|-71.481|1.006496|B13|
|192000|128|40704|40960|0.211086|0/15|.736733|1170.295|1.179067|B11|
|352800|235|175780|176250|0.497571|0/15|.723600|10.512|.932127|B13|
|384000|256|336128|336640|0.874580|0/18|.684733|99.210|1.339533|B13|
P2 관측시간 first→last QPC, 합3.1844803초(요구240초), 모두 1초 미만. QPF10MHz, P2 seq/frame_count/first_frame 전수 연속, 성공 제출 CSV 전체 seq/length/HRESULT 및 실제 P2 일치 검토. 관측 P1/P2 합662459f exact 보고, P0 성공 제출664301f, 차1842f(각 H×2). 제출 CSV 모두 signal_frames=H, 실패 전에 zero drain 미도달. 이 차이는 정상 drain으로 제외할 수 없다. 수신 오류/stop_and_drain 오류 NONE, producer render event timeout or abort, terminal state6/reason6, execution_ok0, window_complete0. 시험기 오류 경로에서 total=sent 대입 전 예외로 actual_signal_frames=0 및 P0_signal_or_tail_errors=관측 프레임 수가 기록됨: 별도 계측 결함, 실제 신호 전무/변조를 뜻하지 않음. P0_P1/P0_P2 raw 비교 오류0 보고, Full 미제출이라 raw 독립 확인 안 함. P01은 이 계측 결함과 무관하게 중단으로 FAIL. P02~04는 짧은 실패 전 구간 통계(30초 성능 비교 불가), >2T 합 P1=5/P2=106. P05 OPEN 전 조건. P06 측정기 CPU one-core 3.975/0/0/0/0/7.284/0/16.014%, peak WS MiB13.51/13.25/12.99/13.01/13.40/13.53/15.67/18.16, 짧은 실패 및 CPU counter 분해능/관측 bracket 영향, 0은 비용 없음이 아니며 정상 30초 비교 불가.

## 직접 중단 경계와 후속 검토
Boundary.csv 7개 B13 STATUS_DATA_OVERRUN 0xC000003C, 192k B11 STATUS_DATA_LATE_ERROR 0xC000003D. B13은 해당 generation의 slot.valid 상태로 재제출; 각 마지막 연속 B2→B1→B13, 동일 packet 및 current. 192k B11 packet=current=318. PcmDelivery.cpp 1009–1088 PcmSubmit의 late/slot protection이 SourceFault(ReasonSubmissionInvalid)를 발생. StreamEngine.cpp 1071–1098 ACX return과 PcmSubmit의 상태 분리, 600–637 ProcessPacket→current increment→notify→schedule. 직접 보호 실패 근거이며 중복/late callback의 근본 원인은 미확정. StreamEngine.cpp 979–989 R5.2 mapped52 및 period>=10000 조건에 의해 이번 PCM32 H32 8rate는 low-frame candidate 미진입. 677–789 기존 R3 sub-1ms half-period floor(약333us), 650us floor는 >=1ms, 기존 R5.2 750us floor를 H32에 그대로 적용하면 목표 cadence보다 길어질 수 있음. B53/54/55 관측은 scheduling/debt 경로와 양립하나 인과 확정 아님. 다음 후보는 실제 host callback/notify/slot lifecycle, safe deadline과 phase/debt 회복의 정합성 중심으로 설계 검토 요청. 보호 제거, duplicate 무조건 무시, 재해석, padding/분할/병합, 고정 S, 무단 timer/OS 설정 변경 금지. 0.5ms 후보 및 1ms 성공본 모두 보존. 승인 전 제품/시험기 변경 또는 재실행 없음. 계측 실패 시 total 산정 결함은 후속 승인 범위에서 최소 수정 검토.
