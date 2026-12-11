# SUB05 결과 — 36 frames 무손실 선별 PASS, 클럭 미달
[English](SUB05_PCM_RESULT.md) | 한국어

2026-12-11 KST. Runner 36687d43491dfc6dfbb85abc4e19f29a0387cfce, driver 68b362779b4149eb4e4b9eee56f12ed606ab7575, tester ee09f33690a12d34523383a774398e9b899d177d. 실험 브랜치 codex/e02-sub05-slot-diagnostics. SUB04 대비 PcmDelivery.cpp synthetic slot allowlist에 44/40/36만 추가; 클럭·ABI·PCM 경로 변경 없음.
48k PCM16 stereo exclusive/event, 유튜브 별도 AMD DP 출력, 부하 비통제, DSD512 동시 미시험. 44/40/36 각 10초 합성 신호, 7 credits, Pro Audio MMCSS. 48 이전 증거 활용.
ZIP STEP07_SUB05_PCM_20261211-124301_a9d1d6b8.zip, 16783417 bytes, SHA256 828F7ED8C6C75821B79A1EDB617521FCFC49DD4976F4896BE1C1B51683EF580C. Manifest 045C5BAC5EAEEEC1310FFE89B0EC42EF3231CC30E7D7EC90CAF92817BAD7D1C7, 98/98 크기/해시 일치, manifest만 추가.
BuildIdentity A010781BA71B966ABE51B2CFC9509709FD082041789EFA14D7B6A39B6E21EBB1; RunStatus 8132B9201FDDDA0D153E4DC0B638B7DD3C5FC8E0CBA5740E1C23D4DECF6668A3; SourceBlobs E23FD349B4DC08D21FB031702A67BAAA573F5C58DA71BE754B41E136EB524FDF; Trials.csv 65E935810D906308CD4ECA4D60E7B736EF27F769F5EDF568E78007257FFE87DC.
Signed SYS 617A44AA1161E6E3E89F92C59A354142FA5168CD5A42FC1E98626B4B0C26AD80; unsigned SYS D636BEE4CE3CF863595E1AA65E04BA60466BA77F64A4931EA027A271B8E77196; INF 8B0A58FCD370BCCF03DD6F37F900C07E654646765723190EFC859B938EFCF20B; CAT 79056C9BC85AC45D8A43F6C595B9A933269C8DD89919659E11EF6171CB985B7A; tester DDDC1A3D8B560AD74869DF93CF2F6ABBCACE0D2496035AF41A9DCC843898C31E.
실제 빌드/시험서명/설치/복구 성공 보고. 원제품 설치 SYS/INF 및 live endpoint 복구 확인(loaded-memory attestation 아님). ZIP/바이너리 현장 보존, 공개 업로드 안 함. 복제 캐시 SUB05Build_20261211-124301_a9d1d6b8.

| frames | 일치 | 공급 Hz | drift ms | jitter P99/max ms | >2T | B56 추가 ms | B55 회수 ms |
|---:|---:|---:|---:|---:|---:|---:|---:|
|44|480084|43139.7387164|1126.5194|0.309033333333/0.679733333333|0|1126.729|0.6441|
|40|480040|39084.30353|2280.95493333|0.476666666667/0.811666666667|0|2281.0975|0.1985|
|36|480060|34663.076195|3847.2033|0.6815/0.9378|54|3848.2398|0|

독립 P2.bin 합성 token 및 record_seq/first_frame 연속 전수 검사 1,440,184/1,440,184 일치; 현장 P1/P2 exact 보고, P1 ETL 별도 독립 디코드 미수행. 전 조건 B13=0, B40/B41=3/3, malformed/ETW lost=0, terminal5/3, accepted=published, pending/inflight=0, 변형/누락/중복/역순/metadata mismatch=0 보고. 3/3 선별 PASS, 실시간 클럭 미달. 36에서 >2T 54회. 명목 .75ms는 실측 전체 지연 아님.

|frames|T01 P50/P99/max ms|T12 P50/P99/max ms|T02 P50/P99/max ms|시험 프로세스 한 코어 환산 CPU %|
|---:|---|---|---|---:|
|44|2.0077/2.3150/2.8052|.0057/.04533/.4824|2.0154/2.3627/2.8763|1.9468|
|40|2.0077/2.41092/2.6332|.0058/.1084/.6931|2.01515/2.434005/2.9033|2.7732|
|36|2.0111/2.4238/2.8423|.0128/.427/.5953|2.0347/2.5185/2.9795|3.1348|

T01/T02 P0=Submissions.csv 제출 QPC, P1/P2=P2_observations.csv, signal 480000 frames 각각 전수 매핑 및 frame-weighted percentile(선형 보간); T12 P2.bin 전 records 10911/12001/13335, QPC 10MHz. phase p2p=1126.5194/2280.95493333/3847.2033ms. CPU는 Resources.csv 최초/마지막 차분, 커널 단독 아님. Peak working set 14475264/14594048/14749696 bytes; private max 5251072/5378048/5525504. 장시간 누수 판정 불가.

## 다음 판단
StreamEngine.cpp 676 고정 7500HNS floor, 693~700 B56 rebase 누적, 743~775 B54/B55 debt 회수; 36의 명목 T와 floor 동일, 회수 여유 부족. B56 누적이 실측 drift와 거의 일치; B55 회수는 미미. 평균 실제 공급 간격 1.01994/1.02343/1.03857ms. guard/기상 지연/스케줄링을 구분해야 하며 floor 단독 원인으로 확정하지 않는다. 후속 실험은 기존 36~44 PCM 성공을 동결하고 클럭 부채 원인에 집중, 먼저 44 단일 후보의 안전한 clock 개선 근거 검토; 새 floor 수치 미확정, 기존 49/52 및 제품 보존, 무근거 변경/32 이하 재협상 반복 금지. 통합 STEP05~07 승인 및 포맷/부하/수명주기 검증 미완.
