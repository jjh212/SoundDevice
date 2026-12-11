# STEP05·06·07 — U01-R2 1차 통합 실측 결과 및 독립 검증 요청
[English](STAGE1_ULTRA_R52_R2_FIELD_RESULT.md)

2026-12-11 KST. [실측 승인](https://github.com/jjh212/SoundDevice/blob/20fe91aa554c7564d757d2dc39cc5b0525cef2e5/docs/development/STEP05/STAGE1_ULTRA_R52_R2_REVIEW_KO.md), [구현](STAGE1_ULTRA_R52_R2_IMPLEMENTATION_KO.md). **정상 무결성·연속성 screen45/45, 제어3/3, R6.2 목표 미달 및 통합 HOLD.** 1회 승인 소진.

## 1. 신원·증거 자체검수
- Approval: 20fe91aa554c7564d757d2dc39cc5b0525cef2e5; driver source: 1cc792f2c234e2e0985143571127f1b17b3d6677; tester source: f9db0a61f6a49137d9bf96bfddc85d07f9eae78e.
- Runner: 8b558f3e425dd6f5a36f7c9040b9c99fb5d397fd, Run_Integrated_U01_R2.ps1 blob 3e30cde755f2ba042be1cce9540fad08fd8e0e32; SHA256 B9171347E610436640CE7E6CB04B52444836F32F1585FE15404219A5A315E9A6.
- ZIP: STEP07_Integrated_U01_R2_S1_20261211-212612_3f36aff0.zip, 380663693B, SHA256 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB.
- Unsigned SYS (field report): 10062BC63D953FF050AF50E95B25E6AC366FC2D8279CBE64996AE5F760E782FA; signed SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

첨부 ZIP 직접 SHA256 대조, manifest994/994 길이/hash 일치, 추가 manifest 자체만. 실제 SYS/INF/CAT/tester/runner5/5 일치, runner Git blob 직접 재계산 일치. ZIP 내 SourceBlobs44/44는 pinned runner의 Base/Diagnostic와 직접 대조; runner map은 작성 시 후보 tree44/44 대조 완료. TesterSourceBlobs3개 및 기존 tester provenance 기록, 복사된 원본 manifest/build/status/product map/tester map hash 5/5 직접 일치. 원본 U01 최초 실패 ZIP/manifest83/83 대조는 현장 기록이며 원본 ZIP 별도 직접 재분석 아님. Windows parser0(5.1.26100.10248), driver build/sign/install 성공 기록, tester build=false/reuse=true, driver reuse=false. Unsigned SYS는 BuildIdentity/UnsignedBuildIdentity 기록, unsigned bytes 미포함. 기존 signer thumb4FBA74B65B856551C8AB7639AA7AD75AADAE7360, 만료2026-12-12 03:20:06 KST 현장 서명/catalog 검증. Free26019356672B, 1회 approval marker 포함. 원본 설치 파일/endpoint 복구 기록 성공(loaded-memory attestation 아님). 신규 원자료는 사용자 ZIP 보존, Git에 raw 미게시.

## 2. 정상 및 제어 결과
A52 first, A4×60s, B01~B39×3s, C01_RESTART_1/2×3s, 3제어 모두 실행. 순수 신호363s, supplement141.1709203s/240s, Exit0=COLLECTED_REVIEW_PENDING. Trials.csv 45/45 integrity/continuity/cleanup/raw/session/normal screen true, tester exit0, B11/B13/B53=0, >2T=0, PCM field P1/P2/synthetic signal exact100%. 정상 155002 records, 32601751 frames, P2.bin 합계205232988B. TerminalStatus104B 직접 decode 45/45: state5/reason2 또는3, accepted=published=결과 counts, pending/inflight/missing0, first_missing Unknown, 고유 session45. Results.txt 오류 필드/ETW lost/malformed0. A52 P2.bin signal2880000+zero tail72 전수 독립 비교0오류(55386 records, 2880072 frames, seed2762450592). 나머지 44개는 tester 결과/terminal/manifest를 대조했으며 payload 전수 별도 재생성 비교 및 P1 ETL 독립 decode 미수행.
- C05_C06_IDLE_C07: ControlChecks.csv 15개 PASS, IDLE_PUBLIC_CONTROL_GATE PASS.
- C06_NO_CREDIT: intentional state6/reason4, accepted3/1440, published2/960, first_missing960/missing480, pending/inflight0; exact-prefix gate PASS.
- C06_ACTIVE_CANCEL: actual_running_queued_cancel=1, cancel_error995/bytes0, RUN state2, before→after pending2→1/inflight0, accepted/published1/4800 유지. 이후 deliberate no-credit terminal6/4 accepted3/14400, published2/9600, first_missing9600/missing4800, pending/inflight0. ACTIVE_QUEUED_CANCEL_EXACT_PREFIX_GATE PASS, NO_CREDIT gate PASS. 제어 terminal state6은 의도적 자극이며 정상시험 fault와 구분. 해당 결과는 현행 시험 범위만; actual in-flight cancel/EOS/power-release 미포함. 제어 P2 별도 payload decode 미수행.

## 3. 장기 성능(48k16, NORMAL7 credits)
| Mode (frames) | T01 P50/P99/max ms | T12 P50/P99/max ms | T02 P50/P99/max ms | Jitter P99/max ms | abs ppm | Phase P-P ms | R2 proposal |
|---|---|---|---|---|---:|---:|---|
|52|1.9827/2.6743/3.3207|.0958/.4645/.7614|2.1221/2.8407/3.5628|.476167/.945567|2.181726|4.099633|WITHIN|
|72|2.9902/3.3353/3.9122|.0398/.1697/.7712|3.0317/3.4209/3.9804|.5013/.8988|3.786747|1.2469|WITHIN|
|480|19.9344/20.4357/20.9125|.0455/.3283/.5789|19.9928/20.515/21.0121|.5682/1.3674|7.639665|1.431|EXCEEDED|
|4800|199.8645/200.5073/200.6775|.0665/.4472/.6749|199.9519/200.5529/200.7437|.756/.8686|2.447418|.9498|EXCEEDED|

A52 R6.2 13개 수치 중 8개 초과: T01 P99, T12 P50/P99/max, T02 P50/P99/max, PhasePP. Jitter P99/max, abs ppm, T01 P50/max 기준 이내, continuity0. R2 기준 전체 이내. A72 R2 이내, A480 max jitter1.3674>1.0ms, abs ppm7.6397>5; A4800 T01 P99 200.5073>200.5ms, jitter P99 .756>.6ms. A480/4800 성능 미달이나 무결성·연속성 screen PASS. 안전 성능 미달 후 계속 수집함. B39+C01 2=41개 SHORT_SCREEN_OK_LONG_RUN_NOT_APPROVED. Ultra B01/05/06/12/16/20/24/28/32/35 모두 R6.2 및 R2 단기 관측 초과(모두 abs ppm, B05 max jitter 추가 R2 초과), 3초 결과 장기 성능 입증 아님. 다른 40표현×4모드 160개 모두 실측한 것이 아님.
## 4. 이전 결과 대비 및 공급 여유
| A52 metric | R6.2 success | U01 failure | U01 retest | Prior driver comparison | U01-R2 |
|---|---:|---:|---:|---:|---:|
|60s complete|yes|no|no|yes|yes|
|B11 late|0|1|1|0|0|
|>2T|0|0 prefix|1 prefix|2|0|
|Jitter P99 ms|.485867|.476367|.463667|.475667|.476167|
|Jitter max ms|.952867|1.020667|1.248767|1.268467|.945567|
|abs ppm|9.243688|24.130361|19.979866|3.423422|2.181726|
|Phase P-P ms|4.019267|3.590367|6.195867|4.236833|4.099633|
|Min pre-release margin ms|not available|not available|.0471|.2325|.2083|
|Median margin ms|not available|not available|.7554|.9387|.9235|

이전 수치는 이전 고정 보고서, 이번 직접 ZIP. A52 P1 signal span2879916 frames/59998.3809ms, drift+.1309ms, Hz47999.8952772, interval55383, min/max .757/2.0289ms. pre-release→직전 P1 margin 순번 대조(두 preroll/zero-tail 제외) 55382개, min .2083/median .9235ms. QPC10MHz, 실제 callback/ReleaseBuffer return latency 아님. B54=22263,55=8277/549.1552ms repaid,56=629/549.1552ms added,57=54/last lead .2916ms,58=14336. 재구성 debt max3.1836/final0ms, boundary45582 rows, B50 3개로 notify-return floor 전 구간 직접 측정 아님. 전체 정상 B54=34705,55=12061/801.7665ms,56=920/805.7566ms,57=74,58=21110; 서로 다른 session 합계로 내부 debt 잔량으로 해석 금지. A52 process CPU one-core8.39535%, peak WS31502336B, private max22335488B(전체 tester, kernel-only 아님).
U01-R2에서 공급 중단 미재현 및 R6.2 최대 지터 기준 회복, R2 내 복귀. 이전 driver 비교에서 발생한 >2T2회 이번 0회. 단일 비통제 실행으로 완전 회귀 해결/특정 줄 인과 확정 불가. 5개 usage snapshot Chrome18/WebView2 6/audiodg1/Explorer1, playback/output route 미보고, 무부하/통제부하 주장 금지.

## 5. 상태
45/45 screen,3/3 controls, 2/4 장기 R2 성능 기준 충족, A52 R6.2 목표 미달. 6개 NOT_RUN_HOLD: C02_FULL_EOS,C03_PARTIAL_EOS,C04_ZERO_EOS,C06_INFLIGHT_CANCEL_RACE,C08_POWER_RELEASE,C09_PRIOR_DEFECTS. 과거 raw 검증 및 Stage2/3 lock, 전체 HOLD/IntegratedApproval=false. 원본 복구 확인. 추가 실행/소스/runner 수정 없음. 독립 검증자에게 원자료 검토와 다음 단계 결정 요청. 사용자 추가 현장 작업 요구 없음.
