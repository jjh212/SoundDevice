# ASIO A06 — D3 공통 점유 후보 구현 및 통합 관찰 준비 결과
[English](A06_D3_CANDIDATE_IMPLEMENTATION.md)

2026-12-15 KST · 구현자 · [완결 지시](A06_OWNERSHIP_AND_INTEGRATED_COMPLETION_DIRECTIVE_KO.md) bb484209953e85240150e9c98ef1f65fdb3927ed.
상태: D3 양쪽 소스 후보 및 관찰 구성요소 구현, Windows 미빌드/미실측, T03~T08 단일 설치·등록·단계 제어·복구 실행기 미완성. 중간 승인 요청 아님.

## 1. 제품 신원·범위
기존 WASAPI 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 / SYS 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC 및 ASIO adaptive DLL 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6 보존. 신규 커널 후보 커밋 014dbcad0ca6bd64704eb9b0f7f71beff826167f. PcmDelivery.cpp 62fbfd7c637c2a119faef3196f35c7857e7b1c53, PcmDelivery.h 5b81f8cafc02fbb7244aa1f33531b1072475bd03, StreamEngine.cpp bd72b9ebe0878fad370aeb93d49c878043ea219e; D3Ownership.h 3ea0e95ee8c3cef827ac2eb151a5240a9161a368. 기존 PCM ABI v1, ACX 주기/포맷/패킷 처리, schema2/control3, H=S, R5.2/R3 불변. 신규 SYS/DLL 아직 없음.

## 2. 선택한 공통 경계
동일 커널의 기존 gLock에서 원자적 활성 승인. 별도 D3-v1 CDO(기존 PCM v1 CDO 관리자 ACL/독점 접근 불변), 시스템/관리자 및 interactive user의 read-access lease IOCTL만 허용. PCM 접근·메모리 매핑 제공 없음. ASIO start()에서 신규 파일 및 revocation event를 열어 IOCTL 0x80016000으로 세대 token을 받는다. init/소비자 연결은 D3 활성 아님. 요청자 모드/PID/실제 caller context/이벤트 객체 종류·권한 검사 및 WDF request context reference 보존; 반환 버퍼 확인 후 gLock에서 online/단일 장치/WASAPI running=0/기존 lease 없음일 때 승인. FileCleanup에서 동일 파일/token 해제, stale release 거부. 전원/제거/복수 장치에서는 취소 이벤트 신호를 보내되 기존 파일의 drain/cleanup 전 강탈 금지. CDO reference 유지. 정상 앱만 대상으로 한 계약이며 임의의 비신뢰 프로세스의 lease 점유 DoS, cross-account/remote ACL, driver unload/장치 재부착 및 fault race Windows 검증 필요.

WASAPI PcmStartSource는 ASIO lease 시 STATUS_DEVICE_BUSY 반환, CRenderStreamEngine::Run은 base Run/타이머 시작 전에 거부 반환. 기존 same-API running/독점/공유/consumer 정책 유지. ASIO는 start 활성 전 승인, 거부/transport/adapter/thread 생성 실패 시 lease 롤백. revocation 전용 비실시간 waiter, 기존 stop event로 callback 중단; captureDone 이후 공급 drain/terminal 완료 후 lease close. 프로세스 종료는 파일 cleanup. callback/스케줄러에 추가 IOCTL/대기 없음. 실제 OS/host의 반환·해제/복귀는 실측 필요. 실제 API 동작을 관찰기가 막지 않는다.

참고 2026-12-15: Microsoft Learn [Object Handles](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/object-handles), [ObReferenceObjectByHandle](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-obreferenceobjectbyhandle), [EvtIoInCallerContext](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfdevice/nc-wdfdevice-evt_wdf_io_in_caller_context), [Using Control Device Objects](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-control-device-objects). 별도 CDO 및 caller-context event reference 선택 근거. 문헌은 실제 WDK compile/실행 증거 아님.

## 3. 실제 검수
D3OwnershipTest.cpp blob f79afbf75e25671c861e3b8f21dadc8cf136df9f. Linux g++ C++17 -Wall -Wextra -Werror -O2 -pthread, clang++ -fsanitize=address,undefined -g -pthread 각각 lifecycle/offline/busy/revoke/stale token/세대 소진 및 mutex로 직렬화한 동시 요청 1000회 PASS. 소스 Git blob 일치. 모델 검수는 WDF/ACX/IOCTL/ACL/프로세스 종료/실제 race 실측이 아님.
비공개 NativeDriver.cpp 기존 SHA256 f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a → 후보 f372402d13255d9ff535ee67f41fed61373d3ee03913e0ee338fa7eea769bb04. 전달용 A06_D3_NativeDriver_Private.patch SHA256 8baa2b963fb959b33246a6016f094ce84a7b7db872c49715e4b498c541482dcc, 9859 bytes. 기존 파일 복사본에 patch -p1 적용 및 후보 바이트 일치 확인. SDK/비공개 소스 공개 저장소 미등록. Windows 컴파일 미실시.
Build_A06_D3_Wasapi.ps1 blob c2df4182d4f6506ed6973682351439f359e7c831: 검증된 FirstRelease 증분 빌드 및 서명 도구에서 고정 후보 014dbcad, map45, changed7, 새 header absent 처리, 실제 compile/link 증거 및 기존 인증서 재사용. 설치 없음. PowerShell/WDK 현장 검증 미실시. 별도 실행 명령 제공하지 않음.

## 4. 관찰 준비
D3 lifecycle ETW kernel provider 6c29ae5b-903f-40ca-9875-46f5381419d3: action1 WASAPI admission,2 stop,3 ASIO lease grant/deny,4 cleanup,5 revoke,6 base Run result; token/active/running/online/status/qpc/seq. ASIO 6c29ae5c-903f-40ca-9875-46f5381419d3: actual start/stop result, Win32 error, generation/epoch/PID/QPC. D3Watch.cpp blob 450576e2b3df0f1a06c89da7512c1b5fcc623122 읽기 전용 real-time+ETL, malformed/lost 기록. 빌드/실측 미확인. WASAPI callback PID는 직접 앱 PID가 아니므로 0 기록, 세션/경로 증거 별도.
PcmA06Natural30Test.cpp gated 모드: LiveReady 스냅샷, 자동 GateQpc.txt 이후 실제 P2에서 30초 시작, WindowDone 표시, 준비 epoch 전체 exact 검사와 실제 관측 epoch 분리. 이전 ungated 모드 유지. Gate 작성은 단계 제어기의 실제 다중 앱/route/거부 증거 확인 책임. Windows 미빌드.
비공개 ASIO 자연 관찰기 stage gate 보완: 기존 AppObserver.cpp a18e2db31fbee0c259c2e61f42c6d768784164a06b80c388e1e762f793bacf78 → 1dfc92f5e92e7b8bbfa81ef432311912cef403b13ae8e05f05511d770fac1251, A06_Observer_StageGate_Private.patch SHA256 0b46054fcfe2a12012e187c1069241fe12dadfe1201aac928cb54455e4900a59, 7418 bytes. 패치 재현 바이트 일치. --capture-gated, LiveReady, GateQpc; prefill 제외/무음 포함, 기준 WAV/고정 rate/H 없음. 현재 gated 30초 tracker는 단일 연속 epoch, 자유 포맷 전환의 다중 epoch 관측창 합성은 미완성. 실제 Windows 빌드 미확인.
A06CrossQpcEvidence.py blob 7cd2e7aaefd665ed922a4c4ebeac03b716a3a29d 및 test a180a20282a9d3c1be6c529f35818858cb440ddb: 파일별 full epoch, 다중 epoch 분리, WASAPI EOS flags1 양/0 frames 별도 terminal metadata; ASIO zero-frame record는 schema2에 없으므로 오류. 서로 다른 epoch 공백을 교차 공급으로 계산 금지. 8 tests PASS 및 기존 A-T02 실제 AppRecords.csv 11801 records/1510528f 파싱 성공(D3 OPEN). Git blob 실제 시험 파일 일치. 동일 QPC domain/route/API 결과/정상 terminal 별도.

## 5. 미완결
T03~T08 실제 단계 제어, 각 앱 준비·기본 출력·독점 설정 안내/실제 route와 경합 증거로 gate 자동 작성, ASIO 다중 epoch 관측창, 통합 Windows 빌드/서명/설치·등록 한 번, 원복·양방향 실제 거부 및 새 epoch, 타 DAC 독립, native7z -v400m full/review/해시·결과 취합 미완성. 기존 성공본 반복 없음. 승인 계약에 필요한 소스 후보 및 관찰 준비만 제출; 제품 설치 명령 및 검증자 중간 승인 요청 없음. 실제 Windows 안전/복구 확인 전 후보 설치하지 않는다.
