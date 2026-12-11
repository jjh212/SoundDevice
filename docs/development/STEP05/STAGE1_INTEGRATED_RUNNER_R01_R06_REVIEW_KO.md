# STEP05·06·07 — R-01~06 독립 재검증 및 잔여 구현 계속 승인
[English](STAGE1_INTEGRATED_RUNNER_R01_R06_REVIEW.md)

2026-12-11 KST. [제출](https://github.com/jjh212/SoundDevice/blob/e94b208c3a464412ecbcd8a33237d5881877fc1e/docs/development/STEP05/STAGE1_INTEGRATED_RUNNER_R01_R06_RESULT_KO.md), 연구 후보 ee751a67819b14e3bf75992ccefe1519ea43a548. [runner](https://github.com/jjh212/SoundDevice/blob/ee751a67819b14e3bf75992ccefe1519ea43a548/docs/development/STEP05/Run_Integrated_60_180_180.ps1) blob 28b6f9dd49b708dd2d1fcb85af2f5638effdfb8d, [tester](https://github.com/jjh212/SoundDevice/blob/ee751a67819b14e3bf75992ccefe1519ea43a548/product/e02/tools/PcmStep04Test.cpp) blob c806f699c99c9a2d26dafb58dd5839f41db6e8f9. 이전 b259e27e224beb8c8bd7a1b21db6fbfd95fc8759 대비 product/e02 직접 tree 대조 43/44 동일, tester 1개만 수정. runner source map 44/44 일치, 내장 B39와 확정 CSV 동일. 드라이버 변경 없음.

## 독립 정적 판정
- R01: runner 91,472~621,694~709. A/B/C ID 사전 정의 및 종료 상태별 기록, 성능 제안과 normal screen 분리, 안전 종료 확인 시 계속 진행 구현 확인. Status ABI104 offsets 0/4/8/16/20/24/32/40/48/64/72/76/80/96/100 일치. 단 598의 pre-ARM whitelist에는 tester 889의 requested period below live minimum or invalid device period가 없음. 유효 period에서 요청만 minimum 미만인 명확한 협상 거부는 안전 pre-ARM 증거로 분리하여 후속 시험 계속; invalid period/신원 불명은 중단 유지. 다른 안전하게 식별 가능한 정상 거부도 동일 원칙, 포괄 exception 무시 금지. Windows 실제 동작 미검증.
- R02: 552~605 기존 CSV 연결, short screen vs 장기 성능 분리 확인. F04 최종 사전 기준, effective rate/drift 및 상대 회귀·자원 판정 미완. 제안 초과는 채택 근거와 분리 기록, 미달을 PASS로 변경 금지.
- R03: B117초+C01 6초=123초 신호, 남은117초에 전환/정리/기타 필수 C 포함. 622~659 budget gate 확인, 동기 프로세스 소요 상한 미검증. 안전 종료 우선, cap 초과 HOLD. C01 동일72 설정 3회 계획은 A 및 두 추가 trial의 정상 session/seq0 실측 확인 필요.
- R04: tester 524~666 active queued cancel은 실제 RUNNING/accepted=published=1/pending2/inflight0에서 정확 취소, pending1/aborted0 및 기존 prefix fault 경로 확인. 기존 경로 재사용 적합. in-flight race 증거 아님; actual EOS C02~04, C08 power/release, C09 prior defects 미완. 가짜 EOS/강제 장애 유발 금지.
- R05: 실제 부하와 내부 resource 표시 구분 확인. Stage1 무부하/2 YouTube+web/3 실제 foobar+oxmuseEngine DSD512 DAC+web 증거, reviewed frozen/preceding linkage 및 실제 PASS 경로 미완. 2/3 동일 artifact, 재빌드/재서명 금지.
- R06: 711~730 ZIP failure 시 raw status/manifest 재작성 확인. 실제 archive/원자료 재현 및 자원·signer 사전 조건 미검증. 기존 trust/안전 복구 유지.

## 지시
재사용 및 제한 수정 정적 검토 적합. 남은 실제 필수 경계·부하·판정·증거 연결 및 안전한 협상 거부 처리만 완성. 새 연구/재작성/계획 확장 금지. 중간 보고 반복하지 말고 기존 성공 로직으로 완료 후 한 번에 완성 소스/runner/사전 기준/실행 가능 근거 제출. 현장 HOLD 유지(상단 throw8, stage2/3 throw462, remainder throw665, StageState HOLD); 잠금 임의 제거 금지. 실제 EOS 등을 기존 방식으로 입증할 수 없으면 정확한 API/소스 제약과 기존 안전 증거 및 대안을 함께 제출; 무기한 탐색/새 시험기 금지, 미검증을 PASS로 변경하지 않음. 40표현/32매핑/4모드/1ms/60·180·180/240초 유지. Windows parser/build/sign/install/실측 및 과거 raw 재현 미수행. 검증자 코드 변경 없음.
