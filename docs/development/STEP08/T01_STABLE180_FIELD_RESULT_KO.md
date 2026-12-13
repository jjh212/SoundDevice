# STEP08 — T01 Stable180 자유 포맷 변경·전환 시간·팝/틱 실측 결과 및 독립 검증 요청
[English](T01_STABLE180_FIELD_RESULT.md)

2026-12-13 KST. Run 20261213-182548_9dd50661. [승인](T01_LIVE180_STABILITY_APPROVAL_KO.md), [설계](T01_LIVE180_STABILITY_PLAN_KO.md), [구현](T01_LIVE180_STABILITY_IMPLEMENTATION_KO.md). [실험 증거 폴더](../../../experiments/STEP08/T01/20261213-182548_9dd50661/).
## 판정
- 180.000s 관측 DEADLINE, 12 epoch/11 실제 포맷 변경, P01 12/12, 22,789,848f(관측 내 22,789,368f + drain 480f), 17,551 records. P1/P2 전 헤더·바이트 일치, 수정/누락/추가/시퀀스/ETW loss/B11/B13/B31 0. Chrome target route 증거 12/12, 비정상 공급 실패 0, 정상 소스 전환 11회 및 최종 client stop. 기존 32/48 실패 미재현; 24/384는 이전 관측 종료 후 선택했던 포맷이며 이번에 검증. 11회 전환 모두 새 PCM 정상 복귀. T01 관측 범위의 PCM/전환 호환성 PASS 제안. 전체 STEP08 PASS 아님. 기존 공유 10ms vs 68f 목표 차이는 OPEN, 측정기 표시/전환 비용은 OPEN. 직접 ACX share-mode flag 미계측; Windows 기본 출력 + 실제 Chrome active session 및 설계자 조작으로 경로 증거. P0 미측정.
- 측정기 실제 180초 지속 PASS, mock 실패/재시도/ESC/시간 종료/spool/PCM16 decode PASS, 실제 ESC 및 실제 오류 지속/무재생 관측은 이번 실행에서 미검증(실제 오류 0). Windows 컴파일 성공, C4101 unused e 경고 1. 실제 cutoff 176064221942, stop signal 176064475772(25.383ms 뒤), 관측 범위와 drain 분리. observer exit=0. 최종 원복 144072/144072 PCM PASS, journal 해제, DevCon install 0/rollback 1, 자동 재부팅 없음. OS 재부팅 요청 해소/로드 메모리 신원 및 출력 역할 원복은 입증 아님; 포맷/default console/media 차이 기록.
## 실험 신원 및 무결성
실제 실행기 9196a51e813d44f26d2b0c06d5fba8483f55397f blob 7a06e62774382d4018322a8fa3881220f447ab20. 제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0 기존 서명 바이너리 재사용, driver build/sign false. 관측기 cbb1cd743b473cbc26933f0f6407e9a2b0736715 blob e496665141b334041288f35b5906bda86aaf6e8a, EXE SHA256 01733D5F5499D5687F7E71277C9589C1FD1F19198D01372D5870727E29379472. OS build 26300, Chrome 159.0.8154.58, Balanced, 7 credits NORMAL Pro Audio. 수신 PCM integer stereo, 컨테이너/유효 비트 분리.
원본 D:/SoundDeviceLab/STEP08_T01_Stable180_20261213-182548_9dd50661.zip (186560167 bytes) SHA256 FFC5FE3E377F44FA4BBC18C4838BF794CF011A8C509E419A3B71C5CF28C2690A. 629 entries, manifest 628/628 크기/SHA 일치. Review.zip (1687420 bytes) SHA256 E55BCAB4573BAF370F2ADE4592B83FBFD2BBC4672B8959E9C3CD9C77828ADB20, 604 entries, 공통 603/603 원본 바이트 일치, Review 전용 RawArchiveIdentity.txt, 원본 전용 P1/P2 26개(12 capture+recovery). observation manifest 531개, hash B3BF3BA08DD578C8C7BB91CB1AEB9DE064E46E499756768ECCFEEFF7EB90D964. contract hash 2FAD8C290AA6F4AD6D452272F6F7EEA0DD52FF3C87C2DE83CEB756B9F2FC2957.
추가 독립 재대조: 실제 ETL의 해당 G2 provider GUID, classic event marker c013, event length 및 ID2/3, 96B Record, chunk offset/length, 세션/seq로 직접 raw buffer 검사. 27,094 P1 청크 재조립, 17,551 P2 레코드 모든 헤더/바이트 및 frame progression/align, 288 경계 사건 multiset(ETL 물리 buffer 순서와 CSV 사건 순서 다름), cutoff 내 P2 observations CSV까지 일치. 오류 0. 이는 이 자료 형식에 대한 별도 binary scan이며 일반 ETW parser/모든 provider의 손실 입증은 아님. ETW loss=0은 현장 계측 결과. 실제 PCM은 공개하지 않는다.
## 전환별 결과
| 전환 | 실제 유효 bit/rate kHz | P2 공급 공백 ms | 통지→새 P2 ms | ARM→새 P2 ms |
|---|---|---:|---:|---:|
|1→2|24/48→16/48|425.562|408.588|5.0703|
|2→3|16/48→24/192|411.061|391.009|0.9454|
|3→4|24/192→32/48|419.905|403.429|1.9351|
|4→5|32/48→32/192|450.340|436.815|7.6187|
|5→6|32/192→32/384|399.738|384.374|7.4092|
|6→7|32/384→24/384|384.237|364.780|9.4228|
|7→8|24/384→24/176.4|498.388|485.519|5.8885|
|8→9|24/176.4→24/44.1|417.739|405.506|10.5347|
|9→10|24/44.1→16/384|370.096|351.509|8.9784|
|10→11|16/384→16/176.4|406.066|394.892|6.7927|
|11→12|16/176.4→24/48|365.771|355.316|10.1988|
P2 공백 평균 413.537, 범위 365.771~498.388ms, 합 4548.903ms. P1 평균 413.486ms. 통지→새 P2 평균 398.340ms(351.509~485.519), ARM→P2 평균 6.7995ms(0.9454~10.5347). 이전 마지막 P2−통지 평균 -15.1969ms(-20.0513~-10.4553), 음수 보존. 실제 driver terminal QPC 존재, 새 source-start branch20 없음(미측정), ARM/first packet으로 구분. UI 클릭 시간 및 가청 무음 길이 아님. 마지막 관측 cutoff 이전 4.7194ms에 P2 존재, 미복귀 통지 없음. 원본 CSV disposition REVIEW_REQUIRED 보존, 이번 보고서에서 정상 전환 근거 검토.
공백 단계 평균: 이전 마지막 P2→STOP 요청 112.5716ms; STOP→worker exit 99.3081ms; worker exit→새 시도 122.4396ms; 새 시도→ARM 72.4180ms; ARM→P2 6.7995ms. 이전 Live180 첫 전환 179.011ms보다 현재 첫 전환 425.562ms로 증가. 다른 포맷 방향 및 환경이어서 엄밀한 동조건 비교 아님. 새 관측기의 status polling/worker teardown/backoff/startup 구간이 전체 공백의 대부분이며 제품 고유 처리 지연으로 단정 금지. 정상 전환 시 backoff 제거, 종료 감지 개선 등 계측기 오버헤드 감소 검토(별도 신규 지연 게이트 없음).
## P01~P06 및 실제 협상
[EpochMetrics.csv](../../../experiments/STEP08/T01/20261213-182548_9dd50661/derived/EpochMetrics.csv)에 12개 전 항목. 전 epoch 실제 10ms packet: 44.1k=441f vs 62, 48k=480f vs 68, 176.4k=1764f vs 250, 192k=1920f vs 272, 384k=3840f vs 544. 약 7.0배, 68f 달성 아님. Windows mix/default period와 일치, 공유 엔진/ACX 협상 원인 추적 필요; 강제 변환/협상 금지. 88.2/96/352.8kHz 미시험. P2 phase p-p 최대 1.6202ms, P1 최대 1.3814ms. P1 |ppm| 최대 36.9235, P2 75.2102(짧은 epoch); 과거 180초 독점 기준 직접 비교 제한. P1/P2 각각 >2T 0, jitter P99 범위 P1 0.6863~0.7958ms, P2 0.6894~0.8681ms; 최대 jitter P1 1.3094/P2 1.6019ms. T12 epoch p99 0.4440~0.4724ms, 최댓값 0.9114ms; T01/T02 미측정(P0 없음). P06 worker 0.7609~1.8774% 한 코어, 가중 평균 1.3882%, peak WS 13,688,832B/private 4,399,104B; supervisor 평균 0.3740%, peak WS 9,904,128B/private 1,765,376B. worker queue peak 30,824B/32MiB, writer error0. P06 후처리 전체 peak 아님. 공급 안정성 P01 우선, 다른 수치 신규 탈락 기준 없음.
## 팝/틱
96 edge/channel/boundary summary(12 epoch*2 sides*2ch*2 edges), 모두 20ms edge/내부 baseline, threshold 0.15. 후보 0, impulse 0, 내부 최대 delta 0.0133311. 22 cross-boundary 채널 delta P1=P2 모두 동일, 최대 0.0634178, P1 기존으로 귀속. 11 실제 전환 동안 P2 추가 디지털 변형/누락/스파이크 증거 없음. 실제 공급 공백은 별도 존재. 무소음 청감/DAC 아날로그 보증 아님. 알고리즘의 후보 검출 한계 및 전환 사이 원자료 미취득 구간 유지.
## 잔여 측정기 결함과 후속
1. 콘솔 NO_PCM 19회 표시, 동일 시점 누적 P2는 증가, 실제 P1/P2 >2T 0. 소스에서 supervisor now를 먼저 읽고 worker last tick을 나중에 읽음; last>now 시 unsigned subtraction underflow로 허위 NO_PCM 가능. 코드·실측 근거상 표시 경로 결함, 개별 발생시각의 shared value는 기록되지 않아 모든 발생 원인 직접 증명 아님. 안전한 now>=last 조건으로 수정 검토. PCM 자체 실패로 세지 않는다.
2. pre-recovery CaptureReview snapshot은 .NET ZipArchiveMode type 미로드 경고, 최종 Raw/Review는 성공. 이후 설계자 확정 7-Zip 전용 실행기 1f71e295d55b7f0eec08176a9bba2b096929a601 및 헌법 c871cdfe426362647c4b15b3581cb2dcc165c26b 적용; 이번 실측은 이전 ZIP 경로이며 7z 실측 검증 아님. 재측정 불필요.
3. 실제 10ms 공유협상 및 400ms급 관측 전환 비용 조사, 실제 ESC/무PCM/실패 지속 미검증 구분. 이전 B31 원인 미확정, 재현하지 않았다고 제거 확정 금지. 제품은 수정하지 않았다. T02~T08 기존 승인 범위, 다음 단계는 독립 검증자 판단.
## 등록 범위 및 제한
공개 저장소에 원본 핵심 결과 17개 및 소스/실행기 5개 exact Git blob으로 등록하고 파생 지표/독립 대조/산출물 인덱스를 추가한다. [원본/산출물 인덱스](../../../experiments/STEP08/T01/20261213-182548_9dd50661/ArtifactIdentity.csv). 실제 원본 ZIP에는 YouTube PCM·개인 환경 정보, SYS에 개인 로컬 경로 포함. 공개 원본 ZIP/Review 전체/테스트 서명 바이너리는 올리지 않는다. Review 포함 604개 전체 파일은 제출된 로컬 원본에 보존. GitHub 연결에는 컨테이너 파일 직접 전송 도구가 없어 EXE/OBJ 등 남은 바이너리와 전체 공개 가능 원자료를 전부 전송 완료했다고 주장하지 않는다. 등록된 범위와 미등록 자료 위치/해시를 명시. 독립 검증 요청.


## 원본 증거 추가 등록
후속 증거 커밋 `f04246c77f6e3c9ededdcc8aa13cc65251bdf06e`에 epoch 1~12의 원본 측정 파일 132개(각 Results, Context, Clock, DelayMetrics, ResourceSummary, SpoolStats, PopTickCandidates, PopTickEdgeSummary, GapEvents, ObservationScope, WindowsMix)를 추가하였다. 132개 모두 제출된 Review ZIP 원본과 Git blob SHA가 동일함을 검증했다. 총 원본 측정/실행 기록 149개, 원본 소스·실행 스크립트 5개를 공개 저장소에 보존했다. 전체 ZIP 및 일부 대용량 원본 로그·바이너리는 공개 제한과 전송 도구 제한으로 미등록이며, 제출 원본 및 SHA256 식별자는 보존한다.
