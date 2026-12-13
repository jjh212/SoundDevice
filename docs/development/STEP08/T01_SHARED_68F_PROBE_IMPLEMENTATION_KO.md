# STEP08 — T01 공유 68f 읽기 전용 협상 계측 구현 및 실측 준비
[English](T01_SHARED_68F_PROBE_IMPLEMENTATION.md)

2026-12-13 KST. [독립 검증 및 승인](T01_SHARED_68F_SOURCE_AUDIT_APPROVAL_KO.md) 4c5727c395bf60208f3e2eb635fb961ea9785ba7. [정합화 지시서](T01_SHARED_68F_CONFORMANCE_DIRECTIVE_KO.md). 기존 68f FIX, T01 공유 규격 미달, T02 보류. 이번 구현은 원인 구분용 읽기 전용 계측이며 제품 성능 개선 완료가 아니다.

## 구현 신원 및 범위
- 제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0 및 서명 SYS 5E1EEF88CBF9CF3EFEB6C913E0CAC6CC96E4ED37701CE1F2B4EA3ADB3EDDF380, INF 0A358EEE6ADFFAFB3E4481C90B7BCA60A138C5C78357900D8CCB746C4976CA85, CAT 2FACF6D34A0C773A0E31A40561105174D98428DB5D279AEB1F82C6C9B218E206 그대로. 기존 SignedCandidate 재사용, 제품 빌드/재서명 없음.
- 신규 관측기 product/e02/tools/PcmAppObserveShared68fTest.cpp, commit 27443bb549d7d33fbbfafe1aec94fe20d9c33ff5, blob 8bed76b51ca5919a96c0eb0aed9b61b8d3602a13. Stable180 원본을 복제하여 상태 관측 스레드에 계측만 추가.
- [실행기](Run_STEP08_T01_Shared68f.ps1) commit 1f6904fad88c78823555e8f43c7285b4a0c6d9ce, blob 4bae94dee9da11d6e6d22e742d5f9d6ce1159009. 별도 루트 D:/SoundDeviceLab/STEP08_T01_Shared68f. 이전 결과, 제품 소스, ABI, 스케줄러, 기존 관측기 불변. 승인 HEAD 대비 변경 파일은 신규 관측기/실행기 두 개뿐(Git compare 확인).

## 실측 및 산출물
- epoch별 KS_PacketConstraints.txt: endpoint 연결 topology filter ID, CM_Get_Device_Interface_AliasW KSCATEGORY_AUDIO alias, 지정 adapter의 present audio interface 열거, 정확한 topology/alias 대응, CONFIGRET/Win32 status, 원본 property type/크기/hex bytes, 최소 HNS/alignment/max bytes/모드 수 및 RAW/DEFAULT GUID·samples·duration. 연결 또는 alias와 정확히 일치하는 목록 항목이 하나인 경우만 신원 특정. 실패/불명확은 미확인; 후보 목록을 실제 적용 증거로 오인 금지. 드라이버 최초 등록 시점·엔진 캐시 적용 여부는 이 조회만으로 입증하지 않는다.
- SharedEngine_N.txt: epoch별 기존 상태 스레드 약 1초 간격(조회 소요시간 포함), Chrome 세션 조회 시작/종료 QPC, IAudioClient3 activation/GetMixFormat 및 GetSharedModeEnginePeriod default/fundamental/min/max frames와 ms, target 68f 매핑 legality, GetCurrentSharedModeEnginePeriod 실제 format 및 frames/ms, current format에 대한 지원 범위 재조회, HRESULT, 전체 format 표현/원본 hex, 각 API QPC 및 P2 누적 frame·last QPC 전후 스냅샷. 활성 상태/포맷 전환과 epoch P1/P2 기록을 사후 대응한다. 관측 클라이언트 속성은 default unmodified, Chrome의 실제 초기화 인자/processing mode 및 engine lock을 직접 확인한 것은 아니다. 서로 다른 rate에서 frame 수를 직접 동일 비교 금지. 실제 장치 PCM은 기존 Context/P1/P2에서 확인. 샘플은 snapshot이며 복수 API 사이 변경 가능; 시간 대응 불명확은 미확인.
- 8개 target mapping 62/68/125/136/250/272/500/544f 및 min/max/fundamental legality 계산 자동 자체 시험 포함. 기존 mock/PCM audit/180초/ESC/실패 지속/전환/팝틱/P01~P06 유지. 새 조회 실패는 로그/미확인으로 남기며 자체로 PCM 실패 판정을 만들지 않는다. 신규 조회는 수신 callback에서 실행하지 않으나 기존 상태 스레드의 COM/CM 호출 소요와 종료 지연에 영향을 줄 수 있어 현장 확인 필요.
- 새 관측기 빌드만 수행. 기존 후보 설치/복구 계약, 7-Zip 원본 직접 400MiB 분할 및 Review 압축/무결성 검사 유지. 자유 조작 180초, 48kHz에서 실제 Chrome 재생 몇 초 확보 권장(고정 순서/추가 관문 아님); ESC 부분 보존. 동일 실행에서 증거 확보, 별도 저지연 요청 스트림 없음.
- [Microsoft IAudioClient3](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nn-audioclient-iaudioclient3), [CM interface alias](https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_aliasw), [CM property](https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_propertyw), [packet constraints](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2). Probe 경로에 Initialize/Start/SetClientProperties, property/registry write 없음. 기존 frozen synthetic harness의 identify-only 호출 및 별도 기존 recovery PCM 시험은 원래 승인 범위 유지.

## 상태와 한계
정적 diff, source pin, query-only 호출 경로와 7-Zip 실행기 확인. 실제 Windows 컴파일/모의시험/API 조회/180초 측정은 아직 수행하지 않았다. 장치 property identity, 실제 period 지원/현재값, 68f legality와 P1/P2 대응은 현장 증거로 판정. 측정기 표시 결함과 전환 오버헤드 개선은 별개이며 이번에 수정하지 않았다. 현재 시험 결과나 공유 68f PASS를 주장하지 않는다. target legal/current10ms 시 별도 합법적 요청 시험은 검증자에게 제안, target illegal/lock/불일치는 실제 증거 보고. 원 T01/규격 완화 금지.
