# STEP04 — 신규 구현자 수정 독립 검증 및 계속 구현지시서
[English](IMPLEMENTER_FIX_REVIEW.md) | 한국어

2026-12-10 KST. 검증 대상 eb24ab55a5c490761c9f7465c6cac94c87b08d0a, 인수 3cff4e03628d775efcc1f03d72c5161deba7be21. [구현 보고](IMPLEMENTER_FIX_RESULT_KO.md) · [인수 지시](NEW_IMPLEMENTER_KO.md) · [공개 계약 §4](../STEP03/CONTRACT_KO.md).

실제 diff: 제품 2개 파일만 변경, PcmDelivery.cpp +5/-3, StreamEngine.cpp +5/-0. 다른 제품 파일, ABI, 명칭, 리소스, 시험기 불변. 최소 범위는 적합. 실제 최초 실패 조건은 미확정이며 현장 실행 미수행.

**독립 판정 HOLD — 현장 재실행 불승인.** D-STEP04-09 OPEN 유지. 두 가지 차단 사항:

1. StreamEngine.cpp 48,306,563–581,851–866 및 PcmDelivery.cpp 543–546,571–634 직접 대조. currentPacket/nextPacket 초기값 0, slot 초기 비유효. 복원한 Packet <= currentPacket 판정은 초기 packet 0의 PcmSubmit 등록을 거부한다. packet 1만 승인되는 경우에도 slot 0은 비유효다. 첫 ProcessPacket(0)이 ARM된 source에서 실행될 때 PcmPublish는 slot.valid를 요구하므로 P1 정상 수락 전에 FAULT할 수 있다. 기존 E02는 동일한 admission 검사 이후에도 slot.valid를 전제하지 않고 실제 ring payload를 취득했다. 기존 admission 조건만 복원하는 것은 기존 취득 경계 보존의 충분조건이 아니다. 또한 구현자 보고의 'publish N 이후 nextPacket=N+1, delta=0 정상 제출'은 StreamPassCallback에서 currentPacket도 N+1로 증가한 이후에는 복원한 admission에서 거부된다. publish와 증가 사이의 경쟁 구간은 별개이며 이번 현장 실패에서 accepted_records=0인 점도 고려해야 한다. 해당 설명은 실제 최초 실패 근거가 아니다. 정확한 초기 ACX callback 순서는 미확인. 원래 32비트 modulo wrap 계약과 invalid submission FAULT 보고도 유지해야 한다(단순 unsigned <= 및 +1 비교와 즉시 반환만으로 계약 충족을 단정하지 않음).
2. Run_STEP04_Field.ps1 12~16행은 여전히 sourceSha=021614ae..., previousDriverSourceSha=73266da... 등 이전 실행 신원에 고정되어 있다. 현재 후보용 스크립트 수정 없음. 그대로 실행하면 현재 수정 제품을 빌드하지 않는다. 실제 이전 캐시 manifest의 빌드 신원 및 현재 후보와의 diff를 확인하여 증분 재개 준비가 필요하다.

## 계속 구현지시
목적함수: 기존 성공 PCM 직접 취득을 보존하고 P1→P2 무손실·최저지연 공급을 완결한다.

- 동결 E02 및 STEP02 승인 소스의 최초 pre-roll/첫 실제 취득과 ACX 제출 번호 의미를 확인하여 기존 취득 경계와 전달부의 슬롯/세대 상태를 정확히 연결한다. 정상 첫 패킷부터 공급 가능한 근거를 제시하라. 단순 조건 삭제 또는 slot.valid 강제, 첫 패킷 생략/무음 삽입, 원본 변경, 신규 계측기 개발 금지. 승인 STEP03의 유효성, EOS, wrap, 오류/보호/권한/요청 수명 계약 유지. 정확한 callback 순서를 입증할 수 없는 부분은 명시하고 기존 증거로 해결할 수 없는 경우에만 최소 진단 필요성을 보고한다.
- 기존 정상 제품명 DSDPCM Sound Device, Windows 장치명 DSDPCM (Sound-Device), 드라이버 표시명 Sound-Device, 제조사 DSDPCM 및 내부 식별자, 리소스 5개, 공개 ABI, 정상 시험기·빌드·서명·복구 보존. D-STEP04-04~08 PASS 유지.
- 실제 현재 제품 SHA를 대상으로 기존 Field 스크립트의 고정 신원 및 캐시 재사용 전제만 필요한 범위에서 정정하라. 기존 성공 사용자 EXE는 입력과 해시 일치 시 재사용. 기존 동일 캐시 증분 빌드 및 기존 단일 72 frames 합성 시험 준비. 전체 재빌드, 별도 일반 제품 빌드, 현장 재실행 금지.
- 고정 제품/스크립트 SHA, 실제 diff, 첫 패킷부터의 상태 전이 근거, 자체검수, 증분 재개 준비를 제출하고 독립 검증을 요청하라.

STEP04 HOLD, STEP05 불승인. 검증자 제품 소스 수정·빌드·현장 실행 없음. 실제 실패 조건을 확정한 것으로 표시하지 않는다.
