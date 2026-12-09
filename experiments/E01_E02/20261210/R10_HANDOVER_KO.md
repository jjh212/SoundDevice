# SoundDevice — R10 종료 및 후임 연구자 인수인계서

[English](R10_HANDOVER.md) | 한국어

- 종료 범위: R01~R10 연구 및 실험 기록. R11 이후는 후임자 담당. 본 문서 작성 시 신규 시험·드라이버 수정 없음.
- 기록일: 2026-12-10 KST.
- 저장소: `jjh212/SoundDevice`, 브랜치 `main`.
- 인수 기준 결과 커밋: [6e27847bf459f260f07d669a95d4b645c94ebf3e](https://github.com/jjh212/SoundDevice/commit/6e27847bf459f260f07d669a95d4b645c94ebf3e).
- R10 실행 스크립트 커밋: [d04d2b1614789b2d3eae5a94bd3f914e64b8458c](https://github.com/jjh212/SoundDevice/commit/d04d2b1614789b2d3eae5a94bd3f914e64b8458c).
- Microsoft 기반 소스 고정 SHA: [bc620750290b6bd463a8168ade5e54255ab9cac7](https://github.com/microsoft/Windows-driver-samples/tree/bc620750290b6bd463a8168ade5e54255ab9cac7).
- 최종 제품 선정·독립 승인·정식 배포: 미완료.

## 1. 목적함수와 절대 규범

Windows Mixer의 PCM을 독립 가상 렌더 엔드포인트에서 직접 취득하고 독립 소비 프로그램으로 무변형 전달한다. DAC·Realtek·물리 출력 장치 및 그 클럭에 종속되지 않는다. 기존 Windows Mixer 취득 방식은 지연시간 요구에 부적합하여 본 연구로 전환했으므로 회귀 금지. 기존 방식 전체가 보편적으로 불가능하다는 주장은 하지 않는다.

절대상수는 Bit-perfect 100% 및 순서·포맷·채널 보존, 누락·중복·변형 0. 정상 실시간 샘플률과 공급 안정성은 필수이며 팝노이즈 발생 원인 및 공급 지터를 최소화한다. 지연시간 최소화는 이 조건하의 최적화다. 1ms 전후가 연구 목표이며 48 frames/1ms, 32/0.667ms, 24/0.5ms는 도전값이지 보장 성능이 아니다. 물리 출력 팝 및 DAC 샘플 클럭 지터와 소프트웨어 공급 지터를 구별한다. 임의 보간·페이드·무음 삽입·패킷 삭제·오류 강제 승인·샘플률 저하로 PASS를 만들어서는 안 된다. 버퍼 확대/추가 프라이밍을 우회 해법으로 쓰지 않는다. 지터·드리프트 최종 수치 기준은 설계자와 합의 전 미확정이다.

반드시 [역할별 헌법](../../../AGENTS_KO.md), [E000 통합 계획](../../E000_EXPERIMENT_PLAN_KO.md), [B000 원본 빌드](../../B000_BASELINE_BUILD_KO.md)를 숙지한다. 최초 E000의 최종 재확인 30초×3 대신 설계자가 이번 취득 최적화에 적용한 실제 단순화 조건은 10초×3, 최종 60초이다. 이 변경을 전체 E000 제품 검증 완료로 해석하지 않는다. 역할별 승인 분리, 한·영 동시 기록, 기존 정상 구현 보존. 후임자는 목적·범위·실험 횟수·사용자 측 실행 비용과 중단 조건을 사전에 설명하고, 이미 입증한 내용을 무의미하게 반복하거나 범위를 확대하지 않는다. 사용자 요청 시 Astra에 전달할 구체적 검토 질문을 제시할 수 있으나 외부 검토를 실제 검증으로 대체하지 않는다.

## 2. 확정 후보 및 측정 경계

E01 Microsoft SimpleAudioSample (PortCls/WaveRT), E02 Microsoft AudioCodec (KMDF/ACX). E03~E07은 선별 제외이지 성능 FAIL이 아니다. 최종 기반 기술은 미선정. 현재 E02의 스케줄러 개선에 집중하되 E01 및 67-frame 기준을 보존한다.

P0=송신기 ReleaseBuffer 직전 QPC, P1=실제 드라이버 취득 관측, P2=독립 소비자 수신. T01=(P1-P0)/QPC frequency. 실제 취득/완료 QPC, 명목 버퍼 시간(N/Fs), 반복 공급 간격, 사용자 수신 시점을 구분한다. 현재 48kHz PCM16 stereo WASAPI 독점 event-driven 합성 신호 실험이므로 **공유 Mixer PCM 직접 취득 및 P1→P2 실측은 미완료**. 공유 믹서 전단 원본 동일성과 믹서 출력 동일성도 별개. ASIO 1.4ms와의 동등 경계 우위 미입증.

## 3. 연구 이력 및 재사용할 성과

| ID | 확인 결과 | 후임자 주의 |
|---|---|---|
| B000/준비 | 원본 빌드 7/7 기록; x86 MSBuild 검증 도구 실패 후 x64 성공 | 테스트 서명은 배포 승인 아님 |
| R01/R02 | E01 초기 계측 이벤트 0(HOLD), 저장 보호 설정 원인 확인 및 일시 복원 후 E01/E02 각각 3ms에서 180초 8,640,000/8,640,000 일치 | E01 일시적 48-frame 블록은 최소 안정 단위 아님 |
| R03/R04 | 기존 3ms 미만 협상 실패; 패킷 제약 변경 후 E01 48/E02 49 할당 가능 | E02 48 frames 독점 협상 실패, 보고 최소 1.0204ms. 프레임 숫자만 변경하지 말 것 |
| R05 | E01 48 FAIL; E02 49/58/62 FAIL, 63 1/3, 64 3/3이나 60초 FAIL, 67 3/3 및 60초 PASS | 65/66 미시험; 67은 시험한 최소 60초 PASS일 뿐 절대 최소 아님 |
| R06 | 49 frames에서 MMCSS Critical·사전 생성·복사 최적화 및 affinity 포함 6/6 FAIL | 동일 사용자 모드 튜닝 반복 금지; CPU19 고정은 격리 아님 |
| R07/R07-A | 기존 6 ETL 오프라인 분석: 186개 불일치 모두 -98 frames (두 패킷 전), 9,114 frames | 두 슬롯 이전 세대 재취득과 일치. 커널 내부 원인은 미완전 관측 |
| R08/R08-A | 제출 콜백과 타이머 이중 관측: 타이머 불일치 30, 29개 즉시 연속 처리와 대응, 1개 비재귀 단간격, 재생 중 +1 ID 30개가 불일치 ID와 정확히 일치 | 즉시 취득만으로 해결되지 않음. 6 late 거부의 타이머 PCM은 일치. 시작 ID 차이 별개 |
| R09 | 재귀 제거 및 예약 시점 기준 0.8T 대기 하한: 49-frame 타이머 무결성 100%, 실효 43767 Hz | 실시간 FAIL, 채택 금지 |
| R10 | 직전 실제 완료 QPC 기준 0.8T 간격, 추가 시간 분해: 49-frame 타이머 무결성 100%, 실효 43617.2 Hz | 실시간 FAIL, 채택 금지. 연구 종료 지점 |

근거: [R01~06 통합보고](REPORT_KO.md), [R07](R07_OFFLINE_DIAGNOSIS_KO.md), [R07-A](R07_A_STALE_OFFSET_KO.md), [R08](R08_RESULT_KO.md), [R08-A](R08_A_TIMING_ANALYSIS_KO.md), [R09](R09_RESULT_KO.md), [R10](R10_RESULT_KO.md). [원본 스크립트](scripts/)에는 기존 11개 및 R10 추가본이 있다.

## 4. 정량 인수 기준

67 frames / 48kHz = 명목 1.395833ms. R05 60초 2,880,000/2,880,000 일치; 실제 블록 min/P50/max=67/67/67. 최초 1.8935ms, T01 min/P50/P95/P99/max=1.4964/2.6910/3.1562/3.3211/3.6448ms. 공급 간격 mean/P50/P99/max=1.395835/1.5093/1.9697/2.4074ms, 명목 절대 편차 P99=0.613733ms. 공급 지터 최종 합격이나 무팝, 실사용 제품 성공까지 증명한 것은 아니다.

| 49-frame 지표 (10초 명목, 각 1회) | R08 | R09 | R10 |
|---|---:|---:|---:|
| 타이머 일치/480000 | 478530 | 480000 | 480000 |
| 재생 중 ID 불일치 | 30 | 0 | 0 |
| 제출 거부 | 6 | 0 | 0 |
| T01 min/P50/P99 (ms) | 0.8858/2.0228/2.6246 | 1.3168/2.1028/2.9713 | 1.2922/2.1099/2.9486 |
| 반복 mean (ms) | 1.021196 | 1.119576 | 1.123402 |
| 공급 지터 P99 (ms) | 0.644367 | 0.564267 | 0.562267 |
| 최대 공백 (ms) | 2.0149 | 1.9308 | 1.9775 |
| 누적 위상차 (ms) | +3.5628 | +967.064 | +1004.74 |
| 실효 rate (Hz, 약) | 47983 | 43767 | 43617.2 |
| 종합 | FAIL | FAIL | FAIL |

R10 완료 시간 분해: wake excess P50/P99/max=249.4/764.9/1159.8μs, entry→complete P50/P99=2.3/11.4μs, complete→rearm P50/P99=3.0/12.3μs. 0.8T=816.7μs, 남은 명목 여유 약 204.2μs. 기상 초과 지연 중앙값이 이를 초과한다. 이 값은 WDF 내부 기상만이 아니라 호출 오버헤드도 포함하며 중앙값 합은 평균 비용이 아니다. ETW 부하의 영향 미분리. R10 실제 완료 지터 P99=0.563067ms, 완료 기록 9796/9796, 최소 간격 0.8207ms. pre-roll ID 오프셋 1과 제출 경로 중복 1/관측 오류 49frames는 여전히 존재한다.

## 5. 기술적 인수 포인트와 R11 이후 연구 후보

원본 [StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp): CStreamEngine::ScheduleNextPass, StreamPassCallback, CRenderStreamEngine::SetRenderPacket, ProcessPacket. MAX_PACKET_COUNT=2는 [StreamEngine.h](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.h)에 정의; R08~10 실제 PacketCount=2 관측. WDF 고해상도 단발 타이머 이미 사용. 원본 지연 기한 추격이 재귀 완료를 발생시킴. R09/R10의 완충 정책은 무결성 회복과 연관되지만 속도 저하가 치명적. 0.8T는 임시 비교값이고 최종 규격 아님.

후임자의 우선 연구 질문: 물리 클럭 의존 없이 정확한 평균 48kHz와 PCM 무결성 및 낮은 공급 지터를 동시에 유지할 수 있는가? 기존 R10 completion_clock CSV, dual_packets, submissions, ETL에서 기한/예약/요청 대기/진입/완료 시간의 분포와 상관을 먼저 확인. 요청 대기별 wake excess, phase slope, 실제 유효 여유, 계측 부하를 분석한다. 다음 단일 변경은 이 근거를 바탕으로 설계자 승인 후 선택한다. 독립 고정밀 스케줄링, 기상 특성 보상, 타이머 대체는 미검증 연구 후보이며 결정된 구현안이 아니다. 단순 PLL/선행예약/API 교체만으로 개선을 보장하지 않는다. 바쁜 대기/DPC 장시간 점유·보안 설정 변경·물리 DAC 피드백은 임의 도입하지 않는다.

[SetRenderPacket 계약](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [NotifyPacketComplete 계약](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete), [ACX streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming), [WdfTimerStart](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/nf-wdftimer-wdftimerstart), [고해상도 타이머](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers). 제출 ID와 재생 ID 분리, 실제 완료 QPC 보고, 슬롯 수명 및 소유권, pre-roll/EOS/Pause/Resume/Stop/DRM 보존. 제출 즉시 취득은 조건부 후보이며 R08 결과만으로 제품 경로 채택 금지. QPC 시간창 매칭 사용; 패킷 번호 조인만으로 음수 지연을 해석하지 않는다. 제출 matched_frames는 중복 합산 가능하므로 고유 시퀀스 정확도가 아니다.

## 6. 실험 순서 및 종료 기준 (후임자)

- 기존 49-frame 조건에서 단일 변경, 10초 1회 원인/가능성 시험. 실패 시 기록하고 다음 설계 판단. 전면 재개발·무제한 파라미터 탐색 금지.
- 비교 순서: 0 Bit-perfect 100%, 1 최소 안정 취득 프레임, 2 최소 실제 T01, 3 지속 취득 프레임, 4 지속 취득 시간 및 실효 rate/phase/jitter, 5 최종 60초 연속성. 10초×3과 60초는 적격 후보만 확장. 평균 정상 rate, 위상 비발산, 공급 간격 분포 및 최대 공백, 불연속 0을 함께 확인. 지터/드리프트 허용 수치는 설계자 합의 필요.
- 49에서 무결성과 실시간 시계 동시 달성 후에만 48 이하 협상 및 실제 할당/계측 가드 수정 검토. 48/32/24는 아직 적격 아님.
- 이후 공유 믹서 PCM 직접 취득, P1→P2 독립 전달 및 호환성은 별도 승인 단계. R10 종료 시 아무 단계도 선행 수행하지 않는다.

## 7. 로컬 환경·복구·증거 인수

로컬 Windows 시험 환경은 설계자 선택이며 격리 VM이 아니었다. VS2026 Community x64 MSBuild 18.10.1, WDK/SDK 10.0.28000.0. 초기 x86 도구 실패 재현 불필요. 기본 물리 출력 장치는 변경하지 않았다. 로컬 루트 `%USERPROFILE%\Downloads\SoundDeviceLab`, 고정 원본 `Microsoft`. E01 ROOT MEDIA 0001, E02 ROOT MEDIA 0002로 설치 보고. 인증 비밀·개인 절대 경로는 공개 금지.

보존 폴더: `TestPackages_20261210-032006` (원본 시험 패키지), `E01_E02_Acquisition_20261210-032631` (3ms), `E01_E02_1ms_20261210-035959` (67-frame 기준; E02 하위 INF/SYS/CAT), `E02_DualObservation_20261210-044758`, `E02_R09_BoundedClock_20261210-050252`, `E02_R10_CompletionClock_20261210-051643`. 마지막 R10 콘솔에서 원본 소스 복원 및 이전 E02 1ms 패키지 재설치·running 확인, 67-frame 재실측 없음. baseline pointer `E01_E02_Latest.txt` 변경 없음 보고. 재현 전 현재 장치/원본 SHA/패키지 해시/환경 상태 확인. 시험 인증서 및 testsigning은 당시 활성 상태; 시험 종료 전체 정리·보안 복구는 미확인. 설계자 승인 없이 추가 보안 변경 금지. 시험 장치·인증서 제거 및 testsigning 복구는 승인된 정리 절차에 따라 처리. 실패 후 자동 복구는 시스템 장애 시 보장되지 않는다.

[증거 보존대장](EVIDENCE_INDEX_KO.md), [해시 대장](EVIDENCE_HASHES.csv). 성공·실패 모두 등록. 미등록: R08_Detail.zip 원본, 각 run 실제 ETL, 상세 event/submission/dual/clock/completion CSV, R07 per-packet diagnosis, 패치·빌드 전문·패키지 해시. R10의 원자료 폴더는 `E02_R10_CompletionClock_20261210-051643\PCM_R10_CompletionClock`이며 패치/빌드 로그/PackageHashes.csv는 상위 폴더. 원본은 삭제 금지. 공개 적합성을 확인한 후 보존; 큰 파일은 안정적 버전 관리 산출물과 해시로 연결. 공개 저장소에 개인정보, 서명 비밀, 보호 미디어를 올리지 않는다.

**전임 기록 자체의 검증 한계:** 초기 [3ms_results.csv](3ms_results.csv)의 R01 240/480/960-frame 행 및 3초 probe 세부 타이밍 값은 현재 원 콘솔/CSV와 전수 재대조되지 않았다. 기존 숫자를 독립 확정값으로 승격하지 말고 원자료를 확보하여 정정이 필요하면 별도 정정 기록을 남긴다. 기존 파일 및 커밋 보존. 실제 ETL 등 원자료 전량 등록 완료 주장 금지. 이번 인수인계도 독립 승인 아님.

## 8. 종료 선언

전임자의 작업은 R10 실험 및 본 인수인계 기록으로 종료한다. R11 코드·빌드·시험·설계 확정은 수행하지 않았다. 후임자는 기존 정상 패키지, 전체 연구 기록, 미해결 결함과 범위 제한을 인수한 뒤 설계자와 다음 단일 실험을 결정한다.
