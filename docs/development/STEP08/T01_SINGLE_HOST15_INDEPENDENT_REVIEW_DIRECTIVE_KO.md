# STEP08 — SingleHost15 독립 검증 및 성공 경로 보존·최초 B31 해결 지시
[English](T01_SINGLE_HOST15_INDEPENDENT_REVIEW_DIRECTIVE.md)

2026-12-13 KST. 인수 HEAD a4b6c00c874be9e6b374029a5a9b13af7fdb3275. [실측 보고](T01_SINGLE_HOST15_FIELD_RESULT_KO.md), [실측 승인](T01_SINGLE_HOST15_INDEPENDENT_APPROVAL_KO.md).

## 판정
단일 호스트 핀 MaxStreams=1 후보의 48kHz68f 정상 공급 구간 성공 인정 및 후속 기반 보존. 전체 T01 FAIL_OR_UNPROVEN, T02 보류. 제품 최종 채택은 아님. 이제 최초 B31 및 실제 최종 혼합 경계 해결에 집중한다. 이미 확보한 68f 성공 구간을 반복 입증하기 위한 실험이나 별도 지터 고도화 금지.

## 독립 확인
실험20261213-221707_1240fa68/run20261213-221707_00221083의 original/Results.txt(blob7a0fd99913ab05fc93a2f9825b9f861c93c81fb6), Epochs.csv(blob972cc4bb3d6477e8a199ec096e69a7e524fc042f), epoch_4/Clock.csv(blob2898f3828a2e771480dabe366e8870c8158b79d1), PacketMapping.csv(blob b2dac5fcabdf535decd5924d60c83b035f22dbc1) 직접 확인. 15.000초 deadline, format notice1, epoch4개 중 준비 reason6 실패3/관측 PASS1, enter generation2/rate48000/target68/preparation confirmed1, requester_failed1, final_mixer_identity UNPROVEN. Epoch4 route1/terminal2/worker 및 analysis exit0. P1/P2 각각 준비2180+관측10588+drain2 records 전부68f mapping, 관측719984 frames, 준비148240/drain136, 합계868360 frames/12770 records. 무손실 전수 일치 및 byte-level raw 교차검증은 구현자 보고에 근거한다. 보고된 SourceLifecycle 최대 RUN1, 관측 source4 단일, 이전 이중 RUN ARM208→0; 17/17 current68/Chrome1/requester1, requester marker/RMS는 보조 증거이고 Chrome 실제 기여·최종 mixer identity 확증 아님. 초기44.1kHz62f 할당 및 API 성공에도 B31 공급0; 실제44.1→48 전환 후 정상68f 공급 성립, 성공→성공 전환 미실증. requester_failed1의 세부 원인도 남은 증거로 확인.
Clock 직접 확인: P1/P2 intervals10587, mean1.41671463115/1.41671381883ms, P99 jitter0.729633333333/0.844033333333ms, max1.37823333333/1.54113333333ms, ppm−33.8561370729/−33.2827753398, phase pp5.21623333333/5.27163333333ms, >2T0/3, unrecovered0/0. T12 P50/P99/max0.0452/0.4665/0.6126ms 및 각 gap 회복은 보고 값. P0/T01/T02 미측정. 수치는 보존하되 P02~06 별도 합격관문 또는 신규 고도화 착수 금지.
제품/관측기692245fc303cdd19f46dd5c038520330d9c33d12, signed SYS D7EA8067C89B04A86609B13A410196332F29A723911613A3A1970F9BBC7457F5, runner117a87622306836dd7869b1a83f6fb01f00c9697. PcmDelivery.cpp L829–900 직접 재검토: invalid slot에서도 nextPacket 진행, Active/attach 및 bound consumer 경로에서 invalid/fault이면 SourceFault. active bound consumer가 없으면 return 가능. 보고된 source4 최초 invalid packet0 뒤 정상 packet1~3 및 packet6 bind는 이 구조와 부합한다. 최초 packet0의 유효 PCM 여부 및 제출/소유권 원인은 미확정. 뒤늦은 ARM 성공이 최초 B31 수정 또는 초기 PCM 전체 보존을 증명하지 않는다.

## 계속 구현
1. SingleHost 성공 후보를 기반으로 유지. MaxStreams=1 및 기존68f 공급·스케줄·무손실 성공 경로를 보존한다. 이중 RUN 억제와 48kHz68f 공급을 다시 연구하거나 관련 없는 코드 수정 금지.
2. 최초 B31 해결 최우선. 이번 source1/3/4 startup과 기존 성공 startup을 기존 원자료로 비교하여 실제 최초 released packet/slot/generation/소유권 및 ACX callback/state/consumer attach 순서를 규명한다. 최초 packet0가 실제 유효한 PCM인지 미확정 상태에서 무조건 등록하거나 재해석하지 않는다. 정상적인 초기 유효 PCM 전부를 실제 소유권에 맞춰 무변형 취득한다. ARM을 늦춰 오류를 회피하거나 invalid 허용/샘플 누락·복제·생성, 단순 fault 초기화 금지. 필요한 최소 제품 수정과 자체검수 수행. 기존 정상 독점과 단일 호스트 성공 경로 보존.
3. Chrome과 test-only requester의 실제 기여가 단일 최종 PCM에 존재하는지 기존 자료로 가능한 범위에서 확인하고, 필요한 경우 다음 수정 검증에 최소 계측 통합. session/marker/RMS만으로 확증하지 않는다. requester_failed1 실제 원인과 포맷 전환 복귀도 해결·기록. 사용자 조작 추가 없이 최종 경계 입증 가능한 방법 사용. 지원 구조 제약이 실증될 경우 보고. 임의 source 선택, 자체 믹싱, guard 삭제, 사후 splitting, 무단 상시 requester 금지.
4. 기존 단일 명령/6단계 및15초 유지. 설계자 선택 주파수별62/68/125/136/250/272/500/544f 자동 선행 준비, 재생 시작/재시작 타이밍 요구 금지. 이번 44.1→48 경로의 최초 B31 해결 및 선택 주파수 정상 공급과 전환 복귀를 실제 증거로 검증. P01 무손실100%/정상 공급, 실제 최종 경계 및 mapping 확인. 기존 P02~06 기록, ESC/실패 관측/복구/압축 원칙 유지. 새 가설/수정에 필요한 실측만 수행, 별도 중간 승인 없이 자체검수·복구 후 계속. 공급 전환 해결 후180초 정식 검증, 제품 채택 전 독점/공유 호환성 확인.
5. 실제 변경·실측·실패/복구 한영 기록 및 제목·고정 링크 제출.

## 검증 한계
등록된 원본4개와 제품 소스 직접 확인. 전체 SourceLifecycle/Boundary/ETL/P2.bin/Review/raw archive는 이번 독립 검증에서 확보·재검증하지 않았다. 구현자 보고의 원자료 무결성/PCM byte-level 검증, Windows 빌드·서명·복구 및 실제 단일 RUN 세부 결과는 해당 보고에 귀속. 독점 회귀 미수행. 검증자는 제품/관측기/실행기 변경 및 현장 실측을 수행하지 않았다.
