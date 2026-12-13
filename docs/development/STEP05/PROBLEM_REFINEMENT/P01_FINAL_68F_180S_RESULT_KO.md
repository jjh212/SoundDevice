# STEP05·06·07 — 68f FIX 최종 180초 실험 준비 및 결과서
[English](P01_FINAL_68F_180S_RESULT.md)

2026-12-13 KST. [설계자 확정·시험 승인](P01_FINAL_68F_180S_DIRECTIVE_KO.md) `0f3709b3bd790b0b7b81bf4b4140a11cd76f3169`. 현재 준비 완료, 현장 미실측. 최종 합격 및 STEP08 승인 아님.

- 설계 확정: 전 모드 68f@48kHz(1.416667ms), 기존 시간 매핑, 1ms 선언. 제품 `1cc792f2c234e2e0985143571127f1b17b3d6677`, 기존 유효 SYS SHA256 `8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450` 재사용. C01/C02/C03 미적용. 제품 변경·재빌드·재서명 없음. 실제 제품 규격 반영은 최종 실측 판단 후 별도 작업.
- 시험기 복제 `product/e02/tools/PcmFinal68f180Test.cpp`, commit `fe6860492e00ef737db92b62dddaf9e7464a5ac3`, blob `6e619f0c698257fa8d2c01fe15661a55d71399da`. 직전 30초 소스 `66cda367e8d3f67fa57ce90ba0306ece7a6c4c12` 대비 configure의 68f mapped PCM16 stereo/load0/180s admission만 추가. 기존 admission 유지, 이후 const GUID G1부터 원문 완전 일치 확인. 새 EXE 현장 빌드/해시 기록 예정.
- [실행기](Run_P01_Final68f180.ps1), commit `eb600f35986927460492d555e127cb5f2b6a7074`, blob `8bddb1afb9e3a800986176a5d5e5b6328f285bd5`. 기존 30초 실행기의 공급 실패 기록/세션 및 신원 확인 후 계속, 필요 시 동일 설치 후보 3초 기능 확인, 불가 시 rollback/재설치, 마지막 원복, 통신 역할 참고 기록, 즉시 저장/재개/압축 유지. 이전 실험과 독립 루트 D:/SoundDeviceLab/P01_Final68f180. 기존 자료 변경 없음.
- 8 rate: 44100/48000/88200/96000/176400/192000/352800/384000, 매핑 62/68/125/136/250/272/500/544, 180초 각 1회. 총 1440초. 매핑 및 P01 원본 판정식 정적 대조 완료. 원본 PCM gate의 전체 신호 커버리지 검사 유지, 결과에 expected signal frames 및 matched frames including tail 추가 기록. P01 8/8만 합격, P02~P06 비교값만 기록. 완료수와 P01 통과수 구분. 실패 조합은 삭제/재시도로 치환하지 않음.
- 현장 실행 후 [30초 결과](P01_PERIOD_SELECTION_30S_RESULT_KO.md)와 비교, 실제 EXE·원자료·복구·8조합 측정/판정 기록 추가. Windows parser, 측정기 빌드, 실제 실행·저장공간·복구는 아직 미확인.
