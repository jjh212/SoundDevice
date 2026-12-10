# R1 실행 스크립트 파서 결함 정정
[English](R1_RUNNER_PARSE_FIX.md)

최초 실행 66c39f78bbee8117be0447689078f168e10ead5f은 PowerShell 파서 오류로 실행 전 중단됨. 스크립트 생성 시 JavaScript 문자열 치환에서 정규식 종결자와 따옴표 조합이 suffix 치환으로 해석되어 INF 검사 줄이 잘리고 기존 서명 블록이 중복 삽입되었음. 사용자 제공 콘솔 기록: line 299 unexpected token, closing parentheses/braces, unterminated string. 빌드·설치·PCM 시험 미실행. 원본 실패 리비전 보존. INF 검사 전체 복원, 중복 서명 블록 제거, 기존 후보 41f846ec8770d63bb033d272453bf32135c2b81b 및 기존 시험기 불변. 실제 PowerShell 파서/Windows 환경 검증은 아직 미수행; 실행 명령에서 ParseFile 검사 통과 후에만 실행한다.
