# STEP08 — T01 공유 68f 원인 감사 독립 검증 및 읽기 전용 협상 계측 승인
[English](T01_SHARED_68F_SOURCE_AUDIT_APPROVAL.md)

2026-12-13 KST. 인수 HEAD 2a7840c36188673999f3a4e77b6263de6c905028. [제출 감사](T01_SHARED_68F_SOURCE_AUDIT_KO.md), [정합화 지시](T01_SHARED_68F_CONFORMANCE_DIRECTIVE_KO.md).

## 판정
원인 감사 및 읽기 전용 해결 경로 적합. 기존 Stable180 관측기에 협상 계측을 추가하고 현장 확인하는 것을 승인한다. 현재 제품 변경/재빌드/재서명은 불필요하다. 공유 68f 실제 달성은 미확인, T02 보류.

## 독립 확인
제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0의 Device.cpp blob 3bb580dbe5bd34df10be5646dadb0342dda017b7 L33–42,252–276: 1ms 최소 선언 및 ACX circuit 등록 후 audio alias property 설정 시도. 실제 property 적용/시점은 미검증. StreamEngine.cpp blob 72687caad42fb6980bbd19eb1e9237b4088641b8 L76–184,603–668,931–984: ACX 요청 PacketSize 보존, 실제 크기 기반 스케줄 및 PcmConfigureSource. PcmDelivery.cpp blob 2615912b574862d2082bb6528c4222766fe7137d L499–501,819–875: 진단 허용 목록의 480/4800은 크기 선택 아님; 실제 submission byte/frame 및 PCM 원본 복사. 감사 결론 지지. 현재 공유 10ms는 엔진 기본 주기와 일치하며 정확한 선택/잠금/등록 상태는 추가 계측 필요.

Microsoft 공식 [Low Latency Audio](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/low-latency-audio), [InitializeSharedAudioStream](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-initializesharedaudiostream), [GetCurrentSharedModeEnginePeriod](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-getcurrentsharedmodeengineperiod), [KSAUDIO_PACKETSIZE_CONSTRAINTS2](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2) 대조: 별도 저지연 요청 없으면 기본 주기, 동일 endpoint 및 processing mode의 저지연 요청은 공유 앱에도 영향을 줄 수 있음. 요청 frames는 fundamental 정수배 및 min~max 이내. 현재 period는 snapshot. 최소 선언은 선택 주기 보장 아님. KS property 등록 시점은 interface enable 이전 요구와 실제 lifecycle 대조 필요. OEMPeriod 문서의 5~9ms 범위는 68f/48k 해결 근거 아님.

## 승인 범위
기존 서명 후보와 Stable180 구조 그대로 재사용. 실제 render KS interface identity/property raw 및 HRESULT, IAudioClient3 default/fundamental/min/max/current format/current period, target legality, P1/P2 actual packet/frame/시각을 QPC·epoch로 연계. 실제 mix/current/장치 PCM 표현 및 rate가 다르면 단순 frames 동일 비교 금지; 각 경계의 시간 단위 및 실제 대응을 기록. 180초 자유 조작, ESC/실패 지속, 무손실 및 전환·팝틱 증거 보존. 읽기 전용: Initialize/Start/SetClientProperties, property/registry 변경 없음. 제품 수정은 증거로 실제 필요할 때만. target legal과 현재 10ms가 확인되면 별도 합법적 저지연 요청 실험은 해결 가능성 검증으로 제안하되 원 T01 성공과 구분. 상시 requester/무음 stream을 무단 제품 적용하지 않는다. target illegal/lock/불일치는 HRESULT와 실제 지원 범위로 보고. 68f 완화 금지. 추가 임의 합격 기준 없음. 기존 7-Zip 규범 유지.

## 한계
이번 검증은 제출 문서 및 위 고정 소스 범위·Microsoft 공식 문서 대조이며 실제 PC의 property/period 조회 또는 새 실측이 아니다. 기존 실측/실패 이력 보존. 제품 소스 변경 없음. 실제 계측 결과를 한영 보고서 및 고정 링크로 제출한다.
