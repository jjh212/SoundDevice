# DSDPCM Sound Device — 2026-12-15 개발 종료 및 후임자 인수인계
[English](CAPTURE_HANDOVER_20261215.md) · [전체 일정표](../E02_DEVELOPMENT_SCHEDULE_KO.md) · [ASIO 세부 일정](ASIO/SCHEDULE_KO.md) · [Golden 관리대장](CAPTURE_MODE_GOLDEN_REGISTRY_KO.md)
설계자 지시: 오늘 ASIO/WASAPI 독점 32/64/128/256f까지 정리하고 특허 작업으로 전환. 현재 개발 종료; 다음 개발 재개 시 A06-03부터. 브랜치 codex/asio-development, 인수 기준 7a55736ea72816de1dbfd14923d68cd159cf3c05. 본 문서는 새 실측·설치·구현 착수 지시가 아니다.

## 완료 및 동결
|모드|Golden|실제 확인 범위|
|---|---|---|
|ASIO|ASIO v1.0.0 / A04 adaptive|48k 32/64/128/256f 각30초 P01 4/4, 종료 debt0; 이전 별도 S64 8rate 180초8/8 보존|
|WASAPI 독점|WASAPI-EX v1.0.0 / A06-02-R3|H32 8rate 각30초 P01 8/8, 평균 정상 시간축, 종료 debt0; 기존1ms H64/128/256 24/24 보존|
|WASAPI 공유|WASAPI-SH v1.0.0 / T02 FirstRelease|DJMAX 직접 지정48k68f180초 P1/P2 exact, >2T0|
|윈도우 공유|WIN-SH v1.0.0 / T01 FirstRelease|Chrome/YouTube 기본 출력48k68f15초 epoch PASS; 별도 Stable180 12epoch/11 전환 복귀 보존|
정확한 제품·파일 SHA256, 승인, 보존 기준 및 범위는 [Golden 관리대장](CAPTURE_MODE_GOLDEN_REGISTRY_KO.md) 정본. Golden은 모드별 개발 기준이며 제품 배포본이 아님. WASAPI 32/32는 서로 다른 성공 바이너리 합산; ASIO adaptive 동일 DLL의 32조합 전체는 아직 미실측. 이미 성공한 알고리즘과 기존 검증 자료를 반복 실험하지 않는다. R3 독립 검증 [고정 승인](https://github.com/jjh212/SoundDevice/blob/15514966ed6ff2190f9ecb72d9768580bca343f4/docs/development/ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE_KO.md), [Golden 고정 등록](https://github.com/jjh212/SoundDevice/blob/7a55736ea72816de1dbfd14923d68cd159cf3c05/docs/development/CAPTURE_MODE_GOLDEN_REGISTRY_KO.md).
R1/R2 실패 원인 학습 보존: R2 B54 누적 debt 및 full-deadline rearm으로 평균 약65%, R3 일시 연장/실제 부채 분리, 실제 generation snapshot 기반 제한적 refill defer, 정상 평균률 및 final debt0. 순간 안정성/지터 잔여(96k peak115.7811ms, P2 >2T 등)는 결과서에 보존. ASIO 사용자 모드 선행 예약/정밀 대기와 WASAPI ACX 고유 공급 제어를 동일 알고리즘으로 강제하지 않는다.

## 재개 지점 및 순서
1. **A06-03 — 다음 최초 작업.** [지시서](ASIO/A06_03_KO.md). 기존 Golden ASIO adaptive/A05 정상 음악 자료를 먼저 인수. 실제 통합 후보의 DLL/커널 D3/ABI/활성 경계 영향 및 신원 확인; 동일 유효 증거이면 재시험 없이 인수. 필요한 경우에만 foobar2000 ASIO+DSD 정상 음악 단독30초, 실제 negotiated rate/format/H 자동, S=H. 통합 후보를 무조건 최신 커밋 또는 설치 복구 제품으로 간주하지 않는다. R3 0.5ms H32와 기존1ms 보호 기준의 공통 커널 영향 및 별도 ASIO/D3 계약을 식별하고, 서로 다른 Golden을 하나의 배포본 PASS로 간주하지 않는다. 통합에 실제 필요한 변경/시험 범위만 근거로 결정. 기존 A06-03~06의 1ms 일반 문구와 R3 0.5ms 후보 예외를 구분; 임의 계약 변경 금지. 새 소스 변경/실측이 불필요하면 기존 증거 인수 후 다음 단계.
2. [A06-04](ASIO/A06_04_KO.md): WASAPI 독점 정상 선점→ASIO 실제 후발 활성 요청 정상 거부, 선점 공급 무손실/연속 및 S=H.
3. [A06-05](ASIO/A06_05_KO.md): ASIO 정상 선점→WASAPI 독점 실제 후발 활성 요청 정상 거부, 선점 공급 보존.
4. [A06-06](ASIO/A06_06_KO.md): 정상 점유 해제 후 다른 API 새 epoch로 복귀. 04/05 기존 유효 증거 우선 인수, 실제 미확인 복귀 방향만 별도 조건.
5. A06 완료 후 [STEP08](STEP08/DIRECTIVE_KO.md) 잔여 OPEN 및 최종 통합 호환성에 대해 기존 증거를 검토하고 설계자 범위에 맞춰 필요한 과제만 정리. 종전 T03~T08 일괄 실행 권한은 취소된 상태이며 자동 재개 금지. 공유 68f 독립 공급/최종 믹서/포맷 전환, 실제 앱 raw/P0, 타 DAC/점유 등 미검증 부분을 구분. 이후 STEP09 배포 패키지, STEP10 최종 설치·실행·제거/시험 릴리스. 기존 권리/서명/정식 배포 승인 경계 유지.

## 재개 시 필수 규범
[헌법](../../AGENTS_KO.md)과 현행 전체 구현지시서 적용. 취득 및 원본 PCM 무변형 전달이 유일 기능. P01 100% 정확/정상 공급 절대조건, P02~06 측정·비교. 공유 두 경로 S=68f@48k 실제 rate 반올림 매핑, 독점 두 경로 S=H(실제 완료 호스트 블록); H 고정 강제 금지. 1ms 일반 선언과 R3 승인 후보0.5ms 예외 별도 유지. 실제 앱 자연 재생, 필요한 조건 각30초, 한 조건 한 명령, 인위 부하/추가 승인/무의미한 반복 금지. 검증자 소스 수정 금지, 구현자 자체검수·안전 복구 후 계속, 기존 유효 인증서/자료 재사용, native7z -t7z -v400m SHA256, 한영 고정 Git 링크. 원자료 접근 제한을 제품 결함으로 혼동하지 않는다. 실제 설치 상태는 R3 이후 원복 성공 제품; Golden 배포 설치 아님.

## 다음 별도 업무
DSDPCM Capture Technology 및 Capture Standard는 API/OS/장치에 종속되지 않는 독자 취득 기술/표준을 지향한다. ASIO/WASAPI는 실시예·시험 수단. 공통 목적함수와 품질 규격, 취득 수단별 독립 최적화. 표준 제정 및 신규 특허성 판정은 아직 완료하지 않음. 어제 출원한 특허 보정 및 신규 Capture 발명 검토로 전환한다. 특허 공개 전 새 기술 명세 대외 공개 지시 없음. 이번 종료 문서는 기존 개발 기록/인수 경로만 정리; 제품 소스·빌드·설치 변경 없음.
