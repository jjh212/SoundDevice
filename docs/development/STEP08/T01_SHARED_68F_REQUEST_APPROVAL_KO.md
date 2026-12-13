# STEP08 — T01 공유 68f 협상 결과 독립 검증 및 저지연 요청 실측 승인
[English](T01_SHARED_68F_REQUEST_APPROVAL.md)

2026-12-13 KST. 인수 HEAD 8ac03165114c7f568e62f8619417a22459114c0a. [실측 보고](T01_SHARED_68F_PROBE_RESULT_KO.md), [직전 승인](T01_SHARED_68F_SOURCE_AUDIT_APPROVAL_KO.md), [68f 정합화 지시](T01_SHARED_68F_CONFORMANCE_DIRECTIVE_KO.md).

## 판정
조회된 공유 엔진 capability에서 8개 목표 모두 legal 확인. 48kHz min48/fundamental1/max480/default480/current480, target68. 기존 제품 변경 없이 합법적 IAudioClient3 요청의 통제 실측을 승인한다. 요청 성공 및 실제 P1/P2 68f는 아직 미입증. T01 규격 미달 및 T02 보류 유지.

## 직접 검토
Run 20261213-190045_8c8c29eb의 CapabilityByRate.csv, EpochSummary.csv, original/Results.txt를 직접 확인. min/target/current (Hz): 44100 45/62/441, 48000 48/68/480, 88200 89/125/882, 96000 96/136/960, 176400 177/250/1764, 192000 192/272/1920, 352800 353/500/3528, 384000 384/544/3840. fundamental=1 전체, 현재 10ms 전체, 171 current snapshots, 151 same-rate queries within P2 spans. DEADLINE 180000ms, 24/24 P01, failed_attempts=0, 23 notices. 보고된 23 전환 복귀, 26,828,868 frames/17,085 records, P1/P2 >2T=0, 팝/틱 후보0 및 복구 결과는 보존. 실제 32 유효비트 미관측, 이전 성공 이력 유지. KS property 읽기 성공이나 exact interface identity 미확정; prefix 차이 정황만으로 확정하지 않음. 실제 Chrome 초기화 인자/lock 여부 및 property 적용 시점 미입증.

## 실험 승인
- 기존 서명 후보 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0 및 성공 공급 알고리즘 유지. 제품 수정/재빌드/재서명 없음.
- 먼저 48kHz에서 실제 mix format 및 지원 범위를 조회하고, 독립 통제 시험용 공유 render client의 IAudioClient3::InitializeSharedAudioStream에서 68f를 합법적으로 요청한다. 실제 HRESULT, Start/Stop, current engine period, P1/P2 실제 packet/frame/시각, P01~P06을 기록한다. 실제 비보호 식별 가능한 시험 PCM만 사용하고 측정기/시험용 스트림을 제품 기능과 구분한다. 임의 silent/dummy 상시 스트림 금지.
- 가능한 동일 실험 안에서 통제 client 단독 및 Chrome 공유와의 동시 사용, Chrome 선행/요청 client 선행에 따른 엔진 lock/선택 및 요청 해제 후 period와 정상 복귀를 확인한다. 불필요한 장시간 반복 또는 전수 조합 금지. 보호 콘텐츠 우회, 다중 소스/독점 계약 위반 금지. 공유 믹서의 실제 P1→P2 정확성 검증이며 앱별 원본 일치 또는 새 client 음원 미혼입을 근거 없이 주장하지 않는다. 실제 앱 스트림의 독립 재생 상태/라우팅과 믹서 결과를 구분한다. 허용되지 않는 동시 사용은 실패/제약으로 기록한다.
- 68f 요청 성공만으로 판정하지 않는다. 엔진 current=68 및 실제 P1/P2 68f와 시간축의 정합, P01 100%, 비정상 공급 실패0 확인. engine format/actual rate가 다르면 실제 시간 매핑 확인. 실제 적용이 없으면 HRESULT/lock 및 실제 측정 증거로 원인 분리. 사후 분할, 타이머 가속, PCM 변환, OS 강제 변경 금지.
- 성공 시 기존 8rate 매핑과 실제 T01 운용 방법(요청 유지/해제, 포맷 변경, 독점 전환, 자원 비용) 검토. 별도 상시 requester 제품 채택은 이번 승인 범위 아님; 설계자 결정 필요. 기존 180초 자유 조작/전환/팝틱 및 7-Zip 규정 유지, 필요한 통제 실험을 제외한 새 임의 합격 기준 없음. T02~T08 범위 보존.

## 검증 한계
이번 독립 검토는 GitHub 등록 보고서, 파생 capability/epoch CSV, 원본 Results.txt 대조에 한정. 전체 원본 7z/ETL/PCM 및 개별 API raw 로그 독립 재검증 없음. 실제 저지연 요청이나 제품 수정은 수행하지 않았다. 구현자는 결과와 실제 신원/원자료 위치/한영 보고서 및 고정 링크를 제출한다.
