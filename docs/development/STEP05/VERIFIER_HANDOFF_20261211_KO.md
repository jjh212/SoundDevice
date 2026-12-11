# STEP05·06·07 — 독립 검증자 교체 인수인계 (2026-12-11 KST)
[English](VERIFIER_HANDOFF_20261211.md)

## 1. 인수 지점 및 역할
설계자가 검증자 교체를 결정했다. 후임은 **U01-R2 1차 장기 통합 시험 결과 검증**부터 이어받는다. 저장소 jjh212/SoundDevice, 제품 개발/검증 문서 branch codex/e02-product-development, 인수 HEAD ed68d74d0ef59f3337b3c94df6bd1e2fddbd6f7e. 연구 branch codex/e02-unified-four-mode-load 관측 HEAD 5c88d9926d3e34f20dfd7761648cee5504 (장기 실행기 준비 commit, 결과 미등록 상태). 인수 시 양 branch 최신 HEAD와 실제 결과 확인. 신규 장기 실행기 Run_Integrated_U01_R2_Long.ps1 blob601a423c2aa9c4e97604a31200c0b7a944729a1d 발견; 전임은 이 실행기 내용/현장 실행을 독립 검증하지 않았다.
헌법/전체 구현지시서/기존 단계별 지시 및 승인 문서 우선. 검증자는 독립 판단·근거·승인/반려·보고를 담당, 제품/시험기/runner 구현이나 Windows 빌드/현장 실행을 담당하지 않는다. 구현자+설계자가 빌드/현장 실행. 사용자에게 반복 질문/추가 작업/검증자 승인 업무 전가 금지. 설계 변경 및 최종 채택은 설계자, 범위 내 다음 단계 검증 승인은 검증자. 한·영 문서 동일 commit 등록, 구현자에게 제목과 고정 링크 위주 전달. 기존 성공 기술/자료 동결, 새 측정기·임의 sweep·무한 최적화 금지. 목표 미달과 기능 실패, HOLD와 PASS, 수집 Exit0과 제품 승인 구분. GitHub 최신 HEAD 및 CAS(expected_sha) 확인 후 문서만 추가.

## 2. 반드시 먼저 읽을 고정 문서
- [현재 유효 장기 시험 지시 및 승인](https://github.com/jjh212/SoundDevice/blob/ed68d74d0ef59f3337b3c94df6bd1e2fddbd6f7e/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_DIRECTIVE_KO.md)
- [R2 60초 실측 독립 검토](https://github.com/jjh212/SoundDevice/blob/d9044e691a61f8d6d83886a284db9bfb047e77f2/docs/development/STEP05/STAGE1_ULTRA_R52_R2_FIELD_REVIEW_KO.md)
- [R2 실제 제출 결과](https://github.com/jjh212/SoundDevice/blob/957aa2247747bcef716d94d02c8812da38873dd6/docs/development/STEP05/STAGE1_ULTRA_R52_R2_FIELD_RESULT_KO.md)
- [R2 사전검토](https://github.com/jjh212/SoundDevice/blob/20fe91aa554c7564d757d2dc39cc5b0525cef2e5/docs/development/STEP05/STAGE1_ULTRA_R52_R2_REVIEW_KO.md)
- [실사용 조건 변경](https://github.com/jjh212/SoundDevice/blob/60d7d914da054ee1d2223c94cfab37e393d28a26/docs/development/STEP05/STAGE1_ULTRA_R52_RETEST_REVIEW_KO.md)
- [기존 성공 성능 목표](https://github.com/jjh212/SoundDevice/blob/9b5c97f895db9c6df5c322c4899b476ac22c641b/docs/development/STEP05/STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE_KO.md)
- [기존 단계 계약](FINAL_05_07_60_180_180_DIRECTIVE_KO.md), [보완 상한](FINAL_05_07_SUPPLEMENT_240_FIX_KO.md), [F01~05 검증](FINAL_05_07_PLAN_INDEPENDENT_REVIEW_KO.md), [STEP08](../STEP08/DIRECTIVE_KO.md). 상충 시 최신 설계 결정 적용.

## 3. 현재 승인과 확정 신원
설계자 마지막 결정: **1차 자체 장기화, 각60초→180초, 최대→180초**. 기존 실제 보완240초였으므로 1차 장기 보완 전체 wall-clock180초로 명시 적용. 2/3차 진입 아님. A52/72/480/4800 각180s, B39×3s, C01 2×3s, 기존 제어3종. 기본720s+보완최대180s=900s(15분 시험 구성), 순수 정상신호843s. 설치/복구/압축 별도. 기존 60s 승인 소진, 신규 장기 1회 승인. 이미 실행했는지 최신 자료/marker로 확인, 중복 실행 금지.
Driver1cc792f2c234e2e0985143571127f1b17b3d6677, tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. 60s runner8b558f3e425dd6f5a36f7c9040b9c99fb5d397fd blob3e30cde755f2ba042be1cce9540fad08fd8e0e32. 동일 R2 signed package/tester 재사용, build/sign0. 실제 hash/manifest/BuildIdentity/RunStatus/source map 및 provenance 대조 필수.
|항목|SHA256 (60s 보고값)|
|---|---|
|SYS|7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E|
|INF|9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304|
|CAT|C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D|
|tester|FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041|
60s ZIP STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip 380663693B, 보고 SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB, manifest994/994. 검증자 source tree/map44/44 직접 확인, raw-byte 접근 실패로 실제 ZIP/terminal/P2/ETL 독립 replay 미수행. 보고와 독립 확인 구분. 원본 첨부가 현재 대화에 있으면 실제 파일 경로·hash 확인 후 검증, Library 이름/크기만으로 검증했다고 하지 말 것. 이전 U01 재시험에 대한 raw 접근 관련 전임 답변의 직접검증 주장은 새 독립 증거로 승계하지 말고 실제 파일과 검증 산출물로 재확인할 것. 이미 있는 원자료를 활용하고 설계자 반복 첨부 요구 최소화.
기존 signer thumb4FBA74B65B856551C8AB7639AA7AD75AADAE7360, 만료 보고 2026-12-12 03:20:06 KST. 실제 cert/time 및 60min margin(설치 직전 포함), 12GiB, 격리/rollback/원본 live identity 안전 gate 유지. 안전조건 불충족 HOLD, 임의 재서명/보안 변경 금지. YouTube/Chrome/ChatGPT/Explorer 일반 사용 허용. 실제 앱/재생/endpoint 기록, 무부하나 통제부하로 허위 표시 금지. 게임 중 안정성은 제품 목적, 게임 실제 검증은 STEP08. 

## 4. 경과 및 판단의 핵심
R5.2 성공 7b933bdb447f37055ef82d9d49b01ed0c0976ecb, R6.2 tester7d16134651997b1fe695eebdf2bb9ea446e272b0. 48k16 52 frames 기존 기술(750us floor,400us wake cap, EWMA1/8,debt1/8T,callback guard) 보존. 1차 직전 통합(2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7) A52 완료 성능 일부 미달, 다른 Ultra6개 연속성 실패. U01 일반화(f9db0a61...) A52 두 차례38.315/39.935s에서 late branch11 terminal6/6 중단. YouTube 중단 후 재현, 일반 앱 원인 증거 없음. pre-release 작성 완료 후 callback admission 늦음; 원인 미확정. 동일 tester+이전 driver 비교60s 완료 late0, >2T2. R2는 legacy 직접 predicate 우선, 다른39 표현 cached extension. 실제 patch StreamEngine.cpp+12/-11,.h 주석만. 163/163 정적 조합, source map44/44/176 hashes 검증. R2 60s 보고 정상45/45,제어3/3, B11/B13/B53/>2T0, 32601751 exact frames; 이전6개 B 단기 회복, C06 queued cancel RUN 성공995/0B,pending2→1, deliberate no-credit terminal6/4 exact prefix3/2. 이는 실제 in-flight cancel/EOS 등 증거 아님.
|Frames|T01 P50/P99/max ms|T12 P50/P99/max|T02 P50/P99/max|Jitter P99/max|abs ppm|phase PP|
|---|---|---|---|---|---:|---:|
|52|1.9827/2.6743/3.3207|.0958/.4645/.7614|2.1221/2.8407/3.5628|.476167/.945567|2.181726|4.099633|
|72|2.9902/3.3353/3.9122|.0398/.1697/.7712|3.0317/3.4209/3.9804|.5013/.8988|3.786747|1.2469|
|480|19.9344/20.4357/20.9125|.0455/.3283/.5789|19.9928/20.515/21.0121|.5682/1.3674|7.639665|1.431|
|4800|199.8645/200.5073/200.6775|.0665/.4472/.6749|199.9519/200.5529/200.7437|.756/.8686|2.447418|.9498|
R6.2 Ultra 목표 T01 2.04/2.66/3.48, T12 .036/.451/.758,T02 2.09/2.78/3.51,jitter .486/.953,abs ppm9.25,phase4.02,>2T0/exact100%. R2 U/L T01 3.1/3.5/4.1,T02 3.2/4/5.1; Media20.1/20.5/21.1,20.2/21/22.1; HQ200.1/200.5/201.1,200.2/201/202.1; 공통 T12 .1/.5/1,jitter .6/1,absppm20 U/L,5 M/HQ,phase6 U/L,2 M/HQ. 정확한 gate는 지시 및 runner 확인. A52 R6.2 5/13 충족,8 초과 모두80us 미만, T12 median +166% 상대치. 측정오차 입증 아님. R2 52/72 충족,480 max jitter+36.74%/ppm+52.79%,4800 jitterP99+26%/T01P99+7.3us. Ultra 클럭9.2437→2.1817ppm 및 지터 개선, min margin47.1→208.3us, 60s 실측 한계. 설계자는 작은 미달에 무한 최적화보다 장기 확인 선택. B3s에서 Ultra10개 ppm 미달, 장기 판정 금지.

## 5. 후임 검증 순서
장기 결과 도착 시 identity/actual reuse/build-sign0/runner180-180/marker/환경/원본복구 및 전 ID 확인. 정상 무결성/연속성/late/terminal과 성능 분리. 기존 A4 60s와 180s T01/P50/P99/MAX,T12,T02,jitter/absppm/phase/>2T/CPU/branch/debt/margin 비교. T02는 동일 frame/run 분포, percentile 합 아님. P1/P2 exact는 실제 payload/metadata/sequence/ETL 근거, prefix 전체 PASS 금지. B3s는 short. 48k 기준 52/72/480/4800 및 1ms 선언 FIX;8 rates×5 native reps/32 rate-mode mapping/40표현, 160조합 모두 field 검증 아님. 기존 measure 경계 P0 actual submit,P1 ACX,P2 IOCP consumer, 아날로그/DSP 품질 주장 금지. 정상부하와 deliberate fault 분리, resource tester 전체 vs kernel 구분. 반복성/부하 차이 고려. 신규 불필요 시험 지시 금지. 결과 정리 후 설계자 최종 채택/고도화 종료 판단; 다음 부하 stage 승인 절차 진행 여부 결정.
미해결: 실제 C02 full/C03 partial/C04 zero EOS, C06 in-flight cancel race, C08 power-release, C09 prior defects, 과거 raw independent replay, driver-only/pool/MDL/leak 증거. 전체 HOLD 및 Stage2/3 잠금. 2차 YouTube+web,3차 실제 foobar+oxmuseEngine DSD512+web, 각4×180s+기존 보완240s, 동일 동결 artifact, 실제 별도 물리 출력/부하 증거. 이들은 현재 승인 아님. STEP08 실제 app shared/exclusive/Windows shared 호환성·게임·동시 공급은 별도. 기존 개발/검증 목적·헌법 변경 없음. 전임은 인수인계 문서만 등록, 제품/runner 수정·실행 없음.
