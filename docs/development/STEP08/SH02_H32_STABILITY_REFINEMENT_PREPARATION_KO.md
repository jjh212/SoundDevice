# SH02 — 공유 H32 공급 안정성 고도화 구현 및 통합 실측 준비
[English](SH02_H32_STABILITY_REFINEMENT_PREPARATION.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/95b5bd3304c5706e671082658f1de0d90502761a/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_DIRECTIVE_KO.md)
2026-12-16 KST · 구현자 · rc.5 기반 별도 codex/sh02-h32-stability. 제품 변경/실행기 등록 및 정적 대조 완료. Windows 일반/계측 빌드와 실측은 미실행. 기존 rc.2/3/5 성공 및 Golden 보존.

## 기존 동일 레코드 분석
각 성공 epoch P2_observations.csv의 record_seq/first_frame/frames 연속 및 동일 QPC frequency로 대조. 360358 rows, 인접360350. delta(P2)-delta(P1)=delta(T12) 일치. P1>2T4325, P2>2T9468, P1 short0/P2 short8951(half-T 기준). 기존 합산 재현. P2-only long 5487건(57.95%), 양 경계 초과3981, P1-only344; P2-only의 T12 증가 중앙값 주파수별87.75~294.6us, P1-only T12 감소 중앙값 -86.6~-38.2us. 어느 한 전달 단계의 인과로 단정하지 않음.
| Fs / H | Source | Obs records | Both >2T | P1-only >2T | P2-only >2T | P2-only short | B53 / B55 | B69 / B70 | Sampled pairs / remaining debt / cap+headroom |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
|44100/29|rc.5|45621|622|51|308|157|1333/14093|0/0|52/26/9|
|48000/32|rc.2|45000|464|33|901|1625|1223/12795|11/0|51/19/5|
|88200/59|rc.3|44848|488|30|321|449|1113/7510|3/0|51/7/0|
|96000/64|rc.2|45001|456|38|847|1583|1244/12903|13/0|51/12/4|
|176400/118|rc.2|44849|442|44|678|1170|1304/13512|15/0|51/29/5|
|192000/128|rc.2|45000|478|40|751|1284|1290/13322|19/0|51/19/4|
|352800/235|rc.2|45039|520|58|853|1355|1514/15327|20/0|51/22/7|
|384000/256|rc.2|45000|511|50|828|1328|1558/15809|26/0|51/22/4|
|Total|3 binaries|360358|3981|344|5487|8951|10579/105271|107/0|409/156/38|
현재 rc.2 Full 첨부는 311918592B/SHA256 1880b469c9bb27c3b658b75f4f12b992c7209a5e9d06bb39c9916aea7f5637bc로 기존393015854B/285e8fec99ffb6f546bf37bf5b962d2ab2a45c468ace30894b5e13e7867885f6와 불일치, 사용하지 않음. rc.2 Review SHA b07dfa324e2f83d4edc770d93a1d605b441e096dbb922cba547b2dcf18d3b465 일치, 성공6 epoch 각각 포함 manifest130/133 검증(P0/P2/ETL 제외3). rc.3/5 Full SHA eb2a65a639a797b2aaa64cc0891c6ca082be7082c16091c3f8bba903c985774e / c0c4a9bbeac39c8b69ffb14956b4dc16735765b3c8e2a8633605e690b1d3a069 일치, 각각133/136 manifest 전부 및 P1 ETL event2 QPC/frame와 P2 raw QPC/frame 44848/45621 observation 직접 일치. 6조건 raw P1/P2 재검증 아님. 기존 제출/실행 기록을 보호하고 재제출/재실측 요구 없음. 분석 CSV SHA256 54239cdbfa0bc6bbad8fc51a70ecce245ae59e0d79c57da98d250d158b6e2307.
PcmPublish의 P1 timestamp는 실제 승인 record 후 ETW/credit retrieve/mapped copy/CompleteOwned 전, P2는 기존 receiver 관측. 기존 7 credits/Pro Audio NORMAL, spool peak2096~4608B/32MiB, writer_failed0; full queue overflow 근거 없음. spool writer/receiver 스케줄링/credit/copy/ETW 별 세부 지연은 미계측, delivery 변경 근거 불충분. B69 107회/B70 0, B53 10579/B55 105271. sampled B59/60/61/62/63/65/73/57 같은 packet으로 대응한 409 표본에서 382 wake가 selected 이후; wake lateness 주파수별 중앙값173.2~187.9us. 156 remaining debt 중 38 실제 lead=T/8이고 slack/2>T/8, 동일 generation B57 callback 이후 estimator도 T/8 초과. B57은 예약 이전 estimator 직접 측정이 아니므로 이전 값 초과/전수 병목 증명 아님. 88.2k 표본 cap+headroom0. 제한된 표본이 부채 중 선행량 추가 여유 후보를 지지; P2 지연 독립 개선 보장 없음.

## 선택한 단일 안정성 후보와 FIFO 공통화
ASIO closure의 debt-only 성공 방향 참고하되 500us preventive 이식/새 x/H 금지. 기존 R3 returned/nonoverdue/healthy/lead-enabled, actual safety slack/2, learned EWMA cap=min(T/2,5000hns), debt repayment T/8(88200/59 T/4), floor/refill/one-defer/guard/PCM/ABI 동일. 실제 lead limit만 남은 debt>0이면 cap, 아니면 T/8. 목적 P1 overdue/장간격 감소 및 P2 전파 감소, P02~06 종합 평가. 기존 P2 경계/전달 코드 불변. 직접 원문 대조 R3 timer, debt/floor, PcmDelivery unchanged. 18432 arithmetic combinations: gate false zero, debt zero old identical, new <=cap/slack/2 and >=old; 실제 runtime 성능 미검증. RAW는 공유/독점 판별 불가, 동일 H32 독점에 영향 가능, 별도 후보 격리/승격 금지.
FIFO 별도 commit: 실제 stream creation DescribeDelivery에서 RAW boolean을 일반/trace 공통 보존. rc.5 정확 predicate의 diagMode 비교만 common state로 치환, nonoffload actual PCM16 44100/H29/2×116B 및 m_H32Source/source/MDL 검사 전부 동일. base128/capture/other H unchanged. 선언/정의 공통, B85만 trace 조건부. 동일 predicate 직접 문자열 대조, 새 공통 RAW state 기본false, 생성시 설정. runtime 미검증. FIFO/lead diff 별도, 44.1 성능을 한 원인으로 귀속하지 않음.

## 통합 실행
44 build inputs 중3 변경/41 동일, rc.5 Full SYS/INF/CAT 실물 hash 재확인 58286a47aff78c5a9ad9e79c7af1cec2873c940a82f98d4a5d995de4b4ac6d98 / 46b29e48239edd58e189c3f82013521688729c062061137fa71394bc465b313d / 58ba6b4bc443965bd3beeb2f2011a2ea71583ace5f5b7374cb8679349e76ca56. D: 원본 cache 보호 및 별도 candidate cache. 동일 소스 nontrace rebuild(미서명/미설치)→trace rebuild(compiler define 및 실제 compile/link log/hash)→기존 signer 1회→install 1회. 두 실제 빌드 아직 미실행. 44100 explicit PCM16 MATCH_FORMAT 및 나머지 기존 float32 proposal/signal, actual representation 확인; 동일 observer/credit/priority/30s window, matched gaps 집계 추가(측정 경계 불변). 8×30s=240s 순차 자동, H29/32/59/64/118/128/235/256. P01/P02~06, B63/67/68, B85, T12, T01/T02 NOT_MEASURED. 기존 안전 복구/3초 기능시험 및 native7z Full/Review volume SHA, 기존 완료기록 resume. 6GiB evidence 여유(구현자 운영 선택). 외부 부하/추가 후보/48·64계열/독점 반복/새 성능 합격관문 없음. launcher Start_SH02_H32_30.ps1 SHA256 23c437cce811e0dfae960ab142768b8b18715168d35d1146458bf4030382c9b1. 고정 Git blob, 실제 Windows parser 검사; runner929/builder271행 정적 delimiter/string/here-string 검사 및 단일 종료 확인. 실제 Windows parser/build/field 미검증. 독립 판정 전 채택 및 Golden 승격 없음.
| Artifact | Fixed commit | Git blob |
|---|---|---|
| FIFO common path | 277573779fe0a0fab1560ccfd28f4319241c65ad | separate commit |
| Debt-only lead | 07b8a3128e0ce5f5ae4cf8d93751779ede11f31b | separate commit |
| StreamEngine.cpp | 07b8a3128e0ce5f5ae4cf8d93751779ede11f31b | be3bdabe4204c143848335da1ce1d1b3a692094a |
| StreamEngine.h | 277573779fe0a0fab1560ccfd28f4319241c65ad | e159808ba7428b909a3656dd29af4918d7e09add |
| RenderCircuit.cpp | 277573779fe0a0fab1560ccfd28f4319241c65ad | 3f38cd8c6c4149da45708261569cad3fb7ed09cd |
| PcmSH02H32Test.cpp | 98848c7bf8ab9500b8dbf582ac237365bc418a7d | cdffc1c9c3610293012941ca2003b8a17c03c41c |
| Build_SH02_H32.ps1 | c0d4e38ca9a7e4246d9cc3da24c87609ffcd6864 | 6cd50fa60309930ba17de05e2fc386a15452a79c |
| Run_SH02_H32_30.ps1 | 63e77b9c8f482af8a361247ecb4e04bf6c356aa8 | c839850985ec7b38a26ddd97a11534730ffce674 |