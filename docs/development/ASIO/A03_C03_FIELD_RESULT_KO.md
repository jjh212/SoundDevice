# ASIO A03 — C03 Windows 독립 소비 실측 및 원자료 검수
[English](A03_C03_FIELD_RESULT.md)

2026-12-14 KST · 구현자 · C03 정상 동기 완료 경로 PASS, A03 진행 중(단계 독립 승인 요청 아님).
[승인 지시](A03_KO.md), [시험 설계 및 소스 해시](A03_C03_FIELD_PREPARATION_KO.md), 기준 aa933452bc2c72e2a59ecb9a43af78ad73da36be. 기존 A02 R1 및 WASAPI 소스/SYS/ABI v1 변경 없음.

## 증거와 실행 신원
제출 ASIO_A03_C03_20261214-153733_589a7349.7z, 1203964B, SHA256 C0C2EDC82F6E026547F1C21BCBA56F01FC593B74C53E74EE61C61C2F78410C99, 콘솔 일치. libarchive로 내부 19개 파일, 총 5126250B 전체 오류 없이 읽음. 3개 stderr 빈 파일. 내부 SourceHashes 10개를 보존된 실제 내부 소스와 직접 재해시하여 모두 일치; Run_ASIO_A03_C03.ps1 03374740360c056109c4abda0fbf5398f3dc4a8defc78ff3352f1ad237c2ffd5 직접 일치; SDK 해시 ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6 (Context 기록). 원본 SDK/제한 소스/바이너리/raw PCM 공개 등록 없음. 원본 비공개 보존.
Windows x64 10.0.26300.0, VS18 2026, MSVC19.51.36260.0, SDK10.0.28000.0. 관리자 PowerShell Run_ASIO_A03_C03.ps1, 새 빌드 configure/build/HostTest exit 0, 컴파일·링크 오류 0, warning 27건(C4324 21, C4996 4, LNK4104 2). 15:37:33.0828797~15:37:58.0506222. Context Result=True, temporary registration cleanup checked (실제 레지스트리 별도 재검사 없음).
BinaryHashes.txt 보고 신원(바이너리 미제출, 직접 재해시 미실행):
- SoundDeviceAsio.dll: 33EC82AEB7242E86A7C03ABE9F6583F6BA5B27C57329CDD4075C323832B34004
- HostTest.exe: DCABC3ECB835B68E10B6ECC86551303E59655A4930037D0A407062AD677E7C7D
- ConsumerTest.exe: 06C700E4EAD460E76DF29B4A93DE50C5F6645AE80AEA0210DB5990F7498FB176

## 정상 경로 실측과 원자료 직접 검수
48kHz PCM32LE stereo, H128 S68, 3초×2 cycle, CoCreateInstance, 동기 outputReady/prefill, bufferSwitch/timeInfo. Host PID2060, 독립 ConsumerTest PID10440/4460, 종료 exit0, 두 정상 terminal, 두 ConsumerMeta data_write_mapping_denied=1. P1/P2 실제 QPF=10000000 Hz. 별도 소비 프로그램의 실제 읽기 전용 mapping 거부 시험 보고 인정(별도 ACL 공격·peer crash 시험 아님).
| Metric | Cycle 0 | Cycle 1 |
|---|---:|---:|
| P1 host blocks | 1121 | 1124 |
| P1/P2 frames | 143488 | 143872 |
| Exact bytes | 1147904 | 1150976 |
| P2 records | 2111 | 2116 |
| P2 spans | 3166 | 3173 |
| Short tail frames | 8 | 52 |
| P1 gap P99 / max (ms, all gaps) | 3.185193 / 3.4723 | 3.194084 / 3.3640 |
| P1 gaps > 2H/Fs | 0 | 0 |
| P2 gap P99 / max (ms, all gaps) | 3.126437 / 3.4270 | 3.127848 / 3.3522 |
| P2 gaps > 2S/Fs | 172 | 180 |
| T12 frame-weighted p50 / p95 / p99 / max (ms) | .1233 / 2.8505 / 3.1975 / 3.4861 | .1131 / 2.8396 / 3.1707 / 3.3828 |
| P1-P0 p50 / p99 / max (ms) | .0005 / .0009 / 8.3087 | .0005 / .0009 / 6.5002 |
| P1 first-last span (ms) | 2984.3294 | 2992.3791 |
| P2 first-last span (ms) | 2985.4843 | 2993.5819 |

P1.pcm 2298880B(287360f), P2 두 파일 연결과 바이트 단위 완전 일치. 두 cycle마다 frame 0부터 HostTest/ConsumerTest 원래 token: uint32(frame*2654435761) XOR 채널별 0x62ed149b/0x93bde741; 574720 words 독립 전수 생성 및 P1/P2 비교, 오류0. 누락/중복/역순/변조0(완료된 기준 신호 범위), P1 generation/firstFrame/half/128f/epoch, P2 seq/firstFrame/68f/flags/terminal tail 전수 확인. P2 span 6339개 전부 실제 P1 generation/offset/QPC/proof/hostFrames 및 전체 연속 범위 일치, P2>=각 P1, P1>=P0, QPC 역전0. P2 실제 timestamp는 pop 반환 후 QPC, P0는 fixture write-complete, prefill 별도. NumPy linear percentile, T12는 각 span의 (P2 QPC - 해당 P1 QPC)/10000을 frame 수로 가중. gap은 연속 레코드 관측시각 차이로 시작 prefill/마지막 짧은 레코드 포함; P1 threshold 5.333333ms, P2 2.833333ms. P1-P0 max는 초기 prefill 포함. P2 2T 초과 총352건, H>S 재분할 burst/잔여 및 scheduling 영향 분리 필요. 시간축 수치는 단기 관측값이며 성능 PASS 아님, PCM 손실이나 비정상 중단으로 자동 판정하지 않음. 정확한 장기 rate/drift/CPU/지터 및 A04 비교 시험은 미실행. 3초 wall run과 완결된 host block span은 동일하지 않으므로 144000f 강제 비교하지 않음; P0 기준은 실제 생성된 fixture frames.
## 판정과 잔여
C03 정상 동기 경로 P0→P1→독립 P2 exact PASS, 정상 stop/restart/terminal 2회, 기준 host attach 의존 제거 후보 정상 동작. C03에 한정하며 A03 전체 완료 또는 독립 승인 아님. A03 잔여: async/late outputReady 및 미지원 host의 세대/마지막 half/정상 또는 fault 명확화, 실제 peer 강제 종료/복구, 포화·중복 consumer·ACL/권한 음성 시험 및 handle cleanup. 일반 앱 A05, cross API A06, 장기 성능 A04, 계약/서명/배포 OPEN. 현 성공 소스 동결 보존, 이 기록만으로 고도화/재시험/다음 단계 승인하지 않음.
## 원자료 해시
| File | SHA256 |
|---|---|
| P1.csv | a4e99ca0509734f96fa0941c29fae7b59e50376c1b2526dc5d128e311f7f99b9 |
| P1.pcm | f1c1da096d59e2f485aaec2540421bbb3ce896d1e8e0359396bbd394f5e04cf7 |
| P2_0.csv | db6e17052ecc486409bd1981d90c2f9521c13ce193a5dde005dd752c375aa6ac |
| P2_0.pcm | 31c14b86d8617ed275b03498f0c3b0063db42dd68a493cf78a1d9000546696f6 |
| P2_1.csv | 0a354f981f399972884d17cfb21f6d395ddc51217a8e86c2258d447a38687267 |
| P2_1.pcm | 23b03104700991235bb938a7e1cdfa2aafbfdd53de6afff82aecee9fe08474ad |
| P2_spans_0.csv | f506960806b415895e9db92503e5fbb226dbb026d51053e3a72b83c00acf7067 |
| P2_spans_1.csv | 9238fdd22816a7a2eb4dce0f39d415386aee5f3e5a79b40810a1e6ff10b60bc5 |
| SourceHashes.txt | 0724ed3165b7eab11851c298be274bb15e14da7c333aefcac4d72ec13cb86495 |
| BinaryHashes.txt | cc7ced29770825fa0805c187f0b91d1136102ce2de74a9c73bf5c038ef4a4bc6 |
| Context.txt | f4786f8170f5937fb5b746a54c24d6b59420c460ea365e7dcc56ea50ed2903f7 |
| HostTest.stdout.txt | 6d32d9191b1c273c98df684d94725f8023581f04183626ed0bd5b91235cff30b |
| ConsumerMeta_0.txt | 480343222fd54fe41ad5cb046f1afe885d6c002a2312c2f345c3a052162129a8 |
| ConsumerMeta_1.txt | cebb427b5d866575089bdb550e013185896fc41343c4e2b6b735b49b101ca206 |
| Build.stdout.txt | 8d62ead7e14dadd2b478c5d04e107d4c7f97c662b31c45232aa7ef8d3f944581 |
| Configure.stdout.txt | 58d7df122a622ae07df75074819ee8a946f7172a268272b3cd3f8d86f0104312 |
| Build.stderr.txt, Configure.stderr.txt, HostTest.stderr.txt | e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 |
