# ASIO A04 — S=H 직접 공급 30초 실측 결과 및 기능 회귀 준비
[English](A04_SH30_RESULT.md)

2026-12-15 KST · 구현자 · [최신 지시](A04_SH_DIRECT_SUPPLY_DIRECTIVE_KO.md) · [준비](A04_SH30_PREPARATION_KO.md). **64/128/256/4096 정상 공급 PASS, 32 PCM exact이나 실시간 공급 FAIL.** 64 성공본 동결, 32 추가 탐색 없음. 제품 변경 없음.

Full 13996868B/83파일/131073925B, Review 2002110B/74파일/16478220B, archive SHA256 직접 일치, libarchive 전량 추출, 내부 manifest 82/82 길이 및 SHA256, Review 공통72/72와 manifest byte 동일. 실제 로컬 후보 15개 소스 SHA256과 현장 기록 15/15 일치. 바이너리는 현장 해시 기록(원본 미제출). Windows10.0.26300.0, i9-10900K/20 logical, Balanced, 14:26:39~14:29:30 KST, 외부 부하 지정 없음. Configure/BuildDirect/R3ScheduleTest/DirectSupplyTest exit0, 기존 padding/strcpy/export 경고. Windows unit 80조합/5555000f/8080 record, scheduler 40조합 PASS. 임시 등록 정리 기록.

5개 실제 H=S, 48k PCM32LE stereo type18, H getter 32..4096/preferred128/granularity1. PCM 7162240f 전량 P1/P2 및 독립 token 기준 직접 byte 대조 exact, 모든 record one span/offset0/flags0, P0/P1/P2 generation/half/position/frame/seq/epoch/proof/QPC 대응 및 정상 종료/stop0/child0/fault0/terminal1/normal1, 데이터 write mapping denied 기록. P0는 결정적 기준/메타(별도 raw 없음). 4096f는 353개 단일 레코드(레코드별 32768B PCM), 분할 없음. 32의 기존 실행기 Result=True/P01=PASS는 생성분 무손실 판정으로 보존; 실제 30.0089767초에 1394880f, 명목 30초 대비 45120f 생성 부족, steady 공급률 46481.799Hz=96.8371%, fitted 46333.725Hz, 종료 debt948.9614ms. 이는 생성분 누락이 아닌 시간축 미달. 종합 정상 실시간 공급 FAIL, 추가 수치 관문 신설 아님. C03 변경/후보 경쟁/32 재시험 금지. 128/256/4096 30초는 호환·정상 공급 증거, 장기 보장 아님.

P02~06 동일 경계: steady prefill 제외, 전체 gap >2T 및 max, jitter abs(gap-T), least squares/phase, frame 동등 가중 지연, CPU QPC 차분/20 logical(32 samples/process), sampled memory. QPF10MHz. T02는 P0→P2 전달 계측, 물리 출력 지연 아님. H별 T 다름. 기존 S64 48k 180초 P2 >2T 6건/약2건분→신규1건/약2건분, max gap3.9457→2.7079ms, T02 max2.8376→.6693ms, P99 .0943→.102197ms, CPU .138445→.169236%. 기존 S64 30초 declared load P2 >2T2→1, max3.1576→2.7079ms, T02 max1.1657→.6693ms, jitter P99 .696451→.698565ms, CPU .135385→.169236%; 배경 미통제/부하 불확실하므로 동등 부하 비교 아님. 단일 관측, 전체 우위/원인 단정 금지.

| H=S | 64 | 32 | 128 | 256 | 4096 |
|---|---:|---:|---:|---:|---:|
| Actual seconds |30.0062301|30.0089767|30.0098232|30.0043508|30.0151577|
| Exact P0/P1/P2 frames |1440320|1394880|1440640|1440512|1445888|
| Blocks/records/spans each |22505|43590|11255|5627|353|
| P1 observed Hz |47999.401367|46481.799062|47999.659613|47998.898105|47999.290395|
| P2 observed Hz |47999.336578|46481.767463|47999.686646|47998.805950|47999.321804|
| P1/P2 fitted Hz |48000.034751/48000.033877|46333.724777/46333.699503|47999.979017/47999.982071|47999.954457/47999.949333|48000.069722/48000.162361|
| PCM exact/normal terminal |PASS|PASS|PASS|PASS|PASS|
| Realtime verdict |PASS|FAIL|PASS|PASS|PASS|
| P1/P2 >2T |1/1|500/498|0/0|0/0|0/0|
| P1/P2 excess >2T ms |.059533/.041233|70.021033/71.777400|0/0|0/0|0/0|
| P1/P2 steady gaps <T/2 |0/5|0/64|0/0|0/0|0/0|
| P1 gap p50/p95/p99/max ms |1.2813/1.811690/2.023494/2.7262|.5512/1.105165/1.354417/2.6505|2.5719/3.053/3.123536/3.5945|5.3278/5.75396/5.933056/6.2849|85.3399/85.73935/86.06275/86.3885|
| P2 gap p50/p95/p99/max ms |1.2816/1.817/2.0312/2.7079|.55185/1.11959/1.359978/2.6855|2.5728/3.05394/3.126644/3.5931|5.3289/5.7552/5.93304/6.3023|85.3476/85.78575/86.06355/86.4015|
| P1 abs jitter p50/p95/p99/max ms |.240633/.500627/.690161/1.392867|.155067/.438498/.687750/1.983833|.125567/.400013/.489573/.927833|.190667/.476473/.703475/1.073233|.194267/.573967/.880350/1.073633|
| P2 abs jitter p50/p95/p99/max ms |.240633/.504657/.698565/1.374567|.157267/.454533/.693311/2.018833|.125967/.402833/.494029/.926433|.191433/.484080/.697321/1.077933|.196867/.622150/.880250/1.068167|
| P1/P2 end phase ms |.3742/.4147|949.121933/949.142333|.2128/.1959|.6887/.7463|.4428/.4232|
| P1/P2 max abs phase ms |2.342733/2.393533|950.676833/950.670533|.985833/.987267|1.222233/1.282833|1.237433/1.229333|
| T01 p50/p95/p99/max ms |.0002/.0007/.001/.0223|.0001/.0005/.0007/.0242|.0001/.0003/.0006/.0115|.0002/.0008/.0011/.0248|.0003/.001/.001745/.0028|
| T12 p50/p95/p99/max ms |.0212/.0699/.101597/.6691|.008/.0429/.067412/.4776|.0094/.0288/.069288/.1432|.0127/.0677/.0889/.4382|.02975/.15837/.184244/.5433|
| T02 p50/p95/p99/max ms |.0214/.0705/.102197/.6693|.0081/.0434/.068012/.4779|.0095/.0292/.069647/.1433|.0129/.0683/.08925/.4386|.03005/.159335/.185195/.5447|
| Reblock residence proxy ms |0|0|0|0|0|
| Host/consumer CPU seconds |.8125/.203125|.640625/.078125|.109375/.015625|.265625/.0625|.0625/0|
| Combined CPU % (20 logical) |.169236|.119756|.020827|.054680|.010411|
| Host WS/private max MiB |32.46875/22.41406|31.79688/22.36719|31.80078/22.37109|31.80078/22.36719|31.80469/22.37109|
| Consumer WS/private max MiB |23.11328/18.39063|25.33203/21.10938|21.23438/16.97656|20.60156/16.28516|21.61328/15.64063|
| R3 planned/entries |22504/22504|43589/43589|11254/11254|5626/5626|352/352|
| R3 overdue/extensions/repayments |111/5667/686|3817/15385/14790|0/0/0|0/0/0|0/0/0|
| R3 repaid ticks |898536|10884936|0|0|0|
| R3 peak/final debt ms |1.6156/0|950.0624/948.9614|0/0|0/0|0/0|
| Max wake late ticks |18131|23019|9856|12092|12318|

## 다음 회귀
동결 direct DLL 사용, C06 정상 10개 기능 세션 각2초(8rate, restart, COM recreation, PCM32LE 내 16/24/32-bit left-aligned fixture), H=S 대표값 및 단일 span 검증; 이전 H!=S/강제 tail 세션 폐기. 기존 C05 4개 partial-write/duplicate/offlane/recovery 및 기존 IPC 6개 disconnect/badack/noack/drain/exit/recover, 실제 이전 magic/control2 hello 거부 추가(7 IPC case). IPC fixture는 128f 단일 record로 수정. 기존 test-only CMake에 TransportTest 추가, 제품 빌드 없음. 새 실행기는 정적 수정, 7 embedded 파일 SHA256 검증, Windows 빌드/실행 및 PowerShell parser 미확인. 15개 동결 소스 및 DLL/SDK 신원 확인, 기존 임시 등록·정리 및 400MiB 압축 유지. 실제 DSD512 부하 확인 및 direct DLL의 30초 부하 실측 잔여, 일반 host/A05/교차 점유 등 OPEN 유지. 8rate S64의 180초 결과 보존, 신규 기능 2초를 30/180초 성능 결과로 표시하지 않음. A04 독립 승인 아님.

| Artifact | SHA256 |
|---|---|
| Full archive |8a1ae91bd48ba2934b5e1aa9c3f450bcd9eaeee01ce28e8d9beddc8c750e8eea|
| Review archive |7065d8dd30320bbd8edc2ed445ff532d44c8e6c810a7d93128e792820fdce379|
| H64 P1=P2=reference |5887b40b8d46d65473ce34a50b418a0262283944f7c51db32bc2958e061acc22|
| H32 P1=P2=reference |3715819c801995e4c2b6902f91445e8c253ca0bb4ca8239e0c6c69dda7e8b710|
| H128 P1=P2=reference |be66d7341949d418775268c128da56eb69e070728add9d35c0f656cccddce34e|
| H256 P1=P2=reference |6583c82451c49792a4d5f34c38236cc6bcc382ddf0e934ad8a4016fdfdb6f41f|
| H4096 P1=P2=reference |8a44f820e0c78c6bf1b3a705ffb8f7072eb2e370d2116ba43a011032ff4cb3ff|
| Direct DLL (field reported) |23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
| MeasureHost (field reported) |4cdc24bbe88e45e1c843f8490c37416c7953d02a8fc206e7181fb8539c70e978|
| MeasureConsumer (field reported) |5306b64eb2e61a6d7d93f0ddc29d64b443953e54d0342007ce2fbd656fff8083|
| Run_ASIO_A04_SH30.ps1 |59f7300268f4dadca3e0334aad80aa85f44fe1644d972dee58d07949828f1edf|
| Run_ASIO_A04_SH_Regression.ps1 |0e8f9215aa5224f61840ec36123f9bbdf104875caea316b194e2365ff804fe70|
| LifecycleHost.cpp |4fd71540f1aa91dddef27014b5a02c7d356e9e3973151c481e18c66e04ef6fdd|
| FormatConsumer.cpp |5564d589e5dab98469c0de39760920dfe3bae6093372bf8c6622a3c5f6f1ded4|
| FormatFixture.h |6ac86991c2bad42f66f00e3b9f7cd87c2a51df3baa986d90d59bcb09cd56fb13|
| BoundaryTest.cpp |72b3fbcef3f27e3dbd1e3da8c3e984e667da3689c07be39a22b929ebbc4f744d|
| ConsumerTest.cpp |8b8ade0bd2589272f1cee1083a550f4f0b8fbb3ab54241fdd33b8d124bbaddc4|
| TransportTest.cpp |6f545536b4fcf6fc74d1c6083376d8715658b30dd6a3f899cee7bfb52314f8e4|
| Test-only CMakeLists.txt |7c5e724d671118391e2a24a6c98736ef84395ea3b433a5cbe7b884ffc0c38b40|
