# SH02 — 공유 H32 공급 안정성 고도화 실측 결과 및 독립 검수 요청
[English](SH02_H32_STABILITY_REFINEMENT_RESULT.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/95b5bd3304c5706e671082658f1de0d90502761a/docs/development/STEP08/SH02_H32_STABILITY_REFINEMENT_DIRECTIVE_KO.md) · [준비](SH02_H32_STABILITY_REFINEMENT_PREPARATION_KO.md)
2026-12-16 KST · 구현자 · 20261216-040849_31b2d44f · 제품07b8a3128e0ce5f5ae4cf8d93751779ede11f31b. **동일 계측 SYS에서 8/8 정상30초 exact, P01 5 PASS/3 HOLD(잔여 내부 debt), 복구 기능 PASS. SH02 공통 lead 정책 전체 채택 비권고.** SH01 누적8 성공 보존, Golden 승격 없음.

## 실측 및 비교
| Fs / H | P2 rate % | Peak/final debt ms | P1 >2T prior→SH02 | P2 >2T prior→SH02 | P2 short prior→SH02 | P2 jitter P99 ms prior→SH02 | T12 P99 ms prior→SH02 | Receiver CPU % prior→SH02 | P01 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
|44100/29|99.999206|146.4535/0|673→944|930→2151|157→2023|.741104→.839204|.1728→.4590|10.0558→6.69093|PASS|
|48000/32|100.000914|25.0147/0|497→641|1365→2258|1625→2731|.787533→.818833|.4424→.4575|8.19195→5.65287|PASS|
|88200/59|99.997441|147.2866/0|518→767|809→1545|449→1177|.740566→.803766|.2611→.4492|6.73846→5.44520|PASS|
|96000/64|99.999094|23.9594/0|494→602|1303→1000|1583→548|.786533→.772033|.4419→.2685|9.64048→9.38286|PASS|
|176400/118|100.000540|3.0857/.3590|486→646|1120→876|1170→200|.777266→.761266|.4377→.1841|9.12298→10.99310|HOLD|
|192000/128|100.000328|81.6498/.4135|518→629|1229→867|1284→195|.785033→.746933|.4390→.1797|8.81255→8.75991|HOLD|
|352800/235|100.000583|6.0835/.4138|578→617|1373→1211|1355→850|.789300→.794300|.4404→.4087|10.72920→9.06926|HOLD|
|384000/256|100.001028|2.6279/0|561→739|1339→886|1328→146|.788133→.761133|.4389→.1441|10.83710→5.49587|PASS|
실제 H=S 8/8, 44100 PCM16 stereo/나머지 float32 stereo, actual FIFO B85 0B/0hns status0, min5215hns/declared5000hns. 8개 정상 terminal, B11/B13/B31/B70=0, format/sequence 오류0. P2 endpoint spans 합계239995.6582ms. 실제 B67/B68 및 B53/B55 전수 debt 재계산 일치. 176.4/192/352.8 잔여 .3590/.4135/.4138ms HOLD, 나머지5 PASS 권고. P01 exact/continuous 모두 성공과 clock recovery 종합 판정 구분. T01/T02 NOT_MEASURED, T12 취득→소비 경계. 새 숫자 합격 관문 없음.
P1>2T 4325→5585(+29.13%), P2>2T9468→10794(+14.01%), P2 short8951→7870(-12.08%), P2 excess988.829838→1225.424932ms(+23.93%), 수신기 CPU 8조건 동일 가중 평균 9.266065→7.68625%(-17.05%). B69 107→36, B70 0. matched adjacent360347 pairs, BothLong3981→5309/P1-only344→276/P2-only5487→5485. P2 추가 초과 절대건수는 거의 동일, 양 경계 초과 증가가 전체 증가 대부분 설명; 단계별 병목/인과 미확정. 실제 B62/63 대응 표본31회 기존 T/8 초과 및 남은 debt>0(44.1/48/88.2/96/176.4/192/352.8/384 각5/5/0/5/4/5/4/3), 전수 lead 활성 횟수 아님. 88.2 표본 미관측은 실제 미작동 증명 아님. 44.1/88.2 peak debt 146.4535/147.2866ms 크게 회귀. 96/384는 P1 초과 증가에도 P2/short/지터/T12 개선 및 종료0. 특히 384 P2>2T -33.83%, short -89.01%, peak8.4108→2.6279ms, receiver CPU -49.29%. 검증자에게 384 우선 조건별 검토, 96은 peak 회귀 포함 판단 요청. 44.1/48/88.2 기존 lead 정책 유지 권고, 176.4/192/352.8 P01 HOLD로 미채택 권고. 후보 통째 채택 금지; 후속 수정/시험 승인 대기. 단일 관측 비교로 인과/재현성 확정하지 않음.
## 자체검수
Full404754390B/Review10675266B SHA256 직접2/2; 추출1264/1223files, 1271282845/56636282B. 공통1223/1223 직접 hash 일치, 8 manifest1067/1067 크기/hash, Complete contract/row/manifest 일치. P1 raw ETL event2 104B TraceChunk vs P2 96B header+QPC full header/sequence/payload exact360415records/41451876frames; event3 boundary213178 CSV multiset 일치. 360355 observation records raw P2 timestamp/embedded P1 timestamp/frame/sequence 일치; adjacent gaps counts 직접 재계산, B53/B55/67/68 debt 일치. Windows ProcessTrace 재실행 아닌 실제 ETL provider header/payload decode. 복구2001records/144072f 및 24 boundary raw exact. 실제 dual unsigned SYS, nontrace log/binlog SHA, signed SYS/INF/CAT 및 설치 복사본과 tester EXE receipt 일치. nontrace CL 2개 관련 command에 trace define0, trace 2/2 define, 각 link evidence. 일반 빌드 미서명/미설치, 런타임 검증 아님. 변경3 source 실물 Git blobs 및 SHA 직접 확인, 44map 중41 동일 기록(보호 전체 실물 직접 대조 아님). 기존 signer, parser/build/sign/catalog/mapping PASS, 기존 C4996 warning1. 복구 SYS/INF/CAT 기존 pins 일치, min10204hns 복귀, journal 없음, 기능 PCM PASS. route/exclusive priority/loaded-memory 별도 미검증. RAW 공유/독점 분리 불가, 격리 후보 유지. 원자료 비공개.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | c67b9a14f9d9d569cd4065b6d670396d2c082a97477d5c07daee8ab86e59b5e0 |
| Builder (console) | 01445cb1bd54f2b997c43099c5976355bbab7ca3954e9c464adf843ad9500509 |
| Nontrace unsigned SYS | c00efac845cddb94265a7a4d3de187721749ff172d03931a7ca23bff8ffb2ac2 |
| Trace unsigned SYS | 9fde4462031c92ef37f96e6508d997bf465e06627e388276833b145832151316 |
| Trace signed SYS | f93837c11b7e97943a87304de30cd7c6f24fd24c9d22cbf6e7eba107e8c8d93b |
| INF | 66ab3af815e2cc90346e6b6ea9c7aaa55bbb74bc1a45245ba461eff6c7f66b61 |
| CAT | 002123a18803a9c28d88a6bd8d8341dc7e849aeb49d1a0c846a4ba12e2143afa |
| Tester EXE | 248a3b6e302bdb6fae9bdd79a684827c62ae603183f7b19389cab9a66bccb1ea |
| StreamEngine.cpp | 760851305e5ba2b3078c909d4434fe01df7852a646cabff1e3b1d7ac9821739d |
| StreamEngine.h | 64aa32beb11c805bd6fcc485cefb42e3a6877a3f9cccef0e351457bcbe875ed1 |
| RenderCircuit.cpp | 9b5843e284c13200a02dd75a774772c20fd9e36998553ac0648d357ae35912da |
| Full .001 | 30c0499f4115478743b7186e32a9013310e5fa8f83a3951e0cee23e4852ca912 |
| Review .001 | fd6ab3d05023ff29168f8962ee22659d1aa9ceea06d9df2e64b20c1d9bdabba8 |
| Derived CSV | 596d02b28ba32fee25bf00797b472c46193a3ab977399b9bf401198801ba7cfb |
