# SH01-rc.3 — 공유 H32 두 미해결 조건 협상 경계 계측 및 클럭 회복 고도화 실측 준비
[English](SH01_RC3_H32_REMAINING_PREPARATION.md) · [구현지시서](https://github.com/jjh212/SoundDevice/blob/f0897e1568a5e534a6cb09f0d6b9901a53eabfe0/docs/development/STEP08/SH01_RC3_H32_REMAINING_DIRECTIVE_KO.md) · [rc.2 결과](https://github.com/jjh212/SoundDevice/blob/97e6f56c589bf41a6fd9a59b94d6950754f323ca/docs/development/STEP08/SH01_RC2_H32_EXCLUSIVE_REUSE_RESULT_KO.md)

2026-12-16 KST · 구현자. 목표 H32 고정. rc.2 제품 3bab03b503fd7594a49da7c5d745736a104d9a59 및 기존 실측 보존. 별도 codex/sh01-rc.3-product 브랜치. **제품/측정기/실행기 등록 완료. Windows 빌드·서명·실측은 미실행.**

## 44.1kHz/29f
rc.2 실제 Full 자료 직접 확인: 동일 native float32 stereo format, min23/fundamental1/legal, MATCH_FORMAT=0, IsFormatSupported S_OK, InitializeSharedAudioStream 0x88890016, released current H441. P1/P2 0, Boundary.csv header only, ETW_lost0/boundary_malformed0. 기존 trace는 실제 AllocateRtPackets 여부를 판단할 수 없음. 내부 원인 미확정이므로 요청 계약/형식/안전 검사/할당 알고리즘을 추측 변경하지 않음. 이 후보는 협상 경계 원인 분리 목적이며 H29 성공 보장 없음.
실제 44100 ACX source의 CRenderStreamEngine::AllocateRtPackets에 SDPCM_SYNTHETIC_TRACE 조건 진단만 추가. B75 요청(PacketSize/PacketCount), B76 실제 base 반환 status 및 요청 size/count, 성공시 B77 각 MDL byte count/offset, B78 packet size 및 bounds observation. packet/current/flags/eos_bytes에 기록, 기존 ETW schema 유지, 포인터/PCM 미기록. armed/running trace session에서 source attach 전 기록 가능, 다른 active source가 있으면 기존 trace 경계 유지. B75~78 즉시 emit, steady P1/P2 actual H 근거에서 별도 분리. 초기화 begin/end QPC, HRESULT, SetEventHandle/GetBufferSize/GetService 결과 기록. QPC 범위별 원자료 추출. 이벤트 미관측은 callback 부재의 증명이 아님. 44.1 실패 시 안전한 경우 88.2 계속, H29 대체·재시도 없음.

## 88.2kHz/59f
rc.2 실제 Boundary.csv unique seq 직접 재계산: period6689hns, T/8=836hns, B53=1347/B55=13995, 11734회 old cap 도달. 전체 적립10694812/회수10676664hns. 마지막 B53 seq208578 late3801hns, debt24764hns, Pause까지6.4951ms. 이후 B55 8회/6616hns 회수, B67=18148hns. 마지막 8회만 증액해도 동일한 선행 부채라면 회수 완료를 보장 못하므로 전 관측의 실제 부채 변화 검증 필요.
정확히 실제 rate88200 및 m_PacketSize=59*actual blockAlign인 기존 H32 분기에서 건강한 notify, nonoverdue, D>0, safe slack 조건 내부 cap period/8→period/4(1672hns). 기존 min(debt,slack,cap), B53/B54 정의, R3 safe floor, lead cap T/8, EWMA, refill, lifecycle, PCM/ABI 불변. B55 actual max 및 >836/>1672 횟수, B67/B68, P02~06. 2016 산술 조합에서 다른 rate/H의 회수액 동등, 부채/여유/상한 조건 검사 PASS; kernel 실제 타이밍 동일성 주장 없음. R3 timer callback 및 refill 관측 원문 직접 대조 일치.

## 보호 및 실행
실제 rc.2 Full의 SYS/INF/CAT SHA256 직접 재해시: 4d984456c2d9d7ab6be3cf48faa227d7d48207fb9d6b8d25d8c885d530103833 / 5c1492c446e81af4d5aa0bc45e3ba335dc482949b8682643bd932305d4face8c / 6762f73807729330baa4c34729c7d50026f0586602857fb4a887ae96f05911ba. 실제 이전 builder Git blob9e0fbf6585a3601cb57f2af06b73f4bd7d06098b 및 4개 제출 변경 소스 재해시 일치. 44개 빌드 입력 중 제품3 변경/41 동일, Device.cpp 5000hns/StreamEngine.h 보존. 원본 cache 및 signed package 별도 경로 읽기·복사/해시 검증, 기존 인증서. 신규 build cache D: 배치(구현자 선택: C: 추가 소모 방지), 기존 D: field evidence. runner/builder 정적 문자열/괄호/here-string 검사, 고정 Git blob 재조회, SHA256 고정값 길이 검사. Windows PowerShell parser/WDK 실제 실행 미검증.
Start_SH01_RC3_H32_30.ps1 첨부 SHA256 7dd9af69765974d113f4afd40be6f4a6c5c53d098790561ebd87c25141a8f6c3, 고정 runner/builder 다운로드·blob·실제 Windows parser 확인 후 단일 실행. 44100/29→88200/59 각30초, 총60초, 한 후보 build/sign/install, 자동 복구 및 3초 기존 기능 복구 시험. 동일 signal/host/수신기 credit/priority/측정 경계. 4GiB evidence 운영 여유. native7z -t7z -v400m Full/Review 및 SHA256, 원자료 비공개. 기존 성공 6조건 현장 재실측 없음; source 정책 보호와 동일 DLL 실측 구분. 48/64계열/독점 성능/외부 부하/추가 후보/자동 채택·승격 없음.
| Artifact | Fixed commit | Git blob |
|---|---|---|
| Product candidate | 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3 | three files below |
| StreamEngine.cpp | 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3 | dd65104a6e2471b293ecce880bb15cdc5841cd0e |
| PcmDelivery.cpp | 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3 | 8c5d09fae77cc7970d9a024755d7b7b7d30deff6 |
| PcmDelivery.h | 6f4999b685b8e9d0ec60ee4787cac51dfa3461b3 | 8db1d98d53e754ca67771c38c125e855d981994e |
| PcmSH01Rc3H32Test.cpp | 74ad03c9f0e88d1dfe78f8d05465e78d8357e38c | 8564da0cf2007b99953d64858ca9938b1056250d |
| Build_SH01_RC3_H32.ps1 | 77908b5eb66fa5d0f898dc8a7fd8eede32584160 | 5242a6aabb3f1e9c8e1a5e55f72cb7e51083f966 |
| Run_SH01_RC3_H32_30.ps1 | 6480dac66c781eda1d245a4d5404c2e941e28ef1 | 74b3ee818570477e36083378a6f51a25c7e1e9c8 |
