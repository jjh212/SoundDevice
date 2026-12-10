# R003 — E02 64 frames 고도화 선행 연구 종료보고서

[English](R003_E02_64_CLOSURE.md) | 한국어

2026-12-10 KST. 설계자 종료 결정 반영. 인수 저장소 SHA `391fd8cccb6c7263b576422c11af4c737e5da9b7`. 연구 질문: 기존 72 frames 성공 구현을 보존하면서 64 frames에서 PCM 무결성 및 실시간성을 동시에 달성할 최소 변경의 근거가 있는가?

## 1. 확정 결정
- E02 72 frames R20 성공 구성을 동결하고 후속 개발의 취득 기반으로 채택한다. 최종 제품 승인 또는 전역 최소 주기 입증은 아니다.
- 64 frames 고도화 연구 종료. 신규 수정, 빌드, 설치, 실험 및 하한 추가 탐색 금지. R21 FAIL을 변경하지 않는다.
- E03~E07 연구 보류(HOLD). 성능 실패 판정이 아니며 자동 재개하지 않는다. E03의 기존 준비·설치·현장 진입 중단 기록을 보존한다. E01 기존 기록도 보존하고 재시험하지 않는다.
- 다음 목적함수: Windows Mixer 공유 PCM 직접 취득 및 소비 프로그램으로의 무손실 저지연 전달. [후속 개발 인수인계](../docs/E02_SHARED_PCM_HANDOVER_KO.md).

## 2. 선행 기술 조사 (2026-12-10 확인)
1. [Microsoft EVT_ACX_STREAM_SET_RENDER_PACKET](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet): 제출 패킷 ID, 현재 패킷과 버퍼 수용 범위에 따른 승인/late/overrun, preroll 및 EOS 계약. 제출 ID와 재생 진행 ID를 혼동하지 않는다.
2. [AcxRtStreamNotifyPacketComplete](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete), [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming): 실제 완료 패킷과 실제 완료 시점 QPC를 통지하고 클라이언트의 버퍼 재사용과 연결한다. PCM 취득·번호 진행·완료 통지·버퍼 수명의 일관성이 필요하다.
3. [AudioCodec StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp#L558-L868), SHA bc620750290b6bd463a8168ade5e54255ab9cac7: StreamPassCallback은 ProcessPacket → CurrentPacket 증가 → QPC → 완료 통지 → ScheduleNextPass 순서. 기한 초과 시 GlitchAdjust 증가 후 StreamPassCallback을 즉시 재호출한다(L619–630). ProcessPacket은 currentPacket % m_PacketsCount로 슬롯을 선택하며 제출 승인된 슬롯 세대를 별도 확인하지 않는다. 연속 처리 후 이전 세대 PCM 취득 가능성은 가설이지 R21 원인 입증이 아니다.
4. [Cableloom FrameClock](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/core.hpp#L48-L63), [Adapter::tick](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/adapter.cpp#L66-L105), [core_tests](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/tests/core_tests.cpp#L59-L67): QPC 경과량을 48000/frequency로 정수 환산하며 나머지를 이월한다. 2.6 μs의 새로운 경과량은 0.1248 frames이며 이월분을 포함해 최대 1 frame(기존 미처리 backlog 제외). PortCls/WaveRT의 처리량 선례이며 ACX 완료 계약과 동일하지 않다. 처리 한도 초과 시 불연속/큐 초기화/무음 처리 가능성이 있어 Bit-perfect 해결책으로 도입하지 않는다. 실제 라이브 성능 입증 없음.

## 3. 기존 실패 증거
| 실험 | 확인 결과 | 의미/한계 |
|---|---|---|
| [R07/A](../experiments/E01_E02/20261210/R07_A_STALE_OFFSET_KO.md) | 49 frames, 186/186 불일치가 -98 frames(2 packets) | 이전 슬롯 세대 해석과 일치; 실제 물리 경합 미확정 |
| [R08/A](../experiments/E01_E02/20261210/R08_A_TIMING_ANALYSIS_KO.md) | 30개 패킷 오류, GlitchAdjust 증가 29회 직후 29/29 오류; 간격 2.1–17.6 μs | 재생 중 +1 제출 ID 30개와 오류 ID 집합 일치; 증가 없는 오류 1건; 이전 상세 분석 기록 기반 |
| [R09](../experiments/E01_E02/20261210/R09_RESULT_KO.md) | 480000/480000 PCM, 43767 Hz, +967.064 ms | 최소 대기 방식 종합 FAIL |
| [R10](../experiments/E01_E02/20261210/R10_RESULT_KO.md) | 480000/480000 PCM, 43617.2 Hz, +1004.74 ms | 완료 기준 시계 변경 종합 FAIL |
| [R12](../experiments/E01_E02/20261210/R12_RESULT_KO.md) | 68 위치 오류, 최소 2.5 μs | 시간적 인과 미확정 |
| [R21](../experiments/E01_E02/20261210/R21_RESULT_KO.md) | 64 위치 오류, 최소 2.6 μs, 3차 10초 FAIL | 동일 회차 관측만 확인; 실제 오류 패킷과 단간격 관계 미확정 |

R08-A 최초 사례: timer 370 → timer 371(6.7 μs, GlitchAdjust 증가) → 사용자 372가 커널 ID373으로 승인 → 사용자 373도 ID373으로 승인 → timer372가 49/49 오류. 제출 거부 6건은 STATUS_DATA_LATE_ERROR였으며 해당 타이머 PCM은 일치했다. R09/R10의 타이머 최소 대기 및 완료 기준 시계 변경은 반복하지 않는다.

## 4. R21 원자료 한계
[해시 대장](../experiments/E01_E02/20261210/R21_file_hashes.csv) 20개 및 결과 전사만 Git에 등록되어 있다. 실제 E02_f64_r3.etl (34,603,008 bytes), E02_f64_r3_events.csv (403,368 bytes), E02_f64_r3_submissions.csv (328,316 bytes)는 로컬 보존 기록만 존재하며 이번 연구에서 원본 미확보/재해시 미수행. [시험기 소스](../experiments/E01_E02/20261210/scripts/Run_E02_R21_64.ps1)상 events CSV에 패킷별 일치 여부가 없고 submissions CSV는 ReleaseBuffer 직전 QPC만 제공한다. ETL PCM 재분석 없이 오류 패킷 위치·2.6 μs의 직접 관계·-128 frames 여부를 확정할 수 없으며, R08과 같은 커널 제출 승인/완료 이중 관측 부재로 ETL 확보 후에도 전체 수명주기 복원은 보장되지 않는다. 이 미확인 사항을 남긴 채 설계자 결정으로 연구를 종료한다. 추가 분석/시험을 종료의 전제조건으로 요구하지 않는다.

## 5. 비용 대비 효과 및 종료 근거
48 kHz PCM16 stereo exclusive event-driven, P0→P1; R20 60초 성공과 R21 10초 실패 회차 비교(동등 기간 아님).
| 항목 | 72 frames | 64 frames |
|---|---:|---:|
| 명목 주기 ms | 1.500000 | 1.333333 |
| T01 P50/P99 ms | 3.0421 / 3.4749 | 2.5839 / 3.2108 |
| 공급 지터 P99/max ms | 0.5522 / 0.9919 | 0.661667 / 1.330733 |
| PCM 및 임시 클럭 | 4/4 PASS | 2/3 PASS, 최종 FAIL |

명목 단축 0.166667 ms(11.11%), 관측 T01 P50 차이 0.4582 ms; P99 공급 지터 약 19.8% 증가. 실패 후보의 낮은 지연을 적격 성능으로 취급하지 않는다. 패킷 세대 일치 확인은 검토 가능한 방향이지만 신규 승인 데이터가 없을 때 대기하면 R09/R10과 같은 시계 지연이 재발할 수 있다. Bit-perfect와 실시간성을 동시에 달성할 최소 변경안의 근거 불충분. 설계자 승인으로 변경안 미제출, 연구 종료. 제품 소스 변경, 신규 실험, 빌드, 설치, 시스템 변경 0건. 실제 공유 PCM 및 P1→P2 미검증.

## 6. 보존
[기존 증거 보존대장](../experiments/E01_E02/20261210/EVIDENCE_INDEX_KO.md), [누적 비교](../experiments/E01_E02/20261210/E02_FRAME_COMPARISON.csv), [R20 해시](../experiments/E01_E02/20261210/R20_file_hashes.csv), [R21 해시](../experiments/E01_E02/20261210/R21_file_hashes.csv), [E03 증거](../experiments/E03/20261210/EVIDENCE_INDEX_KO.md), [E03 현장 중단](../experiments/E03/20261210/FIELD_ATTEMPT_151128_KO.md)을 원형 유지. 원자료·실행 기록·빌드 로그·패키지 및 해시를 삭제·덮어쓰기·재생성하지 않는다. 로컬 원본은 별도 보존 대상이며 현재 도구로 Windows 파일의 존재/백업을 검증하거나 바이너리를 Git에 복사하지 못했다. 기존 등록된 기록과 실제 등록 산출물은 그대로 유지한다. 미등록 원본은 원래 바이트와 SHA-256을 보존하고 공개 적합성 확인 전 업로드하지 않는다.
