# A06-02-R2 — H32 적응형 공급 실측 결과 및 독립 검증 요청
[English](A06_02_R2_H32_FIELD_REVIEW_REQUEST.md) · [지시](A06_02_R2_H32_ADAPTIVE_DIRECTIVE_KO.md) · [구현](A06_02_R2_H32_IMPLEMENTATION_KO.md)
2026-12-15 KST · 구현자 · Run 20261215-190605_02b2be12 · 구현 고정 e471fb33d4cd9d77b51be678df707304a250c2db.

## 판정
**8/8 협상 및 H=S, P01 3/8 PASS, 5/8 FAIL. R2 채택 보류.** R1 0/8→3/8, first-last P2 관측 합3.1844803→182.6119764초(목표240초). 그러나 8rate 실제 P2 공급률 64.0422~65.1837%, 30초 성공 조건에도 약10.53~10.56초 최종 클럭 부채. 정상 cadence 회복 목적 미달. P01의 승인된 합격 관문은 변경하지 않는다. 3개 TARGET_PASS는 그 관문 결과이며 클럭 정상/최종 제품 승인과 다르다. 0.5ms 계약 최종 채택 보류, 기존 1ms 24개 성공 및 R1/R2 후보 모두 보존. 추가 구현/시험 없이 독립 검증과 후속 지시 요청. A06-03 대기.

## 증거 자체검수
Review 11414342B 직접 SHA256 계산 제출값 일치. libarchive 293파일/60655550B 전량 추출. 8개 Complete의 Row/manifest/contract 해시 일치, manifest 211항목 중 187/187 제출 포함 파일 크기·SHA 일치, 24개 P0.bin/P1.etl/P2.bin 제외. Full 568910192B 두 볼륨, 콘솔 test OK 및 제출 해시 목록만 확인; Full bytes, driver/tester binary 미제출로 독립 바이트 PCM/ETL 재디코딩 및 binary hash 재계산 미실시. Review 시험기 소스 3/3 Git blob 직접 계산 일치: 964d19d903e4b4ba963e350ed67ee227b150d7df, 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed, 4635c4f17110a094595bc2a0a93dab2aa759f5d4. MSBuild 및 MSVC14.51.36231 성공, 기존 인증서로 서명/검증 및 설치1회·복구1회. 복제 cache에서 종속 TU 재컴파일 및 INF stamping 발생. Authenticode digest와 full-file hash 구분.
8조건 P2 seq/first_frame/H 전수 연속, 모든 성공 제출 length/HRESULT/first_signal_frame 대조, P1/P2 clock16개 >2T, higher P99 jitter 및 phase pp 재계산 일치. P05 성공3조건 기존 측정기 보고 사용, 실패 OPEN. P06 프로세스 bracket 측정값(호스트·소비자·계측 포함). 

## 실제 계약 및 P01~06
minimum10204→5215→10204hns, default100000 유지; AUDIO/RENDER raw property QueryCR37 bytes0 OPEN. 8/8 실제 target H. P1=P2=22694801f exact(측정기 보고), P0 유효신호22694978f, 전체 성공 제출22696088f. 실패5조건 미관측 유효신호732f(각2H), 성공3조건 유효신호 전량 관측 및 마지막 명시적 zero drain555f 미관측(물리 소비 완료 증명 아님). 변형/누락/추가/순서 및 raw P0 대조 오류0 보고는 관측 P1/P2 범위, 전체 유효 신호 누락732f를 별도 명기. R1 예외 signal=0 결함 수정 확인. 성공3 정상 terminal, 실패5 state6/reason6, render event timeout or abort. 30초 조건 공급률이 낮아 생성한 유효신호 자체가 감소했으므로 30초 P01 PASS를 목표율 전체 PCM 시간량 보장으로 확대 금지.
|Hz|H=S|P01|P2 first-last s|P1=P2 exact frames|P0 signal unobserved|P2 rate %|P1/P2 >2T|P1/P2 jitter P99 ms|P2 phase pp ms|Fault|
|---:|---:|---|---:|---:|---:|---:|---|---|---:|---|
|44100|29|FAIL|21.001493|593166|58|64.042202|47/1725|.489204/.743204|7552.318502|B13|
|48000|32|FAIL|15.763195|490880|64|64.872636|37/737|.490933/.726533|5537.454267|B11|
|88200|59|FAIL|22.444879|1288796|118|65.099618|55/1038|.491866/.723566|7834.004622|B13|
|96000|64|PASS|30.003597|1869568|0|64.905722|77/1814|.488533/.734033|10528.076267|none|
|176400|118|FAIL|4.174702|480142|236|65.183682|7/223|.511566/.728566|1454.133144|B13|
|192000|128|FAIL|29.217018|3642112|256|64.923350|78/1885|.489733/.740533|10248.992200|B11|
|352800|235|PASS|30.003870|6860825|0|64.812173|72/1993|.490600/.727900|10556.246519|none|
|384000|256|PASS|30.003223|7469312|0|64.827866|84/2157|.497033/.725333|10551.444800|none|
P1/P2 >2T 합457/11572, 관측 기간 R1과 달라 단순 건수 우열 금지. R1 명목에 가까운 rate에서 8개 조기 중단, R2는 수명 연장 대가로 rate 약65% 및 phase drift 크게 악화. P1 median interval1.0236~1.0268ms, P2 median1.0196~1.0252ms, 명목 T 약0.667ms. 실제 최종 지연은 일반 T02 P99와 누적 virtual clock debt를 분리.
|Hz|T01/T12/T02 P99 ms|T02 max ms|CPU one-core %|Peak WS MiB|
|---:|---|---:|---:|---:|
|44100|OPEN|—|7.885|24.43|
|48000|OPEN|—|6.933|22.27|
|88200|OPEN|—|8.975|35.17|
|96000|2.1546/.5244/2.4575|3.0612|8.039|44.99|
|176400|OPEN|—|5.609|20.69|
|192000|OPEN|—|9.037|71.92|
|352800|2.1487/.4448/2.4483|2.8469|8.820|121.04|
|384000|2.1493/.4409/2.4464|2.9810|8.822|130.40|

## 적응형 진단 및 실패 원인
B60 activation8/8. B59–66 sampled, B67/68 최종 pause 성공3조건만 확보; 실패 final OPEN, last sampled≠terminal. B50은 retained startup/failure window, 연속 전체 notify 증거 아님. B53–58 실제 관측 합계, diagnostic capture 범위 기준. 176982회 extension 합64287.8663ms, 762회 repayment 합22.4527ms, 130082회 guard rearm. 성공3조건 extension-repayment와 final pause debt 일치. 
|Hz|B53 overdue|B54 extension count|Extension ms|B55 repayment count|Repayment ms|B58 guard rearm|Max sampled applied lead us|Last sampled debt ms|Final pause debt ms|
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|44100|78|20361|7554.5937|93|2.7082|15423|192.3|7181.7609|OPEN|
|48000|71|15267|5539.2956|73|1.8611|11201|164.7|5174.4079|OPEN|
|88200|105|21745|7836.7420|99|3.0801|15827|152.2|7711.7459|OPEN|
|96000|132|29107|10532.6263|104|2.8968|21363|180.2|10333.0202|10529.7295|
|176400|20|4046|1454.2248|23|.6929|2935|146.1|1098.9636|OPEN|
|192000|129|28327|10252.5834|127|4.2033|20802|145.5|9957.7792|OPEN|
|352800|125|29064|10561.5585|131|3.4970|21290|154.0|10369.3320|10558.0615|
|384000|142|29065|10556.2420|112|3.5133|21241|156.0|10366.5647|10552.7287|
직접 실패 B13 3조건, B11 2조건, B31 0. 모든 5조건 실패는 successful host ReleaseBuffer 구간 내부. R1의 357.7~550.7us에 비해 마지막 retained B50 gap 605.9~657.9us로 개선되었어도 중복/late 발생 지속. 소유권 보호를 제거하지 않는다.
|Hz|Fault|packet/current|last retained B50 gap us|last B50→fault us|Within successful ReleaseBuffer call|
|---:|---|---|---:|---:|---|
|44100|B13|20455/20454|638.0|73.8|yes|
|48000|B11|15340/15340|657.9|6.9|yes|
|88200|B13|21845/21844|637.8|30.0|yes|
|176400|B13|4070/4069|605.9|29.3|yes|
|192000|B11|28454/28454|606.2|6.1|yes|

## 구현자 판단 및 검증 요청
R2의 7T/8 guard와 full deadline 재예약 방식은 실제 wake→guard 재예약에 따른 지연과 통지 반환 기준 guard 연장을 반복시키고, 기한 연장을 모두 virtual debt로 적립하는 동안 T/8 회수 가능 slack이 거의 없어지는 구조와 관측이 일치한다. 실제 WDF 재예약 비용이 약1ms cadence의 유일 원인이라고 단정하지 않는다. 실패 전 R1/R2의 guard 선택과 host callback generation 경쟁의 근본 인과는 OPEN. R2를 채택하거나 guard를 더 늘리는 것은 목적함수에 맞지 않는다. 다음 검토는 R1/R2 evidence 기반으로 절대 유리수 시간축과 actual completion/notify-return ownership 보호 및 wake lead의 재예약 비용을 분리하고, 안정적 클럭 회복이 가능한 safe scheduling을 설계하는 방향을 요청. 기존 보호, counter/epoch, ABI, S=H, R5.2/R3 기존 성공 경로 유지. 무조건 중복 무시, 강제 completion, frame 재해석, 추가 부하, 기존 24개 전수 반복 금지. 승인 전 변경하지 않음.

## 복구 및 신원
원복 minimum10204, default100000, 3초144072/144072 exact PASS, journal false, 8/8 finalized exit0은 실행 완료 및 복구이지 제품 PASS 아님. Raw property 및 앱 route/priority OPEN. 
|Artifact|SHA256|
|---|---|
|Review .001 computed, matches supplied|28494F1C1AA30D76F27A97601718795B3372C9B6AB04FFF15E6AFBCC0FF323FC|
|Full .001 declared|780204DD57EC85603EAF798A711917DF84AC72BDD8DBDA1A80440D2ED7BB52A5|
|Full .002 declared|CA05782C081A7E844C9A7AD81A6E8C79E0447552D03D66BA0857AD5963CE750D|
|Signed SYS receipt|32C489CEB632C940C585A9E00EC3F2B8F66DA3BCDC95511019B6C5412294C9FB|
|Unsigned SYS receipt|63CCBB6BB17B5A843475237857605B005DAC00B54911997A401C09BAC1B52F8D|
|INF receipt|101E0A932E7C9E76161F03A33604892FC9970ABB3DDA0B3D04029CB6373E6739|
|CAT receipt|281AC01A2E5F14429AE1287CF0F652759AC275C6C7505B5A1F14DE1148CD9542|
|Tester EXE receipt|7BCDD4980B345101E14F84FBE189DF0EFD64986F151664E3AD400C7AD2F5C23B|
