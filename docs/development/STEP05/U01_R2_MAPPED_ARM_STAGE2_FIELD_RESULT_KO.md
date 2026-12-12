# STEP05·06·07 — MappedArm 2차 저부하 실측 결과 및 독립 검증 요청
[English](U01_R2_MAPPED_ARM_STAGE2_FIELD_RESULT.md)

2026-12-12 KST. **2차 FAIL; 수집 완료, 독립 검증 대기. 3차 및 STEP08 금지.** 설계자 외부 저부하 설정·관리(YouTube/웹서핑, X34P 별도 출력), 합성 PCM만 취득. [실행기 수정](U01_R2_MAPPED_ARM_STAGE2_SIMPLIFIED_RUNNER_KO.md) @ 1d0abfe2d455ef59e3ecd1202433abd5ce11508c. 원래 설계자 승인 d321c47b 및 일괄 수행 권한 c2e596286 유지.

## 원자료 및 신원
분할 두 파일에서 원본 ZIP 복원, 591294222 bytes 및 현장 SHA256 F1F585108A2272BB183E19F5E25FED6C2F5E3B9B89DA27019AC6E6DEB2E3C061 일치. 1014 ZIP 항목, manifest 제외 1013개 파일 길이/SHA256 전수 일치. [산출물 신원](evidence/U01_R2_MappedArm_S2_20261212-161212/ArtifactIndex.csv). 개인정보/호스트 경로 포함 원자료 자체는 공개 Git에 올리지 않고 원본 보존 및 검증자 별도 전달 대상으로 유지. 후보 e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7, signed SYS 24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8, INF 0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018, CAT 64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E, tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. RunStatus: DriverBinaryReused/UserBinaryReused=true, build/sign false. ExitCode=0은 수집 완료일 뿐 성능 PASS 아님.

## 결과
A4 각180초 및 B39/C01 두 회 45/45 수행, PCM gate/IntegrityGate 45/45, 연속성 44/45(A52만 실패), controls 3/3, 보완 140.7753128초/180초. 독립 P2 원본 ABI 및 합성 token/zero-tail 대조 358971 records, 55641739/55641739 frames exact(55426500 signal +215239 tail), 복구 시험 별도 2001 records/144072 frames exact. P1/P2 전수 일치는 기존 시험기 ETL 비교 결과이며 이번 구현자 분석은 P1 ETL 독립 decode를 수행하지 않았다. ValidBits 45행 원래 숫자 유지. 3초 B/C는 장기 성능 PASS를 뜻하지 않는다.

| Frames | P99/max jitter ms | >2T | ppm | Phase p-p ms | T01 P50/P99/max ms | T12 P50/P99/max ms | T02 P50/P99/max ms |
|---:|---|---:|---:|---:|---|---|---|
|52|.486167/1.145767|3|-.417227|5.1173|2.0172/2.6844/3.3791|.0395/.4649/.8114|2.0897/2.8251/3.8120|
|72|.501500/1.013200|0|-1.113341|1.8726|3.0004/3.3441/4.4699|.0392/.2642/.5456|3.0327/3.4395/4.5619|
|480|.562600/1.083600|0|.551142|1.1350|19.9372/20.4253/21.0765|.0450/.3355/.9080|19.9904/20.4944/21.3138|
|4800|.677700/.854800|0|1.765984|.9262|199.8522/200.3939/200.6346|.0804/.4588/.9983|199.9461/200.5219/200.8526|

[4모드 파생표](evidence/U01_R2_MappedArm_S2_20261212-161212/LongTrialSummary.csv). 전 모드 PerformanceProposal=PROPOSAL_EXCEEDED. Ultra R6.2 T01 P99/T12 세 값/T02 P99·max/지터 P99·max/phase/continuity 미달. A72 T01 max 4.4699>4.1 및 최대 지터 1.0132>1.0. A480 최대 지터 1.0836>1.0. A4800 P99 .6777>.6. A52 2T=2.1666667ms, P2 관측 CSV의 P1 QPC 연속 간격 초과 3건(후행 seq 90720 2.2093ms,107748 2.2250ms,116283 2.2291ms). B56 추가 967.1536ms, B55 회수 966.9345ms, 차이 .2191ms, 최종 드리프트 .0751ms. 기존 R5.2 누적 클럭 회복은 유지되나 순간 공급 지연 미해결. 기준 1cc792f2의 선택 시간축(별개 실행) A72 .5011/.9531, A480 .5929/1.0427, A4800 .6299/1.1022 대비 새 P99/max 혼합 개선·회귀; 일반 렌더 arm 보정의 전체 우위 미입증. B25 max 1.1887ms, B12 effective 88196Hz, 모두 단기 관측. 고부하 B31 원인 미해결. 신규 실험/수정 없음.

## 기능 복구
실제 rollback update 성공, approved SYS/INF/CAT/바인딩 oem104.inf/동일 adapter topology 관문 확인. 역사 GUID 690a1ba6… → 시험 직전 372faa0a… → 후보 42047a14… → 복구 및 최종 4190cc45…. 기본 세 역할의 ID 및 Sound Device 기본 DeviceFormat 바이트(44.1kHz/16bit/stereo) 전후 일치. 기존 STEP04 시험기 0E39…의 3초 72f PCM 144072 frames exact 및 terminal 5/3. 역사 GUID 복원 아님, 실제 앱 라우팅·독점 우선순위 설정 미검증. 복구 core evidence 수집, 완전 기능 복구 PASS 아님. RunStatus=FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING. 사용자 부하 관리에 개입하지 않는다.

## 판정 요청
2차 정확성 및 일부 성능 근거 인정, 공급 안정성/지터/울트라 목표 미달로 2차 FAIL, 복구 독립 판정 요청. 과거 FAIL/HOLD 보존. 기존 후보를 합격 처리하거나 동일 후보 재실행하지 않는다. A52 순간 지연 및 다른 모드 지터 개선의 근거 중심 검토가 필요하다. 원본 제출 가능 범위 내 독립 검증 요청; 이번 제출로 3차 승인 또는 STEP08 진행 없음.
