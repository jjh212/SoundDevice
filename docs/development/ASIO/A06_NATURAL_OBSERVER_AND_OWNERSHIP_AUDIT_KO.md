# ASIO A06 — 자연 PCM 관찰기 준비 및 교차 API 점유 경계 소스 감사

[English](A06_NATURAL_OBSERVER_AND_OWNERSHIP_AUDIT.md)

상태: 부분 구현 / 실측 미실시 / 통합 실행기 미완성.
지시: [A06 T03~T08](A06_INTEGRATED_30S_DIRECTIVE_KO.md), 102792b01ff844b6ee6acecf31f2390acdd14ad4.
기존 A04/A05 승인 증거 재사용. 제품 변경 없음.

## 점유 소스 감사

채택 ASIO DLL SHA256 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6의 보존 소스 NativeDriver.cpp SHA256 f5e6bb8f87aeabc6463e16541d2eb567f6eb834f775bc51620f1a1d0058dc81a:
- init의 Local DSDPCM-ASIO-A02-81482BB3 이벤트는 동일 ASIO 세션 예약이며, 실제 활성 PCM 증거가 아니다. 주석에도 cross-API arbitration A06 명시.
- start/stop 및 전송 경계에 WASAPI 활성 점유 조회/거부가 없다.
- WASAPI 승인 소스 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16: PcmDelivery.cpp blob 1212ba84d60d8a82a8c137ba5d6aecb909b4e87d, PcmStartSource/PcmStopSource는 WASAPI 내부 상태를 관리한다. StreamEngine.cpp blob 9e3d834c48d0a729a15a66ec621fd1a4b9bf7d47, CRenderStreamEngine::Run은 PcmStartSource 후 base Run 호출. ASIO 점유에 따른 활성 거부 경계가 없다.

따라서 감사한 활성 경계에서 D3 공통 점유 집행이 확인되지 않는다. 실제 동시 공급/거부 결과는 미실측이다. 관찰기에서 임의로 차단하면 제품 결함을 가리므로 금지. 필요한 최소 공통 원자적 활성 승인/해제 경계를 별도 검토할 수 있으나, 이번에는 동결 SYS/DLL/ABI를 수정하지 않았다.

## 실제 구현 및 검수

- WASAPI 시험 전용 product/e02/tools/PcmA06Natural30Test.cpp (blob a4e6acbf3092e75fe6440f9fa00b6afbeacc9fe5): T02 승인 관찰기 11af13e0a45137457f6f348093e4be0fda0d0bf1 기반. 공유 렌더 요청기 실행 및 InitializeSharedAudioStream 제거, 자연 P2 자동 시작, 30초, Enter/음원/비영 PCM 관문 제거. 기존 ETW/P1-P2 전수 비교 및 전환/팝·틱 증거 로직 보존. AllP2Timeline.csv, 실제 기본 경로/프로세스 기록, route·mapping은 별도 판정. 준비 또는 실패에서 측정 없는 PASS 금지. Windows 컴파일/실행 미확인.
- ASIO 비공개 시험 소스: A05 Integrated30 관찰기의 기준 WAV 생성/비교 및 비영 신호 조건 제거. 완료 콜백 레코드부터 무음 포함 자동 30초, prefill은 보존하되 시작 조건 제외. 기존 schema2/control3 및 실제 H=S 유지. 기존 WindowTracker 경계 시험과 8rate×5H 무음 시작/연속 레코드 시험 40조건을 GCC, Clang(ASan/UBSan)에서 각각 PASS. Windows 관찰기 자체 빌드 미확인. 비공개 패치 A06_Observer_Natural_Private.patch SHA256 0e77ec7f972a1db6a84970607b4434167fdece6895b514e8c99d0a31381bfcc0, 10784 bytes, A05 실행기 원본 6소스에 적용 후 수정본 바이트 일치 확인. 비공개 SDK/관찰기 소스 공개하지 않음.
- A06CrossQpcEvidence.py 및 단위시험: 동일 호스트/부팅/QPC 도메인의 전체 단일 epoch에서 교차 레코드 시각 비교. interleave/분리/equal tick/누락/주파수 불일치/sequence 검증 6개 PASS. 무중첩은 거부 증거가 아님. 실제 소스 신원·경로·terminal·API 요청 결과 별도 필요. 양의 프레임 레코드 전용, zero-frame terminal이 포함된 경우 현재 거부하며 별도 처리 필요. 시험된 파일의 Git blob f0f1c32dfb197cfd740550d4e8cdcb6b23bb503b, c2ddced87a0e9b8983b689e4f4c1e59da725fda8 일치.

## 잔여 범위

T03~T08 전부 현장 미실행. 통합 1회 설치/등록/원복, 복수 앱의 단계별 활성 조건 확인(첫 PCM만으로 T04/T05 준비 완료 판정 금지), T06 양방향 거부와 해제 후 복귀, T07/T08 별도 물리 경로 관측, 증거 통합 및 -v400m native 7z 자동 종료까지는 미완성. 관찰기 단독 30초 로직은 전체 단계 제어기가 아니다. T03 ASIO 단독의 기존 A-T02 증거만 재사용한다. 자연 공유 경로가 68f와 일치하지 않으면 실제 값과 불일치 그대로 기록하며 점유 시험에 렌더 요청기를 개입시키지 않는다. 실제 앱/콘텐츠 지원 및 접근 제한은 미실행/OPEN 처리한다.

Windows 통합 빌드 및 안전한 실행/복구 경계를 확인하지 못했으므로 이번 부분 구현본은 실행 명령을 제공하지 않는다. A06 전체 완료나 D3 PASS 주장 없음.
