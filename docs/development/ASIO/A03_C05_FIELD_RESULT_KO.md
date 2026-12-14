# ASIO A03 — C05 최소 수정 통합 실측 결과 및 독립 검증요청
[English](A03_C05_FIELD_RESULT.md)

2026-12-14 KST · 구현자 · 기준 880fe566c6d309aaccb1534d8d88adf7b93527f3. [C05 지시](A03_C05_INDEPENDENT_REVIEW_DIRECTIVE_KO.md) · [수정 후보 및 신원](A03_C05_FIELD_PREPARATION_KO.md) · [C03](A03_C03_FIELD_RESULT_KO.md) · [C04](A03_C04_FAULT_RESULT_KO.md).
구현자 판정: C05 계획 시험 PASS, A03 필수 검증 범위의 통합 증거 제출. A03 독립 완료 및 A04 착수 승인 요청; 자체 승인하지 않음. C03/A02/WASAPI 기존 제품 보존. 신규 제품 수정 없이 제출 후보 검수만 시행.

## 1. 원자료·실행 신원
제출 ASIO_A03_C05_20261214-162303_0a819e67.7z, 112002B, SHA256 c1c44e3fa40f32df7df78246aca98fb9d639e563692444e5f85f0f7b20202070, 콘솔 일치. libarchive로 10 folders/72 files(6 empty)/540051B 전체 읽기 성공. SDK 2.3.5 ZIP Context hash ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6. C05 13개 소스 및 C03 동결 10개 소스 실제 보존본을 직접 재해시하여 제출 기록과 일치. runner 실제 SHA256 c123c96f290acb93bdf4f67bb34a3ca294f4014b49b9ea7352ae8054087cc6cd 일치. C03/C04 이전 원본 7z 직접 재해시 각각 c0c2edc82f6e026547f1c21bcba56f01fc593b74c53e74ee61c61c2f78410c99 / 5f68e62dbd86bb81f50dd31ae90efc6a30c80c1770f72a41748a5f0534c5782c. OwnershipCounterexample.cpp 실제 재해시 eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8; 한영 정정 이력은 기준 커밋에 포함, 이전 KO 오기 정정 완료. 기존 고정 제출 커밋 보존.
Windows x64 10.0.26300.0, VS18 2026/MSVC19.51.36260.0/SDK10.0.28000.0, x64 Release, 16:23:03.7221434~16:23:33.3906677 KST. Configure/Build/OwnershipTest/TransportTest/HostTest/BoundaryTest exit=0; build 오류0, warning42(C4324 36/C4996 4/LNK4104 2), stderr6개 빈 파일, Context Result=True 및 임시 등록 정리 확인 기록(레지스트리 직접 재조회 미실행). 바이너리 원본 미제출, 아래는 실행기 기록 신원이며 직접 재해시 아님. C03 동결 3개 바이너리 보고 해시 기존 값과 일치. 공개 SDK/제한 소스/바이너리/raw PCM 없음.
| Binary | Reported SHA256 |
|---|---|
| SoundDeviceAsio.dll | 7B0DDF41FA94FEB3E647622A1E080C24FF44A5510AC08A20BAAF7802945187F0 |
| HostTest.exe | C6D42ECD1BBC0BE45C29FFF27721F17678687491A102472BAA2C0813F175BD33 |
| ConsumerTest.exe | FCA42006382C6222BEB327DAEFA5C27C04C77E0796B23C405115211DAEC6D6C7 |
| OwnershipTest.exe | 9B6054DEF1BA521FD48F89DC15DE1DA173C18C8776967CD8ADE99406A2BCD44B |
| TransportTest.exe | E04916817142640DC33E0AE6E7B5C481FB982B8D8A213B0DE0D05A8F48FC8921 |
| BoundaryTest.exe | EF34B570B0A7C4A9A8B25120270FABAB49F05479D07E3C918445967E3BF30215 |

## 2. 정상 및 오류 경계 전수 검수
48kHz PCM32LE stereo H128/S68, QPF=10MHz. Host PID12628, consumers PID11132/11080, 250ms×2 짧은 정상 회귀, bufferSwitch/timeInfo, 논리 출력 latency getter H128f. 복구 consumer PID19660. 모든 정상 stop=0, 정상 terminal, consumer exit=0.
| Case | P1 frames | P2 frames | P2 records | P2 spans | Last record f | Normal |
|---|---:|---:|---:|---:|---:|---:|
| Host cycle 0 | 12416 | 12416 | 183 | 274 | 40 | 1 |
| Host cycle 1 | 12032 | 12032 | 177 | 265 | 64 | 1 |
| C05_partial_write | 128 | 68 | 1 | 1 | 68 | 0 |
| C05_duplicate | 256 | 204 | 3 | 4 | 68 | 0 |
| C05_offlane | 128 | 68 | 1 | 1 | 68 | 0 |
| C05_recovery | 4096 | 4096 | 61 | 91 | 16 | 1 |
| Total | 29056 | 28884 | 426 | 636 | — | — |

실제 P1 29056f(232448B), P2 28884f(231072B); 각 case/cycle frame 0부터 uint32(frame*2654435761) XOR channel constants 0x62ed149b/0x93bde741로 독립 생성, 모든 P1 raw 및 P2 raw prefix와 byte 전수 비교 오류0. 정상 경로 28544f/228352B exact, 누락·변조·중복·역순0. 227 P1 blocks, 426 P2 records, 636 spans의 generation/half/first_frame/sequence/offset/frames/proof/epoch(레코드 내 일관성)/QPF/P0<=P1<=P2 및 시간 비역전 확인. 정상 short tail 40/64/16f 전량 공급. 6개 실제 ConsumerMeta에서 data_write_mapping_denied=1, 정상3/비정상3 일치. 오류 경로 P1 512f, 관측 P2 340f, 차이172f는 정상 무손실로 인정하지 않음.
부분 쓰기: host generations=2, prefill 128f만 P1, 미완료 generation 게시0, stop=-999, child=1, fault=1. 중복 ready: -999, 이미 유효 완료된 P1 256f만, fault=1. off-lane ready: -1000, prefill128f만, fault=1. 세 오류 모두 normal=0. 복구 P1=P2=4096f, driver fault0, 중복 연결 ERROR_PIPE_BUSY(231), 4개 boundary 종료 후 pipe 부재 ERROR_FILE_NOT_FOUND(2). OwnershipTest 네 assertion group 통과: partial-write, explicit+duplicate, terminal cannot manufacture completion, recovery/stale epoch. 실제 일반 호스트의 임의 미통지 쓰기 또는 잘못된 same-lane ready 검출 보장은 아님.
단기 시간축 관측: 정상 회귀 P1 최대 gap 3.1401/3.2019ms, P2 gap>2*S/Fs 23/19건; 복구 P1 max 3.0762ms, P2 >2T 5건. 마지막 short record 포함, 장기 성능 PASS 아님. 시간축 수치 gate 추가 없음.

## 3. IPC 종료·권한
TransportTest 6/6 PASS(별도 프로세스 실제 시험, 소스 assertion 및 로그 확인).
- disconnect: opened=0, open_stage=grant. badack/noack: opened=0, stage=ack. 각 소비자 handle count 61→61; 정리 완료 후 peer가 살아 있는 상태에서 종료 동기화 확인. badack/noack의 nonce 객체(data/credit/event) 재열기 ERROR_FILE_NOT_FOUND를 시험기 assertion으로 확인; disconnect는 nonce=0이므로 동일 객체 부재 검사를 직접 수행하지 않음. data write open ERROR_ACCESS_DENIED는 badack/noack 시험 assertion. 타 프로세스 handle 강제 회수 없음.
- drain: 128f/2 records 실제 소비, terminal=1 normal=0, drain timeout 이후 정상 commit 거부. exit: consumer exit77, alive=false, drain 실패, normal finish 거부; consumer terminal 관측은 없음. recover: 128f/2 records exact, terminal=1 normal=1, 정상 drain. 6개 종료 후 pipe 부재 assertion. 실제 producer 전체 handle count 및 모든 실패 경로를 전수 측정한 것은 아님.
- C05 제어 protocol v2, 데이터 Schema v1/기존 WASAPI ABI v1/S68 및 CaptureCore/Reblock/queue 보존. SID/session/PID/local-only 및 최소 권한 설계 유지. 별도 사용자·remote 부정 실측 미실행; 악의적 동일 사용자 보안 경계/모든 handle 누수 제로 보증 아님. 정상 terminal은 credit drain 후 commit, credit는 메모리 수신 및 validator 승인이지 디스크 flush 보증 아님.

## 4. 통합 판정 및 요청
C03 정상 287360f exact 및 C04 기대 오류/복구 8/8 결과 보존. C05의 엄격한 명시적 동기 완료 후보에서 부분 쓰기 반례 해소 및 변경 경계 회귀 통과. 일반 no-ready/async/late 정상 지원, 표준 host deadline 인도 지원, 임의 미통지 위반 검출, 일반 앱 latency 적합성은 OPEN. B prefill은 SDK 계약에 의존. 지원 범위를 실제 동기 완료 기준 host로 제한하고, 비지원 경로를 정상 PASS로 승격하지 않음. SDK optional outputReady 호환성은 A05 실제 호스트 검증 및 필요한 설계로 이관 요청. 다른 계정/remote 권한 시험 미실행 OPEN. A04 32/64/68/72f 각180초/rate/성능, A05 실제 앱, A06 교차 점유, 계약 서명/배포 권리 OPEN. 기존 정상 C03/C04 전체 반복/추가 180초/타이머 강제 변경 없음. C05 시험 계획 범위 PASS, A03 독립 검증 및 A04 착수 결정 요청. 검증자가 승인하기 전 A04 미착수.
## 5. 주요 증거 해시
| Evidence | SHA256 |
|---|---|
| Context.txt | 5101f21ede87e3a313962b8b695c8bc833847f0b287a9fea2676c12df0baa3b0 |
| SourceHashes.txt | bb137096b5c4b0b2fdbf2ecfc14ac32a64aa51767be2564c298422f18a313059 |
| FrozenC03Hashes.txt | 285bb0db691ac55a3646274b5434306be0b04df1722ebdf6989cbed9267cb79c |
| BinaryHashes.txt | 288c0b1531a56d27f074107ef37a197fab757243bd72917b6b0c0f21374391ac |
| BoundarySummary.csv | b6d9b28954f0b3bc958c6f2f922a75a126515a064c9611e8d265847ae2d34b78 |
| P1.csv | d5bcdf1d9c1c140a6c0a7c1d1c52b1726fd7732f9850d711ab9240c2359ccadd |
| P1.pcm | d04f836e41c3f11dae064f3a3419e41f38d237d98f9a82f938c02c6cd25e5221 |
| P2_0.pcm | a78f170f9074bc0ccb7930b39a699f8cebc0682ffdf1330a96b845079447287f |
| P2_1.pcm | bda5725542bbd2a32a7e58c7af2b4cd0f0ab3cb29f683ee01dcc3596b6f94bea |
| TransportTest.stdout.txt | ebf5eb08e9c695b5dc026951b852da5fcf2db11fd62f6542a181bfaf0606aebf |
| OwnershipTest.stdout.txt | 0bcbbcd8dbbd57145bffd615364ff40308ea2ab1c3e46d5bec0c96c67fb7a1a1 |
| HostTest.stdout.txt | 6f24611039713953636d5ff9c9074604cc308279e53f707df3ab427b370f795f |
| BoundaryTest.stdout.txt | 38f285875f54d302e103235a442b3f098819f2e9f6273decb06e566ca3400ad1 |
