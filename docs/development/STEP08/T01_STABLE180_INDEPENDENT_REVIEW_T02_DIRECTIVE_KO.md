# STEP08 — T01 Stable180 독립 검증 및 T02 계속 진행 지시서
[English](T01_STABLE180_INDEPENDENT_REVIEW_T02_DIRECTIVE.md)

2026-12-13 KST. 인수 HEAD 37968643a0436709c0dce5ae82e69bfb7ed04244. [실측 보고서](T01_STABLE180_FIELD_RESULT_KO.md), [통합 실험 승인](T01_LIVE180_STABILITY_APPROVAL_KO.md), [전체 STEP08 지시서](DIRECTIVE_KO.md). Run 20261213-182548_9dd50661.

## 1. 독립 판정
**T01 관측 범위의 Windows 공유 취득/PCM 무손실 및 실제 포맷 변경·복귀 호환성 PASS. T02 계속 진행 승인.** 68f 설계 규격의 공유 적용은 미달/OPEN이며 전체 STEP08 합격이 아니다. 이전 B31 실패 이력은 보존한다.

- GitHub에 등록된 12개 epoch Results.txt를 직접 대조·합산: P01 12/12, 17,551 records, 22,789,848 matched frames(관측 22,789,368 + drain 480은 보고서 구분), modified/missing/extra/metadata/sequence/ETW loss/malformed/boundary malformed/B11/B13/B31 모두 0. Chrome target route evidence 12/12. 11 source terminal reason3, 최종 reason2. 전체 Results.txt의 180000ms DEADLINE, failed_attempts=0, cleanup_unconfirmed=0을 확인. 원본의 PASS_EPOCHS_PENDING_TRANSITION_REVIEW는 보존한다. FormatTransitions.csv에서 실제 포맷 변화 11회, 양측 P01=1, intervening_attempts=0 확인; 11회 복귀. 전환별 미취득 구간이 존재하며 이를 무손실 연속 단일 스트림이라고 주장하지 않는다.
- EpochMetrics.csv 및 IndependentP1P2Audit.csv 대조: 실제 유효 16/24/32bit, 44.1/48/176.4/192/384kHz의 시험된 조합에서 성공. 미시험 88.2/96/352.8 및 다른 조합은 이번 결과로 보장하지 않는다. 실제 P1/P2 >2T 0, 최대 P1/P2 위상 P-P 1.3814/1.6202ms, 최대 절대 ppm 36.9235/75.2102(짧은 epoch), 최대 지터 P99 0.7958/0.8681ms, T12 P99 최대 0.4724ms, T12 MAX 0.9114ms. P0 부재 T01/T02 지연 미측정. 기존 180초 독점 기준과 동일 조건 비교 아님.
- FormatTransitions.csv 재집계: P2 공급 공백 평균 413.5366ms(365.771~498.388), 통지→새 P2 평균 398.3397ms(351.509~485.519), 이전 마지막 P2−통지 평균 -15.1969ms(-20.0513~-10.4553), 새 ARM→첫 P2 평균 6.7995ms(0.9454~10.5347). 실제 STOP/START 및 통지 경계 차이 보존. 보고서 단계 분해상 ARM 이전 약 98%이나 OS·앱 및 관측기 재연결 비용 포함; 드라이버 고유 전환 지연 단정 금지.
- 12개 PopTickEdgeSummary.csv 96행 및 PopTickTransitions.csv 22행 직접 대조: 후보 0, impulse 0, threshold 0.15, edge max_delta 최대 0.0133311; 전환별 채널 경계 delta P1/P2 22/22 동일, 최대 0.0634178. 기존 검출법과 관측된 PCM에 한해 추가 디지털 팝/틱 증거 없음. 미취득 구간·아날로그 DAC·청감 무소음은 입증 아님.
- 제품 후보 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0, 관측기 cbb1cd743b473cbc26933f0f6407e9a2b0736715 / blob e496665141b334041288f35b5906bda86aaf6e8a, 실행기 9196a51e813d44f26d2b0c06d5fba8483f55397f. 제품 바이너리 재사용 및 복구 PCM 144072/144072 PASS는 구현자 보고. 관측기 실제 deadline 확인, mock 검수 보고. 실제 ESC/무PCM/실패 지속은 이번 실행 미검증. 이전 32/48 B31 실패는 미재현이지 원인 제거 입증 아님.

## 2. 계속 진행 및 OPEN 과제
1. 관측기 NO_PCM 허위 표시: 소스 581행 now-uint64_t(get64(p->last))의 unsigned underflow 가능을 직접 확인했다. last>now일 때 음수/underflow가 발생하지 않도록 일관된 snapshot 또는 now>=last 확인으로 수정한다. 표시 19회 전체 원인 확정은 아님. 실제 공급 실패와 구분한다.
2. 정상 전환 시 불필요한 backoff/worker teardown/startup/상태 polling 지연을 줄일 수 있는 부분만 개선 검토하고 실제 측정으로 비교한다. 오류 재시도 안전 backoff 및 정리 불확실 시 중복 ARM 금지 보존. 제품 알고리즘 교체 금지. 별도 임의 지연 합격 한도 없음.
3. 공유모드 10ms(48k=480f) vs 설계 68f 기준(1.416667ms)은 중요한 OPEN. Windows Audio Engine/ACX 실제 협상 및 지원 계약을 기존 코드/증거에서 추적하고 실제 가능한 저지연 경로를 판단한다. 68f 달성으로 표기하거나 PCM 변환·OS 정책 강제로 맞추지 않는다. STEP08 완료 전 원인, 해결 가능성 및 설계 요구 충족 여부 명시. T01 성공 자료를 보존하고 불필요한 전수 재시험 금지.
4. 기존 B31 실패 원인 미확정 유지; 재발 시 해당 제출/slot/generation 경계 직접 진단 및 최소 수정. 실제 수정 시 기존 성공 경로 회귀 확인. 7-Zip 전용 확정 실행기 및 헌법 적용. 새 제품 빌드/서명은 실제 제품 수정 필요한 경우만.

## 3. T02 — DJMAX 앱 공유
T02를 다음 시험으로 진행한다. 기존 승인 8개 시나리오 유지. Windows 기본 출력은 별도 물리 DAC, DJMAX에서 Sound Device 직접 지정, 독점 OFF 및 실제 앱 공유 취득/경로 확인. 지원되는 비보호 앱 환경에서만 수행하며 테스트 서명 상태의 안티치트 제한을 우회하지 않는다. 허용되지 않으면 앱 미검증 사유와 허용된 동등 경로 증거를 분리한다. 기존 Stable180 구조와 성공 제품 후보 재사용, 필요한 관측기 수정만 반영. 준비 무제한, 재생 유무와 무관 독립 180초, ESC 부분 보존, 자유 재생/정지/재개·포맷 변경, 안전한 자동 재연결. 실제 활성 epoch P01 100% 및 정상 복귀 필수, P02~P06 및 P1/P2 전환시간·팝/틱 귀속 측정. 10ms 공유 협상 및 계측 비용을 명시하고 정상 전환 성능 개선 여부를 같은 관측으로 확인한다. 측정기 자체검수 우선, 별도 추가 승인·신규 수치 관문·설계자 반복 실행 요구 없음. 실패 기록을 보존하고 실제 결함만 수정한다.

## 4. 검증 범위와 제출
이번 독립 검토는 GitHub 원본 텍스트 측정 파일/파생 CSV 및 관측기 소스에 대한 직접 대조·재집계다. 원본 ZIP/ETL/P2.bin/실행 바이너리 자체의 독립 해시·PCM 재디코딩은 하지 않았다. 구현자가 보고한 아카이브 및 raw binary scan 결과는 보고서에 귀속한다. 실제 ACX share flag 미측정, 출력 역할/재부팅 요구 해소/로드 메모리 신원 입증 한계 유지. 제품 소스 변경 없음. 다음 결과는 한영 GitHub 보고서, 실제 변경 SHA, 측정·실패·복구 증거 및 고정 링크로 제출한다. 원음·개인정보 공개 금지.
