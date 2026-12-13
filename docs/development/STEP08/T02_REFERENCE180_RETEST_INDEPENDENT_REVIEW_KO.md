# STEP08 — T02 180초 독립 검증: 공유모드 증거 및 480f 재발 원인
[English](T02_REFERENCE180_RETEST_INDEPENDENT_REVIEW.md)

2026-12-14 KST. [구현 보고](T02_REFERENCE180_RETEST_FIELD_RESULT_KO.md), 827a9b46197b067fd715c3c233873ff127351d8b.

## 판정
P1→P2 480f 관측 epoch PASS 인정(구현자 원자료 전수 비교 보고 및 공개 결과 대조). T02 68f 및 통합 호환성 HOLD. DJMAX 실행/대상 활성 세션과 드라이버 정상 설치 관측, 외부 설치 거부 없음. 정식 전체 안티치트 호환성 보증 아님.

## 설계자 질문 1 — 실제 개설 방식
PID12520 대상 활성 세션 180회, 관측 SharedEngine current480 165/165, target68 LEGAL, requester0, other1. 공유모드 강력 지지, DJMAX 자체 Initialize 호출의 share mode 직접 증거 없음. 실제 앱 원음 및 최종 믹서 신원은 미확증.

## 질문 2 — 480f 재발
기존 T01 제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 및 SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC 동일. T01 requester 활성과 current68 성공 대비 T02 PcmAppShared180Test.cpp 29행 Acer friendly name 일치 검사, 795행 defaultEvidence 실패 return, 821행 InitializeSharedAudioStream 미도달. Request.log EXPECTED_PHYSICAL_DEFAULT_NOT_CONFIRMED 및 DefaultBefore 모든 role target/expected match0 확인. 직접 원인은 요청기 사전검사 자체 종료이며, 실제 Acer 선택 오류/이름 불일치/속성 조회 오류 구분은 불가(원문 미기록). 68f 선행 준비 미실행 상태에서 480f 정상 공급. 68f 요청이 실제 실행됐을 경우의 DJMAX 협상 결과는 미검증. 제품 결함으로 단정하지 않음.

## 후속 방향
기존 성공 제품과 알고리즘 보존. 관측기의 기본 물리 endpoint 식별(실제 ID, friendly name, 조회 결과 기록 및 설계자 확정 장치와 일치 확인)과 68f 선행 준비 경로를 우선 확인. 게임/안티치트 보안 변경 및 실제 외부 거부 우회 없음. 신규 제품 알고리즘 개발 근거 없음. 별도 실행 승인이나 신규 실측 지시는 이번 검증서에 포함하지 않는다.

검증 범위: 고정 Git 보고서, T01 보고서, Request.log, DefaultBefore.txt, SessionSummary.csv, PacketMapping.csv, Results.txt 및 관측기 소스 직접 검토. 전체 raw archive/ETL은 본 검증자가 직접 재분석하지 않았다. 제품/시험 코드 변경 없음.
