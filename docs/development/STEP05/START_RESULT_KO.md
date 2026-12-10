# STEP05·06·07 착수 — 기존 원자료 재사용 및 A 시험 준비
[English](START_RESULT.md) | 한국어

인수 지시 caf149dd9d8532a6314ad1876156ce896df7f38c. 성공 설치 제품 f766e19df9a11219de8543c4594bd9d0513e76e5, 기존 설치 스크립트 7c12773492f1134dc1513c4cf8bb24ee42c50520 동결. 기존 시험기 확장 d65c0cb52b058b5cc69f016a49481abc200d59cf. 제품 전달/취득/ABI/포맷등록 소스 및 설치 미변경.

## 기존 실제 증거
원본 STEP04_20261210-221703_1bb195da.zip (SHA256 0c18252bf05f23c8353c7082b6bb5cdaf5f22e4bbd6493b1ddccdbc576a22868) 및 실패 STEP04_20261210-221159_4d3e6a04.zip (12f044154b0c26114dd1ad552b725d8e25bafeb4916cb32bf3a5be1d041aa7f8)의 Submissions.csv와 P2_observations.csv 직접 분석. 공통 QPC 10MHz, 원본 신호 72 frames 단위 first_signal_frame=first_frame 정확 대응. P0는 ReleaseBuffer 직전 QPC, P1/P2는 공개 계약 경계. 중복 제출된 0-signal tail의 P0 시각 귀속은 모호하므로 T01/T02에서 제외, T12/공급 간격에는 실제 모든 record 포함. P95/P99는 정렬 floor(n*p) 인덱스, P50 median; 지터=abs(실제 연속 패킷 간격-1.5ms). [실측 CSV](evidence/STEP04_reuse_distributions.csv). P1 ETL 독립 재디코드 미수행. 실패 prefix 통계는 실패 분리, 무손실 후보 판정에 혼합 금지. R20 60초 baseline은 P1까지만이며 STEP04 3초 성공을 60초 A로 대체할 수 없다. CPU/메모리 실측 부재. A 목표 비교: 성공 3초 T01/T12/T02 P50/P99/max 및 P1 공급 지터 목표 이내; P2 abs jitter P99 0.6293ms 별도 보고(0.6ms 초과), 목표의 R20 경계는 P1. 실패 P1 jitter max 1.4734ms 및 branch13 fault, OPEN 유지.

## A 시험 준비
[기존 시험기](https://github.com/jjh212/SoundDevice/blob/d65c0cb52b058b5cc69f016a49481abc200d59cf/product/e02/tools/PcmStep04Test.cpp) 확장: 기존 48k PCM16 token 동일, 선택적 rate/container/valid bits/encoding/duration/load args, 포맷별 합성 바이트(24in32 padding zero, float finite), 60초, 실제 제출 범위, 정상 종료 pending/inflight=0 및 프로세스 CPU/WS/private/peak WS와 시스템 CPU raw counter 1초 샘플. 1개 일반 우선순위 부하 worker 옵션, 실제 CPU 사용 기록. Kernel pool/MDL 실제 비용은 미측정. 합성 trace 및 시험기의 자체 버퍼/부하 포함 자원, 드라이버 단독 수치 아님. 실제 Windows 컴파일 및 실행 미수행.
[Run_A_Retained.ps1](Run_A_Retained.ps1): 단일 A 실행, 현재 설치 SYS/INF 해시 및 연결 장치 확인, 3개 시험기 소스 Blob 검증, 사용자 모드 1회 컴파일, 48k/16bit/stereo/72frames/60초 독점 이벤트 기반 정상 부하 시험, 원자료+해시 ZIP. 설치/서명/레지스트리/부트/전원 변경 없음. 성공 스크립트 재실행 금지. A gate 실패 시 정지, 기존 설치 유지. A 통과 전 STEP06 포맷 등록 변경 및 드라이버 증분 빌드 착수하지 않는다(기존 중도 실패 및 현 retained 상태 분리 목적의 필수 관문; 추가 무의미한 재빌드 방지). 이후 B/C는 필요 최소 포맷 등록과 실증된 결함만 통합 변경. EOS/취소/전원/부하 및 포맷 실제 동작 미검증. STEP08 선행 금지. 독립 승인 없음.
