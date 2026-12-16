# A06-03 ASIO 48 kHz 32f 현장 시간축 회복 검증요청서

[English](STEP08_A06_03_ASIO_48K_PREFERRED_32_RECOVERY_REVIEW_REQUEST.md)

**32f 연결 PASS · 30초 캡처 PASS · 공급 안정성 REVIEW_REQUIRED 유지 요청.** 지정 푸바 실행 `20261216-223318_b150f507`은 48 kHz 최소·권장값 32f 보고, 실제 `createBuffers(32)` 성공 및 한 epoch에서 `H=S=32f` P2 45,000개와 스테레오 32-bit PCM 1,440,000프레임을 입증했다. 캡처는 `COMPLETE_WINDOW`로 종료했다. 공급 시간축은 대부분 회복했으나 A04와 같은 내부 종료 부채 확인까지는 근거가 부족하다. 큰 H 재협상 검증을 개시할 명확한 불안정 근거는 확인되지 않았다. [독립 현장 판정](https://github.com/jjh212/SoundDevice/blob/f4f75f1f1750ed0427250c38418a7fe182766a06/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_INDEPENDENT_REVIEW_KO.md) · [현장 실행기](https://github.com/jjh212/SoundDevice/commit/7580feda8fd70be7cd72b21c87e63838822fcc30)

## 원자료 재계산

공통 QPC 10 MHz와 실제 `T=32/48000`을 사용했다. `간격 > 2T`와 `위상 편차 > 2T`는 별개다. 위상 편차는 각 경계의 첫 기록부터 해당 기록까지 QPC 경과 시간에서 같은 프레임 구간의 명목 시간을 뺀 값이다. 각 초과 간격의 회복은 해당 간격 직전 위상 이하로 처음 돌아온 후속 기록으로 계산했다. 회복 창은 겹칠 수 있으므로 사건별 회복 시간은 합산하지 않았다. [분석 코드·요약·경계별 440행 이벤트 표](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)

| 지표 | P1 | P2 |
| --- | ---: | ---: |
| 인접 간격 수 | 44,999 | 44,999 |
| 2T(1.3333 ms) 초과 간격 | 203 | 237 |
| 최대 인접 간격 | 2.0310 ms | 2.0635 ms |
| 최대 위상 편차 | +38.9614 ms | +38.9615 ms |
| 위상 편차가 2T를 넘은 최장 연속 표본 구간 | 1,754.6731 ms | 1,754.6757 ms |
| 마지막 기록의 위상 편차 | +0.9453 ms | +0.9646 ms |
| 초과 직전 위상으로 복귀 관측 | 201/203 | 236/237 |
| 복귀가 관측된 사건의 최장 회복 시간 | 1,073.8398 ms | 1,073.7713 ms |
| 기록상 실효 fps | 47,998.4876 | 47,998.4567 |

위상 편차는 두 경계 모두 시작 약 25.763초에 최대였고, 창 끝까지 각각 38.0161 ms와 37.9969 ms 줄었다. 복귀를 관측하지 못한 P1 두 건과 P2 한 건은 마지막 1.1423~2.4982 ms에 발생했다. 창 끝의 직전 위상 대비 편차는 P1 +1.2048/+0.4961 ms, P2 +1.2296 ms였다. 이후 회복 여부는 관측 범위 밖이다. 2T 초과는 같은 레코드에서 양쪽 198건, P1만 5건, P2만 39건이었다. P2만 초과한 순간에는 P2−P1 관측 간격이 0.0007~0.3996 ms 늘었다. 이 차이는 수신 시각 변동을 보여주며 세부 원인 귀속은 미확인이다. [이벤트별 재계산](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)

## A04 승인 근거와 적용 범위

A04의 승인된 48 kHz/32f 적응형 시험은 P1/P2 2T 초과 109/131건이 있어도, 합성 기준 PCM 전량 일치, 정상 종료, 공급률 99.99984% 회복과 실측 내부 종료 부채 0을 종합해 P01을 통과했다. 후속 v1.1.0 rc.6의 48 kHz 사례는 PCM과 terminal이 통과했어도 내부 종료 부채가 +0.1629 ms로 관측돼 시간축 회복 HOLD였다. 따라서 2T 초과 횟수를 단독 합격 기준으로 삼지 않으며, 캡처 완료와 내부 부채 소진 근거를 각각 확인한다. 호스트, 빌드 및 측정 창이 달라 A04와 A06-03의 횟수 차이로 성능 회귀를 단정할 수 없다. [A04 독립 승인](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md) · [A04 경계별 수치](https://github.com/jjh212/SoundDevice/blob/82ae9c3264082fd7357948de05d23b8fb6509a7d/docs/development/ASIO/A04_SH_ADAPTIVE30_RESULT_KO.md) · [rc.6 실측](https://github.com/jjh212/SoundDevice/blob/f7481d59d7f8b3c7143e3ba1068fa98d3c4a978e/docs/development/ASIO/A04_V11_RC6_BOUNDED_PREVENTIVE_WAKE_RESULT_KO.md) · [v1.1.0 종결 판정](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md)

이번 기록은 32f 연속 전달과 관측 창 내 시간축 회복을 뒷받침한다. 별도 P1 원본 PCM, 스케줄러 내부 종료 부채, 앱 정지 후 마지막 초과 구간은 이 자료에서 미측정이다. `COMPLETE_WINDOW`는 수신 창 완료다. **안정성은 REVIEW_REQUIRED를 유지하고 큰 H 재협상은 개시하지 않는 것으로 독립 재판정을 요청한다.** 동일 현장 시험과 재협상은 실행하지 않았다. [원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/5e7738b433bf1f888b21dea36592eabea839c347/step08/a06-03/preferred32/results/20261216-223318_b150f507) · [파생 분석](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)

## 보존 및 재현

비공개 Git 원본 8개를 고정 커밋에서 가져와 로컬 원본과 Git blob을 대조했다. 분석기는 8개 blob을 검사하고 파일별 바이트 수와 SHA-256을 기록한다. 두 번의 오프라인 재계산에서 요약 JSON과 이벤트 CSV의 SHA-256이 각각 일치했다. 승인된 계정은 비공개 Git에서 `Audit_A0603Preferred32Recovery.py <원자료 폴더> <출력 폴더>`를 Python 3.12로 실행해 재현할 수 있다. [비공개 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/5e7738b433bf1f888b21dea36592eabea839c347/step08/a06-03/preferred32/results/20261216-223318_b150f507) · [비공개 분석 코드 및 결과](https://github.com/jjh212/SoundDevice-Evidence/tree/a6b96e7c31c608f9e8acde84da5f1037226b1751/step08/a06-03/preferred32/analysis/20261216-223318_b150f507)
