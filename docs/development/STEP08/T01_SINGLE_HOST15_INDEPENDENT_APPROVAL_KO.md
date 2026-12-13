# STEP08 — 단일 호스트 핀 후보 독립 검증 및 15초 실측 승인
[English](T01_SINGLE_HOST15_INDEPENDENT_APPROVAL.md)

2026-12-13 KST. 인수 HEAD 688f1d715a58db6380ac0df2f7d03b0c2de387f6. [구현보고](T01_SINGLE_HOST15_IMPLEMENTATION_KO.md), [이전 지시](T01_ADAPTIVE_B31_ARM_INDEPENDENT_DIRECTIVE_KO.md).

## 판정
단일 호스트 핀 용량 후보의 15초 개발 실측 승인. 제품 채택/완결 승인이 아니다. T01 미완결, T02 보류. 기존 실패의 반복 재현이 아니라 OS에 스트림 생성 전 핀 지원 용량을 명시하는 새 가설이다.

## 독립 확인
제품/관측기 692245fc303cdd19f46dd5c038520330d9c33d12의 실제 커밋 diff와 RenderCircuit.cpp L568–601 확인. 호스트 sink pinCfg.MaxStreams=1 한 줄 및 주석 추가, AcxPinCreate 전에 적용. bridge 설정 불변. 진단 기준 1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d 대비 audio 제품 파일 변경은 RenderCircuit.cpp뿐. PcmDelivery/StreamEngine/Device.cpp 및 기존 스케줄러·1ms 선언·보호·슬롯 계약 변경 없음. Microsoft ACX_PIN_CONFIG (https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxpin/ns-acxpin-acx_pin_config) 확인: MaxStreams는 핀 지원 최대 스트림 수. 단일 핀 제한이 Windows의 두 공유 클라이언트 믹싱 통합이나 68f 계약을 보장하지 않는다. 공식 host mixer 설명 https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/hardware-offloaded-audio-processing 및 ACX streaming https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming 참고(2026-12-13 확인).
관측기 blob0407afda5ed79ce901adc64720abe043e9abcab0 실제 diff 확인: preroll begin/release 로그, live trace opened/done, ControlTraceW query/loss, pending/discontinuity, format 변화 이후 lastTick 조건, hold/readiness 무효화. 이전 stale hold 우려에 대한 적절한 보완. ETW 전달 지연 및 실제 Windows 동작은 미검증.
B31 최초 packet0 소유권 미확정 및 제품 B31 수정 없음. 구현자 보고의 WASAPI Start 중 packet1/RUN 시간축은 새 가설 실측의 확인 대상이다. 이미 등록된 경계 로그와 부합하나 이번에는 원본 Request/SourceLifecycle/Review 전체를 직접 재검증하지 않았다.
빌드 helper3870983d34daca6d9afa4dde38194370ecee3887/blob25c16d94386279939999e11246f82e7b6e93faaf 및 runner117a87622306836dd7869b1a83f6fb01f00c9697/blob3997f01f411079b587142ae3102e703dfc012168의 등록 소스 및 고정 참조 확인. 기존 증분 캐시/인증서, 15초 계약, mock, 복구, 7z 경로. 실제 빌드/서명/설치/실행/독점 회귀 미수행이며 44개 manifest 전수 확인은 구현자 보고에 귀속.

## 실측 지시
기존 6단계 고정: YouTube 이미 재생→단일 명령→드라이버 로딩→기본 재생장치/주파수 변경 안내→설계자 변경 후 Enter→15초. 설계자 선택 주파수에 맞춘 62/68/125/136/250/272/500/544f 자동 선행 준비. 신속 처리, 추가 타이밍 조작·재생기 시작/재시작·추가 Enter 금지. 기존 빌드/서명/검사/복구를 필요한 범위에서 자동 통합, 승인된 안전 조건 내 실패 자체 복구 후 계속.
실측으로 실제 최종 혼합 PCM, Chrome/요청기 양쪽 기여와 정상 라우팅, 단일 ACX 경계 및 실제 매핑 packet, P1/P2 무손실100%·정상 공급, 최초 B31 및 전환/복귀 결과를 확인한다. 단순 두 번째 클라이언트 거부/무음/누락, 단일 RUN 또는 engine current만으로 성공 인정 금지. 현재 관측기의 session/marker만으로 최종 믹스 확증할 수 없으므로 실제 얻은 객관 증거 범위대로 판정하고 부족한 경우 미입증 유지. B31 잔존 시 별개 결함으로 실제 최초 경계 기록. 사용자에게 추가 재생 조작을 요구하지 않는다.
기존 15초/ESC/실패 관측/원자료 보존, 기존 P02~06 계측 유지. 별도 ARM 단독 시험이나 이미 입증된 실패 확인용 반복 금지. 제품 채택 전 기존 독점 성공과 정상 공유 호환성 보존 확인, 장기 180초는 공급 전환 해결 후. 최종 혼합이 입증되지 않거나 실패하면 결과에 따라 최소 수정·대안 계속 검토. 상시 requester/자체 믹싱/임의 스트림 선택/guard 제거/패킷 분할 승인 없음.
한영 Git 보고 및 제목·고정 링크 제출. 검증자는 제품/시험기 수정, 빌드, 서명 및 현장 실측을 수행하지 않았다.
