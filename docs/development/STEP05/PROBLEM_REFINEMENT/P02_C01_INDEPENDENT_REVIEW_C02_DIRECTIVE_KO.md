# STEP05·06·07 — P02-C01 독립 검증 및 P02-C02 계속 고도화 지시서
[English](P02_C01_INDEPENDENT_REVIEW_C02_DIRECTIVE.md) | 한국어

[검증 요청](https://github.com/jjh212/SoundDevice/blob/d90888d6eef12527727c7b87dfb2d0b5f047e7d2/docs/development/STEP05/PROBLEM_REFINEMENT/P02_RESULT_KO.md). **P02-C01 FAIL / 미채택. P01 통과 조건 유지.**

## 독립 검증
제출 Review ZIP 605 entries 중 전체 manifest 734개와 공통인 603개 크기/SHA256 직접 일치. 추가 2개는 manifest 및 원본 신원 기록. 접근 가능한 분할본은 001(231473152B), 003(218972160B)만이며 보고된 완전 분할 길이와 불일치; 002/004 미접근. 전체 ZIP 734/734 및 SHA256은 구현자 보고에 한정, 독립 검증으로 주장하지 않는다. Review ZIP 내 32개 Results/ExecutionErrors/BoundaryStatus/Boundary.csv/Context/Clock 직접 대조. 32 unique sessions, fixed 32 mappings PCM16 stereo 각30초, PCM exact 판정 165936647 frames/407814 records, B11/13/31 0, 정상 종료 및 복구 Results PASS. P1 ETL/P2 전체 샘플 직접 재디코딩하지 않음. 전용 EXE SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1 직접 일치. P02 13/32(U2 L6 M2 HQ3), 기준 19/32(U3 L8 M5 HQ3). 2T 초과 4건은 P03 기록. 실제 외부 환경 동일 통제 아님; 저지연 미달을 C01의 직접 인과로 확정하지 않는다.
## 시간축 분석
Review ZIP P2_observations에서 완전 signal records만 선택하여 P1 QPC의 elapsed - nominal phase를 선형 회귀한 분석용 기울기. 합격식은 기존 Clock.csv 그대로 유지.
- U 44.1k 기울기 -0.3345ppm, phase 5.3034ms. 나머지 7개 U 기울기 22.4343~26.3456ppm(기준 파생표 약9.78~15.35ppm), 개선 실패. C01 guard re-arm 및 장기 모드 fresh-arm 보정을 채택할 근거 없음.
- L 44.1/96k abs ppm20.2468/25.0840; phase 기준 충족. 실제 인과 미확정.
- M/HQ 미달 11개 모두 abs 회귀 기울기 5ppm 이내, 원래 endpoint 기반 ppm 미달. M48k 예: drift -0.827ms, abs ppm27.5766, phase P-P0.9058ms, 회귀 기울기 -1.4696ppm. 30초 5ppm은 약0.15ms endpoint phase 차이. 회귀 분석은 원인 분리용이지 합격 판정 대체 수단이 아니다.
## 후속 지시
1. C01 폐기하고 P01 동결 제품 1cc792f2c234e2e0985143571127f1b17b3d6677에서 다음 후보를 구성한다. R5.2 보호, EWMA/T/8 회수, P01 공급 안정성 및 기존 안전·PCM 계약 보존. P02-C01 전체 보정 일괄 재적용 금지.
2. 기존 P01/C01 원자료를 활용하여 명목 절대 시간축과 실제 P1 위상 오차, 회수·기한 보호·시작/끝 wake 편차를 분리한다. 실제 증거에 기초해 P02 단일 가설과 최소 수정 선택. 임의 보정 상수 반복, 측정 구간/측정식·합격 목표 변경, 종료점만 맞추는 조작, 안전 deadline 이전 공급 금지. 측정기 및 시스템 설정 변경 금지. P03~P06 별도 고도화 금지.
3. 기존 동결 전용 측정기 및 실행 흐름으로 P01+P02 누적 32×30초 1턴. 별도 부하 조건·180초 관문 금지. 원본 후속 P 측정 기록 유지. 32/32 모두 통과해야 채택.
4. 설계자 요구대로 다음 후보의 시험 실행과 자동 분할압축을 한 명령으로 통합. 원본 ZIP 400MiB 초과 시 7-Zip -t7z -mx=0 -v400m, 원본 보존·기존 파일 덮어쓰기 금지, 이하 생략. 분할 완료/실패는 수집·전송 상태로만 기록하고 성능 판정과 분리. 불필요한 새 절차·승인 금지. 기존 Review ZIP 활용. 실제 결과와 검증요청은 P02_RESULT에 한영 GitHub 등록.
