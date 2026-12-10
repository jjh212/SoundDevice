# STEP04 — 초기 패킷 및 취득 경계 수정 결과 / 독립 재검증 요청
[English](IMPLEMENTER_FIX_RESULT_02.md) | 한국어

2026-12-10 KST. 저장소 jjh212/SoundDevice / 브랜치 codex/e02-product-development. [독립 HOLD 및 계속 구현지시](IMPLEMENTER_FIX_REVIEW_KO.md) 반영. 목적: 기존 정상 E02 취득부를 보존하고 취득 PCM을 독립 소비자에게 무손실·최저지연 공급한다.

- 인수/독립 HOLD: 64d1db5e516e91354b8a7fd6de3a4fdcd0166558.
- 기존 정상 STEP02: 5cc243f9772d5d39210c4c414c0f359550d76cf8.
- 현장 최초 실패: 021614ae722d5e23dad35bc5f86e7248296d4587; D-STEP04-09 OPEN.
- [수정 제품](https://github.com/jjh212/SoundDevice/commit/ec2de8585764fe0dda6428db65776081ca561548): `ec2de8585764fe0dda6428db65776081ca561548`.
- [수정 Field 스크립트](https://github.com/jjh212/SoundDevice/blob/3eb64529ca8dbd54999ebb047a344c75bb681bd3/docs/development/STEP04/Run_STEP04_Field.ps1): `3eb64529ca8dbd54999ebb047a344c75bb681bd3`. 제품과 스크립트 신원 구분.

## 실제 소스 조치 및 근거
이전 후보 eb24ab55의 오류를 인정한다. 기존 admission의 무조건 복원은 초기 packet 0을 등록하지 못하게 했고 정상 N+1 제출의 설명도 ACX current counter 증가를 반영하지 못했다. 현장 05에서 144 frames 제출, P1/P2 0, fault packet 1은 확인됐으나 최초 실패 predicate와 실제 callback 순서는 여전히 미확정이다.

Microsoft ACX [SetRenderPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet) 및 [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming) (2026-12-10 확인): zero-based packet, 시작 전 pre-roll, 정상 RUN current+1, 실제 진행에 따른 완료 통지, late/overrun. 기존 R20 SdLabTest.cpp 및 STEP04 시험기 모두 pre-roll ReleaseBuffer→Start→event→ReleaseBuffer 순서; R20 72 frames, 4,320,000/4,320,000 일치 기록. 원자료는 ACX callback 번호/flags/호출순서를 직접 증명하지 않는다.

- StreamEngine.cpp +10/-6: E02의 실제 currentPacket snapshot을 PcmSubmit에 제공. ProcessPacket에서 원래 ring index, 실제 packet buffer, 첫 offset을 직접 계산하고 해당 payload를 PcmPublish에 전달. 기존 timer, packet completion, allocation, current counter 불변.
- PcmDelivery.cpp +17/-13, PcmDelivery.h +2/-2: admission 및 slot 등록을 기존 gLock 경계에서 수행. current 대비 ahead, 실제 미취득 generation 대비 delta를 함께 확인한다. RUN 이전 current==next==packet의 pre-roll을 명시적으로 허용하고 RUN 중 current+1을 허용한다. 두 값 모두 unsigned modulo 연산. 이미 취득된 generation, 범위 초과, 중복 slot, flags, EOS, 길이, 보호, MDL/credit/요청 수명 검사 및 오류 latch 유지. 잘못된 제출은 SourceFault를 통해 보고한다. 유효하지 않은 첫 패킷을 강제 valid로 만들거나 생략하지 않는다. PcmPublish는 실제 취득 경계의 payload만 기존 Direct I/O 경로로 복사한다.
- 공개 ABI, 제품명 DSDPCM Sound Device, 장치명 DSDPCM (Sound-Device), 드라이버명 Sound-Device, 제조사 DSDPCM, 내부 식별자, 리소스, 시험기/수신기 불변. 다른 제품 파일 41/44 동일.

## 상태 전이 정적 검토 (실제 callback 관측 아님)
| 조건 | 기대되는 코드 경로 |
|---|---|
| pre-roll: current=next=0, packet=0, RUN 이전, slot empty | valid slot 0 등록 |
| RUN: current=0, next=0, packet=1, slot 1 empty | valid slot 1 등록 |
| ProcessPacket(0), slot 0 valid | P1 record 0, 기존 payload 공급, next=1 |
| 실제 완료 후 current=1, next=1, packet=2 | slot 0 재사용 (이전 generation 소비 이후) |
| RUN current packet 중복/late, consumed generation, 초과 | 오류/FAULT, PCM 성공 반환 없음 |
| current=0xffffffff, next=0xffffffff, packet=0 | modulo +1, 비어 있는 해당 slot만 허용 |
| ProcessPacket에서 등록되지 않은 slot | FAULT, 데이터 추정 또는 생략 금지 |

위 표는 조건식 및 source diff의 정적 검토이며 실제 ACX 순서·컴파일·경쟁 안전성·P1/P2 일치 검증이 아니다. 현장 최초 원인은 특정할 수 없다. 동일 시험 실패가 남는 경우 기존 합성 시험 경로에서 최초 PcmSubmit/PcmPublish 오류 지점의 raw packet/current/next/running/slot/flags를 확인할 최소 진단이 필요하다. 신규 계측기 또는 추가 시험은 이번 변경에 포함하지 않았다.

## 증분 재개 준비
스크립트는 현재 고정 제품 SHA 및 이전 성공 드라이버 빌드 021614ae에 고정, 기존 cache anchor 519c78c0 유지. 이전 cache marker와 driver manifest/실물 SHA-256 검증 실패 시 중단; 새로운 cache 전체 빌드로 우회하지 않는다. 기존 성공 사용자 도구 0deeed89 대비 44개 product path/blob/mode 중 40개 동일, 4개 드라이버 전용 파일만 정확한 이전/신규 blob으로 확인(AudioCodec.vcxproj, PcmDelivery.cpp/.h, StreamEngine.cpp). 사용자 입력 일치 및 기존 manifest/EXE 해시를 모두 확인 후 재사용. 기존 Release x64 synthetic /t:Build, 원본 비교 gate, 명칭 및 RC/서명/설치/복구 절차 보존. 실제 로컬 캐시·Windows WDK/MSVC/PowerShell은 접근 불가하므로 실행 확인하지 못했다. 실제 빌드·실행 및 재사용 여부는 미검증.

## 요청
독립 검증자가 제품/스크립트 diff와 정적 상태 전이, 기존 캐시 재사용 계약을 확인한 후에만 기존 72 frames 단일 시험 재개를 승인할 것. P1/P2 실제 비영 전체 일치, 변형·누락·중복·역순 0, 합성 기준신호 및 정상 종료를 확인한다. D-STEP04-04~08 기존 PASS 보존; D-STEP04-09/01 OPEN/HOLD, STEP04 HOLD, STEP05 미승인. 구현자는 현장 실행/설치·빌드·신규 실험을 하지 않았다.
