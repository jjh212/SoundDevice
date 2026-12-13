# STEP08 — T01 주파수 자유 선택형 선행 준비 후보 구현 및 실측 준비
[English](T01_ADAPTIVE_68F_IMPLEMENTATION.md)

2026-12-13 KST. [신규 구현자 인수 지시](T01_NEW_IMPLEMENTER_HANDOVER_DIRECTIVE_KO.md). 설계자 추가 확정: 단계5에서 선택하는 모든 지원 샘플링 주파수에 대응하는 공급 프레임으로 자동 선행 준비한다. 기존 6단계와 Enter 이후 독립 180초 유지. T01 미완결, T02 보류.

## 1. 목적 및 신원
Windows 최종 혼합 PCM을 실제 협상 주파수별 68f 시간 매핑으로 무손실·정상 연속 공급한다. 1ms 선언, P01 원본, 독점/보호/단일 소비자 규범 유지. 이번 변경은 **시험기/실행기 후보**에 한정된다.
- 기반 지시 HEAD 335d4e0700b1beed1dfaa9de6ceb218c6697b29f; 제품 후보 기존 `1c67ceeccedd682ed1d14b8c45a3d1c412b09c8d`, 서명 SYS F03FEC08AF3D1FEA60CE9726D6119AFDBDC7FBF6F8095EAA8B665792A039B7B9 재사용. 제품 소스 수정/빌드/서명 없음.
- 관측기 [PcmAppObserveAdaptive68fTest.cpp](https://github.com/jjh212/SoundDevice/blob/c4b32191a896ccd983fa68a1dd6f2a3d6dd973ad/product/e02/tools/PcmAppObserveAdaptive68fTest.cpp), SHA c4b32191a896ccd983fa68a1dd6f2a3d6dd973ad, blob d2df462ad53d4bae59793a3f27d05d802736e462.
- [단일 실행기](https://github.com/jjh212/SoundDevice/blob/e8e9852fe6d36106ad9c3b27c87b031ebfb273b5/docs/development/STEP08/Run_STEP08_T01_Adaptive68f.ps1), SHA e8e9852fe6d36106ad9c3b27c87b031ebfb273b5, blob 9944724f4c9623fb762dfe038be5c587268e3703.

## 2. 직접 변경 및 근거
기존 최신 관측기는 48kHz float32 stereo로 고정하고 InitializeSharedAudioStream에 68을 고정 전달하며, 단발 요청과 관측 150초 시 요청 해제를 사용했다. 최초 44.1kHz에서 API 미호출된 기존 결과를 재현할 이유가 없다. 실제 GetMixFormat rate로 62/68/125/136/250/272/500/544f를 계산하고 실제 capability legality를 검증한다. 시험용 stereo float32 mix signal만 지원하며 이전 8rate 실측 mix는 해당 형식이었다. 다른 mix 표현은 명시적 미지원으로 보존한다. 기존 통제 신호는 실제 rate에 맞춰 생성하며 사용자 PCM 처리나 상시 제품 기능으로 편입하지 않는다.
- 실제 format notification 및 별도 읽기 전용 mix descriptor polling으로 재협상 세대를 갱신한다. 초기 0-RUN 증거를 우선 활용하고, 변경 시 이전 requester를 정리한 뒤 새로운 실제 포맷으로 재요청한다. 기존 앱은 중단/재시작하지 않으며 장치/포맷을 몰래 바꾸지 않는다. 명시적 invalidation에 한 번의 동일 세대 복구 시도 허용, 추가 실제 변경 시 재요청. 동일 미변경 실패의 반복 요청 금지. 150초 강제 해제 삭제; cutoff/ESC까지 유지.
- 초기 상태 안내 8초는 기존 절차 안내의 지연 방지용 상태 표시일 뿐 요청을 취소하거나 준비시간을 제한하지 않는다. 처음 또는 후속 실제 준비가 입증되지 않더라도 Enter 이후 독립 180초 관측과 실패 기록 지속. Enter 전후 동일 generation/current rate/target P1/P2/source evidence를 대조하고 stale readiness 무효화. Enter 직후 새 통지가 들어올 수 있는 경합은 준비 미입증 또는 후속 재협상으로 기록; 즉시 Enter 시점의 성공을 보장하지 않는다.
- PacketMapping.csv에 준비/관측/drain, P1/P2 rate, frame_count, flags, count, target 기록. 관측 구간 전체 실제 헤더 매핑 검사, 합법적 EOS 부분 패킷 별도. PCM 정확성 P01과 규격 및 최종 믹서 신원 판정 분리. 기존 P02~P06, 자유 포맷 전환, 팝/틱, ESC, native 7z, 동일 서명 및 복구 경로 재사용. 완료된 압축/복구 결과는 새 실험을 차단하지 않고, 미완료 압축은 기존 측정 재사용.
- Microsoft [InitializeSharedAudioStream](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-initializesharedaudiostream), [GetCurrentSharedModeEnginePeriod](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-getcurrentsharedmodeengineperiod), [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming) 확인 2026-12-13. 요청 성공/현재 period 조회는 최종 render 소유권 또는 P1/P2 정합을 보장하지 않는다.

## 3. 자체검수와 남은 결함
이식 가능한 실제 helper 함수 3개를 추출한 Linux C++17 harness에서 8rate 매핑, 정상/잘못된 크기, EOS, flags, capability 68 assertions PASS. 이는 Windows 전체 소스 컴파일, COM 호출, 스케줄링, PowerShell 실행, 드라이버 또는 현장 성공이 아니다. Windows 실행기는 기존 빌드 및 mock 자체검수를 드라이버 교체 전에 수행하도록 구성. 새 실행기 PowerShell parser 및 Windows compile 미수행.
- 최종 믹서 단일 경계 미입증. 기존 480f/68f 이중 RUN 충돌은 보호 조건 제거로 해결하지 않는다. 포맷 재구성 시 requester/Chrome 순서 경쟁은 여전히 실제 실험 필요. 초기 zero-RUN 미입증 및 동일 포맷 preexisting Chrome에서 requester 진입이 불가능할 수 있다; 이를 사용자 문제로 분류하지 않는다. 테스트 tone 포함 경로는 YouTube-only 최종 믹서와 동일하다고 주장하지 않는다. 상시 requester 채택 미승인.
- B31: 현재 제품 PcmDelivery::PcmSubmit의 pre-RUN initialPrime는 !running/current0/next0/packet1/two-empty-slots 등 제한된 기존 성공 조건에만 적용한다. RUN 중 packet1이 접수된 후 PcmPublish packet0 slot invalid가 발생하면 ReasonSubmissionInvalid로 종료한다. 이 상태와 반복 fault 유지 기전은 소스/기존 보고서로 확인. 최초 packet0 미제출 또는 callback 순서의 원인, payload validity는 미확정. 원시 Boundary.csv/ETL은 최신 공개 기록에 없어 이 단계에서 임의 재매핑·리셋·validity 제거하지 않는다. 이번 새로운 adaptive 준비 경로에서 기존 진단을 사용해 최초 실패 사건을 분리한다. B31 수정 및 독점 회귀 미수행. T01은 항상 FAIL_OR_UNPROVEN으로 명시한다.

## 4. 통합 현장 실험 (새 가설)
기존 승인 범위의 동일 6단계 1회: YouTube 선행 재생, 단일 명령, 드라이버 로딩, 안내 후 Sound Device 기본 출력과 자유 선택 주파수 변경, Enter, 180초. 추가 재생기 조작·재시작·Enter 없음. 기존 시험은 실제 요청 API 미호출이었으므로 새 자동 rate 준비/재협상 검증은 기존 실패 반복 확인이 아니다. 목표 actual mapping/P01 정상 연속성, 포맷 통지 전후 source/packet evidence, B31 최초 사건, 기존 final mixer identity 제한 분리. 최종 PASS는 실제 PCM100%, 정상 연속성, 실제 목표 주기 및 최종 믹스 증거, 필수 전환 및 회귀 검증 후에만 가능하다.
관리자 기존 격리 Windows 시험환경에서 실행기 SHA 고정 및 기존 확인 플래그를 재사용. 다운로드 후 Git blob 확인; SHA256을 로컬에서 계산하여 실행기 self-check에 전달한다. 완료 시 SEND_REVIEW_ONLY로 표시된 비음원 Review.7z 제출; 원음/원본은 로컬 보존. 압축 실패 시 같은 명령으로 기존 원자료 압축 재시도.
