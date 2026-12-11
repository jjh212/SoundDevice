# STEP05·06·07 — U01-R2 3차 고부하 독립 판정 및 공급 중단 원인 해결 지시
[English](STAGE3_U01_R2_HIGH_LOAD_REVIEW.md)

## 판정
**3차 정상 지속 공급 FAIL / 미실행 범위 HOLD / 통합 완료 HOLD.** [결과](STAGE3_U01_R2_HIGH_LOAD_RESULT_KO.md) @ d213a61b0192cfe927de7b82964a61a0ffbe5b5a. 3차 1회 승인 소진. 1·2차 결과와 기존 동결 후보 보존. 동일 무수정 실험 반복 또는 전체 재개발 금지. STEP08 착수 전 이 실제 공급 중단의 해결 경로를 확보한다.

## 독립 확인 및 한계
- 제출 변경은 결과 문서2개뿐. 승인 실행기 제출 dd150db28→현재 product/e02 전체44/44 blob 일치, Stage3 runner blob d097834df55af3cff01e701120fef2e53cd9f9be 동일.
- 실제 콘솔 280줄에서 A52 180초 목표, P1/P2/exact 각각8256040 frames, gate HOLD_OR_FAIL, gaps_over_2T=2, PCM=False, PASS=False, render event timeout or abort, Unsafe or unknown cleanup, 종료 EXIT2 NORMAL0/45 CONTROLS0, INCOMPLETE_HOLD 및 ORIGINAL_DRIVER_FILE_AND_LIVE_ENDPOINT_CONFIRMED 직접 확인. A52 신호 분량172.000833초, 목표8640000 frames 중383960 미취득. 정상 tail 미실행. 1/45 시도, 나머지44 정상 및3 제어 미실행. 취득 prefix 일치와 전체 시험 무손실은 구분.
- 원본 ZIP STEP07_Integrated_U01_R2_Long_S3_20261212-001156_a772eb84.zip Library 크기79469216B 일치, console 기록 SHA256 34A5A9B254F6E03D9EFC847DB15F61B934F76B7D13EFDAC1791B4FBE635F507B. raw materialize 권한 거부: 실제 ZIP/manifest78/78, 실제 바이너리 해시4/4, P2 token 전수 및 terminal/trace 직접 독립 decode는 미수행. 이하 B31/terminal/지터 수치는 구현자 원자료 보고에 근거하며 고정 소스와 대조했다. 원본 endpoint GUID 및 앱 라우팅 복구는 별도 미확인.

## 결함 D-U01-R2-S3-01
보고 terminal state6 reason6, accepted=published158770/8256040, pending/inflight0, missing unknown, abort requests7. 마지막 B31 packet158770, slot0 valid0, slot_packet158768, STATUS_DATA_ERROR. PcmDelivery.cpp L758–775 실제 소스에서 현재 generation의 valid slot 부재 시 SourceFault(ReasonSubmissionInvalid). StreamEngine.cpp L1059–1099 실제 소스에서 SetRenderPacket→PcmSubmit과 ProcessPacket→PcmPublish 분리, 해당 슬롯은 정상 제출 때만 valid. B11/13=0은 B31 부재를 의미하지 않는다. 직접 중단 경로는 제출 유효성 실패; 근본 원인(앱/OS 제출 지연, notification/timer, slot generation/동기화 등) 및 외부 부하 인과는 미확정. PcmStep04Test.cpp L1021–1028 실제 wait 오류는 timeout과 abort를 하나로 보고하므로 3초 timeout이라고 확정 금지. Runner L669 안전 중단은 결함 은폐가 아니라 기존 fail-closed 정책. 목표시간 전체 DelayMetrics 없음.
A52 Stage1→2→3(partial): jitter P99 .483867/.480067/.5118667ms; max1.202967/1.109167/1.4042667ms; ppm1.522792/1.812801/1.842448; phase5.994467/4.4598/6.146567ms; >2T 2/1/2; 공급 중단0/0/1. 보고 gap2.2102/2.4876ms, B31과 별도. 원자료 부족으로 인과/통계적 결론 금지.

## 해결 지시
기존 3차 ZIP의 마지막 정상 패킷158769→실패158770 전후 P0 제출·B01/02·B30/31·B50 notify·B54~58 및 QPC, 실제 producer/receiver/terminal 순서를 대조하고 1·2차 정상 동일 경로 및 동결 R5.2/U01-R2 소스와 비교한다. 제출 콜백 자체 부재와 등록/세대 경쟁, timer/notification 및 producer 지연을 구별하여 최초 어긋난 경계를 특정한다. 추가 계측기/실험/빌드 없이 기존 기록 먼저 분석. 기존 자료에 증거가 없으면 미확인 명시하고 가장 작은 검증 가능한 수정 후보와 근거를 제출한다. 원인에 직접 필요한 최소 변경만 별도 후보에서 수행하도록 한다. 원본 SYS/EXE/runner 및 52/72/480/4800 frames 계약 보존; stale slot 허용, 무음 삽입, gate 완화, 강제 모드 변경, 임의 재서명/보안 우회 금지. 수정 후보의 성공 기준은 동일 고부하 A52 180초 전체 공급, 기존 PCM exact100%, 제출/공급 중단0, 정상 종료·복구 및 기존 연속성/성능 기준 유지. 소스 변경 필요 시 기존 통합 지시에 따라 1차로 복귀하여 변경 영향 및 기존 성공 경로의 회귀를 최소 검증한 뒤 2·3차 순차 승인; 기존 결과는 역사 기록으로 보존. 전체 반복 실험을 지금 승인하지 않는다. 실제 서명 유효기간 및 기존 60분 안전여유 충족 여부는 승인된 현장 절차에서 확인하며 불충족 시 정당한 서명 절차 외 우회 금지. 검증자는 원인 분석/최소 수정 후보 제출을 승인하고 현장 재실행은 별도 판단. STEP08 문서/기존 개발 지시 보존. 검증자 문서만 변경.
