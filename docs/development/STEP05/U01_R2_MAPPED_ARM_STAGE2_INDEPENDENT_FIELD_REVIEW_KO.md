# STEP05·06·07 — MappedArm 2차 독립 검증 및 공급 성능 재고도화 지시
[English](U01_R2_MAPPED_ARM_STAGE2_INDEPENDENT_FIELD_REVIEW.md)

2026-12-12 KST. [제출](U01_R2_MAPPED_ARM_STAGE2_FIELD_RESULT_KO.md) @ 079569d09b53744a80241e98c6aa0327184bc035. 2차 FAIL. 3차 및 STEP08 금지. 기준 1cc792f2, 후보 e2a0cb67. 설계자 승인 d321c47b, 기존 일괄 권한 c2e596286 유지.

## 독립 검증 범위와 결과
설계자 제공 7z.001/002 결합·ZIP 복원 후 591294222 bytes, SHA256 F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061 직접 확인. ZIP 1014 고유 항목, manifest 제외 1013개 모두 실제 길이/SHA256 대조 일치. 원자료는 공개 Git에 올리지 않는다. RunStatus 후보/시험기 신원 및 build/sign false 확인. 45 normal/3 controls, 수집 140.7753128초 보완. PCM/Integrity 45/45, Continuity 44/45, ValidBits 16/24/32 각각 13/16/16행. 기존 tester f9db0a61의 sampleFrame 및 PcmContract Record ABI(96 bytes+관측 QPC 8)를 직접 읽고 전 45 P2.bin의 header(버전/길이/session/rate/format/프레임/sequence/first_frame 등)와 payload를 독립 비교: 358971 records, 55641739 frames 전수 정확(55426500 신호+215239 zero tail). RecoveryPCM 2001 records, 144072 frames 정확(144000 신호+72 tail). Results.txt 오류 카운터 0. P1 ETL 독립 decode 미수행; P1/P2 동일성은 기존 시험기 결과에 근거. 디지털 정확성 합격.
P2_observations.csv의 신호 전량 포함 record P1 QPC를 직접 재계산했다. 52/72/480/4800의 P99/max jitter(ms) 각각 .4861666667/1.1457666667, .5015/1.0132, .5626/1.0836, .6777/.8548. >2T 3/0/0/0. A52 후행 seq 90720/107748/116283, 간격 2.2093/2.2250/2.2291ms. 공급률 오차 -.4172267ppm, phase p-p 5.1173ms, drift .0751ms, B56 967.1536ms/B55 966.9345ms 차이 .2191ms. R5.2 부채 회복 유지. 세 긴 간격 내부에 B58 관측 없음; B54는 후행 P1 이후 각각 0.0517/0.0074/0.0424ms에 관측. 따라서 B54 선행 원인 또는 B58 제거 효과를 주장할 수 없다. 이번 trace에는 직접 arm/expiry 전수 타임스탬프가 없어 Windows 내부 지연 원인 미확정.
모든 A4 PerformanceProposal exceeded. Ultra 목표 T01 P99, T12 3개, T02 P99/max, jitter P99/max, phase 및 공급 연속성 미달. A72 T01 max 4.4699 및 jitter max 1.0132, A480 max 1.0836, A4800 P99 .6777 미달. 기준의 별도 실행 A52 >2T 1건 대비 3건; A52 경로는 후보가 의도적으로 보존하므로 이것만으로 non-Ultra 변경의 인과를 단정하지 않는다. 비울트라 기준/후보 지터 P99/max: A72 .5011/.9531→.5015/1.0132, A480 .5929/1.0427→.5626/1.0836, A4800 .6299/1.1022→.6777/.8548. 혼합 개선/회귀, 우위 미입증. B39/C01은 단기 screening. 고부하 B31 미해결. 성능 불합격.

## 기능 복구 독립 판정
RunStatus 및 실제 archive의 FunctionalRecoveryEvidence/BeforeFunctionalSettings/RestoredFunctionalSettings/AfterFunctionalPCM_Identity 확인. 승인 rollback SYS/INF hash 및 oem104.inf, Running, 동일 ROOT/MEDIA/0002, 기본 세 역할 ID 및 DeviceFormat bytes 일치, recovery PCM 전수 일치 및 terminal 5/3, 후보/복구 GUID 변경 기록 보존. 기능 핵심 복구 증거 적합. 앱 실제 라우팅과 독점 우선순위 미측정이므로 전체 계약 PASS는 아님. 설계자의 외부 부하/장치 설정 입력 생략 지시를 존중하며 추가 현장 검사 또는 복구 반복 설치를 요구하지 않는다. 과거 GUID 복원 주장 금지. 필수 미검증 사항은 별도 기록하고 기존 설계자 승인 범위 및 안전 gate 유지.

## 구현자 계속 진행
1. e2a0cb67 및 원자료 동결 보존. 동일 후보 반복 2차 금지. 기준 1cc792f2를 대조 및 재고도화 기반으로 삼고 non-Ultra mapped-arm 변경은 개선 가설로만 보존한다. 새 후보에 유지할 기술은 목표별 근거로 결정; 기존 성공 R5.2/1ms/40 표현/32 매핑/ABI/보호 조건 변경 금지.
2. 기존 A52 3개 긴 간격과 R6.4 arm→expiry→P1 자료의 시간축을 우선 대조하여 예약 오차/만료 지연/처리 지연을 분리하고, B54/B58 후행 관측을 원인으로 오인하지 않는다. A52 instantaneous 공급과 phase, T01/T12/T02 지표를 동시에 검토한다. 비울트라 A72/A480 max jitter 및 A4800 P99와 기존 지연 목표를 함께 개선한다. 근거 없는 guard/lead/timeout/타이머 해상도 변경 및 기존 실패 clamp 금지. B31은 기존 증거로 분석하되 무조건 대기·미등록/stale PCM 수용 금지.
3. 기존 자료 우선으로 최소 수정 단일 통합 후보를 준비하여 기존 일괄 수행 권한으로 자체 검증, 필요한 증분 빌드 및 기존 인증서 서명, 안전조건 충족 후 2차 일괄 수행. 목표: PCM 100%, 2T 초과/공급 중단/오류 0, 기존 mode별 jitter/clock/phase/T01/T12/T02 및 자원 기준 전부 유지. 불필요한 새로운 시험기/중간 승인/반복 현장 실행 금지. 1차 생략. 2차 독립 PASS 및 명시 승인 후 동일 바이너리 3차. 결과 및 증거 해시 한영 보고. 검증자는 제품/시험기/실행기 수정하지 않는다.
