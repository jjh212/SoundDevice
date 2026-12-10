# STEP 03 — 독립 검증 및 STEP 04 진행 승인
[English](REVIEW.md) | 한국어

2026-12-10 KST. 검증 대상 계약/결과 `96b1ccb16471b8bf931f23958a1993d7c7871fd3`, 이전 승인 `89d392678be0a3e698c964323f8d759d4cde3c8a`, 기존 제품 소스 `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [계약](CONTRACT_KO.md) · [선정 근거](RESULT_KO.md) · [지시서](DIRECTIVE_KO.md).

**STEP03 설계 PASS — STEP04 착수 승인.** 계약 v1의 제한 및 아래 구현 확인 조건을 유지한다. 실제 전달/성능/빌드/설치는 미검증이다.

## 직접 검증
- 한·영 계약 전체 및 선정 결과 열람. 실제 Microsoft [IOCTL 버퍼 규약](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/buffer-descriptions-for-i-o-control-codes), [ACX 제출/EOS](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [Control Device](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-control-device-objects), [OSR Inverted Call](https://www.osr.com/nt-insider/2013-issue1/inverted-call-model-kmdf/) 직접 확인. OUT_DIRECT MDL 및 pending IOCTL completion 방식 적합; ACX EOS 0x200 및 실제 유효 바이트 규약 일치. 최저지연 실측 증거는 아님.
- IOCTL CTL_CODE 독립 계산 5/5 일치: 0x80006000, 0x80006004, 0x8000E008, 0x8000600E, 0x8000E010. 입력 16B, GET_CAPS 48B, RECEIVE 고정 헤더 96B, GET_STATUS 104B; offset/type 폭 대조, 빈틈/중첩 없음(PCM 가변 payload 별도). ABI 정적 검증과 실제 교환은 STEP04.
- 원본 PCM 바이트·실제 포맷·프레임 번호·시퀀스 및 EOS, bounded credit, 실패 명시, MDL/요청 소유권·취소, P1/P2 QPC, 공개 소비자 독립성 정의 적합. 두 제품 동시 소비가 아닌 각각의 사용을 지원하는 v1. 단일 소스/epoch 및 사전 ARM은 실제 앱 지원을 제한할 수 있으므로 STEP08 호환성 판단을 면제하지 않는다.
- 비절단 Git 트리 직접 양방향 비교: product/e02/ 38/38 path/blob/mode 동일, 변경 파일 8개 모두 docs/development 문서. 기존 E02 보존 PASS.
- D-STEP02-01/02/03의 계약 반영 PASS, 실제 해소는 OPEN. 기존 STEP01 보존 OPEN 유지.

## STEP04 구현 확인 조건 (기존 계약의 구체 적용)
1. 실제 P1 제출 유효성·패킷 슬롯/세대·EOS·32비트 wrap 보존, 동시 종료에서 정상 prefix만 공급. 완료 관측 순서와 논리적 PCM 소비 순서를 구분한다. 수신 헤더·길이·포맷·시퀀스·상태를 검증하고 모든 실패를 명시한다.
2. 사전 MDL 매핑, 유한 요청/메모리 한도, 소유권 및 정확히 한 번 완료를 실제 코드로 확인. PCM을 쓰기 전 권한 판정 및 보호 상태 동기화 필수; 사용자 버퍼는 완료 전에도 사용자 접근 가능하므로 실패 완료/폐기만으로 보호가 보장된다고 간주하지 않는다.
3. Control Device는 자체 PnP/전원 관리 대상이 아니므로 실제 ACX 장치의 제거·전원·수명과 명시 결합하여 요청 정리 및 stale 참조 방지. STOP 대기가 RT 또는 완료에 필요한 잠금/직렬 큐를 막지 않도록 한다. IRQL 및 nonpaged 제약 준수. 실제 로컬 경로는 Win32 장치 경로 표기와 C 문자열 escape를 구분한다. 최소권한의 승인된 일반 소비자 접근을 후속 설치에서 확인한다.
4. 기존 정상 경로와 동결 원본 보존; 불필요 PCM 파일 저장 제거/격리, 가상 마이크 노출 제거, 보호 제한 유지. 실제 독립 수신기와 전체 P1/P2 비교를 수행하고 기존 시험기를 활용한다. 별도 광범위 연구 금지.
5. GET_CAPS 상한과 credit 선정은 실제 할당·자원 근거로 STEP04 확정, 성능 최적화/지연은 STEP05, 추가 포맷 STEP06, 안정성/전환/복구 STEP07, 앱 호환성 STEP08. 필요 실제 변경 시 검증자에게 보고하며 목적함수 축소 금지.

## 승인
설계자 위임에 따라 STEP04 착수를 승인한다. 위 확인 조건은 기존 계약 및 결함 조치의 구현 검증 조건이며 새로운 기술·ABI 변경이나 별도 연구를 요구하지 않는다. [STEP04 지시서](../STEP04/DIRECTIVE_KO.md). 신규 제품 소스 수정·실험·빌드·설치 없음.
