# ASIO A03 — C04 오류 경로·독립 소비 복구 검증 준비
[English](A03_C04_FAULT_PREPARATION.md)

2026-12-14 KST · 구현자 · A03 진행 중. [C03 정상 공급 실측](A03_C03_FIELD_RESULT_KO.md), [A03 지시](A03_KO.md). 기준 e0da70bb64d70c559b71e670437292e431ff5b7f. C03 정상 경로 287360f/2298880B exact PASS 보존. 기존 A02/WASAPI/SYS/ABI v1 및 C03 제품 DLL/소비 EXE 변경·재빌드 없음.

## 소스 검토와 시험 목적
C03 NativeDriver.cpp (SHA256 87bf363298c7dfa82c5179245926f08c2d4b5d4fb94495ee619cb2d48194850b), WinTransport.h (e17843053796f69deb4741eaff3d85684fe67e1c9dd38e60e1f31c20550fb7c7), AsioBufferAdapter.h (0b2279379ecb20cc5146a4965ea6726a9c81b4b6478e31d8ed86ffb2ff7642fa), SDK 2.3.5 및 독립 소비 시험 소스를 확인. outputReady에 세대 인자가 없으므로 다른 lane의 완료 통지나 지연 통지를 현재 세대로 추정하지 않는 C03 fail-closed 경로를 시험. no-outputReady의 prior-half 취득과 미확정 마지막 half는 정상 종료 불가. 이는 정상 지원 구현이 아니라 기존 오류 처리 검증. 제품 수정은 실제 결과 분석 이후 필요한 최소 범위만. 일반 호스트 지원·완료 계약의 잔여 사항은 A03 OPEN 유지.
48kHz PCM32LE stereo, H128 S68, 별도 FaultHost.exe. 한 번의 실행에서 동일 COM 인스턴스 및 새 소비 process/epoch를 사용하는 8개 case:
| Case | 기대 결과 |
|---|---|
| 00_bad_hello | 실제 독립 프로세스 잘못된 handshake, grant 없음, start 거부, pipe 제거 |
| 01_async | 다른 thread에서 첫 callback 안에 outputReady 호출, ASE_NotPresent, fault/비정상 terminal |
| 02_late | 첫 callback 반환 이후 두 번째 callback에서 다른 thread로 이전 세대 통지, ASE_NotPresent 및 fault |
| 03_no_ready | 완료 통지 없이 host 정상 주기 진행, prior-half prefix exact, 마지막 미확정 half로 stop/terminal fault |
| 04_peer_death | 20세대 이상 진행 후 시험용 소비 프로세스만 TerminateProcess(exit77), fault 확인, stop 오류 |
| 05_recovery_after_death | 같은 COM instance 재생성/재시작, 새 consumer, 정상 P1/P2 exact, 연결 중 두 번째 pipe open ERROR_PIPE_BUSY |
| 06_credit_full | 실제 별도 소비 프로세스가 1초간 credit 미반환, 64 records(4352f) accepted prefix 정확·fault terminal, overwrite 없음 |
| 07_recovery_after_full | 새 consumer, 정상 exact 및 second connection 거부 |
각 case 후 pipe 부재 확인. 기대 오류를 시험 PASS로 구분하며 비정상 종료를 정상 PCM 무손실 PASS로 표기하지 않음. P1 raw 및 실제로 읽고 flush한 P2 prefix 원자료, P0/P1 QPC/frequency, consumer 종료 코드와 판정, FaultSummary.csv. 강제 종료의 미flush P2 suffix는 미관측이지 무손실 판정 아님. 시작 시 SDK/기존 C03 10개 소스와 DLL/HostTest/ConsumerTest 3개 산출물의 실제 해시 대조. C03 성공 일반 3초×2 시험 재수행 없음, A04 180초 중복 없음.
실제 다른 계정 ACL/원격 거부/모든 handle 누수 및 일반 호스트·비동기 정상 지원은 미검증. 중복 연결, bad hello 및 기존 read-only mapping 검증만으로 ACL 전체 PASS 주장 금지.

## 구현 신원 및 자체검수
내부 시험 소스 FaultHost.cpp SHA256 5fd9f686327dbb6fe8e76a80cf13d92d244e2e67c96aaa4c0fd858b668551e54, CMakeLists.txt 7591d78cb349b6634de6b35934fa8fe5d91e28219838072792bc58f8e7bb0391. Run_ASIO_A03_C04.ps1 SHA256 28ea146e07ba03978580ebcbf2d9b9d1cc8eac896abf640cd3758afe42533eb0. 두 embedded 소스 원본 byte/해시 재검증 완료. 원본 SDK/내부 시험 코드 및 바이너리는 비공개, 공개 GitHub에는 문서/해시만.
기존 SDK 비의존 Linux 시험 실행 파일 a03-recheck-supply, a03-recheck-queue 재실행 exit 0: 48 합성 조합 3603680f exact, 독립 POSIX 128000f exact, stale nonce/full/prefix/abnormal terminal/invalid credit PASS. 새 C04 Windows 시험기/PowerShell 컴파일·구문·실행 검증은 현 작업환경 Windows toolchain 미보유로 미실행. 제품 C04 실측 PASS 아님.

## 실행
관리자 PowerShell에서 내부 전달 Run_ASIO_A03_C04.ps1 1회 실행. 기존 A02 SDK와 C03 경로 재사용, 별도 C04 폴더에 새 FaultHost만 빌드, 기존 C03 DLL 임시 등록(충돌 시 건드리지 않음), 8개 case 자동 실행, 등록 제거 및 확인, 실패 포함 nested Evidence를 native 7z 압축 및 test/SHA256. 수동 재생기 조작 없음. 압축 실패 시 압축만 재시도. 실제 결과 후 판정/수정; A03 완료/독립 승인 요청 아님.
