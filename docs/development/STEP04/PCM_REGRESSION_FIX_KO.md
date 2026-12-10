# STEP04 — 최초 PCM 전달 실패 독립 판정 및 수정 구현지시서
[English](PCM_REGRESSION_FIX.md) | 한국어

2026-12-10 KST. 저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development. 인수 HEAD f8ff4b223a17c695ec9454a4eb0ef92d29f0c3b1, 시험 제품 021614ae722d5e23dad35bc5f86e7248296d4587, 기존 STEP02 승인 제품 5cc243f9772d5d39210c4c414c0f359550d76cf8, 동결 E02 e9f17440b470903353c3358d7d1b35f9d2e2d28f. [헌법](../../../AGENTS_KO.md) · [전체 구현지시서](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [STEP04](DIRECTIVE_KO.md) · [인수인계](HANDOVER_KO.md) · [공개 계약](../STEP03/CONTRACT_KO.md).

## 독립 판정
수령 ZIP STEP04_20261210-203258_3790ccfa(1).zip SHA256 22fcead1a4c7e363bc0ad49a11041c7aaafb3c4729f47c8e6f048ca85449fe56. manifest 56/56 크기·해시 재계산 일치, 스크립트 Git blob c96c8fe86f9754cf4c172cf6098fea8e296deb6e 일치. MSBuild 실제 RC 및 LINK Resources.res 입력 확인. unsigned/signed SYS 버전 5개 및 장치/서비스/제조사/렌더 엔드포인트 표시 기록 일치. D-STEP04-08 PASS, 이전 04~07 PASS 보존. 이전 SYS/INF 해시 및 Running 서비스 복구 기록 일치(로드 메모리 검증 아님). 시험 빌드이지 최종 제품 빌드 아님.
48 kHz PCM16 stereo, 72 frames, 제출 144 frames(ReleaseBuffer 성공 기록), 유효 P1/P2 0/0, 수락/공급 카운터 0, 취소된 수신 요청 6, ETW lost 0. TerminalStatus.bin 104 bytes 독립 해석: state=6 StateFault, reason=6 ReasonSubmissionInvalid, fault_acx_packet=1, terminal_qpc=88054575960, 첫 누락/누락 수 Unknown. 두 번째 제출 QPC 88054575910(ReleaseBuffer 호출 직전)과 차 50 ticks=5 us, 오류 근접성이지 지연 실측 아님. TestExit=2. D-STEP04-09 실제 정상 공급 실패 OPEN; D-STEP04-01 실제 전달 미달 유지. 0/0은 bit-perfect PASS 아님.
소스 실제 대조: 동결 E02 StreamEngine.cpp 819~846 기존 SetRenderPacket은 현재 ACX 패킷 기준 late/overrun 판정; 851~868 기존 ProcessPacket은 실제 ring index/offset/payload 직접 취득. 후보 StreamEngine.cpp 851~862는 PcmSubmit/PcmPublish로 대체. PcmDelivery.cpp 571~605(delta/slot/flags/길이), 608~677(nextPacket/slot.valid/submissionFault 등) 신규 gate에서 P1 trace/수락 및 P2 전달 이전 실패 가능. StreamEngine.cpp 563~584는 ProcessPacket 후 currentPacket 증가 및 ACX 완료 통지. 공식 ACX 계약(2026-12-10 열람): https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet ; pre-roll, 현재 패킷 대비 제출 번호, 실제 진행에 따른 완료 통지, late/overrun 의미 확인. 현재 자료는 어느 predicate가 실패했는지 또는 실제 ACX callback 순서를 확정하지 못한다. P1 trace 이전 gate 때문에 유효 P1=0은 ACX에서 PCM 자체를 취득하지 못했다는 확증이 아니다. 원인 후보는 기존 취득 상태와 신규 제출/소비 상태의 연결 불일치. 현장 재실행 없이 기존 성공 코드 및 원자료 우선 활용.

## 목적함수
**기존 E02 정상 PCM 직접 취득을 보존하고 P1→P2 무손실·최저지연 전달을 복구한다.** D-STEP04-09에 필요한 최소 수정만 한다.

## 구현지시
1. 위 문서 및 고정 소스를 숙지한다. R20 기존 정상 72 frames 취득과 현 후보의 pre-roll, RUN, SetRenderPacket, ProcessPacket, packet/slot generation 및 완료 통지 순서를 대조하여 정확한 회귀 원인을 규명한다. 제출 번호를 사용자 프레임 인덱스로 추정하지 않는다. 두 번호 상태가 다르면 동기화 규칙을 근거로 수정하며 임의 번호 보정 금지.
2. 기존 정상 취득 경계 및 타이밍을 보존하며 승인된 STEP03 계약에 맞게 P2 연결에 필요한 최소 수정. 원본 샘플/포맷/순서, EOS/실패·권한·보호·요청 수명 및 오류 계약 보존. gate 우회, 무음 삽입, 샘플 삭제, 실패 은폐, ABI 변경, 취득부 전면 재개발 금지. 실제 실패 predicate 미확정 시 추가 증거 필요성을 소스 근거와 함께 보고하되 신규 계측 시스템 개발 금지.
3. FIXED 브랜드 DSDPCM / 라인업 Sound / 제품 Device / 풀네임 DSDPCM Sound Device / Windows 장치명 DSDPCM (Sound-Device) / 드라이버 표시명 Sound-Device / 제조사 DSDPCM 유지. 내부 AudioCodec 서비스, ROOT\\AudioCodec, AudioCodec.sys/inf/cat, GUID, 서명 게시자 유지. 정상 RC/INF/리소스 연결 및 기존 사용자 EXE 빌드 증거 보존.
4. 변경 최소화 및 기존 시험기/캐시 활용. 변경된 빌드 입력에 필요한 증분 빌드만 준비; 사용자 입력 불변 및 원래 manifest/실물 해시 일치 시 기존 EXE 재사용. 기존 서명·설치·복구·원자료 보존 절차 유지. 구현자는 고정 SHA의 실제 diff, 원인 근거, 자체검수 및 단일 기존 72 frames P1/P2 시험 재개 준비를 제출하고 독립 검증을 요청한다. 현장 실행은 아직 승인하지 않는다. 별도 일반 제품 빌드, 전체 재빌드, E01/E03~07 재시험 및 후속 STEP 선행 금지.
5. 실제 확인 시 동일 48 kHz PCM16 stereo 72 frames, 비어 있지 않은 실제 수신, 전체 P1/P2 100% 일치, 변형·누락·중복·역순 0, 정상 종료 및 기존 합성 기준신호 gate 유지. 실패 원자료 보존. 성능 전수 검증 STEP05 이후, 최종 빌드 STEP09, 배포 확인 STEP10.

STEP04 HOLD, STEP05 불승인. 검증자 제품 소스 수정/빌드/설치/현장 재실행 없음. 원본 ZIP 개인정보 가능성 때문에 Git 공개 없음; 해시 및 관측 근거만 기록.
