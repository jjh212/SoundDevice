# STEP05·06·07 — 설계자 기능 복구 계약 승인 기록
[English](U01_R2_FUNCTIONAL_RECOVERY_DESIGN_APPROVAL.md)

2026-12-12 KST. 설계자 대화 지시 "승인한다."를 기록한다. 직전 요청은 기존 GUID 일치 복구 조건을 기능 복구 조건으로 대체하고, 현재 의도한 정상 장치 설정과 출력 라우팅을 시험 직전 기준으로 기록하여 시험 종료 후 정확히 복구하며 GUID 변경 이력을 별도 보존하는 것이다. [독립 검증 및 결정 요청](U01_R2_FUNCTIONAL_RECOVERY_CONTRACT_INDEPENDENT_REVIEW_KO.md) @ caa786fc9d01662d5edd37bd7e59dd3a13abdf8a, [기능 복구 제안](U01_R2_FUNCTIONAL_RECOVERY_CONTRACT_PROPOSAL_KO.md) 참조.

이 승인 범위에서 기존 엄격 역사 GUID 일치 관문을 기능 복구 관문으로 대체한다. 역사적 690a1ba6… 복원 또는 이전 시험의 RECOVERY_HOLD 해소를 주장하지 않는다. 실제 시험 직전 의도된 설정을 새 복구 대상 기준으로 기록한다. 원래/직전/후보/복구 GUID 이력을 보존한다. 정확한 승인 rollback SYS/INF/CAT, 서명·published INF·바인딩·서비스·유일한 동일 adapter topology, 기본 출력 세 역할·시험 관련 앱 라우팅·Sound Device 기본 포맷·독점 허용 상태, 실제 PCM 전수 일치 및 정상 종료가 필수다. 지원 Windows/앱 UI 및 공개 조회 API만 사용한다. 별도 물리 DAC 저부하 출력, 격리/권한/서명/60분/12GiB/일회용 marker 및 안전 중단·복구 관문 유지. 실패 또는 증거 부족 HOLD. 신규 보안 권한, 레지스트리 쓰기, 강제 제거/재부팅은 승인하지 않는다.

기존 [일괄 수행 권한](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md) 유지. 후보 e2a0cb67 및 기존 시험기·서명 산출물 재사용. 1차 생략. 2차 기존 모든 정확성·성능 목표, A4 각180초 및 B/C 계약 불변. 기존 시험 2 FAIL, 복구 HOLD는 역사 기록으로 보존. 새 2차 독립 PASS 및 명시 승인 후 동일 바이너리 3차. STEP08 대기. 이 기록은 설계자의 계약 변경 승인을 전사한 것이며 실측 또는 독립 검증 PASS가 아니다.
