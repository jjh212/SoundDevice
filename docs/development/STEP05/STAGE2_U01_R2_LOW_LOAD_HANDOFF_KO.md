# STEP05·06·07 — U01-R2 2차 저부하 실측 준비 및 독립 실행 승인 요청
[English](STAGE2_U01_R2_LOW_LOAD_HANDOFF.md)

## 목적함수
**1차 장기 시험과 동일한 시험을 저부하 환경에서 1회 실시하고 기존 결과와 비교한다.** 저부하용 프로그램은 설계자가 실행하며 PCM 캡처와 무관하다. 구현자는 제어·분석·취득하지 않는다.

## 확정 신원
- [수정 지시](https://github.com/jjh212/SoundDevice/blob/cb6b951e7b30a196fb1746e028ee5abb9b3ebbc6/docs/development/STEP05/STAGE2_U01_R2_LOAD_DIRECTIVE_KO.md)
- [1차 원본 실행기](https://github.com/jjh212/SoundDevice/blob/5c88d9926d3e34f20dfd7761648fd9168cee5504/docs/development/STEP05/Run_Integrated_U01_R2_Long.ps1), blob 601a423c2aa9c4e97604a31200c0b7a944729a1d, SHA256 34803623A4C8BE24800FB674B0EAEFC8FA139B2272CBE3019DD1F01446F5DF16. 원본 보존.
- [2차 실행기](Run_Integrated_U01_R2_Long_S2.ps1): 본 제출 커밋으로 고정. 제품 driver 1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, 기존 동일 SYS/INF/CAT/EXE 해시 및 provenance 검사 유지.
- [1차 장기 결과](https://github.com/jjh212/SoundDevice/blob/67f3d5046c7d6d5426ad2bfca07e6963aa62b61a/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_RESULT_KO.md), [독립 증거 검증](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW_KO.md).

## 자체검수
기존 원문에 14개 지정 문자열 치환만 적용했고 역치환 결과 원문과 완전 일치했다. 변경은 Stage2 식별·외부 독립 승인 식별자와 검토 실행기 SHA256 입력·기존 1회 marker 분리·결과 경로/메타데이터에 한정된다. 1차에서 미실행이던 구형 Stage>1 회귀 평가 분기는 3차 전용으로 비활성 유지(3차 진입 자체 차단). 새 합격/중단 기준이 아니다. 원래 환경 기록 함수의 수집 방법/대상 그대로 유지. 고정 수정 지시 SHA 기반 1회 marker는 승인 식별자가 달라도 반복 실행을 허용하지 않는다. 기존 Stage1 증거 판정 및 원본의 Stage=1 검사는 변경하지 않았다. 독립 승인 SHA 및 승인 실행기 해시 입력은 외부 승인 기록용이며 자체적으로 승인 진위를 입증하는 것은 아니다; 검증자의 고정 SHA 승인 및 실행 명령을 따른다.

A52/72/480/4800 각180초, B39 및 C01 2개, 정상45개/제어3개, 보완 최대180초, 시험 순서·측정기·목표·판정·안전 종료·복구·기존 원자료 수집 그대로. 부하 생성·감시·입증, 추가 측정/시험 없음. 기존 ValidBits 보고 결함은 독립 검증 기록대로 Context 기준 해석, 이번 수정에서 보존. 기존 A52/B05 연속성 초과 및 기타 성능 미달, 전체 HOLD 보존. 2차에서 동일 지표를 비교하되 3차 잠금 유지. 제품/시험기 수정·빌드·서명·현장 실행 없음.

**제한:** 현재 실행 환경에 Windows PowerShell parser가 없어 문법 검사 및 현장 실행 미수행. 기존 실행기 자체 parser preflight 보존. 독립 검증자가 본 커밋과 변경 내역을 검토하고 승인 SHA 및 실행기 SHA256을 확정한 뒤 기존 격리·복구 조건으로 1회만 실행. 승인 전 실행 금지. 추가 설계자 승인 요청 없음.
