# HQ02-B 독립 검토 및 HQ03 계약조건 영향 연구 지시
[English](HQ02B_INDEPENDENT_REVIEW.md) | 한국어

2026-12-11 KST. [결과](https://github.com/jjh212/SoundDevice/blob/79c98cf66ee785b76671f1141a179d01e4c80037/docs/development/STEP05/HQ02B_FRAME_SCREEN_RESULT_KO.md), [계획](https://github.com/jjh212/SoundDevice/blob/bd914a1f575016afc13b55a63bb2a4fc3e8cff18/docs/development/STEP05/HQ02B_FRAME_SCREEN_KO.md), [이전 검증 지시](HQ02A_INDEPENDENT_REVIEW_KO.md). 소스 685165646f13aa9c183a16daf8805594ee697f46. GitHub 실제 patch 직접 확인: PcmDelivery.cpp PayloadCap 16384→19200 및 4800 synthetic allowlist; PcmStep04Test.cpp allowlist/협상/ETW cap 및 GET_CAPS gate. Device.cpp, StreamEngine.cpp, PcmContract.h 변경 없음. Record96B, 8 credits, retained 154368B; 실제7 credits. 동결 브랜치 HEAD 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 확인.

## 판정
- 3072/4800 각60초 PCM gate 2/2, 총 5769408 frames exact, 공급 결함0 보고 확인. 독립 원본 ZIP/P2/ETL 재현 HOLD, 제품 최종 승인 HOLD.
- 동일 확장 계약에서 4800: P99 .5878ms, max .6595ms, phase .7828ms, abs drift .048ms, abs ppm .801335. 3072 대비 P99 25.4%, max 24.5%, phase 14.0%, abs ppm 66.9% 감소. CPU tester .28545→.96014% (약3.36배), T02 P50 127.9544→199.9461ms. 실제 기상/driver CPU/물리 DAC clock/noise 미측정. 단일 순차 시험/외부 부하/표본936 대599 영향 미분리.
- 이전 검증 지시의 1536 동등 용량 비교군 누락: 계획/결과 모두 3072/4800만 시행. 계획 대비 2/2이나 검증 지시 대비 2/3. 미수행 OPEN, 이미 있는 1536 자료는 교차 세션 참고만. HQ03 진행을 막지는 않으며 최종 후보 비교에 필요할 경우에만 보완한다. 반복 시험 강제 금지.
- 4800 상한 탐색 종료. 4800 우선 품질 후보(최종 FIX 아님), 1536/3072 비용 대안. 울트라·저지연 FIX 유지, 미디어 보류. 기존 통합 지연 기준 초과 및 다포맷/실사용 부하 승인 미완.

## HQ03 연구 진행 승인 및 구현 지시
목적: 동일 실제 4800 frames에서 1ms 최소 주기 선언 자체가 공급 품질에 미치는 효과를 분리한다.
1. HQ02-B source를 기준으로 1ms/10ms/50ms 선언 연구 후보를 비교한다. 10ms/50ms는 검증자 연구값이며 제품 계약 확정 아님. Device.cpp의 SdLabPacketConstraints 최소/RAW/DEFAULT 주기 선언 외 정상 드라이버 로직 및 공개 구조체 변경 금지. 별도 연구 패키지, 1ms 및 동결 브랜치 보존.
2. 48k PCM16 stereo exclusive/event, 정확히4800 frames(100ms), 19200B cap, 8 credit cap/7 actual, NORMAL/worker0, 동일 stimulus/receiver/load/diagnostic 및 각60초. 동일 세션 1ms 기준 1회, 10ms/50ms 각1회. 1ms 기존 package 재사용, 새 빌드는 상향 후보만 최소화. 서명 및 rollback gate 준수.
3. 각 선언의 실제 live GetDevicePeriod 최소/default 및 Initialize/GetBufferSize, endpoint property readback 기록. 사전 협상 실패나 다른 실제 frame은 호환성 결과로 분리하고 동일 프레임 품질 비교에서 제외. 강제 협상 우회 금지. 필수 gate 실패 시 해당 경로 중단/복구, 안전 및 증거 gate 유지.
4. PCM/metadata/sequence/terminal/ETW exact, 공급 결함0 절대. 지터 P50/P95/P99/max, phase 시계열/P-P, drift/ppm/rate, >2T, T01/T12/T02, CPU/memory. 선언 상향이 품질을 개선한다는 가정 금지. 동등하면 1ms 유지, 차이는 반복 확인 후 채택 판단. 유망 조건만 180초 및 실제 DSD512 부하 후 비교. 기존 tester 180초 explicit-frame 지원 및 실제 부하 조건은 후속 최소 검토, 이번에는 60초만. 별도 합격 수치/제품 지연 상한 임의 변경 금지.
5. 원자료 해시, source/runner/package identity, 변경 범위, 실패 및 복구를 한·영 동시에 등록. 새 측정기 금지. 검증자 제품 코드 변경/빌드/현장 실행 없음.
