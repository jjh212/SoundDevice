# E03 — 준비 실행 관측 및 증거 패키징 결함
[English](PREPARATION_RESULT.md) | 한국어

2026-12-10 KST. 실행 E03_Preparation_20261210-145026, 고정 실행 승인 020a135f7fd7fac1d0fea9921e1fbb388dc0bc24. 설계자 제공 콘솔 전사에 근거하며 원본 ZIP/파일 미수령.

## 결과
관리자 True, OS build 26300 x64, HypervisorPresent False, Balanced 381b4222-f694-41f0-9685-ff5bb260df2e, testsigning Yes, E03 기존 장치/서비스 0/0, 원본 고정 SHA 탐색 1개, VS/WDK28000 존재, 기존 인증서 1개 및 TrustedPublisher True, Cargo 없음. 격리 환경 및 복구 수단 확인은 아직 별도 필요. 원본 계약 계측 소스 준비 성공; driver/adapter/miniport/stream 컴파일과 링크 성공, SYS/CAT 서명, Inf2Cat 오류/경고 0, /pa SYS/CAT 및 카탈로그 SYS/INF 소속 검증 각각 성공 1/경고 0/오류 0. 시험 인증서 만료 2026-12-12 03:20:06 (콘솔 현지 표기), 타임스탬프 없음. 정식 커널 서명·실제 로드·Windows 최소 주기·PCM 실측 증거 아님.

Get-FileHash 전체 파일 바이트 SHA256 전사:
- cableloom.sys: 1BBC9A054D01DCE5C04172591AAFF9857F8291DFD8CCD18E97BC9E3FEEC2FD31
- cableloom.cat: 671E894868BEBED0F7303EE3FDE604FB6CD0E29963776BB1B146B02FF364546F

SignTool의 서명 검증 digest와 Get-FileHash 전체 파일 해시를 혼동하지 않는다. INF 및 기타 파일 전체 해시 미수령. 원본 바이너리 미확보, 독립 재해시 미수행.

## D-E03-EVIDENCE-01
원래 finally의 Get-ChildItem → Get-FileHash → Export-Csv 파이프라인에서 새로 생성 중인 FileHashes.csv 자신이 열거되어 파일 공유 오류 발생. 빌드/서명 PASS 관측, 증거 패키징 FAIL, 최종 PREP_EXIT 및 ZIP 미출력. 원래 스크립트 고정 커밋 보존. 수정은 해시 대상의 스냅샷과 manifest 자체 제외만 적용. 별도 [복구기](scripts/Recover_E03_Evidence.ps1)는 기존 PreparationStatus.json과 SYS/CAT 전체 파일 해시 일치 확인, 실패 당시 부분 CSV 이름 변경 보존, 모든 기존 파일 해시 산출 후 새 ZIP 생성. 재빌드/재서명/설치/PCM/시스템 변경 없음. 복구기 현장 미실행. 동결 공통 시험기 변경 없음.

증거 복구 결과 및 ZIP 수령 후 공개 적합성 확인 및 Git 등록, 독립 검증 요청. 설치 및 실측은 HOLD. 기존 E01/E02와 E04~07 변경 없음.

## 증거 복구 실행 결과 (2026-12-10 14:52:10 KST, 파일명 기준)
설계자 제공 콘솔에서 복구기 342fa0a19a867d2179770b1186e54cdd8170ca90 실행 성공 관측. SYS/CAT 기존 전체 파일 SHA256 일치, manifest 65개, RECOVERY_EXIT=0, NO_REBUILD NO_RESIGN NO_DEVICE_INSTALL NO_PCM_PLAYBACK. 원래 빌드/서명 결과를 보존하고 증거 패키징 실패 이후 복구 PASS로 기록한다. [복구 콘솔 전사](EVIDENCE_RECOVERY_CONSOLE.txt), [증거 보존대장](EVIDENCE_INDEX_KO.md). 실제 ZIP 및 65개 개별 해시 원본은 아직 미수령이며 독립 재해시·원자료 등록 미완료. 설치/실측 HOLD 유지. 동결 공통 시험기 및 기존 E01/E02 보존.
