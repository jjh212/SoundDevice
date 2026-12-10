# STEP04 — 초기 패킷 수정 독립 재검증 및 단일 증분 현장 재개 승인
[English](IMPLEMENTER_FIX_REVIEW_02.md) | 한국어

2026-12-10 KST. 검토 HEAD 1fdec643c7a2261ac2b06a7be845ae9a4a0fdef0, 제품 ec2de8585764fe0dda6428db65776081ca561548, 스크립트 3eb64529ca8dbd54999ebb047a344c75bb681bd3 / blob 7412837b80f3782ef737c99887fe2c9cb1ba2475. [구현 결과](IMPLEMENTER_FIX_RESULT_02_KO.md) · [종전 HOLD](IMPLEMENTER_FIX_REVIEW_KO.md) · [기존 현장 승인 조건](FIELD_APPROVAL_KO.md).

## 독립 확인
- 비절단 product/e02 tree 비교: 실패 제품 021614ae 대비 44/44 중 41개 동일, 3개 Common 소스만 변경(추가/삭제 0). 성공 사용자 빌드 0deeed89 대비 40개 동일, 4개 정확한 driver-only blob 차이(프로젝트 RC 연결 포함); 스크립트에 고정한 양쪽 blob과 모두 일치. 검토 HEAD와 제품 44/44 일치. ABI, INF/RC, 명칭, 기존 시험기/수신기 불변.
- 실제 diff 확인: StreamEngine.cpp SetRenderPacket은 실제 current snapshot을 PcmSubmit으로 전달. ProcessPacket은 동결 E02의 ring index/버퍼/첫 offset을 직접 계산하여 payload 전달. 기존 timer/완료 통지/카운터/할당 경로 변경 없음. PcmDelivery.cpp에서 pre-roll(current=next=packet=0, RUN 이전) slot0 등록 가능; RUN current=0,next=0,packet=1 가능; ProcessPacket(0)의 정상 등록 slot 검사 및 P1/P2 전달 경로 존재. 등록되지 않은 패킷, 중복/late/overrun/flags/EOS, 보호·MDL·credit·요청 수명 검사 유지. unsigned ahead/delta로 wrap 처리. 공식 ACX 계약 https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet (2026-12-10 확인)과 정상 경로 부합. 첫 패킷 등록에 대한 이전 소스 차단 사유 해소 후보 확인.
- 실제 callback 순서 및 이전 fault packet 1의 정확한 predicate는 여전히 미확정. current snapshot은 gLock 획득 이전이며 타이머 진행과의 경쟁은 실제 확인되지 않았다. 정적 정상 경로 존재를 현장 PASS로 승격하지 않는다. 실패 당시 accepted=0과 실제 callback 순서의 불확실성을 유지한다. 이번 수정이 최초 실패를 반드시 해결한다고 주장하지 않는다.
- Field 스크립트 실제 diff와 pin 확인: 새 제품 ec2de858, 이전 driver 021614ae, 사용자 0deeed89, cache anchor 519c78c0. 이전 제출 ZIP의 BuildIdentity.json 및 DriverArtifacts.json에서 이전 driver SHA, Release|x64|SdpcmSyntheticTrace=true, SYS/INF manifest 및 기존 캐시 경로 확인. 동일 로컬 캐시 및 실물은 현장에서만 확인 가능. 새 스크립트는 marker/manifest/hash 검사를 거쳐 동일 캐시에서 /t:Build, 사용자 EXE 검증 재사용, 기존 리소스·서명·설치·단일 시험·복구 유지. 이전 스크립트 고정 SHA 차단 사유 해소. 제품/스크립트 실제 Windows 빌드 및 구문 실행은 미수행.

## 판정 및 진행
두 이전 차단 항목에 대한 정적 수정 적합. **기존 단일 합성 72 frames 시험의 조건부 Field 재개 승인.** 현장 실행은 설계자 승인 격리 환경, 기존 유효 서명/복구 및 다른 오디오 중지 전제. 고정 blob 확인 및 PowerShell 구문 검사 후 Field 1회. 기존 캐시와 EXE 신원 불일치, 빌드/리소스/서명/설치 gate 실패 시 중단. 전체 재빌드, 신규 시험, 보안 변경 금지. 동일 장치의 실제 제품명 DSDPCM Sound Device, Windows 장치명 DSDPCM (Sound-Device), 드라이버명 Sound-Device, 제조사 DSDPCM 및 기존 내부 식별자 보존.
실제 합격은 비영 P1/P2 전수 일치·변형/누락/중복/역순 0·원본 합성신호 gate·정상 종료·복구 확인 후 판단한다. 결과 ZIP 및 콘솔 제출. 실패하면 자동 또는 임의 재시험 금지, 최초 오류 상태와 제출 원자료 분석; 동일 증상에 대해서는 실패 predicate를 특정할 수 있는 기존 시험 경로의 최소 진단만 별도 검토한다. 구현자 대기(소스 추가 수정/현장 실행 금지), 검증자가 결과 판정 후 다음 지시. D-STEP04-09 OPEN, D-STEP04-01 HOLD, STEP04 HOLD, STEP05 불승인. 기존 04~08 PASS 보존. 검증자 제품 소스 수정 0건, 신규 빌드/설치/실행 0회.
