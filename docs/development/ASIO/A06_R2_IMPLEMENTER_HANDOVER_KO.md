# ASIO A06 — 구현자 교체 인수인계 및 R2 통합 실행 재개 지시
[English](A06_R2_IMPLEMENTER_HANDOVER.md)

2026-12-15 KST · 설계자 교체 결정 · 독립 검증자 인수 기록.
저장소 jjh212/SoundDevice / codex/asio-development / 인수 HEAD 4ed3a18a3a0e82edfe01068bb896021ac40c3f65.
[헌법](../../../AGENTS_KO.md) · [A06 시험 범위](A06_INTEGRATED_30S_DIRECTIVE_KO.md) · [D3 구현 지시](A06_OWNERSHIP_AND_INTEGRATED_COMPLETION_DIRECTIVE_KO.md) · [통합 실행 준비](A06_INTEGRATED30_EXECUTION_PREPARATION_KO.md) · [최종 R2 보고](A06_INTEGRATED30_R2_BUILD_CORRECTION_KO.md).

## 1. 교체 사유 및 인수 시점
설계자는 기존 구현자가 실행 명령과 함께 설계자 실제 조작 절차를 정확하고 상세하게 설명하지 않은 점을 헌법/기존 상세 안내 지시 위반으로 판단하여 교체 결정. 마지막 R1 결과/R2 수정 보고까지 수신. **설계자는 R2 명령을 실행하지 않았다.** R2 빌드/서명/설치/등록/실측 미실시 상태에서 인수한다. 교체는 기존 정상 성과의 폐기나 처음부터 재개하는 지시가 아니다. 후임 구현자는 헌법 및 위 연결 문서를 숙지하고 현재 지점부터 계속 진행한다.

## 2. 확정된 인수 신원 및 증거
- 동결 성공 WASAPI 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 / SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC; ASIO adaptive DLL 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6, C03 보존. 실제 R1 기존 설치 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, 해당 rollback 패키지/서명 유지.
- D3 후보 R2 kernel commit 405986ebd8127ed93e3149b5f7a34f1abff4367c, PcmDelivery.cpp blob b23d4ee870080d0ba2d91f1c9c289a9500765507. R1의 CTL_CODE C4245/C2220 및 PsGetCurrentProcessId C3861 정정(부호 없는 상수, PsGetProcessId(IoGetCurrentProcess()), 동일 IOCTL 번호와 기존 검사 유지). Windows 빌드 미확인.
- 공개 빌드 도구 정정 859296f7fe7920b045a071c5c1707b0d9912a12d / Build_A06_D3_Wasapi.ps1 blob bded54d2c3367fb2a20ec6056f04fa9cc3bba7bd. ASIO 후보 NativeDriver.cpp SHA256 f372402d13255d9ff535ee67f41fed61373d3ee03913e0ee338fa7eea769bb04 불변.
- 기존 R2 실행기 Run_ASIO_A06_Integrated30_R2.ps1 (173132B), SHA256 91152FB9A61346A0C29421AFD3CF96477B4A9A883AEA46A37F06C2DA9F14C442. /DSDPCM Library 및 기존 구현 대화에 전달된 파일 사용. 공개 저장소의 비공개 소스 제한 준수. 인수 시 기존 파일 우선 확인하고, 필요한 안내만 보완. 실제 실행기 변경 필요 시 최소 수정 및 새로운 실제 해시 기록. 불필요한 신규 실행기 작성 금지.
- R1 ASIO_A06_INTEGRATED30_20261215-165025_44d2cfd9: 사용자 모드 ASIO DLL/관찰기/D3Watch 빌드 성공, D3 모델 1000/1000, 자연 PCM 40/40, WASAPI observer mock PASS. Full SHA256 1e8aaf3015e80239c29cc4efe9055ba8975bdb669ab11b262b7c4662d130908e; Review 992d1e047c8ada33771a6cd9b251dd0e9526cd2425b6fbadaf873557c9aa8606; Full manifest 45/45 일치 보고. 기존 설치 변경 전 중단, journal retained=False. R1 콘솔 파일 붙여넣은 텍스트(1)(20261215-075155).txt 242행 모델 PASS, 266~269행 실제 WDK 오류 직접 대조. 원자료 압축 및 R2 실행기 바이트 자체는 이번 인수에서 재해시하지 않았다. 기존 실제 설치 post-run 직접 재해시 증거 없음. 성공 자체검수는 제품 실측 PASS와 구분한다.

## 3. 후임자의 첫 작업 — 상세 실행 안내를 먼저 완결
새 실험 설계나 새 후보 연구가 아니라 R2의 미완료 빌드와 최초 통합 실측을 계속한다. **실행 명령만 출력하는 것은 금지.** 명령을 제공하기 전에 실행자가 전체 작업 흐름을 이해할 수 있도록 실제 실행기와 기존 준비서에 일치하는 순서별 안내를 함께 제공한다. 콘솔에서도 해당 단계에 맞는 동일한 구체 안내를 출력해야 한다. 기존 구현에서 안내가 이미 충분한 부분은 재사용한다.
- 시작 전: 다운로드 파일명/경로, 관리자 PowerShell 필요 여부, 기존 앱 재생 및 기본 출력의 초기 상태(어떤 앱을 정지/유지해야 하는지), 명령 1회. 빌드/검사/설치/등록 동안 설계자가 무엇을 하지 않아도 되는지 명시.
- 각 T03~T08 조건마다: 정확한 실제 앱과 버전/메뉴 경로, Windows 기본 출력 장치, 앱 자체 출력 장치, ASIO 또는 WASAPI/공유 또는 독점 선택, 먼저 재생할 앱/후발 앱, 사용자가 해야 할 선택/재생/정지/복귀 순서를 단계별 명시. 실제 사용 앱의 메뉴가 확인되지 않은 경우 추측하지 말고 확인 가능한 UI 기준으로 안내. T04는 기존 test-signing/anti-cheat 제약에 따른 미실행 OPEN 상태를 설명하고 우회 요구 금지. T08 별개 ASIO 지원 앱이 확인되지 않으면 실제 지원 여부에 따라 OPEN. 실제 콘텐츠 제한 존중.
- T06: WASAPI 선점유→ASIO 후발 요청, WASAPI 내부 공유/독점 전환·복귀, 선점유 해제→ASIO 활성, WASAPI 후발 요청→ASIO 해제 후 WASAPI 복귀의 실제 순서, 각 30초 관측 구간과 전환 관측을 구분. 거부 메시지가 정상 기대 동작인 경우 무엇을 의미하는지 알려주고, 사용자 임의 재시도/시각 맞추기 금지.
- 각 조건의 준비/PCM 자동 감지/30초 측정 시작·경과·완료/다음 조작 요청을 구분한다. Q/X 등 실제 실행기의 취소 동작 및 의미, 정상 종료와 전체 완료, 원복과 제출할 Full/Review/해시/콘솔 파일명·경로까지 정확히 설명. 단계별 안내에서 별도 Enter나 정해진 재생 타이밍을 강제하지 않는다. 정상 재생 중 선택한 음악을 그대로 사용하며 기대 주파수, 고정 H, 기준 WAV 선택 및 비영 패턴 관문 금지. 불필요한 수동 작업/외부 부하 금지.
- 현재 준비서의 계획은 T04 미실행 제외 최대 8개 30초 관측(240초), 준비·전환·정리 별도. 각 실제 앱 지원 및 실제 관측 여부를 구분하며 추가 임의 조건을 만들지 않는다. 설명을 위해 실행기를 분할하거나 승인 단계를 늘리지 않는다.

## 4. 계속 구현 및 검증 요청
D3 첫 활성 API 유지/후발 정상 거부/해제 후 새 epoch 복귀, WASAPI 내부 정책 및 별도 물리 DAC 독립성을 보존한다. 기존 WASAPI 68f 기준·1ms·ABI v1, ASIO S=H FIX·R5.2/R3·schema2/control3, PCM 무변형 알고리즘 불변. P01 절대조건, P02~06 기록 비교, 실제 원본/시각/포맷 전환 미확인 OPEN 유지. R2 kernel 수정 후 Windows 실제 빌드 및 필수 안전/서명 확인 전 설치 금지. 유효 기존 인증서/바이너리/검사 증거 우선 재사용, 동일 입력의 불필요한 재검사나 처음부터 전 단계 재구현 금지. 필요한 증분 빌드/설치/등록 및 자동 단계 실행/복구/자료 수집은 한 명령에 통합. 안전 복구 후 승인 범위에서 계속하고, 실제 미복구/필수 설계자 조치만 즉시 보고. 모든 실패/성공 보존, 7z native -v400m 및 SHA256, 최종 한영 통합 보고서 고정 링크 제출. 이번 인수인계는 제품 소스 변경이나 R2 실행/완료 인증이 아니다.
