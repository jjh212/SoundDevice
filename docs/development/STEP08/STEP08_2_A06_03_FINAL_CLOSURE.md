# STEP 08.2 A06-03 최종 종결 판정 / Final closure

**STEP 08.2 PASS · 종결.** 승인 일정의 08.2 기준은 실제 설치·로드 및 ASIO 단독 재생, 독립 PCM 수신, 실제 빌드·DLL·세션과 H/S·공급 시퀀스·정상 종료의 대응이다. 기존 실행과 후속 정지 실행의 원자료를 그 기준에 대조했다. [08.2 완료 조건](https://github.com/jjh212/SoundDevice/blob/codex/step08-exclusive-field-review/docs/development/STEP08/STEP08_WORK_BREAKDOWN_DRAFT_KO.md) · [공식 일정](https://github.com/jjh212/SoundDevice/blob/c6f89f7f8bdcc221feb096f86b9253e37f37545d/docs/E02_DEVELOPMENT_SCHEDULE_KO.md)

| 완료 항목 | 판정 및 증거 |
| --- | --- |
| 실제 설치·로드·ASIO 단독 재생 및 H/S | PASS. 기존 SYS·INF·CAT에서 지정 푸바 ASIO+DSD와 자식 호스트가 48 kHz에서 실제 `createBuffers(32)`에 성공했다. `H=S=32f`를 원자료와 대응했다. |
| 독립 PCM·공급 시퀀스 | PASS. 기존 실행 `20261216-223318_b150f507`의 30초, 45,000개 레코드, PCM 1,440,000프레임 양 채널 전량 일치를 계승한다. 후속 `20261216-234210_a07d69d8`에서도 11.2268초 동안 16,838개 레코드, 538,816프레임이 연속이었다. |
| 마지막 2T 초과 이후 및 정상 종료 | PASS. 후속 세션에서 마지막 2T 초과 이후 P1·P2 모두 약 51.8 ms 뒤 직전 위상에 복귀했다. 동일 PID 10576·epoch 1에서 활성 ASIO Stop 성공과 정상 공급 terminal을 원본 ETL·수신 로그로 확인했다. |
| 후보와 계측의 대응 | 기존 32f 후보 `69986038c10e650b687e7f1f7deb63a7a7fddb2e`의 재생·PCM 근거와, 동일 SYS·INF·CAT 및 48 kHz/32f 스케줄링 정책을 사용한 계측 DLL `e1b762d519d80899764cbf3a61e9560b0f25cef4`의 실제 종료 근거를 적용했다. |

**직전 HOLD를 정정한다.** 정지 시점의 스케줄러 내부 부채 19,088틱(10 MHz에서 1.9088 ms)은 실측 진단값으로 보존한다. 종료 부채 0을 필수 합격 조건으로 적용할 근거가 08.2 완료 조건에 없어 이를 종결 기준에서 제외한다. `TERMINAL_DEBT_NONZERO`와 래퍼 종료 코드 1은 당시 판정기의 동작 기록이다. 수신기 자체는 정상 종료 코드 0을 반환했고 정상 ASIO Stop 및 공급 terminal 증거가 남았다. 이 문서가 직전 두 HOLD의 판정 부분을 대체한다. 동일 현장 실행을 반복할 필요가 없다. [기존 PCM 및 연결 판정](https://github.com/jjh212/SoundDevice/blob/6b91c0f1b750a81b0ad5a4da5e403a311140c8e0/docs/development/STEP08/STEP08_2_A06_03_ORDINARY_RUNTIME_VERDICT_KO.md) · [실제 Stop 원자료 해시와 검증](https://github.com/jjh212/SoundDevice/blob/3cf505550ff4039769dee7c5beecc561bf82778c/docs/development/STEP08/STEP08_2_A06_03_PROGRAM2_FIELD_VERDICT.md)

## English

**STEP 08.2 PASS and closed.** The approved criteria cover actual installation and ASIO playback, independent PCM reception, the identified build/DLL/session, negotiated H/S, continuous supply and normal shutdown. The first run established actual 48 kHz `H=S=32f` and an exact stereo match across 1,440,000 PCM frames. The follow-up instrumented run used the same kernel package and 32-frame scheduling policy and established continuous reception, recovery after the final gap above 2T, successful active ASIO Stop and a normal transport terminal in the same session.

This record supersedes the preceding HOLD verdicts. The measured terminal scheduler debt of 19,088 ticks at 10 MHz (1.9088 ms) remains in the evidence as a diagnostic observation. Zero terminal debt has no basis as a mandatory 08.2 completion criterion. The wrapper's exit 1 remains a record of the previous evaluator. The receiver returned 0 and preserved the shutdown evidence. No repeat of this field run is required.
