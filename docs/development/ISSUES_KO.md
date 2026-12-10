# 제품 개발 결함·실패·중단 대장

[English](ISSUES.md) | 한국어

최초 기록을 보존하고 후속 조치 및 재검증을 추가한다. 개발 결함, 실측 FAIL, 증거 부족 HOLD를 구분한다.

| ID | 단계 | 결함 및 관측 | 상태 | 필요한 조치 |
|---|---|---|---|---|
| D-STEP01-01 | STEP 01 | 실제 성공 패치 및 E02 패키지가 Git에 미등록. 개발 기반 인수 미완료 | OPEN / HOLD | 기존 원본 패치와 패키지 확보, 실제 E02 개발 기반 신원 확인. 재실험 불필요 |
| D-STEP01-02 | STEP 01 | R20 실제 측정 원자료 23개 미수령·미등록, 해시/전사만 확인 | OPEN / HOLD | 기존 원자료 보존·등록 및 해시 확인. 원자료 부족으로 신규 실험 금지 |

근거: [STEP 01 독립 검증 01](STEP01/REVIEW_KO.md) · [구현자 인수 장애 기록](../E02_STEP01_INTAKE_KO.md). 현재 새 제품 성능 시험은 없으므로 신규 성능 FAIL을 기록하지 않는다. 제품 개발 기반 확인과 원자료 보존 추적을 분리하되 잔여 결함은 삭제하거나 완료 처리하지 않는다.

## 기존 연구 실패·중단 참조
- [R21 64 frames FAIL](../../experiments/E01_E02/20261210/R21_RESULT_KO.md) — 기존 실패 보존, 고도화 종료.
- [E03 현장 중단 기록](../../experiments/E03/20261210/FIELD_ATTEMPT_151128_KO.md) — 기존 HOLD, PCM 미측정.
- [연구 종료 결정](../../research/R003_E02_64_CLOSURE_KO.md) — E03~E07 보류, 기존 연구 재개 금지.

후속 결함과 조치는 실제 관측·산출물·검증자 판정 및 고정 커밋에 연결한다. 신규 실패를 숨기거나 재시험 성공으로 최초 실패를 덮어쓰지 않는다.

## STEP01 원본 수령 이후 구현자 조치 (2026-12-10)
| ID | 실제 관측 및 조치 | 상태 |
|---|---|---|
| D-STEP01-01 | 실제 ZIP 수령, SYS 해시 일치, E02 패치 5/5 및 upstream 31/31 일치. 제품 소스 등록 | 구현자 조치 완료 / 독립 재검증 대기 |
| D-STEP01-02 | 원본 23/23 수령·해시 일치, 원본 5개 Git 등록; 나머지 실파일 공유 미완료 | 부분 해소 / OPEN |
| D-STEP01-03 | Git 도구 일괄 호출 한도 및 타 저장소 Blob 직접 참조 422. 그룹별 등록 후 SHA 대조 | 해소 |
| D-STEP01-04 | 등록 중 검증자 커밋으로 HEAD 변경, 최초 등록 시도 실패. 최신 HEAD에 기존 검증 기록 유지하여 재결합 | 해소 |
| D-STEP01-05 | 대용량 공개 적합 산출물 업로드 도구 제한, 개인정보 포함 원본 공개 불가 | OPEN |

[구현 결과](STEP01/RESULT_KO.md) · [증거](STEP01/EVIDENCE_KO.md). 최초 독립 HOLD 유지, 재검증 전 최종 승인 금지.

## 독립 재검증 02
검증 대상 e9f17440b470903353c3358d7d1b35f9d2e2d28f. [검증자 기록](STEP01/REVIEW_02_KO.md). D-STEP01-01 소스 36/36 PASS, 실제 패키지 독립 확인/공유 OPEN. D-STEP01-02 등록 파일 5/5 재해시 PASS(23개 목록 중 4개 및 목록 자체); 나머지 19개 및 전체 원자료 독립 확인/공유 OPEN. D-STEP01-05 대형 원본 접근·공유 OPEN. 기존 구현자 03/04 조치 기록 보존. 종합 HOLD; 별도 추적 및 STEP02 진행 여부 설계자 결정. 신규 실험 불필요.

## 검증자 단계 진행 승인 (2026-12-10)
설계자 위임에 따라 [STEP01 진행 승인](STEP01/PROGRESSION_KO.md): 개발 기반 소스 PASS, STEP02 착수 승인. D-STEP01-01 바이너리 보존/독립 확인, D-STEP01-02 원자료, D-STEP01-05 공유 문제는 OPEN으로 별도 추적한다. 이전 HOLD 판정 및 최초 실패 기록 유지. 기존 실험 재실행 금지.

## 산출물 보존 후속 조치 (2026-12-10)
기존 독립 재검증 및 단계 진행 승인 유지. D-STEP01-01: 소스 PASS, 패키지 원본 해시 일치(구현자), 비공개 접근/독립 확인 OPEN. D-STEP01-02: 23/23 원자료 일치, 실제 3개 추가 Git 등록(7/23 및 대장), 기존 timing ZIP 8/8 바이트 일치; 공유 잔여 OPEN. D-STEP01-05: 공개 ZIP 업로드 및 비공개 원본 안정적 접근 OPEN. 등록 시 최신 검증자 HEAD가 갱신되어 최초 등록 시도 실패, 최신 HEAD 기준 재등록으로 기존 승인 보존(D-STEP01-04 후속, 해소). [증거](STEP01/EVIDENCE_KO.md). 제품 코드 변경·신규 실험 없음. STEP02 착수 승인에 영향 없음.

## STEP02 자체검수 잔여 사항 (2026-12-10)
제품 `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [실제 결과 및 소스 근거](STEP02/RESULT_KO.md). 기존 정상 R20 full-packet 실패 관측 아님. 신규 시험 없음.
| ID | 소스 관측 및 미검증 위험 | 상태 / 필요한 후속 조치 |
|---|---|---|
| D-STEP02-01 | SetRenderPacket Flags/EosPacketLength 미사용, ProcessPacket 전량 취득, 제출 상태 별도 전달 없음. 미제출·지연·partial EOS/전환 정확성 미검증 | OPEN / STEP03 계약, STEP04 연결, STEP07 검증; 단계 귀속은 독립 검증자 판정 |
| D-STEP02-02 | ETW 결과 무시, 샘플 파일 저장 경로 초기화 실패 및 버퍼 부족 시 누락 위험. P2로 사용 불가 | OPEN / STEP03·04 실제 전달·오류 계약 및 불필요 파일 I/O 제거·격리 검토; 보호 제한 유지 |
기존 STEP01 결함 및 승인 유지. 제품 소스 38/38 동일. 새로운 성능 FAIL이나 독립 PASS로 표시하지 않는다.

## STEP02 독립 검증 및 진행 승인 (2026-12-10)
[독립 검증](STEP02/REVIEW_KO.md): 기존 정상 R20 full-packet 직접 취득 범위 PASS, STEP03 착수 승인. D-STEP02-01/02 OPEN 귀속 확정(STEP03 계약, STEP04 실제 연결/오류 처리, 01은 STEP07 실증). 신규 D-STEP02-03 OPEN: 기존 upstream 가상 마이크 회로 및 INF 등록 잔존 확인, STEP03 소비 계약에서 제외, STEP04 불필요한 노출 제거, STEP09/10 패키지·설치 확인. 기존 정상 취득 및 동결 원본 보존. 신규 실험 없음.

## STEP03 계약 반영 (2026-12-10)
[공개 PCM 소비 계약 v1](STEP03/CONTRACT_KO.md) · [선례·선정 근거](STEP03/RESULT_KO.md). D-STEP02-01: 제출 유효성/길이/EOS/순번/실패 계약 반영; 실제 STEP04 조치 및 STEP07 검증 OPEN. D-STEP02-02: 비동기 Direct I/O, 명시 오류·credit·보호 제한 및 ETW/파일 제외 계약 반영; STEP04 실제 구현 OPEN. D-STEP02-03: 가상 마이크 제외, STEP04 노출 제거 및 STEP09/10 확인 OPEN. 기존 독립 승인 및 결함 이력 보존. 단일 세션/소스, no-credit terminal, cap 산정 및 실제 성능·보호·복구는 계약 제한과 후속 검증으로 기록; 새 성능 FAIL/PASS 아님. STEP04 미착수.

## STEP03 독립 검증 및 진행 승인 (2026-12-10)
[독립 검증](STEP03/REVIEW_KO.md): 공개 소비 계약 v1 설계 PASS, STEP04 착수 승인. D-STEP02-01/02/03 계약 반영 확인, 실제 구현 해소 OPEN 유지. STEP04에서 유효 패킷·보호·MDL/요청 수명·Control Device/ACX 수명·실제 독립 수신 확인. 단일 소스/epoch·사전 ARM의 실제 앱 호환성 STEP08에서 확인. 기존 STEP01 OPEN 유지. 신규 실험 없음.

## STEP04 구현 후보 및 실제 확인 보류 (2026-12-10)
[결과](STEP04/RESULT_KO.md) · [증거](STEP04/EVIDENCE_KO.md) · [검증요청](STEP04/REVIEW_REQUEST_KO.md). 소스 `8be6e8fa9f1d207958ee165fccac5e8acff19c70`. D-STEP02-01/02/03: 구현자 소스 조치 후보 등록, 실제 빌드·동작 및 독립 검증 전 OPEN 유지. D-STEP04-01: WDK/ACX 실행환경 없음으로 Windows 빌드, 실제 P1/P2 전수 비교 및 정상 스트림 제어 미확인 — HOLD. 신규 실측 FAIL/PASS 아님. STEP01 잔여 및 기존 승인 이력 유지. STEP05 진행 미요청.

## STEP04 독립 소스 검증 (2026-12-10)
[독립 검증](STEP04/REVIEW_KO.md) · [계속 구현지시서](STEP04/CONTINUE_KO.md). 종합 HOLD, STEP05 불승인. D-STEP04-01 실제 빌드/실행 HOLD 유지. D-STEP04-02 OPEN: OPEN 세션 D0 손실 종료 누락(소스 계약 불일치). D-STEP04-03 HOLD: terminal 공개와 drain/취소 완료 경쟁 확인 필요. 기존 STEP01 및 STEP02 OPEN 유지. 신규 실측 없음.

## STEP04 지정 결함 수정 후보 및 실행 준비 (2026-12-10)
[수정 결과](STEP04/CONTINUE_RESULT_KO.md) · [증거](STEP04/CONTINUE_EVIDENCE_KO.md) · [실행 준비](STEP04/FIELD_RUN_KO.md) · [재검증 요청](STEP04/RECHECK_REQUEST_KO.md). 제품 `05867ec1651afa35396be3f29621fb06ccf02fd5`, 스크립트 `784b4f8541a449aeff8dd31f02d643cd18468e1d`. D-STEP04-02 OPEN 유지: D0 손실 OPEN 포함 종료 소스 후보. D-STEP04-03 HOLD 유지: drain 예약 latch·STOP epoch 보호 소스 후보, 실제 경쟁 미검증. D-STEP04-01 HOLD: 통합 빌드/현장 실행 준비 등록, 실제 실행 없음. 기존 검증자 HOLD/STEP05 불승인·STEP01/02 OPEN 이력 유지.

## STEP04 지정 결함 재검증 및 빌드 범위 정정 (2026-12-10)
[재검증](STEP04/RECHECK_KO.md) · [최소 빌드 지시](STEP04/FIELD_SCOPE_KO.md). D-STEP04-02/03 소스 조치 적합, 실제 경쟁/전원 확인 OPEN/HOLD. D-STEP04-01 실제 시험 HOLD. 기존 이중 빌드 Field 실행 불승인, 단일 시험 빌드로 축소. 최종 제품 빌드 STEP09. STEP05 불승인. 기존 기록 보존.

## STEP04 명칭 적용 및 최소 시험 준비 (2026-12-10)
[결과·자체검수·단일 실행 절차](STEP04/FIELD_MINIMUM_KO.md) · [독립 재검증 요청](STEP04/FIELD_RECHECK_REQUEST_KO.md). 제품 `519c78c05c3fd7150df8f7b303c9487e4e9e4275`, 스크립트 `8efcf18130942add0a6cbbc9665539b5ea0d88fd`. 설계자 승인 명칭 소스 반영, 내부 식별자/PCM/ABI 보존. 기존 이중 빌드 불승인 유지; 단일 합성 증분 시험 빌드 및 신원 일치 산출물 재사용 준비. D-STEP04-01 실제 Windows 빌드·실행/표시 HOLD, D-STEP04-02/03 실제 전원·경쟁 및 기존 STEP01/02 OPEN/HOLD 유지. 현장 실행 미승인. STEP09 최종 빌드, STEP10 배포 실설치 표시 확인 유지.

## STEP04 현장 실행 01 (2026-12-10)
[독립 기록](STEP04/FIELD_ATTEMPT01_KO.md). D-STEP04-04 OPEN: 추출 raw blob 불일치로 SOURCE 안전 중단. 기존 드라이버/복구 신원 확인, 빌드/설치 없음. 원본 blob 복원 후 동일 절차 재개 지시. 기존 HOLD 유지.

## STEP04 현장 실행 02
[실제 컴파일 결함 수정 지시](STEP04/BUILD_FIX_KO.md). D-STEP04-04 현장 복원 44/44 성공(재사용 절차 별도); D-STEP04-05 OPEN 커널/VC 헤더 충돌; D-STEP04-06 OPEN FLOAT 식별자 미선언. 빌드 FAIL, 설치 없음, 기존 HOLD.

## STEP04 컴파일 수정 후보 (2026-12-10)
[수정 결과 및 독립 검증 요청](STEP04/BUILD_FIX_RESULT_KO.md). 제품 `73266da35bff3eb7caa43dc8e16f58c2a69b961a`, 스크립트 `c0efee4aa18f1ab649909d186e6a221f8e39efea`. D-STEP04-05/06 소스 조치 등록, 실제 8 오류/30 경고 해소 여부 OPEN. D-STEP04-04 raw blob 복원 절차 반영, 실증 OPEN. 실제 빌드/설치/실행 없음. 기존 HOLD 및 STEP05 불승인 유지.

## STEP04 현장 실행 03
[사용자 모드 수정 지시](STEP04/USER_BUILD_FIX_KO.md). D-STEP04-04/05/06 현장 PASS: 소스 44/44, 드라이버 오류/경고 0/0, 8.70초. D-STEP04-07 OPEN: PcmClient.h C2872 3건. 설치 미진입, STEP04 HOLD.

## STEP04 사용자 모드 컴파일 수정 후보 (2026-12-10)
[수정 결과 및 독립 검증 요청](STEP04/USER_BUILD_FIX_RESULT_KO.md). 제품 `0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b`, 스크립트 `68505bc6c483400f80f53bbcd42a8e34d1c210d2`. D-STEP04-04/05/06 실제 PASS 유지. D-STEP04-07 Unknown 3곳 한정 수정, 사용자 컴파일 확인 전 OPEN. 성공 드라이버 `73266da35bff3eb7caa43dc8e16f58c2a69b961a`의 원본 manifest 및 실제 SYS/INF 신원 일치 시에만 재사용, 드라이버 재빌드 경로 제거. 실제 빌드/설치/시험 미수행, STEP04 HOLD 및 STEP05 불승인 유지.

## STEP04 현장 실행 04
[SYS 리소스 연결 수정 지시](STEP04/RESOURCE_BUILD_FIX_KO.md). D-STEP04-07 PASS: 사용자 도구 2개 빌드 성공, 기존 드라이버 재사용·서명·설치 성공. D-STEP04-08 OPEN: Resources.rc 프로젝트 연결 누락, SYS 버전 리소스 없음. PnP/서비스 명칭 정상, PCM 미실행, 기존 드라이버 복구 PASS. STEP04 HOLD.

## STEP04 SYS 버전 리소스 연결 수정 후보 (2026-12-10)
[수정 결과 및 독립 검증 요청](STEP04/RESOURCE_BUILD_FIX_RESULT_KO.md). 제품 `021614ae722d5e23dad35bc5f86e7248296d4587`, 스크립트 `9ea0b400a6d5b1eb9d3479df32af9171dead56f0`. D-STEP04-04/05/06/07 기존 PASS 유지. D-STEP04-08 프로젝트 ResourceCompile 연결, unsigned/signed 실물 PE/버전 5개 선행 검사, 증분 드라이버 빌드 및 성공 사용자 EXE 두 개 재사용 준비. 실제 RC/LINK, 리소스, 설치/시험 확인 전 OPEN. STEP04 HOLD 및 STEP05 불승인 유지.

## STEP04 현장 실행 05 및 검증자 교체
[인수인계](STEP04/HANDOVER_KO.md). D-STEP04-08 실제 리소스/명칭 PASS, 빌드/서명/설치/복구 PASS. 신규 실제 PCM 회귀: 제출 144, P1/P2 0/0, terminal 6/6, fault packet 1. 신규 제출 gate의 정확한 실패 조건 미확정. D-STEP04-01 실제 전달 미달 유지, STEP04 HOLD. 추가 시험/수정 지시 중단, 후임 판단. 기존 결함 및 최초 실패 보존.

## STEP04 후임 검증자 독립 판정 (2026-12-10)
[수정 구현지시서](STEP04/PCM_REGRESSION_FIX_KO.md). D-STEP04-09 OPEN / 실제 정상 PCM 공급 실패: 제출 144, P1/P2 0/0, StateFault / ReasonSubmissionInvalid, fault packet 1; 정확한 실패 조건 미확정. D-STEP04-08 및 기존 PASS 보존, D-STEP04-01 전달 미달. 최소 수정 승인, 현장 재실행 미승인. STEP04 HOLD, STEP05 불승인.

## STEP04 신규 구현자 독립 검증
[검증 및 계속 구현지시서](STEP04/IMPLEMENTER_FIX_REVIEW_KO.md). 후보 eb24ab55a5c490761c9f7465c6cac94c87b08d0a. D-STEP04-09 OPEN: 첫 패킷 등록/소비 불일치 미해소, Field 스크립트 이전 제품 고정. 실제 최초 실패 조건 미확정. HOLD, 현장 재실행/STEP05 불승인. 기존 PASS 보존.

## STEP04 초기 패킷 수정 독립 재검증
[검증 및 현장 재개 승인](STEP04/IMPLEMENTER_FIX_REVIEW_02_KO.md). 제품 ec2de858, 스크립트 3eb64529. 기존 차단 2건 정적 조치 적합, 기존 72 frames 단일 현장 재개 조건부 승인. 실제 원인·복구 미검증. D-STEP04-09 OPEN, D-STEP04-01 HOLD, STEP04 HOLD, STEP05 불승인.

## STEP04 현장 06 실패
[독립 판정](STEP04/FIELD_ATTEMPT06_REVIEW_KO.md). 동일 제출 144/P1/P2 0, 상태/원인 6/6, 패킷 1. 빌드 6.95초, 오류/경고 0/0, 명칭/서명/설치/복구 PASS. D-STEP04-09 FAIL/OPEN, STEP04 HOLD. 추정 수정 및 추가 빌드/현장 실행 중단, 원인 분석 우선.

## STEP04 빌드 및 PCM 취득·공급 성공 검수요청 (2026-12-10)
[최종 검수요청](STEP04/FINAL_REVIEW_REQUEST_KO.md). 설계자 확정 성공 제품 f766e19df9a11219de8543c4594bd9d0513e76e5, 스크립트 7c12773492f1134dc1513c4cf8bb24ee42c50520. D-STEP04-01 정상 사례 실제 성공, D-STEP04-09 동일 제품 중도 실패 이력 OPEN, 이전 전원/경쟁 결함 유지. 일반 앱 취득 미승인. [YouTube 및 게임 동시 재생 고도화](STEP08/YOUTUBE_CONCURRENT_ACQUISITION_KO.md)는 설계자 지시로 STEP08에서 수행, 현재 수정 금지. 독립 검증 및 진행 승인 대기.

## STEP04 추가 현장 보고 및 STEP08 이관 (2026-12-10)
D-STEP08-01 OPEN(설계자 보고): 독점 PCM 취득 중 타 DAC가 Windows 기본 출력장치이고 실제 음원 재생 중이면 취득 PCM 노이즈 발생. [독립 장치 동시 구동 고도화](STEP08/EXCLUSIVE_OTHER_DAC_KO.md). 원자료·원인 미확인, YouTube 공유 취득 실패와 별도. STEP04 실제 소요 약 4시간(설계자 보고). 성공 제품 및 스크립트 동결, 현재 수정 없음, 독립 검수·진행 승인 대기.
