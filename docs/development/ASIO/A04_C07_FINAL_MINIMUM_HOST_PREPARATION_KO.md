# ASIO A04 — C07 최종 최소 호스트 프레임 후보군 시험 준비
[English](A04_C07_FINAL_MINIMUM_HOST_PREPARATION.md)

구현자 · 기준 7a2f63520a673b7ea54606d5ed97a87f45268747. [C03 동결](A04_C03_RECOVERY_FIELD_RESULT_KO.md) · [C04 비교](A04_C04_FINAL_COMPARISON_RESULT_KO.md) · [8 rate 결과](A04_C05_RATE_MATRIX_RESULT_KO.md) · [수명주기 결과](A04_C06_FORMAT_LIFECYCLE_RESULT_KO.md).

## 설계자 최종 결정
C03 알고리즘 유지. H=32/48/64/68, 8 rate, 각30초 32조합을 마지막 후보군 탐색으로 지정. C02 재경쟁 및 추가 알고리즘/프레임 탐색 없음. 대표 H68 및 기존 S 정책, 제품 DLL, WASAPI SYS/ABI v1 및 기존 성공·실패 증거 보존. 최소 host H의 실측 지원 가능성과 ASIO getter의 기존 advertised min32를 구분. 이번 준비에 제품 변경 및 신규 실측 없음.

## EXP-ASIO-A04-C07
동일 PCM32LE stereo, 기존 명시적 동기 완료 기준 호스트 및 독립 소비자, 동일 token/계측 정의, 실제 H 및 S 확인. S=floor(rate*68/48000+0.5). 추가 외부 부하 지정 없음, 실제 배경 미통제. rate 오름차순, 각 H32/48/64/68, fresh process per trial. 32×30=960초 순수 목표. 실패 증거 보존 후 계속.
| Rate Hz | Host H candidates | Supply S | Seconds per candidate |
|---:|---|---:|---:|
|44100|32/48/64/68|62|30|
|48000|32/48/64/68|68|30|
|88200|32/48/64/68|125|30|
|96000|32/48/64/68|136|30|
|176400|32/48/64/68|250|30|
|192000|32/48/64/68|272|30|
|352800|32/48/64/68|500|30|
|384000|32/48/64/68|544|30|

P01 PCM 무손실·정상 공급 100% 유일 성능 gate. P02 clock/phase/부채, P03 H/S별 >2T/공급 간격, P04 jitter, P05 actual QPC T01/T12/T02 및 reblock residue/residence/burst, P06 CPU/메모리 기존 정의 전수 비교. 30초 정상 공급과 안정적인 실제 clock cadence는 별개; P01 통과만으로 심한 시간축 지연을 숨기지 않는다. 기존 C04 48k H32가118.38초에 실패했으므로 단기 PASS로 장기 실패를 덮지 않는다. 각 rate의 최소 통과 후보를 선정, 필요한 신규 최종 후보만180초 확증(기존 유효 결과 재사용); 이는 추가 후보군 탐색이 아니다. 실패한 후보보다 낮은 H 탐색이나 새 알고리즘 경쟁 없음. 4개 H 모두 불충족인 rate는 기존 H=S 성공 증거 유지, 4개 후보 내 최소값 미확정으로 기록. 모든 실제 host/app 호환을 입증하거나 제품 advertised min을 지금 변경하지 않는다. 실사용 부하 및 A04 통합 검증, A05/A06 등 기존 잔여 범위 유지.

## 실행기·자체검수
기존 C05 runner 흐름 재사용. 기존 C02 MeasureHost.cpp 및 C01 MeasureConsumer.cpp의 embedded 원본 SHA256 직접 확인, 각각 유일한 sec!=180 조건을 (sec!=30&&sec!=180)으로 변경; 역치환 시 원본 바이트 일치 확인. 기존 180초 실행도 허용하여 확증 시 새 측정기 변경 불필요. 그 외 계측, 참조 신호, metadata, capacity 공식, QPC, P01 판정, 종료 20초 저장 대기 유지. 5 embedded 파일 SHA256 및 round-trip 직접 확인, frozen 공급 maxSpans19 대비 worst-case ceil((S+H-1)/H) 전32조합 확인. 32조합/30초/실제 S/빌드 대상/400MiB 압축 정적 확인. Windows parser/컴파일/실측은 현재 환경에서 미실행. 제품 DLL 및 기존 바이너리/소스 신원 현장 확인 후 측정 EXE 2개만 별도 build; CMake target에 제품 없음. 기존 SDK 및 C05 headers 재사용, source/header 및 신규 EXE SHA256 기록. 사용자 수동 타이밍 및 시스템 변경 없음. 원자료 full native 7z 및 Review(raw PCM만 제외), 파일별 SHA256/volume manifest, -v400m. 예상 nominal raw PCM 2652480000B(실제 실패/초과 프레임에 따라 달라짐), 10GiB 여유 권장. 우선 Review 및 두 manifest와 console 제출, full 원자료 보존 및 필요시 제출. Review만으로 직접 PCM byte 재검증 주장 금지. SDK/원 PCM/제한 소스·바이너리 비공개.

## 고정 신원
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C07.ps1 | dc65e779ced0d1f8ef8a55f002525fae15132aaefa801692490888ce7c258a5e |
| MeasureHost.cpp (duration guard only) | 90674e5f358e3dcb2fc943eed142ffc070d9336aaaf5e10af257da33fe30ea9a |
| MeasureConsumer.cpp (duration guard only) | 86b000c44c892e56dfd3bf59e52d7c5a9d98d8b97c74659fe90c0eb137c620ed |
| CMakeLists.txt (test-only original C01) | f369fc56e5340e3a99b9b74b5423f93c861c24dc39b650b06b4b2013d1fbcb31 |
| Measure.h (unchanged) | 19832f7e6812209fd9d7e813d103746f5cd1e37e6520dc469a9d5bcf62fd745e |
| R3Schedule.h (unchanged C02 test ABI header) | 2b9a82f0aaa4085c3b09f4b811bbd39468498038ee3f19b46778b83214f1419f |
| Frozen C03 product DLL (prior recorded) | 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8 |