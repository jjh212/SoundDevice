# STEP 08 재생 전 WPR 관찰 결과

[English](ADAPTIVE_SUPPLY_STAGE4_POWER_FIELD_RESULT.md) | 한국어

승인된 단일 실행 `Adaptive-D0-Diagnostic_20261216-192524_037b94af`은 기존 ETW 세션 확인 단계에서 `Existing ETW session state is unverified`, 종료 코드 1, `PREFLIGHT_UNVERIFIED / NOT_STARTED`로 끝났다. WPR 추적을 시작하지 않았고 후보 설치 요청·활성 복구 저널·D3 조회·후보 재생은 없었다. 원복이 필요한 변경도 발생하지 않았다. 후보 전원 전이 원인은 `INCONCLUSIVE`다. [단일 실행 승인](https://github.com/jjh212/SoundDevice/blob/e44bcd3b7fa2b49e6900c904e949e836f0ed6222/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_RECHECK_KO.md) · [비공개 Full 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/75393294d2b8316b6769a604340b34ff3989e676/step08/adaptive-stage4/results/Adaptive-D0-Diagnostic_20261216-192524_037b94af/c74723d296215331)

Full에서 WPR은 기록 중인 세션이 없다고 출력했고 ETW 목록 명령은 성공을 출력했다. 이 실행의 도구별 반환 코드는 저장되지 않았다. 이후 동일 Windows PowerShell 5.1에서 상태 조회만 재현했다. WPR과 logman 세 번씩 총 여섯 번에서 고정 `Invoke-D0Tool`이 종료 코드 `null`을 반환했고, 같은 네이티브 명령을 직접 실행하거나 `Process.Handle`을 먼저 확보한 자식 프로세스에서는 모두 0이었다. 이는 실패 지점과 일치하는 종료 코드 취득 결함을 재현한다. 현장 명령을 다시 실행하지 않았다. [도구 호출 고정 소스](https://github.com/jjh212/SoundDevice/blob/e70b293af2d6c1bb205dc82795d9e9c2e521ffa5/docs/development/STEP08/Stage4PowerObservation.ps1#L2)

비공개 원격을 새로 받아 게시 파일 4개와 추출 원본 25개를 크기·SHA-256으로 대조했다. ETL과 D3 자료는 관찰 시작 전 차단으로 생성되지 않았다. [재해시 및 읽기 전용 재현 근거](ADAPTIVE_SUPPLY_STAGE4_POWER_FIELD_EVIDENCE.json)
