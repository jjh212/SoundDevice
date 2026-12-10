# R3.1 — 종료 경계 RECEIVE 취소 일관성 수정
[English](R3_TERMINAL_FIX.md)

동결 R3 7c3dbf2a37c40a2dcf0bdb79921767a6ad54f379. 64 T1 기존 ETL 재해석: provider d5014712-83f2-4c61-92a4-2611557a1002, event2 7501개 단일 chunk, event3 269개. P1 레코드 헤더 및 payload와 P2 7501/7501 완전 일치(480064 frames). Branch13 관측 0, 53=1(134 HNS + floor(T)=13333 HNS), 54=235, 55=9(13467 HNS 전량 회수). ETL은 provider GUID/80-byte EVENT_HEADER/descriptor/record length 기반 오프라인 해석, 68 T4의 기존 Windows 디코드 수와 대조 일치. 원래 terminal 상태와 실제 실패 Win32 코드는 기존 시험기 미기록으로 불명.

소스 결함: 기존 PostReceive의 동일 epoch 유효 RECEIVE가 source STOP/DRAINING latch 이전 예약 단계에서 겹치면 이후 검사 STATUS_CANCELLED, latch 이후 첫 검사면 STATUS_INVALID_DEVICE_STATE. 소비자 pump는 ERROR_OPERATION_ABORTED 또는 ERROR_INVALID_STATE+종료 확인만 정상 취소 처리. STATUS_INVALID_DEVICE_STATE(0xC0000184)는 Win32 ERROR_BAD_COMMAND(22)로 매핑되는 기존 WDK 19H1 자료(https://www.osr.com/wp-content/uploads/NTtoDos.pdf); 실제 해당 호스트 오류 코드는 미관측. 64의 aborted=5 vs 정상 6과 합치하는 원인 후보이며 확정 원인 아님. STEP03 계약상 신규 RECEIVE 거부, 취소 0 bytes 유지. 수정: 유효 소유권·정확한 버퍼 길이·DRAINING 이상인 첫 검사에 STATUS_CANCELLED 반환. 신규 요청 성공/등록/복사 없음. 잘못된 권한·길이, 기존 FAULT 상태, terminal 및 exactness gate 불변. 정상 RUN 경로·R3 clock/spacing·ABI·PCM 보존. 새 진단 시험기 36ff15506bacfbf155b1283d07ad015a3e141513는 STOP/drain 원문 오류와 P1/P2 증거를 별개 보존, 판정 완화 없음.

Windows 컴파일/현장 검증 전. 기존 R3 소스/패키지 보존. R3.1 별도 후보. 재개 64부터 10/10/10/60, 이후 60/56/52/49/48, PCM gate 유지. 72/68은 R3 결과로만 보존; R3.1 회귀 승인으로 전용하지 않음.
