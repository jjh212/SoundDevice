# STEP08 — StartupOwnership15 독립 검증 및 최초 유효 PCM 취득 계약 정합화 지시
[English](T01_STARTUP_OWNERSHIP15_INDEPENDENT_DIRECTIVE.md)

2026-12-13 KST. 인수 HEAD 06683abe5bad4b7d642f11d48d9a4419cf119f49. [실측 보고](T01_STARTUP_OWNERSHIP15_FIELD_RESULT_KO.md), [이전 지시](T01_SINGLE_HOST15_INDEPENDENT_REVIEW_DIRECTIVE_KO.md).

## 판정
T01 FAIL_OR_UNPROVEN, T02 보류. 새 진단은 KS→ACX 번호 전달 일치와 최초 B31 발생 조건을 좁혔으나 PCM 공급0. SingleHost 성공 기반692245fc303cdd19f46dd5c038520330d9c33d12 및 MaxStreams=1 보존. 진단 제품 cc076c1d8a0f86df522bd8e676d074f257aac585를 성공 제품으로 채택하지 않는다.

## 독립 확인
Run20261213-223909_e67aeb98의 Results.txt(blob9d30da3b9df3097b03e56d9d1464519fe304e26e), Epochs.csv(blobce0fe503ce99c34b753b70c81e350b6a56a6c78f), SourceLifecycleStatus.txt(blob50ed6742998e21c7b8dff46d969244a2471c6c6b), epoch_1/Boundary.csv(blob6f51d92907924272183547b255d8b2b9fced234c), derived/StartupOwnershipTimeline.csv(blob6231af79bb4e639c0a35a61c527e7fbb3332811f) 직접 대조.15초, 3 준비 실패 reason6/0 PASS/0 frames, 관측 ARM0, 460 lifecycle rows/166 observation, source_ids1, loss/malformed/discontinuity0, format notices0, requester_failed0, final_mixer UNPROVEN. 최초 B1/B2 packet1 current0 next0 running1 slot1 valid, B31 packet0 slot0 invalid status0xc000003e. Timeline seq9 base RUN 완료326480339615, seq10 KS packet1 326480340783, seq11 callback1 326480340877, seq12 registration1 326480340961, seq13 invalid0 326480357212. KS/callback packet1~4 번호 4/4 일치. seq3 MAXULONG/0xc000000d는 미파싱 sentinel(원번호 아님). 파생 timeline의 해석 범위에 한정하며 실제 전체 SourceLifecycle/Request/ETL/raw archive를 직접 재검증하지 않았다.
제품 cc076c1d8a0f86df522bd8e676d074f257aac585 RenderCircuit.cpp L705–741 직접 검토: preprocess는 지정 RT property set/id/verb/value/size 모두 충족해야 payload 파싱, 그렇지 않으면 동일 INVALID_PARAMETER 진단 sentinel 기록. 해당 상태는 실제 OS 요청의 완료 결과가 아니다. AcxStreamDispatchAcxRequest는 그대로 호출. StreamEngine.cpp L1073–1150: 초기 current<4 제한, 실제 SetRenderPacket 승인과 PcmSubmit 분리, ProcessPacket은 current ring 위치를 사용. 이 진단으로 관측되지 않은 모든 제출의 부재를 확정할 수 없다.
공식 Microsoft EVT_ACX_STREAM_SET_RENDER_PACKET (https://learn.microsoft.com/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet) 및 KSPROPERTY_RTAUDIO (https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ne-ksmedia-ksproperty_rtaudio) 2026-12-13 확인: released packet 번호와 현재+1 규범, render counter 정상 진행 의무. RUN 후 packet1 자체는 정상 계약에 부합. WASAPI prefill/release는 실제 kernel slot0 유효 소유권의 직접 증거가 아니다. 첫 packet0 실재 유효 PCM 및 미파싱 요청 의미 미확정.

## 계속 구현
1. 초기 packet0가 정상적인 선행 유효 PCM인지, 초기 미제출/미유효 구간인지 구분하여 실제 최초 유효 release에서 정상 무손실 취득 계약을 성립시킨다. 기존 성공 pre-RUN raw1→gen0 특례 및 이번 RUN 후 raw1→gen1 경로를 함께 비교. ACX/KS 공식 계약과 성공 원자료 기반으로 최초 slot0 소유권, 할당 전 seq3 실제 요청 종류/verb/size/값/완료 상태 및 생성·할당·RUN·submit의 순서를 규명한다. 기존 진단에서 동일 sentinel로 합쳐진 사유를 구분하되 원요청 dispatch/반환/타이머 및 PCM에 영향 금지. 먼저 기존 증거와 소스/공식 문서로 최대한 해결하고 추가 계측은 필요한 최소 범위만 허용. 단순 동일 실패 재현 금지.
2. 최초 유효 PCM의 소유권을 기준으로 필요한 최소 수정 후보를 설계·구현한다. 정상적인 미유효 startup 상태와 실제 제출된 PCM의 누락/overrun/fault를 구분하는 가설 검토. 유효 packet0라면 정확한 등록·취득을 복구, 미유효 구간이라면 근거에 맞는 정상 startup 처리로 실제 유효 첫 packet부터 모든 PCM을 보존한다. 이 경우 초기 미유효 구간도 명시 기록하고 전체 PCM 보존을 허위 주장하지 않는다. 단순 ARM 지연, post-RUN raw1→gen0 강제, 미등록 슬롯 임의 허용, PCM 합성·누락·복제, 카운터/스케줄러 변경이나 fault 일괄 reset 금지. 실제 유효 데이터의 시작점 증거 없는 채택 금지. 기존 독점 성공 및 SingleHost68f 정상 공급 경로 보존.
3. ARM 억제 개선은 유지하되 실제 trace 상태 변화에 따른 복귀 보존. 이번 관측 Chrome 증거가 부족하고 성공 PCM0이므로 믹서 정합 및 정상 라우팅은 미입증. 다음 유효 공급 후보에 기존 최종 PCM 기여/전환 검증을 통합하고 사용자 추가 조작 요구 금지.
4. 기존 6단계·15초·자유 주파수 선택 및 실제 매핑 자동 선행 준비 유지. 원인 해결 후보에 필요한 실측만 진행, 자체검수/복구 후 계속. 별도 승인용 보고 또는 단순 진단 반복 실험 금지. P01 무손실100%와 정상 공급, 최초 유효 PCM 시작 경계, 실제 최종 혼합·매핑·전환 확인. P02~06 기존 기록 유지, 공급 전환 해결 후180초 및 독점/공유 호환성 검증. 기존 인증서/증분 빌드/7z 규정 유지.
5. 실제 변경/검증/실패·복구 및 한계 한영 Git 기록 후 제목·고정 링크 제출.

## 검증 한계
등록 원본과 파생 timeline 및 진단 소스 대조. 원본 압축/전체 ETL·PCM 및 Windows 빌드·서명·실행·복구는 구현자 보고에 귀속, 독점 회귀 미수행. 검증자는 소스 수정 및 실제 실행을 수행하지 않았다.
