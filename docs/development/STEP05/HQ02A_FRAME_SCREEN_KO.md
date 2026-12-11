# HQ02-A — 1ms 계약 고정, 고음질 60초 프레임 확대
[English](HQ02A_FRAME_SCREEN.md) | 한국어

설계자 지시 2026-12-11: 4800 frames까지 약 2배 확대하여 품질 수렴점 탐색. 먼저 1ms 선언 계약에서 HQ02 완료, 이후 별도 실험으로 최소 주기 계약 증가의 영향 비교. 울트라·저지연 FIX 변경 금지, 미디어 결정 보류. HQ01 4/4 PCM PASS, 384 우선 후보. 1ms는 Device.cpp SdLabPacketConstraints 선언10000HNS 3곳이며 실제 negotiated period와 별개. SUB01의 2500HNS 계약은 별도. 기존 대조 Windows 보고 min10204HNS/default100000HNS, 현재 HQ02에서 live readback 미실측. Device.cpp blob 3bb580dbe5bd34df10be5646dadb0342dda017b7 불변.

## 1. 첫 실험
48k PCM16 stereo exclusive/event, 7 credits, Pro Audio/NORMAL, worker0, 별도 출력 동일 YouTube 연속 재생, 외부 부하 비통제. 기존 HQ01 기반 c479bc0c01647bfdb8172ad638e2dfcd1c1e7938, HQ02-A source e0b9e9ebbd33460e63fedf8132e70c8dba7345f7. 384/768/1536/3072 각60초 1회(총 신호240초), nominal8/16/32/64ms, 1536/3072/6144/12288B. 기존 16KiB payload/8-credit/131840B 계약, PCM/clock/ABI 유지. 기존 synthetic slot 및 tester frame allowlist만 확장. 44개 기존 cache blob 대조, 2개 교체, HQ01 build cache 복제, tester 및 driver 각각1회 build, test sign1 package. 기존 rollback/identity/endpoint/signature gates 유지, cert validity margin30min. 첫 mandatory gate 실패 중단. Windows 실제 협상 및 시험 미실측. 4800은 19200B로 초과, HQ02-B 별도 용량 확장. 4800 결과를 얻기 전 HQ03 계약 증가 실험으로 넘어가지 않는다(불가시 이유 기록 후 설계자와 범위 협의). 4800 채택 강제 금지.

## 2. 판정
기존 PCM 전수 bit-perfect 및 metadata/sequence/terminal/ETW/clock/priority/resource gate, 변형/누락/추가/중복/역순/공급 결함0. 지터 P50/P99/max, effective rate/drift/ppm/phase P-P, >2T, T01/T12/T02, CPU/memory 기록. 기존 tester CPU는 driver 단독 비용 아님. 패킷·notify 기회와 실제 thread wake 횟수 구분: 기존 측정기에는 실제 전체 thread wake counter 없음. 이를 추정값으로 대체하지 않는다. WPR 등 추가 측정은 필요한 경우 별도 최소 검증. 동일 PCM residual0은 아날로그 노이즈/물리 DAC jitter 개선 증거 아님. 동일 시간 표본수 차이 및 순서/외부 부하/진단 영향 한계 기록. 180초 및 실제 DSD512 부하 최종 유력점만 확인. 성능 개선 수렴 시 더 큰 프레임 채택하지 않는다. 통합 승인 미완.

## 3. 후속 계약 연구 (HQ03, 실행 미승인)
프레임을 고정한 동일 조건의 1ms 기준과 상향 선언 최소 주기를 비교. 후보 선언값은 HQ02 유력 프레임 및 실제 GetDevicePeriod/Initialize/GetBufferSize 결과로 결정; 임의 상향 값 확정 금지. 선언값만 변경한 별도 연구 source, 동일 payload/credits/clock/format/stimulus/receiver/load/duration 유지. 실제 협상 프레임이 달라지면 동일 프레임 품질 비교 불가, 호환성 결과로 분리. 계약 변경에 의한 협상/스케줄링 효과와 단순 패킷 증가 효과를 구분. 1ms baseline source 및 FIX 불변. 아직 계약 변경 구현/시험 없음.
