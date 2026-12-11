# STEP05·06·07 — U01-R2 2차 실사용 부하 시험 준비 승인 및 실행기 검토 지시
[English](STAGE2_U01_R2_LOAD_DIRECTIVE.md)

2026-12-11 KST. [요청](https://github.com/jjh212/SoundDevice/blob/4928a8f135ff8ed27a0f4427d29ddd605bf57448/docs/development/STEP05/STAGE2_U01_R2_LOAD_REQUEST_KO.md), [직전 독립 검토](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE_REVIEW_KO.md) @ 02148c9689787949d7630b8f17df051cc2678893. 설계자 2차 진행 결정에 따라 **HOLD 후보의 2차 증거 수집 준비 승인. 실행기 고정본 독립 검토 후 1회 현장 승인 별도.** 1차 PASS 또는 최종 채택/통합 승인 아님. 실제 4928a8f1 대비 c9fd2212 변경은 요청 문서2개뿐, candidate1cc792f2와 제출 product/e02 tree44/44 일치. 현재 long runner blob601a423c2aa9c4e97604a31200c0b7a944729a1d는 Stage1 전용, Stage2 실행 금지 상태.

## 목적 및 고정 조건
동일 R2 후보의 실제 YouTube 재생+웹서핑 부하에서 PCM 정확성/연속성/지연/지터/clock/자원 증거 수집. 1차 A52/B05 3건 continuity FAIL, R2 1/4, R6.2 4/13, 전체 HOLD 그대로. 1차 재실험/추가 최적화 없음. [기존 2차 계획](FINAL_05_07_60_180_180_DIRECTIVE_KO.md), [보완240](FINAL_05_07_SUPPLEMENT_240_FIX_KO.md) 유지.
Driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. SYS7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E, INF9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304, CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D, tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 기존 60s/180s canonical ZIP SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB / AA9F1A04A42E9355236A25C10C50A81E06BD1B11D0E175CB68DF2B1BD0CC6D7A. 실제 파일, manifest, provenance, build/status/map, signature 확인. 제품/시험기/기존 runner/원자료 동결. 재빌드/재서명/보안우회 금지.

## 실행기 최소 준비 범위
Stage2 전용 별도 실행기, 기존 경로 재사용. Stage1 HOLD를 명시적으로 허용하는 evidence-only 분기, 독립 승인 고정 SHA 및 신규 1회 marker, Stage3 잠금, IntegratedApproval=false, 실제 Stage1 결과를 PASS로 바꾸지 않음. A52/72/480/4800 각180s, 48k16 stereo exclusive/event NORMAL7 credits, B39×3s, C01 2×3s, 기존 제어3종(정상45/제어3, 843s 목표 신호), 보완 wall-clock240s 상한. 기존 40표현/32매핑/1ms 계약, R6.2/R2 및 exact100%, late0, >2T0, cleanup 유지. 성능 수치 미달만 있고 안전/필수 gate 정상인 경우 기록 후 계속, 기존 2차 규범의 필수 gate 실패(무결성/연속성/late/fault 등), identity/unsafe/cleanup/deadline은 안전 종료·복구, 나머지 NOT_RUN/HOLD 기록. 45/3은 계획이며 완주 강제 아님. EOS/in-flight/C08/C09 등 원래 필수 미해결 항목 면제 또는 누락 PASS 금지.
180s A4를 비교 baseline으로 사용(60s는 참고), 동일 경계/포맷/실제 span 및 원본 provenance. 기존 regression proposal delta 기준 .10/.26/.10ms, phase 1.0ms U/L 또는 .25ms M/HQ, abs ppm 10 U/L 또는 2 M/HQ 유지(조사 trigger, 합격 기준 아님). D-U01-R2-META-01 최소 수정 허용: 새로운 별도 성능 유효성 변수 사용, 기존 baseline ValidBits는 고정 원본 Context와 해시 대응표로 확인; 원본 CSV 수정 금지. 새로운 측정기/지표/합격 기준/제품 변경 금지.

## 실제 부하와 안전
YouTube는 시험 가상 endpoint와 분리된 실제 물리 DAC로 재생. 기존 시험 PCM에 혼입 금지. 기존 Windows 지원 API/기존 현장 도구로 실제 audio session 활성/재생 신호 수준(콘텐츠 원본 수집 금지) 및 endpoint ID/장치 신원, 실제 YouTube 재생·웹 활동 확인, UTC 시작/종료 및 시험 구간 연계 기록. A 각 전후 및 보완 전후와 구간 내 충분한 저비용 관측으로 실제 지속 부하 근거 확보; 단순 프로세스 목록·사용자 문구·일회 스냅샷만으로 전체 지속 재생 주장 금지. 구체 수집 방법과 관측 공백을 제출, 측정 오버헤드 최소화, 실제 시험 중단/부하 부족 시 HOLD, 보호 콘텐츠/개인 브라우징 기록/음원 캡처 금지. 자동 입력 또는 별도 인공 worker 부하 강제 금지.
실제 12GiB 및 signer60분 여유(설치 직전 포함), catalog/trust/rollback 확인. 보고 만료 2026-12-12 03:20:06 KST, 동일 만료 확인 시 설치 직전 02:20:06 KST 이상이면 gate 실패. 기존 인증서/보안 설정 임의 변경 금지. 설치 전 원래 adapter/file/live endpoint와 default role/실제 외부 playback route 및 알려진 앱 route를 기록, 복구 후 동일 항목 비교. GUID 변경은 별도 기록, 실제 동일 물리장치 및 필요 라우팅 복원 증거 없으면 routing HOLD; 안전 지원 API 외 강제 registry/설정/재부팅 변경 금지. 기존 복구 동작 보존, 격리/원본 신원 불충족 시 실행 금지.

## 구현자 제출 및 승인
현행 요청 범위 안에서 실행기만 최소 준비, 고정 SHA/blob/diff, Windows PS parser 결과, 승인/1회 marker/identity/부하/rollback/180s baseline/240s cap/metadata/잠금 및 중단 경로 자체검수 제출. 독립 검토 전 현장 실행 금지. 승인 후에만 구현자+설계자 현장 1회, 결과/raw 접근 경로 및 부하 증거 제출. Stage3 및 전체 HOLD 유지. 검증자는 문서만 추가. 추가 시험이나 반복 고도화 지시 아님.
