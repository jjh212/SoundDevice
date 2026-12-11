# STEP05·06·07 — 공급 안정성 단일 빌드·단계별 검증 계획 독립 승인
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_EXECUTION_PLAN_REVIEW.md)

**실행 준비 계획 PASS / 신규 실행기 준비 승인 / 실제 빌드·설치·실측 HOLD(서명·복구 및 실행기 미확정).** [제출](https://github.com/jjh212/SoundDevice/blob/2d9c4acbde40a3e806ac6183dd00ba9c0ffb0d19/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_EXECUTION_PLAN_KO.md). 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce의 C01/C02 변경 동결. G04 직접 해결 미구현 및 G01~05 실측 미검증 유지.

## 독립 확인
- 개발 HEAD d619cec3→제출은 계획 문서2개/소스맵2개 추가뿐. 동결·후보·tester 실제 nontruncated tree와 제출 source map44/44 및 tester map3/3 일치 확인. 동결→후보 제품43/44 동일, StreamEngine.cpp만 변경(기존 독립 검토 유지). 개발 브랜치를 후보 빌드 원본으로 사용 금지.
- 기존 build runner 및 S1/S2/S3 long runner 고정 revision의 blob 4/4 일치 확인. SHA256은 기존 기록값; 이번 4개 전체 raw hash 재계산 아님. 신규 runner/실제 cache/EXE/driver/signature/Windows parser·실행은 아직 미확인.
- 기존 build runner L509 /t:Rebuild를 별도 신규 runner의 /t:Build로 변경하여 동결 cache 복사본 사용, 변경 TU 및 링크 실제 확인, 기존 tester EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 재사용. cache 부적합 시 원본 변경 또는 자동 rebuild 금지. 기존 안전/신원/복구 게이트 유지. 승인된 수정 외 제품 변경 금지.

## 승인 범위 및 실행 준비 지시
계획대로 신규 실행기를 한 번에 준비한다. 기존 단계/시험 로직을 그대로 활용, 후보 신원·증분 빌드 및 이후 package reuse·stage marker·결과 경로·승인 연결에 필요한 변경만 허용. 실제 새로운 runner SHA256/diff/Windows parser 자체검수와 cache·EXE 재사용 경로 및 서명·복구 준비 방법을 일괄 제출. 기존 실행기는 변경 금지. 새 시험기 개발 금지. 기존 시험 시간 각180초×4 및 보완 최대180초, 45 normal/3 controls, 신호843초/단계(세 단계 명목42분9초, 설치/복구/빌드/저장 제외). 정상 조건/판정/기존 R2/R6.2 목표 유지. 단계별 승인 후 동일 바이너리 재사용, 결함별 재빌드/반복 금지. 현재 G04 직접 원인 미확정이므로 정상 기준 시험에서 WPR 기본 실행 금지; 재발 시 최소 별도 진단 판단. 과거 증거는 비교/동등성에 활용하며 신규 동작 PASS 대체 금지.

## 유일한 현장 선결 작업: 유효 서명과 원본 복구
기존 signer 기록 만료 2026-12-12 03:20:06 KST. 기존 long S3 L440–444는 후보/rollback SYS/CAT 모두 승인 thumbprint 및 잔여60분 요구, L410/L746는 원본 rollback 해시 고정. 새 후보 서명만으로는 해결되지 않는다. 구현자는 승인된 정상 lab 서명·복구 경로의 현재 가용 여부부터 확인하고, 원본 성공 패키지 보존 및 유효 복구 가능성의 근거를 신규 실행기 준비와 함께 제출. 서명 갱신/재서명으로 bytes가 달라지는 별도 복구 패키지는 원본과 동일 해시라고 주장 금지; 원본 설치 신원/복구 대상 및 새 서명 신원 분리, 코드/INF 동등성과 catalog/trust·복구 검증 근거 필요. 임의 신뢰 저장소/부팅 정책 변경, 만료 서명 사용 또는 기존 gate 우회 금지. 실제 새 서명/복구 절차 승인 전 설치 금지. 유효 경로가 없으면 그 차단 사유만 보고, 불필요한 사용자 현장 조치/빌드 반복 금지. 설계자 개입은 필수 권한 조치에 한정한다. 검증자는 문서만 등록. 전체 HOLD, STEP08 대기.
