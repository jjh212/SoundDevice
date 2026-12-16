# 일반 A06-03 고정 원복 시도 독립 확인

2026-12-16 KST. 실행 ID `A06-03_20261216-195417_650f8656`. 기존 고정 명령의 `-OrdinaryA0603 -FieldCase Recover`를 한 번 실행했다. 원격 상태는 `Case=Recover`, `Disposition=NOT_STARTED`, `ActiveRecoveryJournal=true`다. 오류는 `Recovery hold: candidate ownership is unavailable after activation`이다. 원래 패키지로의 교체와 합성 PCM 복구 판정은 수행되지 않았다. 현장 호스트에서 같은 실행의 활성 저널을 읽기 전용으로 재확인했다. [비공개 원복 시도 Full](https://github.com/jjh212/SoundDevice-Evidence/tree/6d01e11876988101c04969b7c5d727f5c2f4d751/step08/a06-03/results/A06-03_20261216-195417_650f8656/c63b4513c95e39f9)

원격 Full 1분할과 SHA-256 목록·원본 목록·실행 상태 3개를 읽어 바이트 길이와 SHA-256을 게시 영수증과 대조했다. 네 항목 모두 일치했다. Full은 12,083바이트, SHA-256 `606E6F19BE039E22B9E2FCA1BFB71FC241D2A5C886057BE3CD51032E73260C68`이다. 기존 시험의 Full과 이 원복 시도의 Full은 같은 RunId에서 서로 다른 고정 경로에 보존됐다.

활성 저널과 시험 호스트 상태를 유지한다. 기존 명령 반복과 새 A06-03을 중단한다. 구현자는 사용 중인 장치나 세션이 없음을 확인할 수 있는 원복 전용 경로와 무설치 근거를 Git에 제출한다. 복구 절차에서 기존 안전 관문을 우회하거나 저널을 수동 삭제하지 않는다. [이전 현장 판정](https://github.com/jjh212/SoundDevice/blob/8574a5c1b68da240fa6522a1cfd4930446881c5e/docs/development/STEP08/STEP08_A06_03_ENDPOINT_PERIOD_FIELD_RECOVERY_HOLD_KO.md)

## English summary

The pinned recovery-only attempt also held before restoration. The active journal remains present. The four remote evidence files independently matched the receipt. Pause further runs and submit the smallest separately verifiable recovery-only path without bypassing ownership or journal safeguards.
