# ASIO A06 — R2 실패 기록 및 T03 단독 실행 준비

[English](A06_T03_EXECUTION_PREPARATION.md) · [최신 설계자 지시](A06_ONE_CONDITION_T03_DIRECTIVE_KO.md)

2026-12-15 KST · 구현자 · 승인 범위 6ad20d5a392948cb8557110f639dd532014f211d.

## R2 실제 결과
실행 ASIO_A06_INTEGRATED30_20261215-170134_600bcf25, 17:01:34.6900768~17:02:52.6597741 KST. Full 18386 bytes SHA256 12d16c75a413d04c6ea21e8c5e91ed83c64d45176f11ad0bc4e4e1e029d40ccc, Review 10480 bytes SHA256 f438abeb173b7a48238af9963cce581f9e0157dc1a8ff8219a0719aad14af38c. 제출 원본 직접 해시 및 libarchive 전량 추출, Full manifest 45/45 길이와 SHA256 일치, 공통 45파일 byte 일치. 원자료는 설계자 제출 및 로컬 보존; 비공개 diff 미공개.
기존 설치 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB 및 복구 서명 검증 성공. R2 ASIO DLL, 사용자 모드 관찰기, D3Watch 빌드 성공, D3 1000회 모델, 자연 PCM 40조건, window 및 mock self-test 통과. Windows 커널 PcmDelivery.cpp line591 error C3861 PsGetProcessId 선언 미확인; 기존 CTL_CODE C4245/C2220 재발 없음. 커널 빌드 exit1, 후보 서명/설치/등록/실측 미실행. RunStatus JournalRetained=False. 별도 post-run 설치 해시 없음. 실측 합격 아님.

## 최소 수정 및 T03 실행
제품 수정 05fd22f02a3ed4922431f785ab950bbd4ac005dc, PcmDelivery.cpp blob 21a437454cc97bc8405aa6264059e49ddc1a4a39: Private.h의 wdm.h 선행 포함과 ntddk.h 선언 가시성 문제로 추정하여 이 번역 단위에서 ntddk.h를 먼저 포함. [Microsoft PsGetProcessId](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ntddk/nf-ntddk-psgetprocessid) 문서 근거. 기존 현재 연결 프로세스 PID 대조, 파일 PID, UserMode, PASSIVE_LEVEL 및 event access 검사, IOCTL/ACL/PCM 처리 유지. 실제 WDK 컴파일·링크 미확인. 빌드 도구 216eaa407a3543476296cb2cefc36998baf9fae9 blob 2905fe68db75df2272b86c608d89330b72944dba, 후보 SHA 및 map 내 PcmDelivery blob만 수정. 68f/1ms/ABI v1, ASIO S=H/R5.2/R3 및 D3 정책 불변.
기존 R2 원본 173132B SHA256 91152FB9A61346A0C29421AFD3CF96477B4A9A883AEA46A37F06C2DA9F14C442 보존. 채팅 전달 Run_ASIO_A06_T03.ps1 adapter 10506B SHA256 C1145EB5C37AA0FE4691E84EF3A6159E8A3F136B84CBDD5774362D05209BB903. Library의 R2 텍스트 직접 확인, 수정 anchor 17개 고유 확인. 원본 raw bytes materialization 불가이므로 현장 기존 SHA 일치 파일을 검증한 뒤 최소 변환, Windows PowerShell AST 검사(최상위 시험 호출 T03 1개, ASIO 등록 호출 없음), 실제 파생 SHA 출력 및 Context 기록 후 자동 실행. 원본에 포함된 제한 소스/SDK 비공개 유지. Windows AST 실행 및 파생 파일 실제 해시 아직 미실측.
기존 R2 로컬 빌드 로그와 self-test 및 소스 목록 13개 해시와 실제 소스 확인, R2 생성 DLL/관찰기 재사용(이전 증거에 binary SHA 없음: 현재 재사용 시 실물 SHA 최초 기록), DLL은 journal 신원만 사용, AppObserver --routes 읽기 전용, ASIO 등록 및 재생 없음. WASAPI 후보 증분 빌드/서명/안전 확인 후 설치 한 번. T03 단독, 물리 기본 출력, TIDAL 직접 장치 선택/Exclusive Mode ON/지원 비보호 음악 자연 재생, 30초 관측 자동 시작/경과/완료, TIDAL 정지/해제/복구, 원복과 native7z -v400m Full/Review 및 SHA256. TIDAL 실행 버전 가능 시 기록. 실제 exclusive API/원본 독립 증거 여부 별도 판정, P01 및 P02~06 실측 결과 미확인. T04~T08 호출 삭제, 추가 부하/포맷·타이밍 강제 없음. 다음 조건은 결과 검토 후 별도 지시. 본 문서는 실행 준비 기록이며 검증 요청 또는 제품 합격 판정이 아니다.
