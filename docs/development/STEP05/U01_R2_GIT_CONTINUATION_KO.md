# STEP 05·06·07 공급 안정화 인수
[English](U01_R2_GIT_CONTINUATION.md) | 한국어

2026-12-12 KST. 설계자 지정 드라이버 `1cc792f2c234e2e0985143571127f1b17b3d6677`에서 직접 분기한다. 회귀 커밋 `b2ee48e8`의 `product/e02` 44개 경로·Git 모드·blob이 동일함도 확인했다. 이번 분석은 지정 커밋의 소스를 기준으로 한다. C01/C02, B25 예약 보정, 이후 floor clamp는 비교 이력으로 둔다.

## 실험 인수 및 적용 판단

| 근거 | 적용 판단 |
|---|---|
| E02 R20 72프레임 기준, STEP04, R1~R3.1 | 취득·전달 계약과 지연 시 연속 완료를 피하는 보호를 보존한다. 과거 완료 직후 연속 호출 뒤의 B13은 이후 세대 미등록 B31과 발생 경계가 다르다. |
| R4~R5.4 및 sub-ms SUB01~07 | PCM 일치 외에 공급률·연속성 확인이 필수다. R5.2 기상 보상과 콜백 floor를 유지한다. SUB07은 B58을 없앴으나 공급률과 위상이 악화됐다. |
| R6.1~R6.4 | 수신 HIGH 및 인위적 추가 부하의 개선은 재현되지 않았다. R6.4 수신 스레드 실행 대기는 P1 이후 해당 추적의 P2 지연을 설명한다. |
| HQ01~04 및 통합 4모드 | 확정 52/72/480/4800프레임, 1ms 선언, 포맷, ABI, 실제 7 credits를 유지한다. 전 모드 지터·전달 기준을 적용한다. |
| U01-R2 및 이후 고도화 | 1cc792f2를 기준으로 한다. 조기 기상을 없앤 버전에서는 클럭 회복이 악화됐다. B25 단기 선별로 원인이나 지속 개선은 확정할 수 없다. |

[실험 보관 목록](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/EXPERIMENT_ARCHIVE_INDEX_KO.md) · [동결 연구](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/FROZEN_RESEARCH_INDEX_KO.md) · [통합 계획](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/FINAL_05_07_EXECUTION_PLAN_R2_KO.md)

## GitHub 자료 재계산

- **테스트 2 실패본.** 정상 회차 요약 45행 중 A52만 2T 초과 5회. 보고 간격 2.2723~2.4152ms는 2T를 105.6~248.5μs 초과했다. A52 공급률 오차는 약 −6416.14ppm. B56 추가−B55 회수는 1162.4969ms로 실측 drift보다 0.1473ms 크다. A4800은 지터 P99 0.7741ms로 공통 기준 미달이다. 설치 파일과 live endpoint 복귀는 보고됐고, 원래 GUID·라우팅 복구는 미확인이다. [시험 2 요약](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/evidence/U01_R2_S2_20261212-030647/TrialSummary.csv) · [시험 2 검증](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_AUTONOMOUS_FIELD_REVIEW_KO.md)
- **기존 테스트 3.** 지정 기준본 A52는 정확히 일치한 8,256,040프레임, 약 172초 뒤 B31에서 종료했다. 10MHz QPC로 패킷 158769의 B30→P1 1.3μs, P1→B50 50.7μs, B50→다음 B31 953.5μs를 확인했다. B50은 notify 반환 후 기록된다. P0 시각은 ReleaseBuffer 호출 전에 읽지만 성공적으로 반환한 뒤 저장한다. B01은 락 획득과 합성 슬롯 관측 이후 기록된다. 기록 부재만으로 producer 제출 지연·미호출과 콜백 진입·락·등록 경쟁을 구분할 수 없다. [시간축](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/evidence/S3_158770_timeline.csv) · [구현 전제 검수](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_C_S3_01_FEASIBILITY_KO.md)
- **R6.4 비교의 교란.** 선택된 큰 간격 네 건은 CPU 1/2에서 coarse-only 요청을 보였고 명목 간격 두 건은 CPU 10/18이어서 같은 CPU 대조가 없다. 정상 4277에도 10000 HNS 요청 뒤 fine 요청이 있었다. 기존 추출은 큰 간격 상위 네 건과 명목에 가장 가까운 두 건을 골랐다. 따라서 여섯 행으로 전환 빈도나 인과관계를 판단할 수 없다. 이 10초 추적은 180초 실패의 원본과 별개다. [6개 구간](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/evidence/U01_R2_R64_DispatchWindows.csv) · [추적 검증](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_R64_TIMER_DISPATCH_EVIDENCE_REVIEW_KO.md)

## 다음 증거 확보

기존 R6.4 ETL, 일치하는 PCM ZIP 및 설치된 xperf로 [전체 시간범위 추출](Export_R64_FullTiming.ps1)을 사용자 Windows에서 실행한다. 기존 오프라인 dumper로 0~11,000,000μs를 읽는 절차다. WPR 시작, 드라이버 설치, 빌드, PCM 재실행은 없다. Downloads 루트 ZIP이 500,000,000바이트 이하면 그대로 전달한다. 초과 시 기존 7-Zip으로 450MiB 분할본을 만들고 전체 분할본 검사 및 원 ZIP·전달 파일 해시를 기록한다. SEND로 표시된 파일과 해시 CSV를 비공개 증거 저장소에 전달한다. 전체 이벤트에는 호스트 식별정보가 포함될 수 있다. Windows 실행은 미확인이다.

기존 QPC 정렬 범위를 사용하고 온전한 신호의 전체 P1 간격에서 coarse-only, coarse→fine, fine-only, 관측 전환 없음의 분포를 비교한다. CPU별로 구분하고 미관측과 해상도 유지 확인을 구별한다. 타이머 식별자와 arm/expire 또는 callback 대응 이벤트 유무를 확인한다. 해당 이벤트가 없다면 R6.4로 드라이버 경계를 구분할 수 없다. B31은 정확한 세대의 콜백 진입 증거가 확보돼야 in-flight 대응을 검토할 수 있다. A52와 다른 모드는 arm·dispatch·등록·락 중 실제로 지연을 지배하는 경계를 좁힌 뒤 최소 변경을 선택한다. 신규 현장 시험은 적격 후보 또는 미확정 경계를 실제로 구분하는 진단이 준비된 뒤 진행한다.

1차는 설계자 지시로 생략한다. 2차는 FAIL 및 복구 HOLD다. 2차 합격 후 동일 바이너리로만 3차를 진행한다. 기존 4모드 각 180초, 보완 시험, 목표 및 안전 조건을 적용한다. 이번 제출은 제품 변경, 빌드, 실측 결과 및 독립 승인을 포함하지 않는다. [현행 관문](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md)
