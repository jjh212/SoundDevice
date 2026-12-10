# DSDPCM Sound Device — STEP04 신규 구현자 인수 및 계속 구현지시서
[English](NEW_IMPLEMENTER.md) | 한국어

2026-12-10 KST. 설계자 지시에 따라 전임 구현자 업무를 종료하고 신규 구현자에게 인계한다. 본 지시서가 종전 PCM_REGRESSION_FIX_KO.md의 실행 지시를 대체한다. 종전 독립 판정 및 실패 기록은 보존한다.

## 1. 목적함수
**이미 검증된 기존 PCM 직접 취득부를 보존하고, 취득된 PCM을 독립 소비 프로그램에 무손실·최저지연으로 전달한다.**
STEP04는 취득부 재개발이 아니다.

## 2. 확정 신원
- 저장소 jjh212/SoundDevice / 브랜치 codex/e02-product-development.
- 인수 직전 HEAD c5ea25bfa35a7e12e9ccca249088acf85b0f57d0; 본 지시 등록 커밋을 인수한다.
- 기존 정상 STEP02 제품 5cc243f9772d5d39210c4c414c0f359550d76cf8, 독립 승인 89d392678be0a3e698c964323f8d759d4cde3c8a.
- 동결 E02 성공 소스 e9f17440b470903353c3358d7d1b35f9d2e2d28f.
- STEP03 승인 be596949562260d6947472737d87f31089c17123.
- 현재 시험 제품 021614ae722d5e23dad35bc5f86e7248296d4587; D-STEP04-09 OPEN.

## 3. 반드시 숙지할 문서
[헌법](../../../AGENTS_KO.md) · [전체 구현지시서](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [일정표](../../E02_DEVELOPMENT_SCHEDULE_KO.md) · [STEP04](DIRECTIVE_KO.md) · [STEP03 공개 계약](../STEP03/CONTRACT_KO.md) · [인수인계](HANDOVER_KO.md) · [최초 실패 및 소스 대조](PCM_REGRESSION_FIX_KO.md).

## 4. 확정 제품 정보 (FIXED)
브랜드 DSDPCM / 라인업 Sound / 제품 Device / 풀네임 DSDPCM Sound Device / Windows 장치명 DSDPCM (Sound-Device) / 드라이버 표시명 Sound-Device / 제조사 DSDPCM. 기존 내부 서비스 AudioCodec, ROOT\\AudioCodec, AudioCodec.sys/inf/cat, GUID, 공개 ABI, 서명 게시자 유지. 정상 명칭 및 SYS 리소스 5개 항목 보존.

## 5. 인수 및 구현
- STEP02 정상 소스를 취득부의 기준으로 삼는다. 기존 CRenderStreamEngine::SetRenderPacket, ProcessPacket의 ACX 패킷 번호, 실제 버퍼·offset·취득 시점 및 완료 통지를 현재 소스와 비교한다. 기존 R20 48 kHz PCM16 stereo 72 frames 정상 취득 근거를 우선 활용한다.
- 최초 STEP04 구현에서 StreamEngine.cpp 124줄 추가/138줄 삭제, PcmDelivery.cpp 687줄 신규 작성 및 기존 취득 함수의 PcmSubmit/PcmPublish 교체 확인. 현장 05에서 144 frames 제출, 유효 P1/P2 0/0, StateFault/ReasonSubmissionInvalid, fault packet 1. 정확한 실패 조건은 미확정이다. 기존 성공 취득부에 신규 전달부가 왜 영향을 주는지 먼저 규명한다.
- 기존 정상 취득 로직을 최대한 원형 보존/복원하고, 실제 취득된 PCM을 승인된 소비 계약에 따라 기존 전달부에 연결한다. 유효성·길이·EOS·보호·요청 수명·권한·오류 처리는 필요한 최소 범위에서 유지 또는 수정한다. 단순 gate 제거, 오류 은폐, 무음 삽입, 데이터 삭제, 임의 번호 보정 금지. 기존 정상 구현을 무조건 통째로 롤백하지 않는다. 명칭/빌드/전달/제어의 정상 부분은 보존한다.
- 기존 PcmReceiver.exe, PcmStep04Test.exe 및 빌드 캐시를 활용한다. 사용자 빌드 입력 불변과 해시/manifest 신원 확인 시 성공 EXE 재사용. 변경분 증분 빌드만 준비한다. 기존 서명/설치/복구 절차 및 실제 증거 보존. 현장 재실행은 검증자 승인 전 금지.
- 신규 취득기·계측기·검증 시스템 개발, 공개 ABI 변경, DSP, 공유모드 강제, E01/E03~07 재시험, 64 frames 재탐색, 전체 재빌드, 후속 STEP 선행 금지.

## 6. 완료 및 독립 검증
고정 SHA, 기존 취득 코드와 비교한 실제 diff, 회귀 원인 근거와 미확정 사항, 자체검수 및 기존 단일 시험 재개 준비를 제출한다. 실제 STEP04 완료는 동일 72 frames 합성 시험에서 P1/P2 비어 있지 않은 전체 시퀀스 100% 일치, 변형·누락·중복·역순 0, 정상 스트림 제어 및 기존 합성 신호 gate 통과로 판단한다. STEP04 HOLD, STEP05 불승인. 최종 빌드는 STEP09. 검증자는 제품 소스를 수정하지 않는다.
