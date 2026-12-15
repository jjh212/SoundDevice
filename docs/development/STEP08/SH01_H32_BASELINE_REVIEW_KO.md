# SH01 — 공유 H32 누적 8/8 성공 정책 확정 및 후속 고도화 기준
[English](SH01_H32_BASELINE_REVIEW.md) · [rc.5 결과](https://github.com/jjh212/SoundDevice/blob/4fdddb3e0421a13bc337e1d09865ac5c0a881ced/docs/development/STEP08/SH01_RC5_H32_44100_FIFO_RESULT_KO.md)

2026-12-16 KST · 독립 검증자. H32 P01 누적 성공 정책 승인. 최종 단일 제품/Golden 승격 아님.

## 1. rc.5 독립 판정
제품 0ba791e890bb8932166fc3f109b17d88a3dcabab, SYS 58286a47aff78c5a9ad9e79c7af1cec2873c940a82f98d4a5d995de4b4ac6d98. rc.4 대비 실제 Git 제품 소스 diff1파일 StreamEngine.cpp, 17행 삽입만(기존 내용 삭제 없음, blob3db2d1fd4c6a95cd6e04fa241489d07b9287b59c). 실제 validated nonoffload RAW PCM16 stereo44100/H29/2×116B 조건에서 기존 trace override가 FIFO0/Delay0 반환; 기존 base128/0 및 다른 조건, R3·88200/59 T/4 정책 보존. 보고서 및 비공개 CSV SH01_rc5_1cell_independent_metrics.csv 직접 대조. raw Review materialization 권한 부재로 ETL/PCM/패키지 실물 독립 재검증 불가.
동일 rc.4 앱 명시 PCM16/MATCH_FORMAT=1; B85 FIFO0/0, init/start/stop0, actual engine H/ACX H/S=29/29/29, mix float32 유지. QPC30초, P2 span29.9995134s, reported exact45629records/1323241f(관측1323009+drain232), B11/B13/B31=0, format_changes0, terminal reason3, B63 및 B67/B68 각1, peak/final debt3.3141/0ms, 적립/회수1070.1790/1070.1790ms. P01 PASS 승인. T01/T02 NOT_MEASURED(P0 대응 미입증).
최초 복구 terminal unavailable HOLD 보존, 복구 재개에서 H29 재실측/재빌드 없이 기존 드라이버 144072f/2001records exact 기능시험 PASS 보고. 복구 인정, 최초 실패 원인/loaded-memory/라우팅·우선순위 미완.
rc.4 동일 H29/PCM16 FIFO128B 실패에서 rc.5 0B 성공으로 선언 수정의 유효성 확인. Windows 내부 거부 규칙 전체 입증은 아님. RAW는 공유/독점 구별자 아님; 해당 RAW 독점 경로 영향 가능. **현재 FIFO 수정은 SDPCM_SYNTHETIC_TRACE 내부에만 존재하여 일반 제품 빌드 반영 미완.** 전체 제품에 그대로 승격 금지.

## 2. 채택 기준 및 P02~06 현황
각 행은 실제 성공 관측의 독립 제품 신원을 유지한다. rc.2 3bab03b503fd7594a49da7c5d745736a104d9a59 6조건, rc.3 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3 1조건, rc.5 0ba791e890bb8932166fc3f109b17d88a3dcabab 1조건. 3개 제품 누적8/8, 동일 최종 바이너리8/8 아님.
| Fs/actual H=S | 채택 | P2 >2T | P2 short | P2 jitter P99 ms | T12 P99 ms | receiver CPU one-core % | final debt ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|
|44100/29|rc.5|930|157|.741104|.1728|10.0558|0|
|48000/32|rc.2|1365|1625|.787533|.4424|8.19195|0|
|88200/59|rc.3|809|449|.740566|.2611|6.73846|0|
|96000/64|rc.2|1303|1583|.786533|.4419|9.64048|0|
|176400/118|rc.2|1120|1170|.777266|.4377|9.12298|0|
|192000/128|rc.2|1229|1284|.785033|.4390|8.81255|0|
|352800/235|rc.2|1373|1355|.789300|.4404|10.72920|0|
|384000/256|rc.2|1339|1328|.788133|.4389|10.83710|0|
P1/P2 >2T 누적4325/9468, P2 short8951. 위 값은 각 30초 성공 관측 합산이며 단일 실행 통계가 아니다. P01 유일 공급성능 합격 관문 유지, P02~06 측정 비교; 2T 수치를 새 합격 관문으로 삼지 않는다.

## 3. 후속 작업 경계
설계자 확정 순서: H32 완결 → 공급 안정성 고도화 → 성공 알고리즘 Golden 동결 → 적응형 T/x 및 적응형 H 연구. 현 시점은 첫 단계의 성공 증거 확보; 신규 연구 착수 아님.
다음 고도화 계획에서 (a) 실제 가상 render FIFO 계약을 trace/nontrace에서 일관되게 반영하는 최소 제품 설계 및 기존 독점/공유 영향 분리, (b) P1 공급 간격과 P2 소비 전달의 추가 간격·short·T12·CPU 비용을 분리하여 기존 원자료와 성공 코드로 원인 분석을 우선한다. 초기화 개선과 스케줄러/소비 경로 개선의 인과 혼합 금지. 현재 성공한 고정 회수/선행 예약/보호 정책 및 H32, 0.5ms, S=H 보호. 이전 ASIO/WASAPI 성공 근거 활용. 단순히 같은 성공 시험을 반복하거나 외부 부하·48/64 계열 시험을 추가하지 않는다. 실제 수정·통합 실측 범위는 별도 계획에서 승인한다. 기존 68f/독점 Golden 유지. A06-03~06 및 최종 통합·호환성·배포 검증 유지.
본 기록은 검수·성공 정책 보호 및 다음 계획의 기준 등록이다. 제품 코드 수정/추가 시험/최종 Golden 승격 지시 없음.
