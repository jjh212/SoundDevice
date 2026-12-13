# STEP08 — T02 68f·180초 독립 검증 및 T03 앱 독점모드 구현지시서
[English](T02_68F180_INDEPENDENT_REVIEW_T03_DIRECTIVE.md)

2026-12-14 KST. [T02 실측](T02_REQUESTER_PREPARATION180_FIELD_RESULT_KO.md) 39ff5327657edefd947d4645f3db4f784a483f03. [STEP08 전체 지시](DIRECTIVE_KO.md).

## T02 판정 및 제품 인수
48kHz PCM24 stereo, 실제 DJMAX 활성 세션과 68f 공유 엔진, silent requester, 타 앱 활성0, 비영 PCM 8639767/8640012(99.9972%)의 동시 증거로 실제 DJMAX 경로의 180초 정상 공급 성공 인정. P1/P2 9833888 frames exact, 144616 records, 관측127059 records/경계 전부68f, 변형/누락/추가/sequence/metadata0, B11/B13/B31=0, 2T 초과0, 정상 terminal. 제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC 보존.
P2 rate -0.9203755ppm, phase PP2.184967ms, jitter P99/max0.512133/1.257233ms, max gap2.6739ms, T12 P50/P99/max0.011/0.1391/0.8486ms, CPU one-core3.47241%, peak WS13799424/private4411392B. P0 부재 T01/T02 지연 미측정. P02~06 별도 합격 관문 없음.
기존 480f 원인은 Acer friendly-name 비교 실패로 requester 초기화 미도달. 실제 이름 및 ID 식별 정정 후 68f 요청 성공. 기존 관측기 수정만으로 달성. 제품 수정 근거 없음.
공개 원본 Results, AppContribution, Clock, DelayMetrics, PacketMapping, SessionsAfter, ResourceSummary 및 고정 관측기(8259da43, blob11af13e0a45137457f6f348093e4be0fda0d0bf1)의 silent ReleaseBuffer 소스 직접 대조. P01 exact는 기존 측정기 판정, raw PCM/ETL 독립 재비교는 미수행. 직접 앱 share-mode 인수, 앱 원본/최종 믹서 신원, 초기 slot0, 실제 포맷 전환 및 출시 호환성은 OPEN; 복구 성공은 콘솔 보고 근거. 해당 증거를 PASS로 승격하지 않는다. T02 정상 48k68f 성과는 PASS 인정, 전체 전환 완료는 미검증. 동일 성공 시험 반복 없이 T03 착수 승인.

## T03 목적함수 및 구현·실측 승인
**실제 TIDAL 앱 독점 출력 경로에서 Sound Device가 협상된 PCM을 48kHz 기준68f 매핑으로 무손실 취득·공급한다.**
- Windows 기본 출력 별도 물리 DAC, TIDAL Sound Device 직접 지정/독점 ON. 정상 지원되는 앱·비보호 PCM만 사용. 실제 독점 개설·협상 포맷 및 경로 증거 확보. 보호 콘텐츠 우회나 보안 설정 변경 금지. 허용되는 실제 TIDAL 경로가 없으면 미실행 이유와 독립 비보호 참조 경로의 결과를 분리 기록하며 실제 앱 PASS로 대체하지 않는다.
- 기존 제품, 유효 서명, 1ms 선언, 68f round-half-up 매핑, ABI, 기존 독점 취득 성공 로직 및 복구 계약 보존. 공유 전용 requester를 독점 경로에 강제하지 않는다. 기존 측정기와 실행기 재사용; 필요한 관측기 최소 변경만. 제품 재빌드/재서명은 실제 결함 없으면 금지.
- 기존 6단계 단일 실행 명령과 설정 완료 Enter 이후 180초. 재생 시작/재시작 타이밍 요구 금지. 실제 지원되는 PCM 비트심도·주파수 자유 변경 및 복귀를 동일 관측에 포함, 추가 입력/고정 횟수 강제 금지. Windows 기본 포맷으로 독점 PCM 강제 변환하지 않는다.
- P1/P2 전수 exact 100%, 정상 공급·종료·복구 및 실제 68f 매핑 확인. P02~06 기존 자동 측정, 전환/귀속 분석 기존 규범 적용, 별도 성능 관문/추가 시험 금지. P0 없는 지연 미측정. 발생하지 않은 전환은 OPEN 기록. 실제 결함만 수정. T04~08 범위 임의 확대 금지.
- 구현자 자체검수 후 고정 리비전 및 단일 현장 명령을 설계자에게 제공, 추가 승인 대기 없이 승인 범위 내 진행. 한영 결과 및 고정 링크 제출. 검증자는 문서만 등록, Windows T03 미실행.
