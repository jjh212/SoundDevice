# STEP04 — E02 정상 취득부와 PCM 전달부 분리 / 빌드 재개 준비
[English](DELIVERY_BOUNDARY_FIX.md) | 한국어

2026-12-10 KST. 설계자의 지시: 검증 완료 E02 신호 생성·취득을 기준으로, 전달부를 기존 취득부에 맞춘다. 빌드 및 오류 수정은 구현자와 설계자가 담당하며 독립 검증자는 결과 검증 및 단계 승인만 담당한다.

- 기존 정상 E02/STEP02: 5cc243f9772d5d39210c4c414c0f359550d76cf8.
- 인수: da30ddef05eface2758d6e3f5f1d262b16f489f3.
- 수정 제품: c2bf59690ca9f57a3abbeb0d292d126b73c0c5fc.
- 스크립트: cf3d59e2a972b6228023012f5ca3cb20c2aebc34, blob ff8297a1fbceaf2087f756c65d26af2cfab64e49.
- 이전 현장 06 빌드: ec2de8585764fe0dda6428db65776081ca561548.
- [기존 실패 분석](PCM_FAILURE_CAUSE_ANALYSIS_KO.md). D-STEP04-09 FAIL/OPEN 유지.

## 확인된 결합 결함
E02 SetRenderPacket은 자체 raw current/next 판정 상태를 ACX에 반환하고, ProcessPacket은 기존 ring index, 실제 PCM 포인터, 첫 offset 및 m_PacketSize를 사용한다. STEP04 기존 후보는 PcmSubmit(신규 전달부의 slot/flags/세대 판정) 반환값을 ACX에 직접 반환했다. 이는 전달부 실패가 기존 재생·취득 제어에 개입하는 구조적 결함이다. 최초 현장 실패의 구체적인 predicate는 여전히 미확정이다. P1 accepted=0은 신규 전달부의 유효 수락 건수이며 기존 PCM 직접 취득 동작 자체의 실패 증거가 아니다.

## 실제 수정
- StreamEngine.cpp: ACX 반환을 신규 소비 세션의 PcmSubmit 반환에서 분리. 일반 RUN은 E02 current/next 기준, unsigned modulo wrap 지원. ACX 문서상 시작 전 packet 0 pre-roll은 이전 STEP04 후보의 예외를 독립 source 상태로 명시. 이 초기 예외와 wrap은 동결 E02의 문자 그대로의 <= 비교와 다른 부분이다. 기존 1ms packet constraints/RAW/DEFAULT, ring/offset, base timer, packet completion, allocation, format 및 PCM bytes 처리 불변.
- PcmDelivery.h/.cpp: sourceStatus 전달, source가 거부한 패킷 등록 방지. 기존 슬롯/세대/flags/EOS/보호/credit/MDL 및 오류 gate 유지. 전달부가 실패하면 소비 세션 FAULT, 원래 ACX 반환값에 전파하지 않는다.
- SaveData.cpp 및 기존 PcmStep04Test.cpp: 기존 synthetic ETW provider, ID2 PCM 및 비교 gate 보존. ID3 metadata-only trace는 일반 제품 빌드에서 제외. 24개 초기 이벤트 제한, 최초 실패는 제한과 무관하게 기록(활성 세션 경계 내). 기존 시험기의 ETL callback에 ID3 decode만 추가하고 Boundary.csv 및 BoundaryStatus.txt 저장. 신규 측정기/시험기/ABI/PCM 변환 없음. Branch 1 submit entry, 2 success, 10 state/EOS, 11 late, 12 overrun, 13 duplicate, 14 flags, 15 length, 16 source reject, 20 start entry, 21 source attached, 30/31 publish valid/invalid pre-update. 실제 첫 실패 분기를 식별할 목적으로 기록하며 진단 성능을 정상 지연 성능으로 해석하지 않는다.
- 제품 명칭, 리소스, 내부 식별자, 공개 ABI 및 수신기 변경 없음.

## 빌드
기존 성공 캐시 anchor 519c78c0 및 이전 driver manifest ec2de858 확인. 기존 44개 파일 중 원본 성공 사용자 빌드 0deeed89 대비 정확한 차이 6개(5개 driver 입력, 기존 시험기 1개), 나머지 38개 일치. 기존 PcmReceiver.exe는 원본 manifest 및 hash 검증 후 재사용. 수정된 기존 PcmStep04Test.exe만 재컴파일, 동일 소스의 검증된 결과가 존재하면 재사용. 기존 Release x64 synthetic /t:Build 증분 driver, 원본 명칭·리소스·서명·설치·복구 gate 유지. 전체 재빌드 및 일반 제품 별도 빌드 없음.

실제 Windows 빌드 및 PowerShell 구문 실행, 로컬 cache 상태, 실제 PCM 공급, callback 순서 및 진단 trace 수집 미검증. 본 수정은 구조 결합 해소 후보이지 실제 D-STEP04-09 해소 판정이 아니다. 설계자의 계속 구현 지시에 따라 소스 및 스크립트를 수정했으며 추가 현장 설치/시험은 실행하지 않았다. STEP04 HOLD, STEP05 미승인. 독립 검증은 실제 결과를 확보한 후 요청한다.
