# STEP04 — 현장 06 독립 실패 판정 및 반복 빌드 중단 지시
[English](FIELD_ATTEMPT06_REVIEW.md) | 한국어

2026-12-10 KST. 제품 ec2de8585764fe0dda6428db65776081ca561548, 스크립트 3eb64529ca8dbd54999ebb047a344c75bb681bd3, 이전 승인 7ba2c2c0db93accc5bbf308e454480e502617a76. [이전 현장 실패](HANDOVER_KO.md), [이전 재개 승인](IMPLEMENTER_FIX_REVIEW_02_KO.md).

## 독립 실물 검증
ZIP STEP04_20261210-210507_5aa0831f.zip SHA256 033AD2CBF39B8A96154AFB7EE99A4B6B9212195F19424284DB00CC42D1327BED. 57 entries, manifest 56/56 size/hash match, script Git blob 7412837b80f3782ef737c99887fe2c9cb1ba2475. Source 44/44, restored 3, user EXEs reused, driver incremental build 6.95 seconds, MSBuild 0 errors/0 warnings. Unsigned SYS SHA256 B2456D8E56821FCA81E26053BFEDD5A310458F9ECEAC5A42239D99292F9CA5EA. Signing, actual installed naming/resources and update successful; original SYS/INF hash and service Running restored (installed file identity, not loaded-memory attestation). Red Git stderr is informational fetch; red test stderr and yellow FIELD_RUN warning reflect actual test failure, not compilation defects. TestExit=2, ExitCode=2.
48k PCM16 stereo 72 frames. Submissions 72+72 frames, QPC 107392067756/107392071100, freq 10 MHz. TerminalStatus.bin independently decoded: state=6, reason=6, fault_acx_packet=1, terminal_qpc=107392071149; accepted/published records/frames all 0, missing Unknown, aborted requests 6, ETW lost 0. P1/P2 0/0, execution_ok=0. Second submit timestamp to terminal 49 ticks=4.9 us, vs prior 50 ticks=5.0 us (not delivery latency). Identical observed failure signature; exact predicate/callback sequence remains unknown. No successful delivery evidence.

## 판정 및 지시
D-STEP04-09 FAIL/OPEN 유지. D-STEP04-01 HOLD, STEP04 HOLD, STEP05 불승인. D-STEP04-04~08 빌드/명칭 PASS 보존. 사용자 지적: STEP04에 이미 2시간 소비. 검증자는 정확한 실패 원인을 확정하지 않고 후보 재시험을 승인하여 같은 실패를 반복한 책임을 인정한다.

**추정 기반 제품 수정과 추가 빌드/현장 실행을 중단한다.** 구현자는 실제 기존 성공 E02 취득부 및 현재 PcmSubmit/PcmPublish의 연결을 재분석한다. 기존 원자료로 먼저 실패 조건을 좁힌다. 0 accepted, fault packet 1, 두 번째 제출 직후 terminal이라는 사실과 모순되는 원인 가설을 배제하고, 실제 ACX 계약 및 첫 두 제출의 상태 전이를 대조한다. 동일 증상에 대한 정확한 predicate를 기존 증거로 특정할 수 없다면, 기존 synthetic trace 경로에서 최초 실패 지점/해당 함수, raw packet/current/next/running/slot/flags/길이 및 초기 제출과 최초 publish의 실제 순서를 기록할 최소 진단안을 문서로 제출한다. 추가 진단은 기존 시험 경로에 한정하고 제품 동작 변경, 신규 계측기/시험기, 검증 완화, 무음 삽입, 샘플 생략, ABI 변경 금지. 원인 확인 후에만 수정안 결정. 구현자는 임의 빌드/실행 금지. 검증자와 설계자가 빌드/현장 확인을 담당한다. 원인 분석 및 최소 진단 필요성/범위를 검증자에게 먼저 보고하라. 제품 명칭 DSDPCM Sound Device / DSDPCM (Sound-Device) / Sound-Device / DSDPCM, 정상 빌드·캐시·EXE·기존 복구 보존.

검증자 제품 소스 수정/빌드/실행 0회(이번 현장 실행 승인 및 사용자 실행은 별도). 원본 ZIP은 개인정보 가능성으로 공개하지 않고 해시와 결과만 기록한다.
