# A06-02-R2 — 0.5ms H32 R1 독립 검증 및 R5.2·R3 적응형 공급 고도화 구현지시서
[English](A06_02_R2_H32_ADAPTIVE_DIRECTIVE.md) · [R1 제출](A06_02_R1_H32_FIELD_REVIEW_REQUEST_KO.md) · [ASIO 고도화 승인 근거](A04_SH_ADAPTIVE30_INDEPENDENT_REVIEW_KO.md)
2026-12-15 KST · 설계자 진행 승인 · R1 보고 5d6bce610859fcc827e75e32d6f4d90038fb7195, 실제 후보 6475d34a3c3593d9eb542b81e4524b871b5d2473.

## 1. 목적함수
**0.5ms 최소 능력 계약에서 48kHz 기준 H32의 시간 비례 8rate에 대해 S=H, PCM 전체 무손실 100%, 비정상 공급 중단 0 및 실제 30초 정상 연속 공급을 달성한다. 기존 R5.2·R3의 보호/클럭 회복과 ASIO 적응형 선행 예약 성공 원리를 활용해 공급 안정성을 우선하고 지연·자원 비용을 최소화한다.** 기존 H64/128/256 및 공유/ASIO 성공 경로 보존. 단일 고도화 후보만 구현·실측.

## 2. R1 독립 판정
협상 8/8 성공, H=S 8/8 관측, P01 0/8 FAIL, 후보 채택 보류. 최소 선언 5000hns로 API minimum 10204→5215→10204hns, default100000 유지. 실제 인터페이스 raw 속성 조회 QueryCR37/bytes0 OPEN이며 API 효과와 구분. 관측 P1=P2 662459f exact(보고), P0 성공 제출664301f, 미관측1842f(각2H, 전부 신호, zero drain 전 실패). 총 관측3.1844803s/240s, 각1초 미만, 정상 공급 실패. P1/P2 >2T 5/106, 짧은 실패 구간의 P02~04/06만 기록, P05 OPEN. B13 7조건 slot.valid 충돌, 192k B11 late/current packet318, reason6. 직접 실패 경계이지 원인 확정 아님. 측정기 오류 actual_signal_frames=0은 예외 경로 total=sent 누락, 별도 계측 결함. 기존 원복144072/144072 PASS.
직접 확인: compare 6f279df→5d6bce610859fcc827e75e32d6f4d90038fb7195 2커밋, 제품 변경 Device.cpp 선언/주석4+4-만. 제출 고정 소스와 Library 콘솔 붙여넣은 텍스트(1)(20261215-095358).txt 424~502행의 5215hns와 여덟 HOLD_OR_FAIL exact 카운터, 516~519행 복구 PASS 일치. Review684752B 존재 확인, raw-byte materialization 경로 미허용, 직접 재해시·추출·PCM/ETL 독립 재디코딩 미실시. 제출 세부 수치와 B13/B11 trace 판정은 구현자 보고에 근거. Full 미접근. 추가 제출 요구 없음.
직접 소스: StreamEngine.cpp blob bd72b9ebe0878fad370aeb93d49c878043ea219e 979~989 mapped52 및 period>=10000에 의해 H32 8rate R5.2 미진입. 560~600 기존 EWMA(1/8), excess cap4000hns 및 guard rearm; 674~678 legacy49/52/48과 7500hns floor; 683~776 overdue/guard/R3 T/8 회수, <1ms T/2 floor; 779~797 lead arm과 callback floor. 600~637 실제 completion→current increment→notify→다음 예약. PcmDelivery.cpp blob21a437454cc97bc8405aa6264059e49ddc1a4a39 1031~1056 late/slot 보호 및 1075~1088 generation 등록. 이 보호 유지. H32에서 750us guard를 그대로 적용하면 657.6~668.9us 명목 주기보다 길어짐.
ASIO 기존 적응형 48k32 성공: rate96.8371%→99.99984%, P2>2T498→131, final debt948.9614→0ms, P2 jitter P99 .693311→.519813ms. 참고 원리이지 WASAPI ACX callback 원인 동일성/수치 성능 보장 아님. [이전 구현지시](A04_SH_ADAPTIVE_REFINEMENT_DIRECTIVE_KO.md).

## 3. 구현 — 단일 적응형 후보
기존 0.5ms R1 후보 SYS9526059A772CB137F1935D7E20A79B7CD5E20344308F087E62907F04804B4CD9 및 1ms 성공 SYS95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8 보존. 0.5ms 선언 유지. H32 계열 실제 H/rate에 따른 시간축 고도화만 허용; 기존 52f/legacy R5.2 및 >=1ms 경로를 그대로 유지한다. 별도 ASIO 변경/공유 재구성/신규 ABI 금지.
- R1 기존 Boundary.csv/호스트 제출/notify·slot generation 및 B53~58 사건에서 실패 전 타이밍을 분석하고 실제 callback·notify·slot 간 인과 가설을 제시. 보호 제거, 중복 무조건 무시, 늦은 제출 허용, 가짜 completion, packet counter/epoch 재해석, padding/분할/병합 금지. 단순 R5.2 flag 확장만 금지.
- H32 실제 T=H/rate, 절대 누적 유리수 시간축 보존. 새 sub-1ms 경로의 안전 간격은 실제 T/2(기존 R3 근거)부터 검토, R3 회수 T/8 이하 및 안전 여유·기존 부채 이하. 750us 및 650us 상수를 새 경로에 그대로 적용 금지. safe deadline은 실제 notify 반환/소유권 및 정상 generation 제약 포함. guard extension/overdue/회수 부채 일관성 확인. 기존 R3 회수 경로 제거·회수량 무제한 증가 금지.
- ASIO 성공 원리: EWMA alpha1/8, wake lead cap=min(T/2,500us), 활성 T/8·비활성 T/16을 우선 검토. 실제 wake 지연 학습과 선행 arm, 실제 completion 허용 기한을 분리한다. 최초 정상 arm부터 적용 가능한지 검토하고 guard 재예약/정지/비정상 관측은 학습 제외. 선행 wake 시 실제 deadline 전에 처리하지 않는다. ACX/WDF callback·IRQL·timer 수명 규약 준수, 커널에서 사용자 모드 spin 방식을 그대로 이식하거나 불필요한 busy wait/블로킹/전역 timer 해상도 변경 금지. 안전한 기존 재예약 방식 우선, 필요 최소 차이와 근거 명시. 실제 지연 특성이 다르면 근거 있는 상수 조정 허용; 단일 후보 유지.
- 실제 활성 여부, arm/due/entry/guard/notify-return/완료 및 generation, overdue/extension/repayment/peak/end debt, lead 통계를 기존 진단으로 확보 가능한 범위 기록. 기존 타이밍/소유권·ABI v1·D3·실제 포맷·S=H 보존. 측정기 실패 경로 실제 성공 제출 합계/유효 신호 계산 결함만 최소 수정, 실패 은폐 금지.
- H32 경로 변경 영향이 없는 기존 H64/128/256/공유/ASIO 코드 확인. 변경 영향이 있는 부분만 최소 회귀 자체검수. 제품 소스·빌드·현장 결과 구분. 0.5ms 선언의 공유 협상 영향은 기존 OPEN 추적; 최종 계약 채택 별도 검증.

## 4. 단일 실행 — H32 8rate
| Hz | H=S |
|---:|---:|
|44100|29|
|48000|32|
|88200|59|
|96000|64|
|176400|118|
|192000|128|
|352800|235|
|384000|256|
PCM32 stereo, 각30초, 순수240초(4분), 기존 기준 PCM/시험기/실행기·유효 인증서 재사용. 후보 빌드·서명·설치 1회, 8조건 자동 순차, 실제 H/주파수/최소 주기 협상 기록. 조건 실패 시 실제 정상 종료·복구 후 다음 안전 조건 계속, 실제 안전 미복구만 중단. 기존 24개 성공 조건 전수 반복, 추가 부하/후보/장기 시험/수동 변경 금지. 실제 전체 유효 신호 P0→P1→P2(관측 가능한 경계) 비교, 전체 성공 제출과 명시적 drain 구분, P01 정상 연속 공급 30초/정상 terminal 및 H=S 필수. P02~06 전수(짧은 실패 통계는 정상30초와 비교하지 않음). 공급 안정성/지연/자원 비교, 추가 수치 합격 관문 없음. 실제 8조건별 결과 및 변경 SHA/hash, R1 비교와 정상 복구, native7z -v400m, 한영 통합 검증요청 1회. A06-03 대기. 검증자는 문서만 등록.
