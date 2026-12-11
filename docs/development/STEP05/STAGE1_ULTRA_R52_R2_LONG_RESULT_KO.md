# STEP05·06·07 — U01-R2 1차 장기 통합 실측 결과 및 독립 검증 요청
[English](STAGE1_ULTRA_R52_R2_LONG_RESULT.md)

2026-12-11 KST. [승인](https://github.com/jjh212/SoundDevice/blob/ed68d74d0ef59f3337b3c94df6bd1e2fddbd6f7e/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_DIRECTIVE_KO.md). **PCM45/45, 정상 screen43/45, 제어3/3, 연속성 초과3건, 전체 HOLD.** 1회 승인 소진.

## 신원·원자료
- Approval ed68d74d0ef59f3337b3c94df6bd1e2fddbd6f7e; runner 5c88d9926d3e34f20dfd7761648fd9168cee5504, blob 601a423c2aa9c4e97604a31200c0b7a944729a1d, SHA256 34803623A4C8BE24800FB674B0EAEFC8FA139B2272CBE3019DD1F01446F5DF16.
- Original ZIP STEP07_Integrated_U01_R2_Long_S1_20261211-215550_d89a414d.zip, 592027283 bytes, SHA256 AA9F1A04A42E9355236A25C10C50A81E06BD1B11D0E175CB68DF2B1BD0CC6D7A. Submitted 7z stored volumes 314572800 +277454709 bytes; ZIP payload reconstructed through seekable virtual byte stream, SHA256 exact, no new archive published.
- Driver source 1cc792f2c234e2e0985143571127f1b17b3d6677; tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e. Actual SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E; INF 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304; CAT C637FA8B603690DD1F6F1D2EB7A6C53721EF519E7A3E521E85401D2ACB17CC6D; tester FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

ZIP manifest994/994 길이/SHA 직접 대조, manifest 외 추가0, runner Git blob 및 5개 바이너리/실행기 SHA 직접 일치. 복사된 원본60s build/status/manifest/trials/tester provenance/source map/tester map 7개 hash 일치. 원본 ZIP/994 entries 및 driver44/tester3 map 대조는 현장 기록, 이번 원본 ZIP 별도 전수 재분석 아님. Windows parser0 PS5.1.26100.10248, build/sign 모두 false, binary reuse true. preflight free24412725248B/pre-update24412164096B, 기존 signer/catalog/trust 현장 PASS, 실제 installed file/live endpoint 복구 보고(loaded-memory attestation 아님). 5개 usage snapshots Chrome18/WebView2 6/audiodg1/Explorer1, 실제 playback/route 미보고, 무부하/통제부하 주장 금지.

## 정상·제어
A4×180s, B39×3s, C01 2×3s 모두 실행, 843초 정상 목표 신호 수집, screen PASS 신호660s. Supplement145.6422622/180s. 모든 정상 PCM exact 358971 records/55641739 frames, error counters0; B11/B13=0 전 시험, 정상 terminal104B 직접 decode45/45 state5/reason2 또는3, accepted=published, pending/inflight/missing0. A52 P2 raw 51840360B(166155×312), signal8640000+60 zero tail, seed2762450592 기존 token 전수 대조0 오류. 나머지44개는 Results/terminal/manifest 검수, 별도 전체 payload 재생성 비교 미수행. P1 ETL 독립 decode 없음. 제어15개 idle checks PASS, NO_CREDIT 및 ACTIVE_QUEUED_CANCEL exact-prefix PASS. 의도 fault6/4 각각 accepted3/published2, frames1440/960 및14400/9600, pending/inflight0, active error995/bytes0, actual_running_queued_cancel1. in-flight cancel 별도 HOLD.
A52/B05만 ContinuityGate false 및 tester exit1; 다른43 exit0. Cleanup45/45. 수집 Exit0은 제품 PASS 아님. 단기41개 중40 screen PASS, B05 포함 2T 초과 별도. 10개 Ultra 단기 중 R2 내2(B16/B35), 초과8; 장기 승인 아님.

## 60초/180초 성능 비교
| Frames | T01 P50/P99/max ms (60→180s) | T12 P50/P99/max ms | T02 P50/P99/max ms | Jitter P99/max ms | abs ppm | Phase P-P ms | >2T | R2 |
|---:|---|---|---|---|---|---|---|---|
|52|1.9827/2.6743/3.3207 → 1.9962/2.6753/3.442|.0958/.4645/.7614 → .0651/.4648/.7863|2.1221/2.8407/3.5628 → 2.1101/2.8426/3.79|.476167/.945567 → .483867/1.202967|2.181726→1.522792|4.099633→5.994467|0→2|within→exceeded|
|72|2.9902/3.3353/3.9122 → 2.9971/3.2853/4.1|.0398/.1697/.7712 → .0395/.1452/.544|3.0317/3.4209/3.9804 → 3.0328/3.3613/4.1714|.5013/.8988 → .5009/1.0039|3.786747→1.002785|1.2469→1.9321|0→0|within→exceeded|
|480|19.9344/20.4357/20.9125 → 19.9337/20.4733/21.0779|.0455/.3283/.5789 → .0444/.2311/.5953|19.9928/20.515/21.0121 → 19.9917/20.5549/21.3536|.5682/1.3674 → .5989/.9661|7.639665→.460581|1.431→1.2738|0→0|exceeded→within|
|4800|199.8645/200.5073/200.6775 → 199.8448/200.4161/200.7045|.0665/.4472/.6749 → .0796/.2984/.4764|199.9519/200.5529/200.7437 → 199.946/200.5258/200.9723|.756/.8686 → .6749/.9382|2.447418→.751528|.9498→.9579|0→0|exceeded→exceeded|

이번 R2 장기 기준1/4 충족(480). A52 R6.2 초과 T01 P99,T12 전부,T02 전부,max jitter,phase,continuity; R2 max jitter/continuity 초과. A72 max jitter1.0039ms>1ms; A4800 jitter P99 .6749ms>.6ms. 각 span 및 비통제 실사용 차이, 성능 회귀 인과 단정 금지. 
**보고 메타데이터 결함:** 기존 runner Invoke-NormalTrial의 [int]$valid 파라미터가 Ultra 성능 평가에서 $valid=$true/$false로 덮여 Trials.csv ValidBits=1로 기록(11 Ultra: A52,B01/05/06/12/16/20/24/28/32/35). 실제 Context.txt A52=16/B05=32 등이며 tester 호출은 그 전에 실행됨. 원본 CSV 수정하지 않음; 포맷 판정 Context 기준. 기존 runner부터 존재하는 보고 변수 충돌이며 이번 최소 시간 변경과 별개. Context/Trials 표시 일치 결함 독립 검토 요청, 추가 수정 승인 없음.

## 연속성 세 건 및 시간 보정
A52 T=1.083333ms, P1 packet22359→22360 2.1762ms(첫 P1 기준24.2241122s),33735→33736 2.2863ms(36.5482756s). B05 44.1k float32/32/48, T=1.088435ms, packet896→897 2.2211ms(0.9764856s). 각 signal P1 adjacent QPC 직접 재계산. A52 P1 min/max .7574/2.2863ms, pre-release→직전 P1 margin166151개 min .1596/median .9497ms(60s 보고 .2083/.9235), B05 min .3575/median .9444ms. 실제 callback/ReleaseBuffer return 지연 아님. B54=60941,55=21468/1418.213ms,56=1621/1418.213ms,57=162/lead .2823ms,58=39175, 재구성 debt max5.2006/final0ms(60s3.1836/0). B05 debt max2.5123/final0, B55/56 23.4973ms 각각. A72 B53 1회 packet42007, B54=667,B55=10/1.7567ms,B56=0,B57/58=0; trace B56−B55만으로 내부 debt 음수 단정 금지. A72 2T0, 정상 PASS, 성능 초과. A52 B50 3개, B05 4개, notify-return floor 전수 직접 측정 불가. CPU tester 단일코어 A52 7.7211%(60s8.39535%), A72 2.2294%, B05 6.0225%; A52 peak WS67784704B/max private58744832B. 공급 중단/late 없음. 연속성 미달이 PCM 손실과 동일하지 않으며 아날로그 팝노이즈 직접 증거 아님.
전체 HOLD, C02/03/04 EOS, C06 in-flight, C08/C09/과거 raw HOLD, Stage2/3 lock. 추가 제품/시험기/runner 수정 및 실측 없음. 원자료는 사용자 파일로 보존, Git에는 보고만 등록. 검증자 독립 판단 요청.
