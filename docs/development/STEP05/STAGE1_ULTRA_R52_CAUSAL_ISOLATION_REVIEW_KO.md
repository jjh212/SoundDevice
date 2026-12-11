# STEP05·06·07 — U01 원인분리 독립 검증 및 단일 변수 비교시험 승인
[English](STAGE1_ULTRA_R52_CAUSAL_ISOLATION_REVIEW.md)

2026-12-11 KST. [제출](https://github.com/jjh212/SoundDevice/blob/72626b54fc5b3e1e60fa48b4d41b3a296c69fd89/docs/development/STEP05/STAGE1_ULTRA_R52_CAUSAL_ISOLATION_KO.md), [이전 검증 지시](STAGE1_ULTRA_R52_RETEST_REVIEW_KO.md) @ 60d7d914da054ee1d2223c94cfab37e393d28a26. **원인분리 분석 적합, A52 단일 driver 비교 1회 조건부 승인. 근본 원인/고도화 채택/통합은 HOLD.**

## 독립 원자료 재검증
설계자가 직접 첨부한 STEP07_Integrated_S1_20261211-204034_932ba37e(1).zip 20158701B의 실제 SHA256 74D2CDFA8468AEE0207E0E5294EA59C1529F3B891782393928B98A7820FD469D 일치. ZIP manifest73/73 길이 및 SHA256 일치, manifest 자체만 추가. SYS/INF/CAT/tester/runner 실제 SHA256 보고값5/5 일치. P2.bin11501880B,36865 records×312B, synthetic token(seed2762450592)1916980 frames 전수 비교 오류0. ABI96B header, session/seq/first_frame/packet/format/flags/reserved/p1_qpc/p2_qpc 및 P2_observations.csv 대조36865/36865 일치. TerminalStatus104B 직접 해석 state6/reason6, accepted=published36865/1916980, missing unknown, pending/inflight0, terminal QPC291463764238, fault packet36865. 원자료 접근 제한은 이 첨부본에 한해 해소. P1 ETL 독립 decode 및 나머지 3개 과거 원자료 독립 재분석은 미수행. 정상 60s 전체 PASS 아님.

Submissions/Boundary/P2 observations 독립 시간축 확인(10MHz): generation36865 pre-ReleaseBuffer291463763678, 직전 P1 packet36864 291463764142, B50 detail(pre-notify)291463764177, B50 return trace291463764180, B40 physical token52/52 slot invalid291463764195, B1 291463764196, B11 291463764197. Pre-release는 P1보다46.4us 앞, B1은 pre-release보다51.8us 뒤, B11은 B50 detail보다2.0us 뒤. P1 기준 정상 수용 구간 minimum margin47.1us(동일 순서 startup 제외), 실패46.4us. 직전 P1 interval .7916ms vs nominal1.083333ms. Resources 최초/최종 process CPU one-core10.71908% 재계산. 원인분리 보고의 핵심 수치 확인. PCM 작성 완료 후 admission이 늦었음을 지지하나 ReleaseBuffer 내부, scheduler/DPC/lock, ACX callback의 개별 지연 및 root cause 분리 불가. 보호계약 우회 금지.

## 독립 소스 대조
직전 통합2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7 vs U01 f9db0a61f6a49137d9bf96bfddc85d07f9eae78e product44개 중 StreamEngine.cpp/.h 및 tester만 변경; 제출 연구 tree는 U01 44/44 동일. 직전 통합 PcmDelivery.cpp11~15 cap307200/credit8/record96; 현재 tester927~934 동일 계약 gate, prepare7. 기존 PcmClient/ABI 유지. R5.2 driver16KiB와 현재 tester 직접 교차 불가. 직전 통합 driver와 현재 tester의 정적 호환성 확인; 실제 install/negotiation/run 미검증. driver 패키지 전체를 바꾸는 비교이며 cache classifier 단일 소스 줄 또는 완전히 통제된 실험이라는 주장 금지. 이전 통합 A52가 60s 완료했으나 목표 일부 미달; 비교용이며 채택본 아님.

## 승인 범위: A52 60초 한 번
제품/시험기 변경 없이 직전 통합 signed driver package만 교체, 현재 U01 tester 유지. 원본 실패/성공 산출물과 branch 보존. 이전 승인 소진; 이번 승인으로만 1회 실시.
|항목|SHA256 (실제 대조 필수)|
|---|---|
|직전 SYS|50DC2071B6645C659411121F9A5C3F10EB71F889D9529766A3083FA4FDFD6CD5|
|직전 INF|AB4553CFE130966DF5B91F8838F5F42AF371AD420981C6217F0CC9507A26D599|
|직전 CAT|5D6D297F2F872DE1A08710EF6E76647B9B8AE02E6814A647E93A4C7C5E32B661|
|현재 tester|FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041|
직전 package 실제 bytes는 검증자 미확보(보고값). 현장 보존 원본 및 BuildIdentity/RunStatus/manifest, source SHA/map, 실제 package/tester hashes, catalog/trust/signer, 원본 rollback/live identity 일치 확인. 기존 재사용 runner0f2c2e65ad6f74067ed76cab80b10ea91fe98efe 기반 최소 변경 허용: driver/tester 분리 provenance, A52 only, 승인 metadata, 일반 실사용 조건 및 새로운 planned/attempted status(나머지 unrun/out of scope, 전체 HOLD). 원래 통합 시험 계약 변경 금지. 실제 Windows parser 자체검수, fixed runner SHA/diff 및 승인 연결 후 실행. 12GiB, 기존 격리/복구 및 signer60분 여유(설치 직전 포함), 실제 인증서 유효성 유지. 원본 package 확보/신원/안전 조건 실패 시 HOLD 및 blocker 보고, 빌드·재서명·보안 변경 금지. 새 계측/우선순위/프레임/버퍼/late admission 변경 금지.

48k16 stereo exclusive/event 52Frames,1ms declaration,NORMAL,7credits,60s 기존 측정기. 일반 실사용 허용(YouTube 선택, Chrome/ChatGPT/Explorer 종료 요구 금지), 실제 상태/endpoint/시간/Resources/Context 기록, 통제 부하 또는 무부하라고 주장 금지. 안전 fault/identity/cleanup/deadline 중단 및 원본 복구. 목표 exact100%, 60s 완료, 정상 terminal, late0, >2T0 및 R6.2/R2 성능 별도 비교. 기존 raw/manifest/branch/debt/margin/resource와 실제 실패 경계 일괄 제출. 이전 driver에서도 late 재현 → U01 변경이 실패의 필수 조건 아님. 완료 → U01 driver 회귀 가설 우선 조사(단일 실사용 비통제 trial로 인과 확정 불가). 목표 미달 기록, 채택 승인 아님. 비교 후 추가 실행/수정 없이 검증자 결과 제출. 다른 포맷/모드/C06 및 Stage2/3 미실행; EOS/in-flight/C08/C09/과거 raw HOLD 유지. 검증자 제품/runner 수정 및 Windows 실행 없음.
