# STEP05·06·07 — D01 강제 재부팅 발생 및 시험 중단
[English](U01_D01_UNEXPECTED_RESTART_HOLD.md)

2026-12-12 KST. 설계자가 D01 2차 실행 안내 이후 Windows 강제 재부팅을 보고했다. 제품 8e067ed7f3dce4b82b91557686fde1c46fcb7b15, 실행기 34896d08d76d0fb0fc17d1212aab980060598c60. 실제 중단 단계, bugcheck 여부/코드, dump, PCM, 설치·복구 상태는 미확인. 신규 커널 경로의 결함 가능성은 가설이며 인과 확정 금지. D01 실험 중단 및 동일 시험 재실행 금지. 기존 정상 복구 패키지로 파일/바인딩 복구 우선. [긴급 복구](Restore_D01_AfterUnexpectedRestart.ps1)는 기존 staged rollback exact SYS/INF/CAT 및 서명을 검증하고 AudioCodec 단일 인스턴스에서 필요한 경우에만 기존 devcon update 1회 수행한다. 이미 rollback 정상 파일/바인딩이면 설치 생략. 재부팅/강제 제거/새 인증서/PCM 시험/부하 제어 없음. 최근 시스템 이벤트와 minidump 목록만 콘솔에 표시, 원본 시험 폴더·marker·dump 보존. 기능 복구 및 원인 미검증이며 파일/바인딩 확인을 실제 PCM 복구 PASS로 해석하지 않는다. Windows 실행 미수행. 2차 FAIL/HOLD, 3차/STEP08 금지.
