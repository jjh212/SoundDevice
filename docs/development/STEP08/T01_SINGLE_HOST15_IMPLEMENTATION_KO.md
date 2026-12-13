# STEP08 — 단일 호스트 핀 용량 후보 및 ARM 실시간 증거 보완, 15초 실측 준비
[English](T01_SINGLE_HOST15_IMPLEMENTATION.md)

2026-12-13 KST. [계속 구현 지시](T01_ADAPTIVE_B31_ARM_INDEPENDENT_DIRECTIVE_KO.md) 2f05d4b694e05f971c829f44899deee4f671b3b9. T01 FAIL_OR_UNPROVEN, T02 보류.

## 1. 실제 변경과 새 가설
기존 Adaptive 실측은 같은 RAW host pin에 68f/480f 두 ACX RUN이 존재했고, 제품 전달부는 단일 source만 처리한다. 현재 RenderCircuit.cpp는 host sink의 MaxStreams를 명시하지 않는다. [Microsoft ACX_PIN_CONFIG](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxpin/ns-acxpin-acx_pin_config)의 MaxStreams는 핀이 지원하는 최대 스트림 수이다. 가상 장치의 기존 단일 물리 렌더 공급 능력을 OS에 생성 전에 명시하는 최소 후보로 host pin에 **pinCfg.MaxStreams = 1** 추가. bridge/capture, packet constraints(1ms), RAW/DEFAULT, ABI, 기존 PcmDelivery/StreamEngine, 보호, running guard, 스케줄링, 슬롯 검사는 불변. 이전 요청 순서 재시험이 아니다.

이는 지원 용량 표기 후보이지 Windows가 두 공유 클라이언트를 반드시 하나의 믹서에 합친다는 보장이 아니다. 두 번째 클라이언트의 단순 거부/무음/라우팅 실패/별도 480f/68f RUN 또는 공급0은 실패. 현재 관측기의 Chrome session 활성/요청 marker는 보조 증거이며 최종 혼합 신원 또는 YouTube 실제 기여 증명 아님. 실제 P1/P2와 최종 믹스 근거 확인 전 채택 금지. [Windows 공유 오디오 엔진](https://learn.microsoft.com/en-us/windows/win32/coreaudio/user-mode-audio-components), [endpoint EFX](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/audio-processing-object-architecture) 및 [ACX audio engine](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming) 검토. EFX/loopback은 현재 kernel packet 계약과 다른 경계이고 새 설계 결정 없이 대체하지 않는다.

## 2. 최초 B31 추가 원본 대조
기존 Review 실제 원본 Request_1/Request.log: 48kHz 요청68f, WASAPI buffer148f(ACX 실제 68f 두 슬롯과 다른 경계), Initialize 종료 QPC292530765298, Start 시작292530766354/종료292530772639. SourceLifecycle 원본 RUN QPC292530770907, Boundary 원본 B1 QPC292530772236(즉 Start 호출 반환 전), B2 QPC292530772321, B31 packet0 QPC292530785964(경계 이벤트). 기존 P01 pre-RUN raw1→gen0과 달리 신규 PcmSource running=1 상태 raw1→gen1. CRenderStreamEngine::Run이 PcmStartSource를 base Run 앞에서 호출하며 base Run은 ScheduleNextPass 후 m_CurrentState=Run 설정. B1 시점 base state 미기록; PcmSource running과 실제 ACX state 동일시 금지. [ACX SetRenderPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet)은 실제 released packet 전달, 정상 current+1; [GetCurrentPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_get_current_packet)은 zero-based 현재 패킷. 공식 자료로 최초 slot0 실제 유효 payload 소유권은 증명되지 않음. 따라서 RUN 후 raw1→gen0 확대, 카운터 sentinel, 미등록 slot 허용, 생성/누락/복제하지 않음. 기존 요청기 preroll fill/release QPC 및 frames 로그 추가, 본 후보의 새 upstream topology에서 최초 B31 경계 함께 확인. 제품 B31 수정/해결은 미완료.

## 3. ARM 보완
기존 15초 관측기에서 기존 display cadence에 ControlTraceW(EVENT_TRACE_CONTROL_QUERY)로 EventsLost/LogBuffersLost/RealTimeBuffersLost 확인. query 실패/실제 loss/trace 종료/미개시/pending/불연속이면 hold 및 readiness 근거 무효; 기존 안전한 retry로 복귀. 실제 format notice/mix change 시 마지막 이벤트의 QPC가 새 상태 이후인지 확인. 별도 timeout gate 추가 없음. 실시간 ETW 전달 지연 자체를 완전히 배제하지 못하며 Windows 검증 필요. [ControlTraceW](https://learn.microsoft.com/en-us/windows/win32/api/evntrace/nf-evntrace-controltracew), [ETW properties](https://learn.microsoft.com/en-us/windows/win32/api/evntrace/ns-evntrace-event_trace_properties). 기존 15초/ESC/전환 기록 유지.

## 4. 고정 신원 및 자체검수
- 제품/관측기 후보 692245fc303cdd19f46dd5c038520330d9c33d12: RenderCircuit.cpp blob 5e75359152752a38c2819e3388620c898ca8b1b1; PcmAppObserveAdaptive68f15Test.cpp blob 0407afda5ed79ce901adc64720abe043e9abcab0.
- 기존 build helper 기반 Build_STEP08_T01_SingleHost.ps1: 3870983d34daca6d9afa4dde38194370ecee3887/blob 25c16d94386279939999e11246f82e7b6e93faaf. 44개 manifest/tree 전부 일치, P01 frozen 대비 변경6개(이전 진단6개 중 RenderCircuit만 추가 수정), 기존 증분 캐시 및 기존 인증서 사용. 새 인증서 발급 없음.
- 단일 실행기 [Run_STEP08_T01_SingleHost15.ps1](https://github.com/jjh212/SoundDevice/blob/117a87622306836dd7869b1a83f6fb01f00c9697/docs/development/STEP08/Run_STEP08_T01_SingleHost15.ps1): 117a87622306836dd7869b1a83f6fb01f00c9697, blob 3997f01f411079b587142ae3102e703dfc012168. 실제 signed identity 생성/검증 및 동일 package 재사용, 기존 rollback/observer mock/기존 native 7z 유지. 실패 시 별도 비음원 FailureReview.7z 생성 시도. 새 15초 독립 루트 D:\SoundDeviceLab\STEP08_T01_SingleHost15. 기존 원자료 불변. 정적 소스/manifest/참조 정합 확인. Windows 컴파일/PowerShell 구문 실행/서명/설치/실측/독점 회귀 미수행.

## 5. 다음 실험
기존 YouTube 재생 상태에서 단일 명령, 필요한 빌드/서명 자동 수행 후 기존 드라이버 로딩, 기본 장치와 자유 주파수 선택 안내, 변경 후 Enter, 15초. 이전 요청 성공/실패 반복이 아니라 host capacity 변경에 대한 새 가설 검증. B31 최초 경계, 실제 두 클라이언트 기여, 단일 RUN, 실제 negotiated packet mapping, P1/P2 PCM100% 정상 공급 및 전환/복구 확인. 기존 무손실/보호/독점 계약 유지. Chrome 거부 또는 확인 불가 시 최종 PCM 경계 성공 아님. SEND_REVIEW_ONLY 표시 파일 제출. T01 미완결; 공급 전환 해결 후180초 정식 검증.
