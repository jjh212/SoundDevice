# DSDPCM Sound Device — STEP04 검증자 교체 인수인계 (2026-12-10)
[English](HANDOVER.md) | 한국어

설계자 지시: 현 검증자 업무 종료, 후임자에게 인계. 이 기록은 현장 05 최초 실패의 보존 및 인수 자료이며 신규 구현지시·실행승인·설계 변경이 아니다. 추가 시험과 제품 수정 중단. STEP04 HOLD, STEP05 불승인.

## 1. 프로그램 정보 및 최상위 요구
[전체 구현지시서](../../IMPLEMENTATION_DIRECTIVE_KO.md), [역할별 헌법](../../../AGENTS_KO.md), [일정표](../../E02_DEVELOPMENT_SCHEDULE_KO.md), [STEP04 지시서](DIRECTIVE_KO.md)를 먼저 숙지한다.
- 브랜드 DSDPCM, 라인업 Sound, 제품 Device, 풀네임 DSDPCM Sound Device. Windows 장치명 DSDPCM (Sound-Device), 드라이버 표시명 Sound-Device, 제조사/Provider DSDPCM. 내부 서비스 AudioCodec, ROOT\\AudioCodec, AudioCodec.sys/inf/cat는 보존. 실제 엔드포인트는 Windows 접두어 포함 스피커(DSDPCM (Sound-Device)).
- 제품의 유일한 기능: Windows 재생 PCM을 드라이버단에서 최대한 빠르고 정확하게 취득(P1), 독립 소비 프로그램(P2)에 무손실·최저지연 공급. Sound Processor/Engine은 주요 소비자이나 필수 의존 대상 아님. DSP·EQ·변조·물리 DAC 출력·가상 마이크·별도 제어판/설정창/트레이 UX는 범위 밖. 장치 선택과 독점 설정은 Windows/앱, 지원 상태 표현 및 제어 UX는 소비 프로그램 담당.
- 사용자 관점 Windows 기본 공유 / 앱 직접 지정 공유 / 앱 독점. 실제 경로는 공유(믹서 출력 직접 취득)와 독점(믹서 우회) 두 가지. 독점 핵심, 공유 호환 보조. S01 기본 출력 지정 독립, S02 앱 출력 대상 지정(명시/상속 구분), S03 앱 독점 설정은 S02 전제; 설정과 실제 점유 구분. 허용된 Windows 선점 조건에서 독점 우선. 단일 실제 독점 점유, 공유 혼입 금지, 해제 후 공유 재개 확인. 미노출 앱 설정은 미확인. 대표 STEP08: YouTube 기본 공유, PUBG/DJMAX/EZ2ON 앱 공유, TIDAL 공유/독점; 설계자 분류이며 실제 지원 미검증. 테스트 서명 상태 안티치트 및 보호 콘텐츠 우회 금지.
- 기존 성공 E02 직접 취득을 재사용한다. 72 frames는 R20 성공 조건(48 kHz PCM16 stereo WASAPI exclusive event-driven)이지 모든 포맷 강제값 아님. 명목 1.5 ms와 실제 P0→P1 T01 P50/P99/max 3.0421/3.4749/4.0785 ms 구분. 기존 4,320,000/4,320,000 frames 일치 보고. P1→P2는 100% 동일, 변형/누락/중복/역순 0; 정확성·안정성이 절대조건. P1에서 이미 취득한 PCM을 P2에 전달하는 것이 STEP04 목적이지 취득부 재개발이나 검증기 개발이 목적이 아니다.
- 공개 소비 계약 v1: [STEP03](../STEP03/CONTRACT_KO.md), 독립 소비 도구 PcmReceiver.exe, 합성 시험기 PcmStep04Test.exe. 공개 장치 경로 `\\\\.\\DSDPCM-SoundDevice-PCM-v1`, Input/Caps/Record/Status 16/48/96/104 bytes, IOCTL 5개, 단일 소비자/활성 렌더 스트림/epoch, Direct I/O credit 방식. ABI의 실제 동작은 미승인. 제품 코드 `product/e02/`; P1 `CRenderStreamEngine::ProcessPacket`; 현 연결 `PcmDelivery.cpp`의 PcmSubmit/PcmPublish, 소비 `consumer/PcmClient.h`, 시험 `tools/PcmStep04Test.cpp`.

## 2. 인수 신원
저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development, 인수 HEAD 5c16929f36650c8028ee06aee2d0fa62934c2cef.
- 동결 E02 성공 소스 e9f17440b470903353c3358d7d1b35f9d2e2d28f; STEP02 제품 5cc243f9772d5d39210c4c414c0f359550d76cf8, 승인 89d392678be0a3e698c964323f8d759d4cde3c8a. STEP03 승인 be596949562260d6947472737d87f31089c17123.
- STEP04 최초 후보 8be6e8fa9f1d207958ee165fccac5e8acff19c70, D0/drain 수정 05867ec1651afa35396be3f29621fb06ccf02fd5, 명칭 519c78c05c3fd7150df8f7b303c9487e4e9e4275, 커널 컴파일 수정 73266da35bff3eb7caa43dc8e16f58c2a69b961a, 사용자 컴파일 수정 0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b, **최종 시험 제품 021614ae722d5e23dad35bc5f86e7248296d4587**. 시험 스크립트 9ea0b400a6d5b1eb9d3479df32af9171dead56f0 / blob c96c8fe86f9754cf4c172cf6098fea8e296deb6e.
- 설계자 로컬 E01 WDM Simple Audio Sample ROOT MEDIA 0001 장치 인스턴스 제거 완료; 기준신호발생기 아님. E02 ROOT MEDIA 0002 유지. 시험기는 별도 EXE에서 신호 생성. E01 패키지 삭제하지 않음. E02 기존 설치 AudioCodec Device, SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C, INF SHA256 6E3A04231A7F8480B39731791CDB1EEFCEC35516C033D80D249E3C2F6537AB29. 현장 05 이후 동일 파일 신원 및 서비스 Running 복구(로드 메모리 attestation 아님).
- 기존 로컬 캐시 이름 STEP04_SyntheticCache_8aa46dbf244529e6c7600da3 (Downloads/SoundDeviceLab 아래). VS 2026 VC 14.51.36231, WDK 10.0.28000.0, Release x64 synthetic trace. 기존 시험 서명 인증서 만료 2026-12-12 03:20:06 현장 표시 기준, 향후 유효성 별도 확인; 임의 서명/보안 변경 금지.

## 3. 현장 실행 이력 및 최초 PCM 실패
| 실행 | 결과 | 결함 |
|---|---|---|
| 194856_f30fc904 | 소스 raw blob 불일치, 빌드 미진입 | D-STEP04-04 |
| 195236_19ffd2e3 | 44/44 복원, 드라이버 오류 8/경고 30 | 05/06 |
| 200254_25c3f5db | 드라이버 8.70초 0/0, 사용자 C2872 3건 | 07 |
| 201544_64f45cbf | 사용자 2 EXE, 서명/설치 성공, SYS 버전 리소스 누락 | 08 |
| 203258_3790ccfa | 증분 빌드 3.95초 0/0, EXE 재사용, 명칭/설치 성공, 최초 PCM 전달 실패, 복구 성공 | 신규 실제 실패 |

현장 05 ZIP `STEP04_20261210-203258_3790ccfa.zip` SHA256 22FCEAD1A4C7E363BC0AD49A11041C7AAAFB3C4729F47C8E6F048CA85449FE56. 직접 ZIP 확인: manifest 56/56 크기·SHA256 일치, 스크립트 blob 일치. 원본 ZIP은 설계자 보유/대화 첨부, 개인정보 포함 가능하여 Git에 게시하지 않음. 이전 ZIP 및 실패 기록 보존. 실제 unsigned SYS SHA256 2CC3F503470E1AB5CB73A3AD5E2F1A18A87DF057A3168A8B9B87A041C93364FB, signed SYS FE82F6AF663BA2B3030FFB4DBE33FD29EE269F5529B3593714463FE94A34686D. SYS 리소스 5/5, RVA 69632 size 1048; 명칭 실제 확인. D-STEP04-04~08 현장 결함 해소 확인. 새 제품은 최종 배포본 아님.
- Context.txt: 48k PCM16 stereo 72 frames, QPC 10MHz, max payload 16384, max requests 8, aborted requests 6, trace lost 0.
- Submissions.csv 두 행: 제출 72+72=144 frames, QPC 88054573168 및 88054575910. 사용자 ReleaseBuffer 성공 기록이지 ACX 제출 콜백 성공 증거 아님.
- TerminalStatus.bin 104 bytes 실제 unpack: state=6, reason=6 (ReasonSubmissionInvalid), fault_acx_packet=1, terminal_qpc=88054575960, accepted/published records/frames 모두 0, first_missing_frame/missing_frames UINT64_MAX(미확인). P1 ETL 유효 record 0, P2.bin 0 bytes, matched 0, execution_ok=0; 비교 HOLD_OR_FAIL. 타임아웃 또는 abort 메시지, TestExit=2; 단순 타임아웃으로 치부 금지. 0/0은 무손실 성공 아님.
- 원래 패키지 복구 결과 PRIOR_INSTALLED_FILE_IDENTITY_RESTORED, 서비스 Running. 화면에 기존 AudioCodec Device 표시 정상. 실제 아날로그 출력 시험 아님.

## 4. 핵심 회귀 조사와 후임자의 우선 판단
실제 소스 대조 결과, 기존 STEP02 StreamEngine.cpp의 ProcessPacket은 현재 패킷 번호→ring index→기존 offset→실제 payload 취득 및 기존 trace/save 경로였다. SetRenderPacket은 기존 currentPacket 기반 late/overrun 판단이었다. STEP04는 이를 신규 PcmSubmit 상태/slot 검증과 PcmPublish로 교체했다. 현 후보 PcmDelivery.cpp 571~605, 608~677: delta/slot/flags/길이 검증과 publish의 slot.valid/packet/nextPacket/submissionFault gate가 P1 trace 및 P2 copy보다 앞선다. 따라서 현 P1=0은 기존 물리/ACX 취득 자체가 없었다는 확증이 아니라 신규 gate 이후 유효 P1 관측이 없었다는 뜻이다. reason=6 및 fault packet=1은 실제 확인했지만 어느 조건식에서 실패했는지는 현재 원자료로 확정할 수 없다. ACX 초기화·preroll·packet notification·현재 packet generation과 제출 콜백의 실제 의미를 기존 성공 코드 및 공식 계약과 대조해야 한다. 임의로 검증 완화/무음 삽입/샘플 삭제/ABI 변경 또는 새 계측 시스템 확대 금지. 현장 원자료를 우선 활용. 성공 구현을 왜 교체했는지, 기존 취득 경계와 전달부를 어떻게 최소 연결할지 후임자가 판단한다. 이 문서는 특정 수정안 또는 추가 시험을 승인하지 않는다.

## 5. 현 검증자의 실패 및 인수 조건
설계자의 지적은 목적함수와 프로그램 정보 망각이다. 검증자는 이를 인정한다. 실제 목적은 기존 성공 PCM 취득 보존과 독립 소비 공급이며, 명칭/메타데이터는 이미 설계자가 승인한 선행 적용 사항이지 기능 성공을 대체하지 않는다. 검증자가 소스 승인 단계에서 커널/사용자 헤더 충돌, FLOAT 상수, Unknown 충돌 및 RC 프로젝트 연결 누락을 선제 발견하지 못해 현장 반복을 초래했다. 첫 스크립트 소스 추출 결함, 최초 이중 빌드 지시의 과도한 범위, 반복적인 절차 위주 검증으로 설계자 시간·노력을 소비시켰다. 특히 STEP04 신규 패킷 gate가 기존 R20 정상 취득/공급을 보존하는지 먼저 입증하지 못한 채 빌드·명칭 검증을 반복했다. 소스 PASS를 실제 동작 PASS로 승격하지 말 것. 기존 정상 구현 활용 및 최소 수정이 우선이며 설계자에게 불필요한 명령을 반복 요청하지 말 것. 후임 검증자는 기존 승인 범위에서 독립 판단·진행 승인 담당. 제품 소스 수정은 구현자 담당. AGENTS/확정 설계 변경 금지. STEP01 원본 공유 잔여, STEP02 01~03 실증, STEP04-01 실제 전달 미달, 02/03 전원/경쟁 실증 잔여 유지. STEP05 이후 착수 금지. 최종 통합 빌드는 STEP09, 배포 실설치는 STEP10. 현 검증자는 인수 기록만 등록하고 종료한다.
