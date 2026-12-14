# ASIO A04 — C05 동결 C03의 7개 잔여 샘플링 주파수 검증 준비
[English](A04_C05_RATE_MATRIX_PREPARATION.md)

2026-12-14 KST · 구현자 · 기준 f725b6af316b24f05c28d9b5933cc0b6230d952c · [C04 결과](A04_C04_FINAL_COMPARISON_RESULT_KO.md) · [A04 승인](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE_KO.md).
C03 알고리즘/H68 대표 선정 유지. 신규 제품 수정/빌드/실측 없음. 기존 WASAPI/SYS/ABI v1, C05(A03), A02/C03(A03), 기존 48k 성공본 보존. 48kHz C04 H68의 정상 180초 관측 재사용. H32 탈락, H64 호환 후보 유지. 실제 앱 H 강제 및 S 정책 변경 없음.

## EXP-ASIO-A04-C05
동일 C03 DLL 및 C02 호스트/C01 소비자, PCM32LE stereo, 기존 결정적 token, 명시적 동기 완료 기준 호스트, 추가 외부 부하 지정 없음(실제 배경 미통제). H=S=floor(rate*68/48000+0.5). 실제 rate 협상, createBuffers, sample type, QPC, position, 원본·독립 수신 전량 및 정상 종료 확인. 7×180=1260초. 
| Rate Hz | H=S frames | Seconds |
|---:|---:|---:|
|44100|62|180|
|88200|125|180|
|96000|136|180|
|176400|250|180|
|192000|272|180|
|352800|500|180|
|384000|544|180|

P01 무손실 및 정상 공급 100% 유일 성능 gate. P02~06 동일 기존 공식 및 R3Stats, H/S 주기 기준 2T, jitter, 실제 P0/P1/P2 지연, CPU/메모리 및 부채 회수 비교. P1/P2 독립 경계 및 측정기 비용 구분. 고주파수에 따른 PCM copy/validator 비용 증가 가능성 가설, 실측 전 개선 또는 PASS 주장 없음. 8 rate와 H/S 매핑 및 C03 getChannelInfo ASIOSTInt32LSB=18 코드 확인. 실제 16/24bit 별도 sample type 미지원으로 구분; 32bit 컨테이너의 원본 비트 보존과 16/24bit 실제 협상은 별개. 포맷 세부/수명주기/실사용 부하 검증은 잔여, A05 일반 앱/A06 교차 점유/권한/라이선스 OPEN.

## 실행기 및 증거
기존 C04 runner 재사용/수정: 7 rate 반복, 실제 매핑, 동일 180초, 기존 3 바이너리 현장 해시 및 11 소스 신원 확인, fresh process per rate, 실패 보존 후 계속, registry 임시 등록/정리, 시스템 설정 변경/빌드 없음. 원래 full PCM 검사 및 원자료 저장은 측정기 그대로. 384k에서 두 PCM 메모리 선할당 총 약1.17GB, 메타 포함 보수적 합계 약1.63GB(제품/OS 기타 메모리 제외). 7 rate 원 PCM 예상 3,840,480,000B, full evidence 및 archive 합계 약8GB 이상 가능; 여유 공간 기록 및 10GiB 미만 경고만, 임의 실행 금지 조건 아님. 기존 20초 종료 후 consumer 파일 저장 대기 제한은 유지; timeout 발생 시 실제 취득 실패와 저장/검증 종료 실패 구분. 
원본 Evidence 모든 파일의 경로/길이/SHA256 FileHashes.csv 생성(자기 자신 제외), raw PCM 포함 native full 7z -v64m/test/SHA256, 별도 Review는 raw *.pcm만 제외하고 전체 시간축·판정·로그·원본 파일 해시 포함(ReviewScope.txt 추가), 동일 native 7z/test/SHA256. 대용량 full 원자료는 현장 보존, 우선 Review 전부와 양쪽 volume manifest/console 전달. 원본 PCM 실제 byte 독립 재비교는 full 원자료 접근 시에만 주장 가능, Review의 PCM 보고 해시와 독립 생성한 token digest 대조 및 기존 실제 측정기 판정 사용 가능. 실패/필요한 경우 해당 원본을 추가 검수; 불필요한 대용량 반복 제출 없음. 압축 실패 원자료 보존/압축만 재시도. 원 PCM/SDK/제한 소스/바이너리 비공개.

## 자체검수 및 고정 신원
C03 실제 보존 소스6 및 C02/C01 측정 소스5 해시 직접 일치, rate/H capacity 산술 확인. 기존 R3 40 synthetic schedule, supply 48 rate/H 3603680f exact, POSIX queue 128000f exact 및 fault/credit/epoch 재실행 exit0. runner 정적 확인 7 rate/180s/동일 EXE/no build/두 native archive. Windows PowerShell parser 및 실제 7 rate 실행 미확인(현 도구 없음).
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C05.ps1 |0519e659503b39b880eeb17b74e508a5101f90713cbea631401c3fdd5792fb1b|
| Frozen C03 DLL |453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8|
| C02 MeasureHost.exe |dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97|
| C01 MeasureConsumer.exe |0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b|
