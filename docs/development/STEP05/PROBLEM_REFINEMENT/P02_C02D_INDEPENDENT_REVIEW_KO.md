# STEP05·06·07 — P02-C02D 시간축 독립 검증 및 복구 HOLD 해소 지시
[English](P02_C02D_INDEPENDENT_REVIEW.md) | 한국어

[검증 요청](https://github.com/jjh212/SoundDevice/blob/85bfa0f5845b5f370021199727bd9c7b43887135/docs/development/STEP05/PROBLEM_REFINEMENT/P02_RESULT_KO.md) · [실험 방향성](../STEP05_07_PROBLEM_REFINEMENT_PLAN_KO.md). **진단 결과 활용 승인 / 제품 P02 미완료 / RECOVERY_HOLD 유지.**

## 독립 확인
- 스페이스 Library에서 정확한 실행 ID STEP07_P02_C02D_20261213-002537_a1c843f8의 001~004를 모두 찾고 메타데이터 크기 419430400×3+133324946 bytes와 Transfer.json 일치 확인. 해당 4개 raw-file materialization은 접근 경로 제한으로 실패. 전체 원본 ZIP SHA256 7DFDC49C1ED66DF94492E62EF43C5A67802D58A8D89A2FB1A5525CF0FA0B5A92 및 726/726은 구현자 보고이며 독립 복원·해시 검증으로 주장하지 않는다. 앞으로 원자료 미첨부 시 스페이스 먼저 조회.
- 첨부 Review ZIP SHA256 D3DDB65E69847FAB38A0F9D82FBDDC892E3247E21075AAE31A1D195155F6B40F, 597 entries, manifest 726개 중 공통 595/595 실제 길이·SHA256 일치. runner 8642AEA06561855B25690F053D7390D0F541AC4F7E8312DDCFC5ECADB4881F3E, 동결 tester 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1, 복구 tester 0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1 및 포함된 unsigned/signed SYS·INF·CAT, rollback SYS·INF·CAT의 실제 파일 해시를 기록과 직접 대조 일치. Windows 서명 검증 로그와 실제 Windows 실행은 제출 증거 범위.
- 32 unique sessions, 32×30초, Results/ExecutionErrors/BoundaryStatus 전수 직접 확인. tester exact 165936647 matched frames/407814 P1·P2 records, 변형/누락/추가/순서/metadata/ETW loss/malformed 0, 정상 terminal state=5/reason=3, pending/in-flight 0, 32/32 PCM 및 P01 충족. P02 U2/L7/M5/HQ3=17/32, >2T U6/L1/M0/HQ0. 원본 P1 ETL 및 PCM payload 전체 재디코딩 없음.
- 진단 소스 a944dae812b524eca099824dfffb34f2dd90978b의 실제 diff 확인: StreamEngine.cpp/.h 및 PcmDelivery.cpp에 B59~64 snapshot/trace 추가. 타이머 호출 인자와 기존 R5.2 정책 변경 없음. P01 기준과 비교 시 기존 동결 P Series tester 소스 추가는 앞선 개발 이력이며 이번 진단 diff의 시험기 수정 아님. 진단 계측 오버헤드 가능성 유지.

## 학습 및 범위 축소
B59~64 packet pivot 및 완전 signal P2_observations 조인으로 29390건 재산출; U 최초/최종 due 차이 237건, 다른 모드 0. U selected−nominal 범위 1.4986~4.1325ms, 최초 arm→entry P95 .529240~.751575ms. M/HQ selected=nominal, arm−selected 중앙값 .0002~.0006ms, 최초 arm→entry P95 .515475~.619145ms. 전체 final entry→P1 P99 .002444~.007736ms. M384k endpoint delta -.3941ms = arm+.0005/wake−.3956/entryP1+.0010ms; HQ96k +.2653ms = arm0/wake+.3120/entryP1−.0467ms. 구현자 파생 분석 직접 재현 일치.

P01→C01→C02D는 단순 보정량 확대, 부채 회복 억제, guard-only 개선을 반복할 근거가 없음을 보여준다. M/HQ의 주된 관측 편차는 예약 계산이나 최종 PCM 처리보다 **계산된 due→callback entry** 경계이며 U는 부채/보호와 결합한다. U의 arm−selected에는 의도한 R5.2 lead가 포함된다. B61/63은 WDF 내부 실제 만료가 아닌 호출 직전 due 근사이고 B62/64는 context 획득 후 시각; OS timer expiry와 dispatcher 내부 원인, 해상도 전환, lock 인과는 확정하지 않는다. ETW 교란·비동등 환경·단일 실행 한계. P02 합격 아님.

## 복구 판정 및 계속 지시
1. 실제 rollback package 및 FinalPreparedRollback 기록의 SYS/INF, oem104.inf, ROOT/MEDIA/0002, Running 일치. RecoveryPCM Context 48k/16bit/72f, trace_lost0, aborted_requests5; EndpointIdentity에 장치 match 존재. Failure.txt 및 콘솔 exit2: terminal state unavailable. 실제 PcmStep04Test.cpp stopAndDrain 예외 시 statusValid=false, terminal 저장/후속 P1 비교 이전 종료 경로 확인. Review ZIP에는 RecoveryPCM P2.bin/TerminalStatus/Results/Boundary 없음. 구현자 원본 P2 분석은 독립 재검증 못함. 정상 시험 32개 완료와 복구 전체 완료는 구분. RestoredFunctionalSettings 미생성. 복구 HOLD 유지.
2. 기존 복구 상태에서 현장에 필요한 조치는 **기존 3초 기능 복구 재검사 및 원래 기능 설정 비교**만이다. 먼저 현재 파일/장치 신원과 기존 복구 증거 활용, 기존 동결 recovery tester와 동일 인자·기준으로 새 결과 경로에 실행하고 기존 BeforeFunctionalSettings 기준의 정상 종료·PCM·라우팅/기능 설정 확인을 완료한다. 실패 시 실제 stop/drain 오류 경계를 기존 증거와 코드로 확인하고 직접 필요한 최소 대응만 수행. 이미 복구된 드라이버의 강제 재설치, 재부팅, 재서명, 시스템 설정 변경, C02D 32조합 재실행 및 중복 자료 제출 금지. 복구 완료 전 신규 드라이버 설치·실측 금지; 복구 결과 및 다음 후보는 기존 결과서에 기록 후 검증 요청.
3. 제품 원본은 P01 1cc792f2, C01 및 C02D는 실패/진단 경험으로 보존. C02D trace는 성능 후보로 채택하지 않는다. 다음 P02 실제 개선은 M/HQ due→entry 편차를 줄이는 검증 가능한 단일 기술 가설과 U 보호·회수 보존을 근거로 최소 변경을 선정한다. OS 내부 원인 미확정을 이유로 무한 진단하지 말고 기존 증거로 가능한 대안을 검토한다. 과거 실패 반복 및 측정기·기준·시스템 설정 조작 금지. 기존 원자료 재사용, 추가 진단은 실제 변경 선택에 필수인 경우에만. 정상 복구 확인 후 기존 P01+P02 32×30초 누적 시험과 자동 분할 계약 적용. P03 착수 없음.
4. 한영 GitHub에 결과/검증 요청 등록. 별도 승인·장기 시험·새 절차 신설 없음. 이번 지시는 제품 소스 변경이나 실측 승인 완료가 아니다.
