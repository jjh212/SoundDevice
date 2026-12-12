# STEP05·06·07 — D01 BugCheck 0x20 확인 및 기존 드라이버 복구 결과
[English](U01_D01_BUGCHECK20_RECOVERY_RESULT.md)

2026-12-12 KST. [중단 기록](U01_D01_UNEXPECTED_RESTART_HOLD_KO.md) @ 81bd9f4320b020d5e96b4e6ad7f329567dc1569b. 설계자가 긴급 복구 실행 콘솔을 제출했다. D01 제품 8e067ed7f3dce4b82b91557686fde1c46fcb7b15, 2차 runner 34896d08d76d0fb0fc17d1212aab980060598c60. 원본 현장 폴더 STEP07_D01_Stability_S2_20261212-194043_a8c8d43e. 시험 원자료와 dump는 미수령; 이 보고는 실제 콘솔 근거에 한정한다.

## 장애
- 19:44:28 비정상 종료(EventLog 6008); Kernel-Power 41 19:44:58; WER 1001 19:45:06.
- BugCheck 0x00000020 (0,1,0,1). Minidump 121226-11078-01.dmp, 1,884,146 bytes, 19:45:02(현장 파일 목록). dump 해시/stack/!analyze 미확인.
- [Microsoft 0x20](https://learn.microsoft.com/en-us/windows-hardware/drivers/debugger/bug-check-0x20--kernel-apc-pending-during-exit): KERNEL_APC_PENDING_DURING_EXIT. Arg2=+1은 APC 재활성화 쪽 초과에 해당하며 Arg3=0은 PASSIVE_LEVEL이다. Arg1=0, Arg4 예약값. 구체적인 초과 경로와 종료 스레드 미확정.
- D01의 DeadlineThreadStart에서 KeLeaveCriticalRegion() 호출 및 PsTerminateSystemThread() 종료 경로가 신규 변경점이다. [PsCreateSystemThread](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-pscreatesystemthread)는 초기 critical region에서 실행된다고 문서화하므로 해당 호출 자체만으로 결함 확정 불가. APC 균형과 종료 경로를 우선 검토하되 임의 삭제/추가 금지. D01 설치 중 장애 발생은 확인됐으나 덤프 없이 D01 스레드의 인과 또는 정확한 실패 단계 확정 금지.

## 복구
|항목|복구 전|복구 후|
|---|---|---|
|Instance|ROOT/MEDIA/0002|동일|
|PnP|OK|OK|
|Service|Running|Running|
|Published INF|oem107.inf|oem104.inf|
|SYS SHA256|728EED2A1E6D9D859DF261CC1EE4AA6B739DEE979E1DE57BA10559D2E196FDCE|423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB|
|INF SHA256|5260B006A1D9C8421A48844AD0BAC2559AA70BC86E28BCF18576929F08295AA7|F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED|

기존 staged rollback devcon update 성공, RESTORE_EXIT=0, RECOVERY=ROLLBACK_FILE_AND_BINDING_OK. 복구 후 PCM/라우팅/실제 loaded-memory 별도 확인 없음. 복구 파일 및 바인딩 성공과 기능 검증을 구별한다. 새 인증서/재부팅/반복 시험 없음.

## 결정
D01 안전성 실패, 연구 후보 동결 및 재실행 금지. 제품 기준 브랜치 불변. 기존 성능 합격 기준 완화 없음. 실제 장애 전 측정 결과 및 dump 미수령이므로 성능 판정 또는 근본 원인 단정 금지. 원본 현장 폴더/덤프 보존. 이후 필요시 기존 dump와 중단 자료의 오프라인 검토만 우선하며 별도 현장 계측/반복 빌드/설치 금지. 이번에는 추가 설계자 작업 요청 없음. 독립 검증 요청: D01 안전성 실패, 복구 파일/바인딩 확인 및 후속 기술 판단. 2차 FAIL, 3차/STEP08 금지.
