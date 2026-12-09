# R10 — 실제 완료 시각 기준 최소 간격 (2026-12-10 KST)
[English](R10_COMPLETION_CLOCK.md) | 한국어 | [R09 결과](R09_RESULT_KO.md)

## 목적 및 Astra 검토 반영
R09 타이머 PCM 480000/480000 정확, 실효 43767 Hz, 누적 +967.064ms로 종합 실패. Astra 검토에서 제시된 단일 수정: 기존 0.8T 상대 재예약 하한을 직전 실제 완료 시각 + 0.8T로 이동. 명목 기한은 R09와 같은 누적 바이트 기반 절대 기한(HNS), 실제 완료 QPC를 동일 HNS 기준으로 변환, target=max(deadline,lastCompletion+ceil(0.8T)), wait=max(1,target-armTime). 첫 Run 및 Pause/Resume 후 첫 예약은 하한 미적용. WDF 단발 고해상도 타이머, 기존 ACX 완료 통지, PCM 및 패킷 번호 정책 유지. 타이머 기상 지연이 누적 오차의 유일한 원인이라고 가정하지 않는다.

## 비교 및 증거
E02 49 frames/48kHz/PCM16 stereo/exclusive event-driven, 같은 R09 seed/송신기/10초 1회. 추가 ETW ID3 메타데이터 56 bytes/완료: 실제 packet ID, 명목 기한 HNS, 목표 HNS, 예약 직전 QPC, 요청 HNS, 콜백 진입 QPC, ACX에 전달한 완료 QPC. 기존 계측 유지. 고정 크기 스택 레코드 ETW 기록이며 추가 계측 부하가 교란 요인이 될 수 있다. 예약 직전 QPC는 WDF 내부 예약 시각의 근사이며 wake excess에는 호출 오버헤드 포함. 실제 완료 시계와 ProcessPacket 취득 시계 별도 보고. 제출/타이머/완료 신원 및 누락, 정확 PCM, 지터, 위상·실효 처리율 비교. 수치 드리프트/지터 최종 허용한계 미확정; PCM_CONTINUITY_PASS_CLOCK_REVIEW는 제품 합격 아님. pre-roll 오프셋 별도, 물리 팝/공유 믹서/P1→P2 미검증. 48/24 frames 및 다른 변경 보류.

## 실행
[scripts/Run_E02_R10_CompletionClock.ps1](scripts/Run_E02_R10_CompletionClock.ps1). R09 원본 기반, E02만 증분 빌드·시험서명·임시 설치, 이전 1ms 패키지 복원 시도, 원본 파일 복원 및 로그 보존. 시스템 설정 변경 없음. 시스템 장애 시 자동 복구 보장 없음. Windows 컴파일/실측 전. 공식 [WDF 타이머](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/nf-wdftimer-wdftimerstart), [ACX 완료 통지](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete), [고정 원본](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp).