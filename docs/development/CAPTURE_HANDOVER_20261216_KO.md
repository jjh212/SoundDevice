# DSDPCM Sound Device — 2026-12-16 개발 종료 및 검증자 인수인계
[English](CAPTURE_HANDOVER_20261216.md) · [헌법](../../AGENTS_KO.md) · [전체 일정](../E02_DEVELOPMENT_SCHEDULE_KO.md) · [고도화 요소 목록](SUPPLY_REFINEMENT_ELEMENT_REGISTRY_KO.md) · [적응형 연구 계획](TRANSIT_ADAPTIVE_RESEARCH_ROADMAP_KO.md)

설계자 결정: 오늘 개발 종료. 다음 세션에서 “Sound Device 이어가자”(오타 포함)라고 하면 이 문서를 현행 인수 정본으로 읽고 재개한다. 이전 2026-12-15 인수인계의 재개 순서보다 우선한다. 검증자 브랜치 `codex/asio-v1.1.0-rc.1`, 기록 직전 기준 852b5d1fc82c055cbcc8aac0c4d3338bff882eb6. 제품 변경·새 실행 지시 아님.

## 1. 역할과 재개 지점
후임자는 독립 검증자다. 제품 구현/빌드는 구현자 담당. 설계자가 제공하는 고정 Git 검증요청서, 실제 소스 diff 및 제출 자료를 검수하고 승인 범위에서 다음 구현지시를 한영 동일 커밋에 등록한다.
**현재 진행 단계: [SH02-R2 — H32 성공 정책 선별 및 P2 전달 경계 원인분리 구현지시서](https://github.com/jjh212/SoundDevice/blob/852b5d1fc82c055cbcc8aac0c4d3338bff882eb6/docs/development/STEP08/SH02_R2_H32_DELIVERY_BOUNDARY_DIRECTIVE_KO.md).** 이 지시서가 마지막 발급 지시다. 결과 접수 전 다음 후보/실험 지시를 중복 발급하지 않는다. 후임자는 이 지시의 실제 결과를 먼저 인수한다. 현재 확인된 마지막 실측은 SH02이며 R2 결과/현장 실행 상태는 미확인.

## 2. 완료·보존 상태
| 방식 | 기준 | 확인 범위 |
|---|---|---|
| ASIO | 알고리즘 Golden v1.1.0 | 누적32/32 P01, 종료 debt0. rc.1 29조건, rc.2 1, rc.4 2. 기존 v1.0.0 DLL 보존 |
| WASAPI 독점 | 알고리즘 Golden v1.0.0 | R3 0.5ms H32 8/8 + 기존1ms H64/128/256 24/24, 종료 debt0 |
| 앱·Windows 공유 | H32 누적 성공 정책8/8, 기존68f Golden 보호 | rc.2 6조건+rc.3 88200/59+rc.5 44100/29. 동일 SH02 계측 SYS에서 8/8 exact, P01 5 PASS/3 HOLD. 신규 Golden 미동결 |
[독점 동결](EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE_KO.md), [ASIO 채택 정책](ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md), [공유 H32 검수](STEP08/SH01_H32_BASELINE_REVIEW_KO.md). 서로 다른 성공 바이너리를 단일 최종 배포본 PASS로 표시 금지. 기존 68f 공유 Golden: DJMAX 48k PCM24 180초, YouTube Windows 공유15초 성공 근거 등 기존 대장 유지.
공통 H32 최소 매핑 Fs 44.1/48/88.2/96/176.4/192/352.8/384kHz → H29/32/59/64/118/128/235/256, 실제 S=H. 호스트 실제 협상 권한 존중. 중간 H(예:48k/48f) 전수 실측은 미완. 0.5ms는 신규 H32 후보 선언, 기존1ms Golden 보존.

## 3. 공유 채택 정책 및 고정 신원
SH02 결과 [고정 보고](https://github.com/jjh212/SoundDevice/blob/ae9503f97374d790cf2d3b0d32aedf0e0cf5d604/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_RESULT_KO.md). 제품 07b8a3128e0ce5f5ae4cf8d93751779ede11f31b, signed trace SYS f93837c11b7e97943a87304de30cd7c6f24fd24c9d22cbf6e7eba107e8c8d93b. FIFO 공통화 별도 commit 277573779fe0a0fab1560ccfd28f4319241c65ad 승인, trace/nontrace 컴파일 성공, nontrace 실제 런타임 미검증. H29 PCM16 RAW nonoffload 2×116B 및 실제 MDL/source 검증 조건에서 FIFO0/Delay0, 다른 경로128/0 보존. RAW는 공유/독점 구분 불가; 공통 변경으로 독점 Golden 자동 승격 금지.
| Fs/H | 선별 lead 정책 | 회수 정책 | 성공 근거 |
|---|---|---|---|
|44100/29|T/8|T/8|rc.5 FIFO0|
|48000/32|T/8|T/8|rc.2|
|88200/59|T/8|T/4|rc.3|
|96000/64|T/8|T/8|rc.2|
|176400/118|T/8|T/8|rc.2|
|192000/128|T/8|T/8|rc.2|
|352800/235|T/8|T/8|rc.2|
|384000/256|SH02 debt-only 확대|T/8|SH02|
rc.2 제품 3bab03b503fd7594a49da7c5d745736a104d9a59, rc.3 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3, rc.5 0ba791e890bb8932166fc3f109b17d88a3dcabab. SH02 공통 lead 확대 미채택. 176.4/192/352.8 종료 debt .3590/.4135/.4138ms HOLD. 96k P2 개선과 P1/peak 회귀 혼합으로 이전 정책 유지. 384k P2>2T 1339→886, short1328→146, peak8.4108→2.6279ms, T12 P99 .4389→.1441ms, receiver CPU10.8371→5.49587%, final0; P1 561→739 악화도 기록. 실제 384000/H256 정확한 조건만 채택. SH01 P1/P2>2T4325/9468→SH02 5585/10794; P2-only5487→5485. 기존 R2 지시에서 선별 복원하고 전달 경계를 분석한다.
자료: Library의 SH02_H32_8cell_independent_metrics.csv 및 SH02_H32_matched_gap_analysis.csv 직접 대조 완료, 압축 raw 접근 제한으로 독립 재추출 불가. 이전 rc.2 Full 신원 불일치 기록 및 일치 Review 보존. 원자료/개인정보 공개 금지. SH02 이후 기존 드라이버 복구 기능 PASS 보고; 실제 현재 설치 상태 새로 확인하지 않음.

## 4. 다음 순서
1. SH02-R2 결과 인수. 기존 자료 우선 분석; 추가 경계 계측이 필요한 경우에만 48k/32f float32 30초. 실제 P1, kernel completion 호출 직전, user dequeue, 기존 P2, credit 재등록/consumer callback의 동일 record_seq/QPC 대응. P1/P2 정의 유지. 재시험 자체가 목적 아님.
2. 전달 경계 원인·실측을 판단해 근거 있는 최소 수정 또는 고도화 종결 결정. SH02 선별 정책 및 FIFO 공통화 보호, 임의 후보 반복·다른 프레임·외부 부하 금지. 공급 안정성 개선 후 공유 Golden 동결(별도 판정).
3. 설계자 승인 후속 연구: 기존 개별/복합 고도화 기술 목록을 활용하는 적응형 제어 및 연결 단위 계약 관리. 구체 설계·검증은 Golden 이후; 현 단계 착수 금지.
4. 기존 A06-03~06 미완료 과제: ASIO 자연 음악 단독 및 API 상호 독점 우선순위/점유 해제 복귀. 기존 유효 증거 우선, 실제 필요한 조건만. STEP08 잔여 통합 호환성, STEP09 배포 패키지, STEP10 최종 실제 설치/실행/제거·시험 릴리스. 단일 통합 DLL/SYS, nontrace runtime 및 중간 H 미검증 사항 유지. 실제 실행 순서는 후속 검증자 지시로 확정.

## 5. 절대 규범
PCM 취득 및 무변형 전달만 제품 기능, DSP·DAC 재생 및 버퍼는 후속 소비 프로그램 영역. P01 무손실 정상 연속 공급 절대조건, P02~06 전수 비교, 추가 수치 합격 관문 금지. 정상 종료 내부 debt 및 실제 공급 결함 구분. P0 대응 미입증 T01/T02 NOT_MEASURED. 한 명령, 필요한 동일 후보 빌드/서명/설치1회, 기존 인증서 재사용, 자동 복구/취합, native7z -t7z -v400m SHA256. 정상 자체복구 후 계속. 영구 일회성 잠금·불필요한 재승인·사용자 타이밍·반복 부하 금지. 한영 지시/판정 동일 커밋, 고정 링크 전달. 원자료 접근 제한은 사실대로 기록. 구현자와 검증자 역할 혼동 금지.
오늘 종료는 문서 인수 기준 확정이며 추가 제품 소스 변경, 시험, 빌드, 설치, Golden 승격을 수행하지 않았다.
