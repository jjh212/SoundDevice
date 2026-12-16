# STEP 08 통합 검증 세분화 제안

2026-12-16 KST 검증자 초안. 아래 번호는 검증 진행을 표시하는 제안이며 설계자 승인 후 공식 일정에 반영할 수 있다. 기존 STEP 08 완료 조건과 시험 증거를 계승한다.

| 제안 단계 | 범위 | 완료 근거 | 현재 확인 |
| --- | --- | --- | --- |
| 08.1 통합 후보 고정 | 최종 후보의 소스, 일반·계측 빌드, ASIO DLL, 패키지·도구 신원 고정. 기존 합격 기록과 동일하거나 변경된 경로를 대응 | Git 커밋과 산출물 해시, 변경 영향, 재사용할 시험 근거가 연결됨 | R3·DLL·도구 준비 근거 있음. 최종 통합 후보의 대응과 판정 남음 |
| 08.2 일반 런타임·ASIO 단독 | 일반 빌드의 실제 설치·로드, A06-03 ASIO 단독 재생과 독립 PCM 수신 | 실제 빌드·DLL·세션, H/S, 공급 시퀀스와 정상 종료가 대응됨 | 기존 모드 합격 계승. 최종 일반 빌드 실측 확인 남음 |
| 08.3 실제 앱·라우팅·포맷 | 일반 빌드의 WASAPI 독점, 앱 직접 공유와 Windows 기본 공유, 포맷 전환 | 실제 앱이 의도한 엔드포인트로 공급함을 확인. 관측한 주기와 실제 H/S 근거, 전환 후 정상 공급을 기록 | 공통 공유와 기존 독점 합격 계승. 최종 경로·전환 확인 남음 |
| 08.4 우선권·해제 | A06-04 WASAPI 독점 선점, A06-05 ASIO 선점, A06-06 해제 후 상대 API 시작 | 양방향에서 기존 공급 유지와 후발 요청 거부를 확인. 해제 후 이전 PCM이 섞이지 않는 새 세션 확인. 계측 결과의 적용 빌드 명시 | 고정 시험 절차 있음. 최종 통합 현장 판정 남음 |
| 08.5 원복 확인 | 설치를 수반하는 각 시험의 원복과 복구 후 실제 앱 확인 | 이전 패키지·기본 출력·포맷·PCM 공급 복원과 앱 라우팅·우선권을 증거로 확인 | 일부 실행의 기술 원복 근거 있음. 실제 앱 경로와 우선권 확인 남음 |
| 08.6 독립 종료·STEP 09 인계 | 최종 후보에 대해 08.1~08.5 근거 및 범위를 독립 판정 | 필수 검증을 모두 닫고 승인 소스·산출물·제약·증거 링크를 STEP 09에 인계 | 08.1~08.5 판정 대기 |

08.1로 후보를 고정한 뒤 08.2에서 일반 런타임을 확인한다. 08.3과 08.4는 시험 호스트와 빌드 전환 여건에 맞춰 진행할 수 있다. 08.5의 원복은 각 설치 시험에서 수행하고 08.6에서 결과를 모아 판정한다. 단계별로 PASS, HOLD, 미실측을 구분하고, 기존 합격은 시험 범위 안에서 재사용한다.

적응형 T/x와 선행 예약, 독점 연결 재협상·가변 묶음, 공유 연결 유도 및 100ms 실측은 승인된 일정에 따라 병행 연구로 추적한다. D0/WPR 진단은 적응형 독점 실측이 재생 전에 멈춘 원인을 조사하는 항목이다.

[공식 일정](https://github.com/jjh212/SoundDevice/blob/c6f89f7f8bdcc221feb096f86b9253e37f37545d/docs/E02_DEVELOPMENT_SCHEDULE_KO.md) · [A06 현장 준비](https://github.com/jjh212/SoundDevice/blob/0d0e7aff65a1985f9281af9372a9c9dcab66445b/docs/development/STEP08/STEP08_A06_FIELD_PREPARATION_KO.md) · [직전 진행 점검](https://github.com/jjh212/SoundDevice/blob/de7fb99c0f5e05125909c9494db1c140d16835b2/docs/development/STEP08/SOUND_DEVICE_OBJECTIVE_SCHEDULE_STATUS_20261216_KO.md)

## English summary

This draft proposes six closure points within STEP 08: pin the integration candidate, verify ordinary runtime and standalone ASIO, verify actual application routes and format changes, verify ownership and restart after release, verify restoration, and issue the independent handoff to STEP 09. Restoration is checked for each installation trial. Earlier evidence carries forward within its verified scope. Adaptive supply research follows the parallel path defined by the approved schedule.
