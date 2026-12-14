# ASIO A04 — C04 최종 호스트 프레임 비교 결과 및 대표 H68 선정
[English](A04_C04_FINAL_COMPARISON_RESULT.md)

2026-12-14 KST · 구현자 · 기준 63aa3a9cf73b3bfc49947da0870570eb342b3a71. [시험 준비](A04_C04_FINAL_COMPARISON_PREPARATION_KO.md) · [C03 동결](A04_C03_RECOVERY_FIELD_RESULT_KO.md). H32 FAIL, H64/H68 PASS. 동결 C03 및 대표 H68 선정, 나머지 rate 검증 진행 대상. A04 전체 완료 승인 아님. C05/C02/A02/A03-C03/WASAPI 및 기존 실측 보존. 제품/측정기 변경 및 빌드 없음.

## 증거 및 실제 환경
ASIO_A04_C04_20261214-175542_c1a81d01.7z.001~006, 총376413373B, 제출 manifest 6/6 직접 SHA256 일치. libarchive 전체 44files/3dirs/456257754B 정상 추출. 보존된 C03 소스6/6, 측정 소스5/5, runner 실제 SHA256 0ace46a9573944f6d398dbbb86f00fdfa1fc8543bc3b77ef245d008c1adbda64 일치. 현장 BinaryHashes.txt의 C03 DLL 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8, C02 host dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97 및 C01 consumer 0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b 기존 기록과 일치; 바이너리 원본 미제출/직접 재해시 아님. Context BuildPerformed=False, Result=False(실패 후보 포함), 임시 등록 정리 확인 기록, 레지스트리 직접 조회 아님. 17:55:42.7806445~18:03:54.0762749 KST, Windows10.0.26300.0, 20 logical processors, 기존 조건 동일 추가 외부 부하 없음(배경 부하 미통제). 48k stereo PCM32LE sample type18, min32/max4096/preferred128/granularity1, 실제 createBuffers0, H32/64/68, S68, logical latency=H, QPF10MHz. 모든 consumer data write mapping denied1. SDK/제한 소스/바이너리/원자료 비공개.

## 전수 검수
기존 분석 코드 재사용, H32에만 생성 P0 1블록 추가(174571 vs P1 174570) 명시적으로 분리. 실제 수신된 모든 P1/P2 raw를 독립 token reference uint32(frame*2654435761) XOR 0x62ed149b/0x93bde741와 500000f 단위 전수 비교, 변조0, 관측 prefix 차이0. P1의 generation/half/position/frame/proof, P2 seq/epoch/first_frame/flags, span별 P1 실제 generation/offset/frames/QPC/proof, continuity/time order 확인. P0는 생성 메타데이터 및 결정적 기준 신호(미수신 마지막 블록의 별도 raw P0 저장 없음). H32 P0-P1 32f, P1-P2 40f, 총72f 미공급, terminal normal0, child1, callback_fault1/product_fault1, stop=-999. 정상 두 후보 P0=P1=P2 전량 exact, stop0/child0/normal1/fault0, H64 short tail28f 정상 공급. P1 prefill 및 P2 prefill/short tail 제외 steady percentile, all gap >2T/max, abs(gap-T), QPC least squares cadence/phase, span frame-weighted latency 제외 prefill, CPU QPC 차분/20 logical, valid samples 120/182/182 per process. Reblock residence proxy=max contributing P1 QPC minus span P1. P01 유일 성능 gate, P02~06 비교용; 단일 관측 한계, 측정기 CPU/메모리 포함. H32 비교 기간 차이. P1/P2 latency는 물리 출력 지연 아님.

## H32 실패 및 H68 선정
기존 C01 H32 5.5417초에서 C04 118.3826초로 지속 시간 증가(약21.4배), 그러나 P1 fitted rate 약47282Hz, peak debt4500.397ms/end1992.3765ms, 회복 불충분. 마지막 P0 generation174570은 P1 미취득(최종 유효 generation174569). Host switchBlock 소스에서 fill 후 outputReady 실패 시 callback_fault; 이번 메타 및 마지막 P0/P1 불일치가 해당 경계 실패와 일치. CaptureCore 16-slot full 등 내부 실패 가능성은 있으나 fault enum/queue occupancy 직접 증거 없으므로 원인 미확정. 최악 P2 gap18.7537ms 직후 여러 레코드 burst, 대응 마지막 기여 P1 차이1.0351ms, 이전/현재 P2-P1 .0145/17.7331ms. 이는 독립 공급 경계 지연 관측이지 ring full의 직접 증명 아님. 공급 성능 채택 탈락, 새 32f 최저 버퍼 경쟁 없음.
H68 대 H64: P2 >2T1765→29(-98.36%), jitter P99 1.602033→.543871ms, T02 P99 1.8147→.0801ms(-95.6%), reblock residence0, CPU .072046→.067705%. H68 P2 최대10.5689ms는 H64 10.2562ms보다 큼. H68 최대 P2 gap 대응 P1 gap1.5171ms, 이전/현재 P2-P1 .0175/9.0693ms; 소비/공급 스레드/OS 원인 미분리. H68 C03 앞선 180초 P2 >2T16/max7.6209와 이번29/max10.5689 차이, 환경 변동 및 일반 우위 단정 금지. C03 고도화 종료 및 H68 대표 선정, H64 정상 호환 후보 보존. S68 정책 변경 아님, 실제 앱 H 강제 아님. 나머지 7rate H=S(rate) 대표 시험 각180초, 유효 48k 결과 재사용. 포맷/수명주기/부하, A05/A06, 권한/라이선스 OPEN. 전체 A04 승인 요청 전 잔여 완료 필요. 
## 수치 및 증거 신원
| Metric | H32 | H64 | H68 |
|---|---:|---:|---:|
| Acquisition seconds |118.3825623|180.0073601|180.0077401|
| P0 generated frames |5586272|8640448|8640420|
| P1 frames |5586240|8640448|8640420|
| P2 frames |5586200|8640448|8640420|
| P1 blocks |174570|135007|127065|
| P2 records/spans |82150/246450|127066/254131|127065/127065|
| Final short record f |0 (abnormal)|28|0|
| P01 |FAIL|PASS|PASS|
| P1 all / steady gaps |174569/174568|135006/135005|127064/127063|
| P2 all / steady gaps |82149/82148|127065/127063|127064/127063|
| P1 >2T |1707|13|6|
| P2 >2T |677|1765|29|
| P1 excess sum ms |212.722300|1.982133|1.454500|
| P2 excess sum ms |286.443833|441.648267|51.829633|
| P1 steady gap <T/2 |0|0|0|
| P2 steady gap <T/2 |77|102|80|
| P1 steady gap p50/p95/p99/max ms |.5491/1.1272/1.3299/2.5482|1.5035/1.6654/1.8678/2.8821|1.5160/1.6647/1.9356/3.7342|
| P2 steady gap p50/p95/p99/max ms |1.4342/2.240765/2.756806/18.7537|1.5068/2.5152/3.0187/10.2562|1.5156/1.6664/1.935738/10.5689|
| P1 absolute jitter p50/p95/p99/max ms |.153867/.460533/.663233/1.881533|.250467/.361733/.536367/1.548767|.137833/.417667/.535892/2.317533|
| P2 absolute jitter p50/p95/p99/max ms |.318167/.833263/1.366533/17.337033|.245733/1.099633/1.602033/8.839533|.138833/.421067/.543871/9.152233|
| P1 fitted Hz/ppm |47282.067861/-14956.919566|47999.968989/-.646066|47999.974650/-.528118|
| P2 fitted Hz/ppm |47282.133463/-14955.552846|47999.965167/-.725685|47999.970233/-.620151|
| P1 end/max abs phase ms |1992.645133/4500.843500|.595433/3.225367|.154533/2.550267|
| P2 end/max abs phase ms |2001.101067/4499.791667|-.161367/8.311500|.155733/9.242267|
| T01 p50/p95/p99/max ms |.0001/.0007/.0008/.0404|.0001/.0006/.0008/.0280|.0001/.0006/.0008/.0416|
| T12 p50/p95/p99/max ms |.5692/1.5941/2.1297/18.7682|.8882/1.6237/1.8145/10.2680|.0099/.0545/.0795/9.0693|
| T02 p50/p95/p99/max ms |.5694/1.5943/2.1304/18.7683|.8883/1.6238/1.8147/10.2681|.0101/.0551/.0801/9.0705|
| Reblock residence p50/p95/p99/max ms |.5500/1.5687/2.0695/3.2581|.7290/1.6073/1.7856/2.8821|0/0/0/0|
| Host CPU s |2.859375|2.140625|1.906250|
| Consumer CPU s |.421875|.453125|.531250|
| Host/consumer CPU % all 20 logical |.120768/.017818|.059459/.012586|.052949/.014756|
| Combined CPU % |.138587|.072046|.067705|
| Host sampled WS/private max MiB |105.89453/98.30469|105.89453/98.33594|105.89063/98.30078|
| Consumer sampled WS/private max MiB |95.77734/91.65234|95.75781/91.62500|95.76172/91.63281|

| R3 counter | H32 | H64 | H68 |
|---|---:|---:|---:|
| planned/entries |174569/174570|135006/135006|127064/127064|
| overdue |17839|231|82|
| extensions |56867|5015|3793|
| repayments |99656|1325|481|
| repaid ticks |73153823|1810724|727045|
| peak debt ticks |45003970|25024|18456|
| end debt ticks |19923765|0|0|
| max wake late ticks |20339|19885|24795|
| QPF |10000000|10000000|10000000|

| Evidence | SHA256 |
|---|---|
| .001 |97fb1db9e77e66b0073ef2c75593df6a2e007fa61ea83990650641348f2f2c59|
| .002 |d8298b9a37209820b411887546faa5854972e8f1e923e0566b97deafe395c102|
| .003 |f782c6c07d49d1a866b1b489e4e656be1c3b8061b9e536dd7dcb4cbbd93c7fc5|
| .004 |71bd6e8df8687b4a4f5100ee6fe9d5fa2d63c33ea26e41dc0a1016f10a4a9c7c|
| .005 |af65d2e0e4c1ed7ba913dd9509d41e6c03457388b61b64461addceb3ff5b28b6|
| .006 |cf298dd74003017486e76f7a52ada276258ec4312e329c6c0f7b5e6c474d5b10|
| Concatenated archive |b5dee26c27e3807558a177c6b988eaa1df6b83b5c623ba6f39154118e767151d|
| Context.txt |956c035a9d9f875b5f5d3db3d8d41968eb8529e9333141a298c53de730cc8e1f|
| Matrix.csv |35ac6e755bf99d34933d7e1b875b8bac5637728dcc11b0544ae879f6987e5207|
| BinaryHashes.txt |59fe98e94c88987ce022178c014bcfb8384b6c7e60919092bf7523494c662d10|
| FrozenC03Sources.txt |d0cc5858eae1591b77cdb10837f39fb9fa1181c7ff7601d56e25bfa2a7f03bfd|
| MeasurementSources.txt |d4f0df97f69de7ada0b2ba021119b4c95aaccb96f509a9b1bd1bf911bb5e89f2|
| H32/R3Stats.txt |f27e1892d38d5b2f4c4a084b8519c5c06b6545d88b867f2206acd7aed1e8d3ee|
| H64/R3Stats.txt |5624350eae096c591569e4c663f5b1017950d3b06dd74aaa41088e11443fd603|
| H68/R3Stats.txt |f6ff377b57c2350d599356dee0729912cb1a07524457874806087b83cc6a1938|
| H32/P1.pcm |2074631acff2586dabd9e1d7e01ebd10468d09f55e5a9f993a577118e0d3a1f7|
| H32/P2.pcm |84dab310864d4fb92b877b5458dcdc1e142eed60c9d4c4c22ac79e9d1144ffdf|
| H64/P1.pcm and P2.pcm |1f5b131be38966f8a9d905e1738237f2995b1a70596bdb6b9008d34818fa5372|
| H68/P1.pcm and P2.pcm |bc76504ba7cc1a3ecedbb616e9d7c710d51ca47822a6a81062407b18d71f98e8|
