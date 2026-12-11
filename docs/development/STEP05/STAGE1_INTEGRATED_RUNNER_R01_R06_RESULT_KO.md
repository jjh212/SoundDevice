# STEP05·06·07 — 통합 실행기 R-01~06 제한 수정 결과

[English](STAGE1_INTEGRATED_RUNNER_R01_R06_RESULT.md)

인수 [잔여 구현 지시](STAGE1_INTEGRATED_RUNNER_REVIEW_KO.md) @ 6a5ae9b459641e76e0dc871ed56a7b4d8a223004. 연구 후보 ee751a67819b14e3bf75992ccefe1519ea43a548. [통합 실행기](https://github.com/jjh212/SoundDevice/blob/ee751a67819b14e3bf75992ccefe1519ea43a548/docs/development/STEP05/Run_Integrated_60_180_180.ps1) blob 28b6f9dd49b708dd2d1fcb85af2f5638effdfb8d; [기존 시험기 최소 확장](https://github.com/jjh212/SoundDevice/blob/ee751a67819b14e3bf75992ccefe1519ea43a548/product/e02/tools/PcmStep04Test.cpp) blob c806f699c99c9a2d26dafb58dd5839f41db6e8f9. 이전 b259e27e 기준 변경 파일 두 개: runner +164/-93, tester +40/-8. 44개 product blob과 source map 44/44 일치, tester 외 제품 코드 변경 없음.

- R01: A/B/C 사전 ID와 미실행 사유/STARTED_HOLD 기록. 정상 integrity/continuity와 성능 제안 분리. 제안 초과만으로 중단하지 않음. 실패 시 기존 terminal ABI의 동일 session, STOP state, accepted=published, pending/inflight0 등과 설치/endpoint 신원 확인 또는 명시된 pre-ARM unsupported/mismatch인 경우에 한해 계속. 미확인 종료 및 direct-control 실패는 보수적으로 중단. Stage PASS 경로 미완.
- R02: A/B의 T01/T12/T02/phase/ppm/interval/clock 증거를 기존 CSV로 연결; B short screen과 장기 채택 분리. R2 수치 제안 유지. HQ04 480/4800 jitter P99 .6393/.6770ms로 .6ms 지향 초과 사실 유지. F-04 최종 승인/회귀 및 자원 비용 판정 미완.
- R03/C01: 기존 B39 117초에 동일 48k16/72-frame/3초 시험 두 번(6초) 연결, 새 session/기존 seq0 검증 재사용. 보완 signal 최소123초, 기타 가용117초(의도적 오류 및 실제 EOS 등 별도 포함되어야 함). 남은 필수 신호 및 경과/정리 기준으로 시작 제한. 실제 전체240초 보장 아님.
- R04: 기존 runNoCredit에 activeCancel 선택만 추가. 4800 frames 기존 HQ 주기, 3 credit 중 실제 RUNNING 첫 completion 이후 대기 요청 한 개 정확 CancelIoEx, before/after status 및 0 byte aborted, 기존 2-credit prefix 전수 대조와 no-credit terminal drain 재사용. 별도 no-credit 기존 시험 유지. 실제 queued cancellation 검증 후보이지 driver-owned in-flight race를 증명하지 않음. C02~04 actual EOS, in-flight cancel race, C08 power/release, C09 prior defect 실제 종결 HOLD. 가짜 EOS/강제 power/remove 금지.
- R05: 내부 worker/resource와 외부 load evidence 표기 구별, 실제 부하 미확정 로그 수정. 기존 Stage2/3 동결 artifact 분기 보존, 독립 채택 및 실제 부하/출력 증거 연결 미완.
- R06: ZIP 실패 때 raw RunStatus exit/HOLD와 manifest 재작성, 실패 ZIP을 성공으로 광고 금지. 12GiB는 기존6GiB 대비 보수 제안, 가용 byte 기록; 실측 근거 미확보. 60분 signer margin은 복구30분+계획 시험 최대16분+잔여14분(1차22분)의 보수 제안이며 build/전환 상한 보장 아님. 기존 신뢰/보안 설정 유지, 2/3 재서명 금지. 실제 독립 raw 재현/전수 증거 미완.

현재 소스 정적 대조만 수행. Windows parser/C++ compile/sign/install/현장 시험 없음. 전역 REVIEW HOLD, 부하 HOLD 및 mandatory remainder HOLD 유지. 이번 결과는 지적사항 일부 구현이며 전체 완료나 현장 실행 승인 요청이 아니다. 나머지는 승인된 실제 경계 시험과 사전 기준/증거 연결에만 한정한다.
