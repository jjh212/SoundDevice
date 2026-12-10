# SUB04 결과 — 44 frames PCM 전량 일치, 슬롯 진단 HOLD
2026-12-11 KST. [English](SUB04_PCM_RESULT.md)
Runner 3add8a24f4c9e3b3c50c8639bb4a374561e69e17; driver 0455e173f7c88cb4b8063bb0a06977bf24ef57e1; tester ee09f33690a12d34523383a774398e9b899d177d.
ZIP STEP07_SUB04_PCM_20261211-040133_19a0e194.zip, 10852866 bytes, SHA256 883069771805F12683C4FFFFDBC55E4DBCABA4BAD7C9A1F05BB032B1D637F32D.
Manifest 90DC90564AD3CEED370831691C260434488DD592BC6B1E6856A33F2A487EE359 (82/82 size/hash match, only manifest extra).
BuildIdentity D095E4EA3B333F0512F5738984EDA35DAC5BE4524F5357D8CB688432BB4692C4; RunStatus EE91DB526C2F9F340D85C76895C9A8D09974D383E8F8AE98A7D4C9C4DBC4FC28; SourceBlobs EF04F6CF256A9563CE5AD80363588243680255F438E5534A615E741D97B3773D; Trials.csv 0672A039D5F18732AF89FCA848643FFC7BA051AB6637DF517B47EA55A789BBF.
Signed SYS AE5F1C7A6FBBEE1AAB4CB1A8F83B21B216CA0480CDEBF2DA769A726B2E2733FB; unsigned SYS 3EB7E5AD5FCCED94853CF704654DB78DE2AC26B69E31190B5951BD2925BB29DC; INF E62C47F52BCC975FBAC9F2E07E40B15E3ED1E6E62EF5905503D0898493D5B978; CAT D2B5D8E6B0EC25387A926BC3F3565556B35CBB5668405AA11167BB0F1D6EC1DE; tester DDDC1A3D8B560AD74869DF93CF2F6ABBCACE0D2496035AF41A9DCC843898C31E.

## 실측 및 판정
48k PCM16 stereo exclusive/event, 일반 실사용 브라우저/유튜브 별도 AMD DP 출력, 부하 비통제. DSD512 동시 미시험. 48/44 각10초 명목 신호 완료, 40/36 미실행. 원자료 ZIP 직접 읽어 82/82 크기/SHA 확인. P2.bin 960132 frames(480048+480084) 전수 synthetic token/record_seq/first_frame 연속 독립 확인, 변형0; P1 ETL 원자료의 별도 독립 디코드 미수행, 현장 시험기 P1/P2 exact. 양쪽 execution_ok=1, terminal5/3, accepted=published, missing/duplicate/out-of-order/metadata/ETW lost/pending/inflight 0, credits7 MMCSS 등록. [측정 CSV](evidence/SUB04_040133_metrics.csv). 실제 driver build/sign/install 및 원래 driver file/live endpoint 복구 보고. 원본 ZIP 및 test-signed 패키지 공개 업로드 안 함.
- 48: 종합 PASS, 480048 exact, rate45980.5167581Hz, drift439.1602ms (SUB03 1040.1267ms보다 감소), jitter P99/max .5044/.862ms, phase p2p439.1602ms, B13=0, B54=9296 B55=190/10.7476ms B56=512/449.6718ms B58=3835. 
- 44: PCM PASS 480084 exact, 정상종료, B13=0 (SUB03 중도충돌 재현 없음), rate42191.517166Hz drift1376.5568ms, jitter P99/max .580633333333/.792733333333ms, phase p2p1376.5568ms, B54=9187 B55=97/3.5841ms B56=1626/1380.7718ms B58=4180. 종합 HOLD: SlotObservationsPresent=False, DiagnosticEventsPresent=False, test exit0, PCM gate true; runner exit2, 1/4 종합 통과, 최저 종합48. 44를 승인된 최소 frame으로 변경 금지. 두 조건 모두 실시간 clock 부족.
## 진단 HOLD의 소스 원인
후보 0455e173...의 product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp 500~501행:
```cpp
if (s->packetBytes!=frames*4 || (frames!=72 && frames!=68 && frames!=64 && frames!=60 &&
    frames!=56 && frames!=52 && frames!=49 && frames!=48)) return;
```
기존 synthetic 슬롯 관측 함수의 allowlist가 44/40/36을 제외한다. 실제 48 Boundary.csv B40=4 B41=3 B50=3, 44 B40/B41=0 B50=4, malformed/trace_lost=0. 따라서 슬롯 관측 부재는 이 소스 조건과 일치하며 PCM 중단이 아니다. B13 관측0은 이번 실행 내 증거이지 영구 무충돌 보장 아님. 후임자는 기존 함수 허용 목록에 44/40/36만 추가하는 진단 범위 수정부터 수행(오늘 미수행), 동일 SUB04 클럭/ABI/PCM/보호/수신기 불변, 검증 gate 삭제 금지. 기존 48 유효 증거 활용, 44→40→36 영향 범위만 짧은 선별 시험(독립 검증자가 지시). 44 결과가 승인된 뒤 clock 회수/위상/지터 고도화, 28/32 계약 원인 별도. 오늘 추가 구현/시험 없음.
