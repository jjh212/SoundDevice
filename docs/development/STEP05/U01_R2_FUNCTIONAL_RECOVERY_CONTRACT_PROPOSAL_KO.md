# STEP05·06·07 — 기능 복구 계약 구체화 및 공급 경로 소스 대조
[English](U01_R2_FUNCTIONAL_RECOVERY_CONTRACT_PROPOSAL.md)

2026-12-12 KST. [독립 검증 지시](U01_R2_ENDPOINT_BOUNDARY_INDEPENDENT_REVIEW_KO.md) @ 028dbd1a04adfb941ffe692e9ad541815aca6fc5. 기존 일괄 권한 유지. 기준 1cc792f2, 빌드·실험실 서명 확인 후보 e2a0cb67. **제안이며 설계자 승인 전 실행/gate 변경 없음.**

## 복구 계약 대안의 실현 가능성
기존 tester 소스 [PcmStep04Test.cpp L255–333](https://github.com/jjh212/SoundDevice/blob/028dbd1a04adfb941ffe692e9ad541815aca6fc5/product/e02/tools/PcmStep04Test.cpp#L255-L333)는 active render endpoint를 열거하고 IDeviceTopology의 단일 연결을 따라 PKEY_Device_InstanceId로 어댑터를 대조한다. 정확한 장치 표시명과 유일성을 검사한다. GUID는 기록값이며 선택 기준이 아니다. 기존 EXE와 --identify-only 재사용 가능. 이 기능만으로 기본 출력이나 앱별 라우팅을 입증하지 못한다.

Microsoft [Default Audio Endpoint Selection](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/default-audio-endpoint-selection), [Endpoint ID Strings](https://learn.microsoft.com/en-us/windows/win32/coreaudio/endpoint-id-strings), [GetDefaultAudioEndpoint](https://learn.microsoft.com/en-us/windows/win32/api/mmdeviceapi/nf-mmdeviceapi-immdeviceenumerator-getdefaultaudioendpoint), [PKEY_AudioEndpoint_StableId](https://learn.microsoft.com/en-us/windows/win32/coreaudio/pkey-audioendpoint-stableid) (확인일 2026-12-12): ID는 업데이트에 따라 달라질 수 있다. StableId는 보존 시도이며 이 가상 장치에서의 지원/일치 미확인. 기본 출력 세 역할은 공개 조회 API로 확인 가능. 비공개 PolicyConfig/registry write를 사용하지 않는다.

| 관문 | 기존 도구/정상 설정으로 확인할 증거 |
|---|---|
| 시험 전 | 기존 승인 rollback SYS/INF/CAT hash, 서명/60분 여유, 정확 published INF, adapter/service 및 기존 tester topology. 원래 역사 GUID와 현재 GUID를 구분 기록. 현재 기본 출력 세 역할, 외부 부하용 실제 물리 DAC 및 사용 앱별 설정/실제 라우팅, Sound Device 기본 PCM 포맷/독점 허용 상태 기록. 이미 사라진 역사적 설정은 미확인으로 남기고 설계자가 의도한 복원 대상을 명시해야 함. |
| 후보 설치 후 | 기존 정확 후보 hash/바인딩, 유일한 topology 일치 endpoint 및 실제 PCM 취득 확인. 후보 GUID 별도 기록. 외부 부하가 동일 물리 DAC인지 확인. |
| 복구 | 동일 승인 rollback hash와 DriverStore/서비스/토폴로지, 활성 유일 endpoint. Windows 정상 사운드 설정 및 앱의 자체 장치 선택으로 기록된 상태를 복원. 기본 출력 역할 및 실제 재생 앱 라우팅을 다시 대조; 설정 표시만으로 실제 공급 주장 금지. 기존 tester 합성 PCM 정확성/정상 종료 확인을 동일 실행 복구 단계에 결합하는 방안(기존 짧은 시험 재사용, 별도 반복 설치 없음). |
| 판정 | 원래/설치 후/복구 후 GUID 전부 기록. 불일치 자체를 숨기지 않고 대안이 명시 승인되었을 경우에만 기능 복구로 별도 판정. hash/토폴로지/라우팅/PCM/종료 또는 필수 근거 부족 시 HOLD. 서명·격리·권한·공간·일회용 marker 및 안전중단 불변. |

기존 tester에는 기본 출력 역할/앱별 라우팅 전수 조회 기능이 없다. 기본 출력은 지원 공개 API 또는 Windows 정상 UI, 앱별 출력은 해당 앱 및 Windows 볼륨 믹서에서 확인; 실행 중 세션/실제 재생과 대조한다. 확인 불가 항목은 HOLD이며 모든 앱의 저장된 설정을 자동으로 읽거나 복원할 수 있다고 주장하지 않는다. 현재 시스템을 재검사하거나 설정 변경하지 않았다. 최초 시험 전 라우팅 원본이 없으므로 과거 상태의 정확 복원 입증은 별개다. 정확 GUID gate 대체 및 의도한 복원 대상 확정은 설계자 결정이다.

## 공급 경로 대조 — 변경 필요성 판단
- [R6.4 전수](U01_R2_R64_TIMER_CENSUS_RESULT_KO.md): 긴 간격 105건 중 100건은 B58 없음, 기한→만료 중앙 1092.3us, 만료→P1 0.8us. [StreamEngine.cpp L549–815](https://github.com/jjh212/SoundDevice/blob/028dbd1a04adfb941ffe692e9ad541815aca6fc5/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L549-L815)의 R5.2 조기 예약과 실제 callback 750us floor는 분리되어 있다. 현재 후보는 울트라를 보존한다. callback 연산 감소만으로 만료 이전 지연의 해결을 주장할 근거 없음. 전역 해상도/guard/lead/timeout 변경 및 실패 clamp 반복 금지.
- 비울트라는 기존 후보의 120조합 상대 예약 보정이 유효한 개선 가설이다. 실제 공급 지터와 clock/phase 개선은 미측정. 기존 서명 바이너리를 보존하며 새 후보를 중복 제작하지 않는다.
- [PcmDelivery.cpp L674–775](https://github.com/jjh212/SoundDevice/blob/028dbd1a04adfb941ffe692e9ad541815aca6fc5/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L674-L775): PcmSubmit B01은 Lock 이후, slot.valid는 등록 마지막에 설정, PcmPublish B31은 동일 Lock 안에서 nextPacket/slot generation/submissionFault 검증 실패. [StreamEngine.cpp L1077–1118](https://github.com/jjh212/SoundDevice/blob/028dbd1a04adfb941ffe692e9ad541815aca6fc5/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L1077-L1118)에서 SetRenderPacket은 currentPacket을 읽은 뒤 PcmSubmit에 들어간다. 기존 B31 사례에서 callback 미진입과 lock 대기/등록 진행을 구별할 수 없다. 무조건 대기, 미등록 slot 수용, stale payload 허용은 부적합. 현재 증거만으로 추가 제품 수정 정당화 불가. 기존 고부하 증거의 관련 관측이 없는 상태에서 신규 3차 금지.
- 기존 성공 R5.2, 1ms, 40 표현/32 매핑, ABI, 보호, 성능 기준 유지. 제품/runner/시험기/패키지 변경 0, 신규 빌드·서명·실측 0. 기술적 근거 확보 전 추정 수정하지 않는다. 공급 고도화 완료로 보고하지 않는다.

**현장 실행 차단:** 원래 GUID의 안전한 정확 복원 미입증. 설계자에게 요청하는 유일한 결정은 기존 엄격 GUID gate 대신 위 제한된 기능 복구 계약을 허용할지 여부 및 과거 미확인 라우팅의 의도된 복원 대상 확정이다. 승인 전 기존 gate 유지. 시험 2 FAIL, 복구/설치 HOLD, 시험 3 및 STEP08 금지.
