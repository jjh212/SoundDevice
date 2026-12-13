# STEP08 — T01 공유모드 68f 규격 정합화 원인 감사 및 해결 경로 검증 요청
[English](T01_SHARED_68F_SOURCE_AUDIT.md)

2026-12-13 KST. 구현자 소스 감사 결과. [정합화 지시서](T01_SHARED_68F_CONFORMANCE_DIRECTIVE_KO.md) 60351df4544741e7287d3147d106ca8807242afb. [Stable180 실측](T01_STABLE180_FIELD_RESULT_KO.md). [68f 확정](../STEP05/PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE_KO.md).
목적함수: 공유 실제 P1 취득 및 P2 공급 48kHz 68f(1.416667ms) 및 8주파수 매핑, 1ms 선언 유지, 기존 무손실/독점 성공 보존. T01 규격 미달, T02 착수 보류. 과거 12/12 PCM PASS·11회 전환 복귀·180초 관측 성공 및 팝/틱 결과는 불변.

## 1. 실측 경계와 규격
| Hz | 목표 frames | 기존 공유 실제 frames | 실제 주기 |
|---:|---:|---:|---:|
|44100|62|441|10ms|
|48000|68|480|10ms|
|88200|125|미측정|미측정|
|96000|136|미측정|미측정|
|176400|250|1764|10ms|
|192000|272|1920|10ms|
|352800|500|미측정|미측정|
|384000|544|3840|10ms|
Stable180 P1/P2 실제 헤더와 원본 비교에서 모두 같은 packet frames, 정규 패킷 간격 10ms, 2T 초과 0. P1→P2 합치기나 사후 분할 문제가 아니다. epoch1 WindowsMix.txt GetMixFormat float32 stereo/48k, GetDevicePeriod default=100000hns, minimum=10000hns. 이 API의 minimum은 독점 최소값이므로 공유 최소 주기를 입증하지 않는다. P1 actual PCM integer24/32 container, 480 frames. 믹스 포맷과 실제 장치 포맷 구별. 기존 결과 [원본 epoch 기록](../../../experiments/STEP08/T01/20261213-182548_9dd50661/original/). 480/68=7.0588배. 68f 독점 성공은 공유 성공 증거가 아니다.

## 2. 실제 제품 소스 대조
감사 기준 제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0. 다음 3개 파일은 현재 HEAD와 해당 제품 커밋 blob 동일.
- [Device.cpp](../../../product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp#L33-L42), blob 3bb580dbe5bd34df10be5646dadb0342dda017b7. KSAUDIO_PACKETSIZE_CONSTRAINTS2: MinPacketPeriodInHns=10000, FILE_BYTE_ALIGNMENT, MaxPacketSizeInBytes=0, RAW/DEFAULT each SamplesPerProcessingPacket=0, duration=10000hns. 1ms 지원 선언이지 68f 고정 요청 아님. L252–276 AcxDeviceAddCircuit 이후 D0 전 audio interface alias에 IoSetDeviceInterfacePropertyData; 실패 KdPrint 후 원기능 유지. 실제 설치 인터페이스 property 원바이트/설정 성공 및 엔진 적용 시각 미입증. 설정 순서와 적용 여부는 점검 대상이지 결함 확정 아님.
- [StreamEngine.cpp](../../../product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L76-L184), blob 72687caad42fb6980bbd19eb1e9237b4088641b8. L76–184 ACX 입력 PacketSize를 할당하여 RtPacketSize 및 m_PacketSize에 그대로 저장. L931–984 실제 MDL 경계 검증 뒤 PcmConfigureSource에 실제 packet size 전달. L603–668 StreamPassCallback→ProcessPacket→ACX completion, 다음 주기 계산은 m_PacketSize/bytesPerSecond 기반. L1090–1100 실제 ring slot 전달. 52f R5.2 조건은 특정 소패킷 스케줄러 선택, 할당 프레임 지정 아님. 종전 480/4800 모드 프레임 강제 분기 발견 안 됨.
- [PcmDelivery.cpp](../../../product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L749-L876), blob 2615912b574862d2082bb6528c4222766fe7137d. L425–429,601–606 actual source size/format; L674–747 submission validation; L819–875 submission.bytes/blockAlign, original header/PCM copied to pending P2. L499–501 480/4800 등은 SDPCM_SYNTHETIC_TRACE 진단 허용 목록이지 공급 크기 선택 아님. 스케줄러/ABI 수정으로 입력을 68f로 강제할 근거 없음.
- RenderCircuit.cpp L755–796 RAW stream callback 등록; CircuitHelper.cpp L98–129 RAW/DEFAULT bridge. 이 RAW는 signal processing mode이며 WASAPI exclusive 증거 아님.
- PcmFinal68f180Test.cpp L158–169: Initialize(EXCLUSIVE, EVENTCALLBACK, requested, requested, exact format), alignment 처리 및 actual GetBufferSize 확인. L911–927 GetDevicePeriod 최소 검증. 반면 PcmAppObserveStable180Test.cpp L49–58은 GetMixFormat/GetDevicePeriod 읽기만 수행. 현재 IAudioClient3 지원 주기/활성 주기 또는 Chrome 초기화 요청값 기록 없음. 
결론: 10ms의 데이터 경계는 ACX 입력 packet에서 확정. Windows 공유 엔진의 기본 주기와 정확히 일치하므로 기본 주기 협상 유력. 다만 엔진이 68f 요청을 허용하는지, 다른 클라이언트가 주기를 잠갔는지, 장치 property 캐시/등록 문제가 있는지 및 Chrome이 어떤 API/주기를 요청했는지는 현재 증거로 확정 불가. Windows 공유모드 68f 불가능 판정도 아직 불가.

## 3. 공식 API 제약
Microsoft Learn:
- [Low Latency Audio](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/low-latency-audio): shared engine은 별도 클라이언트 요청이 없으면 기본 주기 사용. IAudioClient3로 지원/현재/요청 주기 구분.
- [KSAUDIO_PACKETSIZE_CONSTRAINTS2](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2), [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming): KS audio interface의 packet constraints로 지원 범위를 표현. min 선언은 선택 주기 보장 아님. property는 streaming interface enable 이전에 설정해야 한다는 문서와 실제 ACX 등록 lifecycle 대조 필요. 임의 max cap으로 68f 강제 금지.
- [GetDevicePeriod](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient-getdeviceperiod): shared default와 exclusive minimum 반환.
- [InitializeSharedAudioStream](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-initializesharedaudiostream): 요청 frames는 fundamental의 정수배, min~max 이내. invalid period/engine lock 등 실패 기록 필요.
- [GetCurrentSharedModeEnginePeriod](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-getcurrentsharedmodeengineperiod): 현재 format/period snapshot, 변경 가능. OS 정책 우회 없이 사용.

## 4. 최소 해결 경로 및 필요한 증거
첫 단계는 제품 수정이 아닌 기존 Stable180 측정기의 읽기 전용 협상 계측 확장(제안). 기존 180s/ESC/자동 재연결/P01~06/팝틱 구조 재사용. 같은 기존 signed candidate 사용, 재빌드/재서명 없음. 별도 장시간 반복/신규 전수 조합/사용자 추가 입력 요구 없음. 후보 드라이버가 실제 활성 상태인 동일 T01 실행에서 다음을 채집하고 기존 P1/P2와 같은 QPC로 연결한다.
1. 정확한 ACX render KS audio interface identity 및 DEVPKEY_KsAudio_PacketSize_Constraints2 live raw bytes/size/RAW DEFAULT 값, HRESULT/Win32 status. 읽기만; property 수정 없음. 올바른 interface와 후보 신원 확인. 미조회 시 미확인. 기존 Device.cpp 등록 순서 및 결과 조사.
2. 동일 IMMDevice IAudioClient3::GetSharedModeEnginePeriod(GetMixFormat actual) default/fundamental/min/max 및 각 actual rate/format의 target legality(min<=target<=max && fundamental>0 && target%fundamental==0). GetCurrentSharedModeEnginePeriod로 활성 Chrome 재생 중 실제 engine format/current period, 전환 후 재측정. 즉시 QPC 기록, 각 epoch P1/P2 actual frame/interval과 대조. query-only, Initialize/Start/SetClientProperties 미호출. 서로 다른 mix/actual rate 및 처리모드는 동일하다고 가정 금지.
3. 판정 분기:
   A. live property/적용 경로 누락이 실증되고 엔진 지원범위가 불일치하면, 문서 지원 lifecycle 내 최소 property 등록 결함 수정 후보. 1ms 선언, 포맷, P01 알고리즘 및 ABI 유지. 기존 독점 68f 회귀와 공유 실측 확인. 추정만으로 kernel 수정 금지.
   B. target legal이나 Chrome 활성 current period가 10ms면, 현재 앱/엔진 선택 문제. 합법적 IAudioClient3 저지연 요청을 하는 공유 클라이언트로 최소 통제 검증 가능(앱이 요청하는 동작 자체가 다른 조건임). target request HRESULT/current period/실제 P1/P2 확인. 별도 스트림 생성·PCM 합성은 원 T01 성공 증거가 아니며 먼저 검증자 검토 및 설계 범위 확인. 제품 운용에서 독립 low-latency requester가 필요하다면 유지 조건/다른 앱·독점 전환/다중 소스 보호/추가 CPU 및 무음 주입 금지 여부 검토 후 설계자 결정. 무단 dummy/무음 stream 추가 금지.
   C. target 불법(fundamental/min/max), lock 또는 정상 요청 후에도 실제 ACX packet 불일치하면 실제 HRESULT/범위/원자료로 제약 보고. 지원 가능한 근접값은 참고값으로만 보고, 68f 규격을 완화하거나 10ms를 채택하지 않는다.
   D. 엔진 current와 P1 크기가 불일치하면 ACX bridge/packet negotiation boundary를 추가 추적, 증거에 따라 최소 수정. 강제 AllocateRtPackets size/timer 수정 금지.
4. 최종 T01: 실제 P1과 P2 모두 목표 packet mapping 및 실제 시각을 확인, PCM100%, 비정상 실패0, 실제 전환 정상복귀. 정상 EOS tail은 따로 기록. 기존 P02~06, 전환/팝틱 보고 유지; 직접 관측하지 않은 조합 미검증. 사후 480f 분할/묶음, 타이머 가속, 샘플 조작, OS registry override 금지. 7-Zip 압축 규정 준수. 실제 제품 수정이 필요한 경우에만 기존 인증서/증분 빌드, 관련 독점 회귀 검증. 측정기 표시 및 전환 오버헤드 별도.
## 5. 제출 상태
소스 감사 및 공식 API 대조 완료. 제품/측정기 변경·빌드·설치·현장 추가 시험 없음. 위 읽기 전용 계측 확장은 다음 구현 경로 제안이며 아직 구현/실측하지 않았다. 기존 성공 데이터 동결. 68f 공유 정합 미달 유지; T02 보류. 독립 검증 요청.
