# STEP05·06·07 — U01-R2 3차 고부하 실측 준비 및 독립 실행 승인 요청
[English](STAGE3_U01_R2_HIGH_LOAD_HANDOFF.md)

## 목적함수
**1·2차와 동일한 실험을 설계자가 제공하는 고부하 환경에서 1회 실시하고 비교한다.** foobar2000 DSD512 실제 재생은 오로지 외부 부하용이며 취득 대상이 아니다. 시험기의 합성 기준신호만 기존대로 취득한다. 외부 프로그램 제어·분석·연결·취득 및 별도 부하 감시·입증·측정 없음.

## 고정 신원
- [최신 보완 지시](https://github.com/jjh212/SoundDevice/blob/45f6c12956e32f011337b61c1ded92a2f3c0893e/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_DIRECTIVE_KO.md), 최초 지시 17d93656dfe916b530e5e17902d53a7cf263b1ff.
- [2차 원본 실행기](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1), blob c1d21c1611d9bb807b70174251f309c199346889, SHA256 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93. 원본 보존.
- [3차 실행기](Run_Integrated_U01_R2_Long_S3.ps1) 본 제출 커밋으로 고정.
- Driver 1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. 기존 원본 ZIP 및 동일 SYS/INF/CAT/EXE 확보·검증 로직 유지. EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 제품·시험기 소스 변경0줄, 빌드·서명0회.

## 정적 자체검수
2차 원문에 15개 지정 문자열 치환만 적용, 역치환 원문 완전 일치. 단계3 전용 진입/승인 식별자, 부하 선언 문구, 실행기 기록명, Stage3 전용 marker, 상태 메타데이터 외 변경 없음. 1·2차 승인 재사용 금지, 1·2차 진입 차단, 기존 2차 marker 및 결과 보존. 기존 비활성 회귀분기는 명시적으로 false로 유지(본문 보존); 비교는 결과 분석에서만 수행. Stage2Authorized=false/Stage3Authorized=true는 현재 실행기 승인 범위로, 과거 2차 종료 및 승인 기록을 변경하지 않는다. 외부 승인 입력은 승인 자체의 진위 증명이 아니다.
A52/72/480/4800 각180초, B39×3초 및 C01×2×3초, 정상45/제어3, 보완 최대180초, 기존 시험 순서·측정기 호출·목표·판정·안전 종료·복구·원자료 수집 동일. 기존 ValidBits 결함은 Context 기준 해석. 기존 1·2차 미달 및 전체 HOLD 보존. 별도 부하 제어 없음.
Windows PowerShell parser 및 현장 실행은 미수행; 기존 parser preflight, 12GiB, signer60분 여유, 신원·복구 gate 유지. 검증자가 고정 실행기 SHA256/변경 내역을 검토하고 1회 실행 승인 후만 실행. 이전 서명 기록 만료 2026-12-12 03:20:06 KST, 실제 잔여 유효기간은 현장 기존 gate에서 확인. 추가 설계자 승인 요구 없음.
