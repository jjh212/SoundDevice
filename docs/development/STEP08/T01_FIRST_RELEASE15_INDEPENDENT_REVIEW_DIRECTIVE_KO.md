# STEP08 — FirstRelease15 정상 공급 성공 기반 보존 및 T01 공급 전환 검증 지시
[English](T01_FIRST_RELEASE15_INDEPENDENT_REVIEW_DIRECTIVE.md)

2026-12-13 KST. 인수 HEAD 3358d2edcc5d889ae2d009ba7f09e3a71ac39e68. [실측 결과](T01_FIRST_RELEASE15_FIELD_RESULT_KO.md), [목적함수 중심 개정 지시](T01_STARTUP_OWNERSHIP15_INDEPENDENT_DIRECTIVE_KO.md), [STEP08 전체 지시](DIRECTIVE_KO.md).

## 목적함수 및 판정
실제 Windows 공유 재생의 최종 PCM을 자동 무손실 취득하고 선택 주파수의 68f 기준 매핑으로 공급하며 실제 재생/포맷 전환에 정상 대응한다. STEP08은 기존 성공 알고리즘의 실사용 호환성 완결이다.
FirstRelease15의 48kHz68f 최초 준비부터 정상 공급 및 P01 epoch PASS 인정. 성공 제품 후보 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 보존. 전체 T01은 전환 및 최종 혼합 경계 미입증으로 미완결, T02 보류. 초기 유효 PCM 누락 여부는 미확증이며 등록된 PCM 전체 일치와 구분한다.

## 독립 확인
Run20261213-230646_dd9064c3 등록 원본 Results.txt, Epochs.csv, epoch_1/Results.txt, PacketMapping.csv, Clock.csv, DelayMetrics.csv, SourceLifecycleStatus.txt 및 파생 FirstReleaseTimeline.csv 직접 확인. 15초, 1 epoch/1 PASS/0 실패, preparation confirmed1, requester_failed0, format notices0. P1/P2 각각22842 records/1553256 frames 일치, 오류0, 준비832660/관측719984/drain612 frames, 전 범위68f, B11/B13/B31=0, terminal2. 최초 미등록 interval B32 1회, 최초 accepted packet1/seq0. SourceLifecycleStatus727 rows/330 observation/source_ids1/loss0/malformed0/discontinuity0. 보고상 단일 RUN 및 두 세션 활성, marker/RMS는 최종 혼합 보조 증거. Clock mean P1/P2 1.41667848305/1.4166777274ms, ppm−8.34090354218/−7.80751659291, P99 jitter0.743833333333/0.834033333333ms, max1.29833333333/1.53013333333ms, phase pp2.55626666667/2.59816666667ms, >2T0/1, unrecovered0/0. T12 P50/P99/max0.0451/0.4632/0.7829ms. P0 없는 T01/T02 지연 미측정.
제품 비교 SingleHost692245fc303cdd19f46dd5c038520330d9c33d12→3f0e864c160ef55df78dc6bc2cd0c86dd001ec16: PcmDelivery.cpp/.h 및 관측기1개만 변경. PcmPublish L852–882의 제한된 최초 미등록 interval 분기 확인: one-shot, fresh two slots, gen1 valid full packet, sole online running source, 보호/fault/EOS 없음 및 consumer accepted0 조건, slot0 읽기/발행 없이 정상 renderer 순서에 맞춰 nextPacket 진행. 기존 유효 slot0 취득을 대체하는 무조건 skip이 아니나 실제 slot0 유효 PCM 부재 자체는 미입증이다. 이 한계를 유지하고 실제 유효 PCM 누락 증거가 있을 경우만 관련 결함 수정. 별도 KS/ACX 전수 규명이나 B32 제거 작업으로 회귀하지 않는다.
전체 raw/ETL/P2.bin/Review 및 실제 Windows 빌드·서명·복구는 직접 재검증하지 않았다. 원자료 무결성 및 byte-level 일치는 구현자 보고에 귀속. 독점 회귀 미실행.

## 계속 구현 지시
1. FirstRelease15 성공 소스 및 signed SYS 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC, 기존 실행기/측정기 활용. 실제 결함 증거 없는 제품 수정, 동일48kHz 성공 반복, B31/B32 독립 연구, 별도 P02~06 고도화 금지. 제품 변경 불필요 시 기존 서명 패키지 재사용.
2. 다음 15초 실험의 목적은 선택 주파수별 자동 선행 준비와 실제 정상 공급→정상 공급 전환 확인이다. 기존 6단계 그대로, 설계자 주파수/비트 심도 자유 선택 및 변경, 재생 타이밍/횟수/순서 강제 금지. 측정 중 실제 변경이 발생하도록 자유 변경 가능함을 안내하며 추가 입력 요구 금지. 62/68/125/136/250/272/500/544f 매핑, P01 100%, 실제 협상/전환/복귀 및 디지털 전환 결함을 기존 계측으로 확인. 실제 발생하지 않은 전환은 미검증으로 기록. 전수 조합 반복 시험을 추가하지 않는다.
3. 실제 YouTube 최종 혼합 PCM 여부를 기존 자료와 다음 실측에서 확보 가능한 객관적 증거로 확인한다. 필요 시 최소한의 기존 계측 활용. session 활성/marker/RMS만으로 Chrome 기여 확증 금지. 사용자 추가 재생 조작이나 별도 믹서 개발 금지. 초기 미등록 구간은 기록 유지, 실제 유효 PCM 누락을 숨기지 않는다. 내부 소유권 전수 해명을 별도 선행 관문으로 만들지 않는다.
4. 정상 공급 및 전환 해결 후 기존180초 정식 T01 검증으로 진행, 완료 결과에 따라 T02 착수. 기존 독점 및 공유 호환성 보존, P02~06 측정·비교만 수행. 8개 시나리오 목적함수 유지. 필요한 수정/자체검수/실측/복구만 계속하고 중간 승인용 보고 추가 금지.
5. 실제 결과를 한영 Git에 등록 후 제목·고정 링크 제출. 검증자는 제품/실행기/측정기 소스를 변경하지 않았다.
