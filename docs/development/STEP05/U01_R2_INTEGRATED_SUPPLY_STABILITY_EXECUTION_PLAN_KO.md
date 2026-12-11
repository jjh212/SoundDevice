# STEP05·06·07 — 공급 안정성 통합 후보 단일 빌드 및 단계별 검증 준비 계획
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_EXECUTION_PLAN.md)

## 1. 목적 및 승인 경계
[독립 성능 영향 검토](https://github.com/jjh212/SoundDevice/blob/d619cec3e3da770d391dff2d97fdb19600f11e1a/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_CANDIDATE_REVIEW_KO.md). **C01/C02 후보 그대로 유지; 하나의 driver 증분 빌드 및 동일 산출물의 1→2→3차 최소 검증. G01~05 해소 및 성능 보존은 실측 전 HOLD. G04 직접 해결 미구현.** 이번 제출은 실행 준비 계획과 고정 소스맵이며, 신규 실행기 구현·승인 또는 빌드/서명/설치/실측 수행을 주장하지 않는다. 추가 소스 변경0. 신규 빌드·실측 승인 없음. 기존 개발 브랜치, 성공 산출물, STEP08 및 원자료 보존.

## 2. 고정 신원 및 소스맵
- 동결 driver 1cc792f2c234e2e0985143571127f1b17b3d6677, 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce, branch codex/e02-u01-r2-integrated-stability. [44개 동결→후보 blob map](evidence/U01_R2_Stability_SourceBlobs.csv): 실제 Git tree 양쪽 nontruncated 44개, 43 동일, StreamEngine.cpp만 72687caad42fb6980bbd19eb1e9237b4088641b8→6472e7b95dbf3bf0d62eade8242005594b3086bc. 기존 장기 실행기 내 expectedMap의 Diagnostic 44/44가 동결 tree와 일치함을 직접 확인.
- tester source f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, [3개 blob map](evidence/U01_R2_Stability_TesterSourceBlobs.csv), EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 실제 현장 EXE 재해시는 실행 준비 시 필수; 이 문서의 Git blob 확인과 구별.
- 원본60s run STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0, ZIP SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB, manifest ED184C49907DD443B4550B768E8812B5C7A5258F7A7C59B42BD1A5FD36E63849(994 files), BuildIdentity 6E6A959E2D5278BEE23E745BD60BFF68CBD0483417D28705F99D73DB89A5721D, SourceBlobs 70AAF86E07484611027E19BA0C0F2EE48D470505B6880C12267803D0A601D9C2, TesterSourceBlobs 75F8D91E92227537F6188AF97FD00390F58D1BB780774BEB8C0431B9D5A18EDC. 기존 검증 방식 그대로 원자료/manifest/EXE 확인. 60s 원본의 unsigned SYS 10062BC63D953FF050AF50E95B25E6AC366FC2D8279CBE64996AE5F760E782FA, signed SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E, INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304, CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D. 이들은 비교/동결 신원이며 새 후보의 출력 해시가 아니다.

## 3. 실행기 기반 신원 및 신규 실행기 계약
기존 승인 스크립트는 수정하거나 그대로 신규 후보에 실행하지 않는다.
| 역할 | 고정 원본 revision / blob / SHA256 |
|---|---|
| [기존 driver 빌드·복구](https://github.com/jjh212/SoundDevice/blob/8b558f3e425dd6f5a36f7c9040b9c99fb5d397fd/docs/development/STEP05/Run_Integrated_U01_R2.ps1) | 8b558f3e425dd6f5a36f7c9040b9c99fb5d397fd / 3e30cde755f2ba042be1cce9540fad08fd8e0e32 / B9171347E610436640CE7E6CB04B52444836F32F1585FE15404219A5A315E9A6 |
| [1차 장기](https://github.com/jjh212/SoundDevice/blob/5c88d9926d3e34f20dfd7761648fd9168cee5504/docs/development/STEP05/Run_Integrated_U01_R2_Long.ps1) | 5c88d9926d3e34f20dfd7761648fd9168cee5504 / 601a423c2aa9c4e97604a31200c0b7a944729a1d / 34803623A4C8BE24800FB674B0EAEFC8FA139B2272CBE3019DD1F01446F5DF16 |
| [2차 장기](https://github.com/jjh212/SoundDevice/blob/17591b0ae626293ce76407cc4d3f7ba65cca7f82/docs/development/STEP05/Run_Integrated_U01_R2_Long_S2.ps1) | 17591b0ae626293ce76407cc4d3f7ba65cca7f82 / c1d21c1611d9bb807b70174251f309c199346889 / 71ECE054F76CE01EBCF24E90209063A3E86D39C68AD7B9AA16B70219EEE8DF93 |
| [3차 장기](https://github.com/jjh212/SoundDevice/blob/dd150db28f2b5e57653cf0d8994ad9fc65681fc5/docs/development/STEP05/Run_Integrated_U01_R2_Long_S3.ps1) | dd150db28f2b5e57653cf0d8994ad9fc65681fc5 / d097834df55af3cff01e701120fef2e53cd9f9be / 458AAB02C75A104D065BCC7ED94DF9A4621026BC26F5DF8B3CA883731A7BA3EB |

원본 revision/blob 직접 확인, SHA256은 이전 승인/원자료 기록값. 신규 실행기는 기존 build+long trial/terminal/복구 로직을 재사용하고 후보 신원, 단일 Build/Sign 경로, 이후 동결 후보 패키지 재사용, stage별 승인 및 marker, 결과 경로만 필요한 범위에서 연결한다. 신규 실행기 revision/blob/SHA256은 아직 미생성·미확정; 기존 runner의 고정 원본 SYS/EXE 해시 및 만료 signer를 단순 치환해서 바로 실행 금지. 새 실행기 제출 시 원본과 diff, PowerShell parser, 단계별 독립 승인 SHA, 실제 runner SHA256, candidate/source map/BuildIdentity 및 이전 stage 승인·결과·복구 증거 연결 검토 필수. EXE 인수 경로만 기존 원본 manifest에서 재사용, 새 driver는 실제 새 해시로 별도 기록. 기존 Stage3에서 비활성이었던 legacy regression 분기 유지, 절대 성능/무결성 기준 그대로. 기존 Trials ValidBits 변수 충돌은 Context 기준 해석, 수정 범위 확대하지 않음.

## 4. 단일 driver 증분 빌드 계획
1. 기존 BuildIdentity의 BuildRoot 및 unsigned cache 위치를 현장에서 읽기 전용 확인. 원본60s의 IntegratedBuild_20261211-212612_3f36aff0 경로는 기존 실행기 명명 규칙상 예상 위치이며 실제 존재 확인 전 단정 금지. WDK10.0.28000.0, 기존 VS x64 MSBuild, Release/x64, SdpcmSyntheticTrace=true, SignMode=Off, EnableInf2cat=false, 기존 SDK/toolchain 동일성 확인.
2. 원본 cache의 unsigned SYS/INF 및 source44개 frozen blob 일치 확인, 원본 cache 무변경 별도 BuildRoot로 복사. source map 44개 검증 후 StreamEngine.cpp만 후보 revision에서 받아 git hash-object --no-filters 일치 확인. 나머지43개 고정. 원본 빌드 중간 산출물/경로의 의존성, tlog, 컴파일·링크 출력 stale 가능성 검토; 복사한 cache가 적합하지 않으면 무단 Rebuild나 임의 fallback 없이 HOLD.
3. 기존 빌드 명령의 /t:Rebuild 대신 **/t:Build** 한 번만 요청(기존 /m /nr:false 등 유지). 변경 TU 재컴파일 및 link 실제 기록, 새 unsigned SYS가 동결 unsigned와 다름, link/package SYS/INF 일치, version 및 INF DriverVer 이외 내용 동일, 기존 cache 무변경, EXE 재빌드0 확인. 다른 TU 재컴파일은 빌드 의존성에 따라 발생 가능; 1개 TU만 실행됐다고 사전 주장하지 않음. MSBuild 성공 및 실제 로그 없으면 완료 선언 금지.
4. 서명·패키징은 별도 승인된 동일 lab signer/trust 및 기존 절차로 candidate SYS 서명→Inf2Cat→CAT 서명→SYS/CAT 및 catalog 내 SYS/INF 검증. 새 BuildIdentity에 candidate SHA, source-map SHA256, unsigned/signed SYS, INF/CAT/EXE SHA256, signer thumbprint/NotAfter, toolchain/runner/approval/빌드로그 신원 기록. 2·3차는 이 동일 승인 패키지 재사용, 재빌드/재서명0. 원래 설치 상태와 복구 패키지 신원·유효성 별도 검증.

## 5. 실제 실행 차단 조건
기존 lab signer 4FBA74B65B856551C8AB7639AA7AD75AADAE7360의 기록 만료 2026-12-12 03:20:06 KST(타임스탬프 없음). 현재 유효한 대체 signer/trust 및 **복구 패키지의 유효 서명** 미확인. 기존 실행기는 candidate와 rollback SYS/CAT 모두 같은 승인 signer 및 60분 잔여 조건을 요구한다. 새 후보만 서명해도 기존 rollback 만료 문제는 해결되지 않는다. 원본 성공 바이너리/서명/패키지 보존, 정당한 서명 및 별도 복구 준비 절차에 대한 검증자 승인 필요. 기존 OS trust/boot 정책 변경·검증 완화·만료 인증서 재사용 금지. 60분 gate는 build/sign/update 전 각각 유지, 12GiB 및 격리 호스트/원본 파일/live endpoint 복구 gate 유지. 원본 endpoint GUID/앱 라우팅 복구는 별도 미확인 상태. 새 signer 및 rollback 신원 없이 실행 명령 제출하지 않음.

## 6. 동일 후보의 단계별 최소 검증
| 단계 | 환경 | 기존 동일 시험 | 다음 단계 조건 |
|---|---|---|---|
| 1 | 기존 1차 환경(무부하 통제 주장 없음) | A52/72/480/4800 각180s, B39×3s(포함 B05 및 타 포맷), C01 restart2×3s, 제어3, 보완 최대180s | 실제 후보 기존 기준 전수 평가 및 독립 승인 |
| 2 | 설계자 제공 저부하 | 1차 동일 | 1차 승인 및 동일 패키지, 2차 독립 승인 |
| 3 | 설계자 제공 DSD512 실시간 변환 고부하(캡처와 무관) | 1차 동일 | 2차 승인 및 동일 패키지, 3차 독립 판정 |

각 정상45/제어3, 신호 총843s, 기본720s+보완 최대180s(설치/복구/증거 저장 제외). 세 단계의 유일한 실험 조건 차이는 외부 부하. 별도 부하 측정·제어 없음. 기존 유효 동등 증거(동일 tester/ABI/포맷, 미변경 제어 코드 및 이전 raw)는 회귀 범위 판단과 비교에 재사용; 변경된 timing의 현재 동작이나 미실행 PASS를 과거 증거로 대체하지 않음. 현 단계의 보수적 최소 범위는 기존 통합 1회/단계이며 개별 G별 중복 빌드/실험 없음. 실패/불완전 복구 시 기존 안전 중단; 새 stage/재실행 자동 진입 금지. 별도 단계 승인과 marker 보존.
G01 A52 >2T0, G02 B05 >2T0, G03 A72 max jitter/clock/기존 B53 보호 유지 및 >2T0, G04 A52 고부하180s 전체 exact/late/B31/중단0, G05 A4 및 native regression의 기존 R2/R6.2/clock/delay 기준 충족, 정상 종료 및 복구. R2 A52/72 P99 T02≤4ms, A480≤21ms, A4800≤201ms; max jitter≤1ms, P99≤.6ms, 나머지 기존 전체 13항목 기준 유지(52 R6.2 별도 목표 .486/.953ms 등 그대로). 수치 및 기존 gate는 고정 long runner를 기준으로 사용, 임의 완화 금지. C01 B58은 early observation이지 실제 rearm 횟수가 아님. T12 변동 가능성 및 C01/C02가 우연한 제출 여유를 줄여 B31/late를 악화시킬 가능성 검증 포함. 실제 개선량은 미측정. 전체 HOLD 및 STEP08 대기.

## 7. G04 재발 시 원인 분리 (기준 시험에 WPR 기본 동시 실행 금지)
기존 자료에서 callback entry/lock wait/producer wake·ReleaseBuffer/ACX notification을 확정 분리할 수 없다. [기존 R6.4 WPR CPU+Power](https://github.com/jjh212/SoundDevice/blob/d619cec3e3da770d391dff2d97fdb19600f11e1a/docs/development/STEP05/Run_R64_Trace52.ps1) 및 [시간축 보고](https://github.com/jjh212/SoundDevice/blob/d619cec3e3da770d391dff2d97fdb19600f11e1a/docs/development/STEP05/R64_TIMELINE_RESULT_KO.md) 경로 재사용 후보. **별도 승인 시 한정 진단**, 성능 기준시험과 분리. 기존 설치 profile/event coverage 사전 확인, CSwitch/ReadyThread(실제 producer/receiver TID), DPC/ISR 및 idle/clock metadata, 가능하면 기존 provider의 notification/callback/timer 이벤트. 실제 확보 이벤트만 사용. QPC/ETL 정렬·loss 검증, producer Ready→Running 지연/실행 구간, DPC/ISR 점유 및 P1 gap 상관, 실제 B01/B02/30/31/50 시각과 비교. 기존 OS trace가 exact generation, callback entry 또는 lock acquisition을 제공하지 않으면 경쟁 원인 미확정 유지. C-S3-02는 in-flight 근거 및 안전성 확보 시에만 별도 검토. 진단의 부하 및 저장 비용 미측정, 추가 시간은 승인 시 확정. 진단 자체의 지터/지연을 기본 성능치로 대체 금지. 원자료 로컬 보존, 개인 process 정보 Git 공개 금지.

**요청:** 단일 증분 빌드/단계별 검증 계획 및 source map 독립 검토. 먼저 유효한 후보·rollback 서명 경로와 신규 실행기 고정 신원 확정 필요. 실행기 및 실제 실행 승인 전에는 현장 명령 제공하지 않는다.
