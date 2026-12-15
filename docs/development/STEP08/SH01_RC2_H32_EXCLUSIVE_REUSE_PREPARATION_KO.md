# SH01-rc.2 — 독점 R3 성공 기술 재사용 및 공유 H32 8조건 통합 실측 준비
[English](SH01_RC2_H32_EXCLUSIVE_REUSE_PREPARATION.md) · [구현지시서](https://github.com/jjh212/SoundDevice/blob/c94d6b3669d04c9aa92578a82139fec60d0420e5/docs/development/STEP08/SH01_RC2_H32_EXCLUSIVE_REUSE_DIRECTIVE_KO.md) · [rc.1 결과](https://github.com/jjh212/SoundDevice/blob/32a6305848a8f7ebc6a95b65d8df899e7a4948e0/docs/development/STEP08/SH01_SHARED_PERIOD_CONTRACT_MATRIX_RESULT_KO.md)

2026-12-16 KST · 구현자. 32f 목표 고정, 기존 rc.1 제품 98540ef6b512fa67be6d9455a35388505b1fbad6 기반 별도 codex/sh01-rc.2-product 브랜치. 독점 성공 R3 40c1af2506a141348081195d11a6f4a7741f7967 및 공유/독점 Golden 원본 변경 없음. **제품 소스·측정기·통합 실행기 등록 완료, Windows 빌드/서명/실측은 아직 미실행.**

## 실제 재사용 및 자체검수
StreamEngine.cpp 실제 R3 H32 타이머 콜백, ScheduleNextPass R3 본문, 상태 초기화, 통지 상태, Pause 진단, FreeRtPackets reset 재사용. R3 타이머 본문·스케줄 본문·PcmH32RefillState는 Git 원본과 직접 문자열 전수 대조 일치. StreamEngine.h 동일 R3 blob. 공유 rc.1 Run() 경로 동일, D3 admission 및 새 소유권 ABI 제외. PcmDelivery.cpp/H는 R3 refill read-only 관측 및 B59~74 진단 보존, 나머지 PcmSubmit/PcmPublish/보호 계약 유지. H32 표현 조건만 PCM32 integer/float32 8-byte stereo 및 PCM16 integer 4-byte stereo로 확장. 기존 2slots, 실제 rate/H, period<1ms, MDL/offset/allocation 검증 유지. R3 수학/상수/회수/안전 알고리즘 변경 없음. Device.cpp 5000hns 동일 blob f6d5cd0807c110f132a9eb73a85a292d8c25a1fa. rc.1 빌드 소스 지도 44개 중 제품4 변경/40 불변. 실제 rc.1 서명 패키지 receipt와 SHA256 확인, 현장 cache 복사·원본 전후 확인. Windows SDK/MSVC/WDK 및 PowerShell parser 현장 전 미실행; runner/builder 정적 괄호·문자열·here-string 구조검사 및 runner 단일 종료/중복 함수 없음 확인, GitHub readback 일치. 8 target 산술 대조 완료.

## rc.1 실패 근거 및 측정기 최소 보강
44.1/29 실제 original mix와 proposal 모두 동일 float32 stereo/44100, min23/fundamental1/target29 legal, current441. InitializeSharedAudioStream 0x88890016(AUDCLNT_E_BUFFER_SIZE_ERROR). 정확한 내부 원인 미확정. 44.1k native mix rate 동일 시 MATCH_FORMAT 불필요 요청만 제거, 같은 29f 및 같은 제안 bytes 유지. IsFormatSupported와 closest 결과 기록하되 대체 형식 자동 적용 없음, 재시도/완화 없음. 88.2/59 B13 seq1675 current342/packet343/valid slot343; 176.4/118 B13 seq151649 current31466/packet31467/valid slot31467. 384/256 B11 seq33594 current=next=packet6852 while running, slot old6850. 실제 보호 분기 중복 소유 및 late submission 확인, OS/타이머 인과 미확정. R3 보호 재사용, 안전 검사를 완화하지 않음.
기존 SH01 측정기 동일 비영 signal/7 credits/Pro Audio NORMAL/실측 경계 보존. cutoff 이후 requester Stop/release 먼저 수행하여 receiver 및 ETW가 R3 Pause B67/B68을 받을 수 있게 함; 실제 B67/68 각 단일 사건/ETW 정상일 때만 내부 final/peak 기록, 불충분 시 NOT_MEASURED. B63 실제 H32 분기 관측 및 B59~74 counts/refill state/defer/unresolved raw 추출, 기존 재구성 부채 별도. B11/B13 원본 trace 보존. KS rc.1 topology 연결 경로 literal {2}. wrapper를 제거한 전체 경로 비교 및 native C++와 다른 C# DEVPROPKEY 오기 9404f781-7191-409b-8b0b-80bf0c22629a→9404f781-7191-409b-8b0b-80bf6ec229ae 수정. 실제 귀속/복구 비교 현장 확인 필요.

## 단일 실행 및 제출
Start_SH01_RC2_H32_30.ps1 비공개 첨부 SHA256 952B15F4F921C542DF7DD2854F6B36A1D8E73A0882FD6F323E203034910CA42E. 고정 runner/builder Git blob 및 실제 Windows parser 검사 후 단일 실행. 기존 rc.1 cache 및 서명 패키지 재사용, 별도 후보 cache 및 기존 인증서, 동일 driver build/sign/install 1회. 8조건 H=29/32/59/64/118/128/235/256 각각30초, 순수240초. rc.1 결과 보존 및 기존 rollback 3초 PCM 기능검증, 6GiB 운영 여유(원자료/압축 확보용). 기존 실제 P01~06 및 T12, P0 대응 미입증 T01/T02 NOT_MEASURED. 실측 원자료/소스 SHA256/패키지/runner/tester/actual R3 diagnostic 및 native 7z -t7z -v400m Full/Review/volume SHA256. 실패는 안전 복구 가능한 경우 다음 조건 진행, 자동 추가 후보/재시험/48/64계열/독점 성능 재시험/외부 부하/Golden 승격 없음. 실제 최종 채택은 독립 검증 후.
| Artifact | Fixed commit | Git blob |
|---|---|---|
| Product reuse | 3bab03b503fd7594a49da7c5d745736a104d9a59 | four files below |
| StreamEngine.cpp | 3bab03b503fd7594a49da7c5d745736a104d9a59 | d493fb17124887fd6dad7dc9fa55c1c70085fdd9 |
| StreamEngine.h | 3bab03b503fd7594a49da7c5d745736a104d9a59 | 4227a93e7b68dfe1a148503f61336f2050895d2e |
| PcmDelivery.cpp | 3bab03b503fd7594a49da7c5d745736a104d9a59 | a9baaa4153aed9ec6e4adaad844b701859ed8704 |
| PcmDelivery.h | 3bab03b503fd7594a49da7c5d745736a104d9a59 | 25fa1c8750836964bc5612f82339927110063f43 |
| PcmSH01Rc2H32Test.cpp | 0339337ae011d3166e05a121b471372904110af6 | 387fd12e60bd71a55ae67b6f8983388874cb292f |
| Build_SH01_RC2_H32.ps1 | f8be9258e7d6daffbc3bdde2e201b7c387c2c98f | 225d69408be30cf1d0a1a4c21a5326af514bc604 |
| Run_SH01_RC2_H32_30.ps1 | ffe77a1ed2a485e654dd862bb4996277f506376d | feb84f5844c014e7c3b8ecde6ec0306f22d793d8 |
