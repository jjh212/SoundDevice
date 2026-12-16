# Sound Device STEP 08 검증자 인수인계

## 현재 상태

08.1 일반 R3 통합 후보 및 원격 입력 고정 PASS. 08.2 A06-03은 푸바 ASIO+DSD 실제 재생, 48 kHz H=S=32f 연결, 30초 독립 PCM 수신과 원본 전량 일치 PASS. **08.2 종결 HOLD**다. 공급 시간축 판정은 REVIEW_REQUIRED이며 캡처 창 종료 이후의 ASIO 스트림 정상 종료 증거가 없다. STEP 08 전체 종결과 STEP 09 인계는 대기 중이다. [08.1 판정](https://github.com/jjh212/SoundDevice/blob/9d3da5ce86d257adcd78665d70bd4612cef3c76b/docs/development/STEP08/STEP08_1_ORDINARY_CANDIDATE_CLOSURE_KO.md) · [08.2 최종 판정](https://github.com/jjh212/SoundDevice/blob/6b91c0f1b750a81b0ad5a4da5e403a311140c8e0/docs/development/STEP08/STEP08_2_A06_03_ORDINARY_RUNTIME_VERDICT_KO.md) · [세부 일정](https://github.com/jjh212/SoundDevice/blob/codex/step08-exclusive-field-review/docs/development/STEP08/STEP08_WORK_BREAKDOWN_DRAFT_KO.md)

## 확인한 증거

- 128f 기준 실행 `20261216-215753_19d491d8`과 32f 실행 `20261216-223318_b150f507` 모두 48 kHz 스테레오 PCM 1,440,000프레임 전량이 원본과 일치했다. 32f는 DLL이 최소·권장 32f를 보고한 뒤 푸바의 자식 ASIOhost64.exe가 32f를 요청해 연결했다. 기존 SYS·INF·CAT 위에서 사용자 모드 DLL만 교체했다. [128f 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/3240ade8a2dcfceacf98fb26345eaf425822e110/step08/a06-03/live-capture/results/20261216-215753_19d491d8) · [32f 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/5e7738b433bf1f888b21dea36592eabea839c347/step08/a06-03/preferred32/results/20261216-223318_b150f507)
- 32f P2 레코드 45,000개는 연속이다. P1/P2의 2T 초과 203/237건 중 201/236건은 직전 위상으로 회복했다. 캡처 끝의 명목 시간 대비 차이는 +0.945/+0.965 ms다. 마지막 초과의 후속 상태와 스케줄러 내부 종료 부채는 미측정이다. 관측 창의 완료는 ASIO 스트림 정상 종료의 근거로 사용하지 않는다. [독립 분석](https://github.com/jjh212/SoundDevice/blob/168b74f9333405ed85b39244c6465de41967aba2/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_INDEPENDENT_REVIEW_KO.md)
- 32f와 128f 모두 기존 AdaptiveWake 스케줄러를 쓰는 빌드였다. 별도 STEP 08 적응형 공급 후보의 실측으로 사용하지 않는다. 32f 공급 불안정은 확정되지 않았으며 더 큰 H 재협상도 실행하지 않았다.

## 이어서 처리할 일

1. 기존 관측의 한계를 먼저 확인한다. 전임 검증자는 30초 캡처를 승인하면서 마지막 초과 이후, 드라이버 내부 종료 부채, 앱 정지 후 ASIO 스트림 정상 종료의 관측을 포함하지 않았다. 가능한 기존 근거부터 대조한다. 추가 현장 관측이 꼭 필요하면 확인되지 않은 항목을 한 번에 관측하도록 제안한다. 기존 재생과 PCM 합격 시험을 그대로 반복하지 않는다.
2. 08.3 실제 앱 라우팅·포맷 전환, 08.4 A06-04~06 양방향 선점·후발 거부·해제 후 새 세션, 08.5 원복 및 실제 앱 경로, 08.6 종결·STEP 09 인계를 추적한다. 기존 모드별 8주파수 합격 근거를 계승한다. [기존 모드별 근거](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md)
3. 검증자가 증거 분석과 판정을 맡는다. 수정할 코드나 기대 동작이 확정됐을 때만 구현자에게 구현지시서를 보낸다. 현 구현자는 기존 새 구현자 STEP 08 채팅이다. 검증자는 제품을 직접 구현하지 않는다.

## 설계자 결정

48 kHz 기준 목표 32f, 주파수 비례, 실제 호스트 H를 따르고 안정적이면 S=H다. 독점에서 불안정이 확인되면 더 큰 호스트 H로 재협상부터 검토하고, 불가할 때 가변 S=kH를 검토한다. 32f 연결 시험의 완료 근거와 릴리스 판정을 구분한다. 68f는 폐지된 정책이다. 현장 조작은 1번 설치 또는 필요한 DLL 준비와, 설계자가 WAV를 재생한 뒤 실행하는 2번 캡처로 분리한다. 기존 SYS를 사용할 수 있으면 재설치하지 않는다. 공개 Git에 지시·상태·판정을 고정하고 비공개 Git에 원자료를 보존한다.
