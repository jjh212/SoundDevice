# STEP05·06·07 — 1-1 통합 후보 중간 독립 검토
[English](STAGE1_INTEGRATION_CANDIDATE_REVIEW.md)

2026-12-11 KST. 대상 [후보 c68f4df](https://github.com/jjh212/SoundDevice/commit/c68f4dfb4a4092319b1b3baddd4562c70767e6c6), [제출 보고](https://github.com/jjh212/SoundDevice/blob/770f38952cbabd05381d9ded29ffaa0331110de3/docs/development/STEP05/STAGE1_INTEGRATION_CANDIDATE_KO.md), [매트릭스](STAGE1_NATIVE_FORMAT_MATRIX.csv). [240초 FIX](FINAL_05_07_SUPPLEMENT_240_FIX_KO.md), [포맷 확대 검토](FINAL_05_07_FORMAT_EXTENSION_REVIEW_REQUEST_KO.md), [60/180/180](FINAL_05_07_60_180_180_DIRECTIVE_KO.md) 및 F-01~05 유지.

## 확인 및 판정
- CSV 독립 재계산: B39/39 고유 ID, 각3초 총117초, A4 재사용 시 고유 포맷40/40 및 rate-mode32/32, half-up frame 및 stereo payload 오류0. 매트릭스 PASS(160개 전체 실측 아님).
- 후보/제품 HEAD 비절단 트리 44/44 blob 경로 동일, 38개 동일, 변경6개 PcmDelivery.cpp/.h, StreamEngine.cpp/.h, RenderCircuit.cpp, PcmStep04Test.cpp. 후보 직전 commit 대비 실제 patch3개(RenderCircuit.cpp, PcmDelivery.cpp, PcmStep04Test.cpp) 확인. 제품 브랜치와 연구 브랜치 분기, 단순 compare는 merge-base 기준이므로 트리 직접 비교. 동결 R5.2 branch 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 유지.
- RenderCircuit.cpp 338–374: 기존 44.1/48 PCM16 유지 및 38개 native 확장, rate/container/valid/align/avg/PCM·float GUID/stereo mask, 기존 AllocateFormat 재사용 확인. 실제 ACX/WASAPI 협상 미실측. StreamEngine.cpp 875–907 실제 negotiated format 및 metadata, 659–674 rate 기반 packet time 및 R5.2 192000 bytes/s/208·196·192B 한정 유지; 신규 rate/format 고도화는 실제 실패 근거 필요.
- PcmDelivery.cpp 11–15/389–391/425–429 cap307200, record96, exact307296, 8 credits2458368B, 7 credits2151072B 산술 적합. 기존 ABI/PcmClient.h 동일; prepare 195–209 caps 기반 사전 할당 및 한 credit headroom. 고정 최대 cap이 모든 모드에 적용됨; 모드별 동적 cap 구현이라고 주장 금지. 실제 pinning/pool/retained/소비자 비용 및 회수 확인 필요. SaveData.cpp 69–90 기존8192B ETW chunk 및 tester 194–235 재조립, 최대 packet38 chunks; ETW loss/실제 시간 영향 검증 필요.
- tester 63–99 39개 매핑/3초 및 A60/180 허용, 145–154 실제 협상, 479–498 exact frames/GET_CAPS/7 credits gate 확인. plain WFX fallback 요청 mask0과 실제 ACX 정규화 mask 차이 가능성: 실제 협상 metadata 확인, 임의 mask 강제/검증 완화 금지. 기존 토큰 유지; 실제 EOS/수명주기 runner 미완.
- 현재 Clock.csv 695–739 >2T 및 measurement_status는 기술통계이며 exitCode는 PCM gate에 의존. 완성 runner가 >2T0/MEASURED/성능·원자료·terminal 등 필수 gate를 실제 단계 판정에 결합해야 한다. 단순 exe exit0을 단계 PASS로 사용 금지.

## 계속 진행
중간 소스/매트릭스 검토 적합, 구현 계속 진행 승인. 완성 제품/Windows compile/sign/install/실측 승인 아님. F-03 실제 full/partial/zero EOS, cancel/credit/invalid/close/power/reconnect, C09 이전 결함, F-04 사전 성능 기준 및 cap 계약 검토, F-05 원자료 독립 재현/전수 대응표, 240초 runner 및 실제 부하 gate를 기존 도구로 완결. 117초 신호 외123초 가용, 실제 실행가능성 미입증; 안전한 STOP/drain/복구 우선. 구현자 결과 제출→검증자 비교 분석/브리핑→설계자 채택/종료. 완성 소스/runner 제출 후 현장 실행 검토; STEP08 선행/프레임 재탐색 금지. 검증자는 제품 코드를 수정하거나 빌드/실행하지 않았다.
