# ASIO A03 — C04 오류 경로 및 복구 실측 원자료 검수
[English](A03_C04_FAULT_RESULT.md)

2026-12-14 KST · 구현자 · C04 기대 동작 8/8 PASS. A03 진행 중. [시험 계획](A03_C04_FAULT_PREPARATION_KO.md), [C03 정상 경로](A03_C03_FIELD_RESULT_KO.md), 기준 27e608b9f76e0445a566eb5e28e00065c1d77dc8. 기존 A02/WASAPI/SYS/ABI v1 및 C03 제품 DLL/소비 EXE 불변.
## 증거
설계자 제출 ASIO_A03_C04_20261214-154944_9a6c7e32.7z, 44153 bytes, SHA256 5F68E62DBD86BB81F50DD31AE90EFC6A30C80C1770F72A41748A5F0534C5782C, 콘솔 일치. Linux libarchive로 8개 폴더/55개 파일(6 empty), 349592 bytes 전체 읽기 오류0. Windows 10.0.26300.0, VS18/MSVC19.51.36260.0, SDK10.0.28000.0. 15:49:44.1913963~15:50:00.9544079 KST, configure/build/FaultHost exit0, 오류0/C4324 경고7, stderr 3개 공백. Context Result=True, temporary registration cleanup checked(독립 레지스트리 재조회 미실행). QPF 10000000. C03 소스 10개 및 C04 시험 소스 2개 직접 재해시 일치, runner SHA256 28ea146e07ba03978580ebcbf2d9b9d1cc8eac896abf640cd3758afe42533eb0 직접 일치. FrozenC03Hashes의 3개 바이너리 해시는 C03 기록 일치(바이너리 직접 재해시 미실행). FaultHost.exe 보고 SHA256 AC247577040B6D98AA5BABC4533E441450FB1B52A33F21B289B57224EFEA0701. SDK 및 제한 연동 소스/산출물/raw PCM 비공개.
## 실제 결과 (48kHz, PCM32LE stereo, H128/S68)
| Case | P1 f | P2 observed f | stop | child exit | expected behavior |
|---|---:|---:|---:|---:|---|
| 00_bad_hello | 0 | 0 | -999 sentinel, start denied | 0 | PASS |
| 01_async | 128 | 68 | -999 | 1 | PASS |
| 02_late | 256 | 204 | -999 | 1 | PASS |
| 03_no_ready | 3840 | 3808 | -999 | 1 | PASS |
| 04_peer_death | 3456 | 3072 | -999 | 77 | PASS |
| 05_recovery_after_death | 4096 | 4096 | 0 | 0 | PASS |
| 06_credit_full | 4480 | 4352 | -999 | 0 (fault fixture) | PASS |
| 07_recovery_after_full | 3840 | 3840 | 0 | 0 | PASS |
총 P1 20096f/160768B, 관측 P2 19440f/155520B. 모든 실제 원자료를 cycle별 frame 0부터 uint32(frame*2654435761) XOR channel constants 0x62ed149b/0x93bde741로 생성 후 직접 byte 비교: 오류0, P2 관측 prefix는 해당 P1 prefix와 일치. P1 157 blocks의 generation/first_frame/half/128f/P0<=P1/QPF/시간축 확인. P2 nonempty regular CSV 178 records, 265 spans 전수 확인: seq/first_frame/frame count/flags/epoch별 data, 해당 P1 generation/offset/frames/hostFrames/QPC/proof, P2>=P1. Stall CSV 64 records 순서·범위 일치, P2 span/QPC 미기록. 강제 종료 P2 CSV와 spans 빈 파일, PCM 3072f만 검증; 미flush suffix/시간축 미관측. 비정상 경로 차이 총656f는 손실 없는 정상 공급으로 주장하지 않음. no-ready는 host 31 generations 중 완료 P1 30 blocks, 미확정 마지막 128f 정상 완료 아님; 정상 tail 공급 아님. Async/late ready return -1000, fault flag1 및 stop 오류, consumer abnormal exit1. bad hello sent=1 grant_received=0. Credit 1초 미반환, 64×68=4352f exact prefix, terminal=1 normal=0. 복구 정상 7936f/63488B 일치, 마지막 short tail 16/32f 보존, 두 case child exit0, driver fault0. 중복 연결 ERROR_PIPE_BUSY(231) 2/2, 전 case 후 ERROR_FILE_NOT_FOUND(2), 해당 pipe 제거 확인. 같은 COM 인스턴스 내 새 세션 복구.
## 판정·잔여
C04 기대 오류/복구 시험 PASS, 일반 비동기/late/no-outputReady 정상 지원은 아님. 다른 사용자 계정 ACL, remote rejection, 모든 remote handle 누수와 실제 일반 앱 호환 미검증. A03 전체 완료 아님. A03 잔여 완료 소유권 및 ACL 계약 검토 후 필요한 최소 검증 수행. A04 성능 및 A05 실제 앱/A06 cross API 유지. 계약/서명/배포 OPEN. 기존 C03 정상 PASS 재시험 불필요.
## 주요 증거 SHA256
FaultSummary.csv 699f23e5584a6db07ac06d3f795095ea4f73ad5eacfe0a4083b31af60bf37879
Context.txt 4634d30ad807090390a0d50893d553ea13b46108827d55affcb7923e402e21f1
FrozenC03Hashes.txt fde2b19050e49bb0e9d29f3cd855476c61603174f545916493a71c00defc9d12
SourceHashes.txt 4dcc81a6ffff3eb571b868a61349dd678d0c3267a7e9406f5196b28d764c962b
BinaryHashes.txt 083df1ec27a3d9f586d70f6b336d07a044ff192f08b5835404a0c426b4495d5c
FaultHost.stdout.txt 5b67a19c42bcb8217c69d22e3c5cd000e894080f2cc9cb4d9864f8053c4f4a82
