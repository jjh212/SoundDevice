# DSDPCM Sound Device — STEP04 PCM 공급 실패 원인 분석 및 최소 진단안
[English](PCM_FAILURE_CAUSE_ANALYSIS.md) | 한국어

2026-12-10 KST. 저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development. 인수 HEAD 313af1ab343ee0850b08b741fcc078c5a3a7427f, 실패 제품 ec2de8585764fe0dda6428db65776081ca561548, 기존 정상 제품 5cc243f9772d5d39210c4c414c0f359550d76cf8. [현장 06 독립 실패 및 중단](FIELD_ATTEMPT06_REVIEW_KO.md) · [현장 05](HANDOVER_KO.md) · [STEP03 계약 §4](../STEP03/CONTRACT_KO.md).

목적함수: 기존 정상 E02 PCM 직접 취득부 보존 및 P1→P2 무손실·최저지연 공급. **정확한 최초 실패 predicate 미확정. 추가 추정 제품 수정 및 빌드/현장 실행 중단.**

## 1. 기존 증거 재분석
독립 검증자가 실제 ZIP에서 확인한 기록을 사용했다. 이번 구현자 분석에서는 ZIP 원본을 직접 재해시하거나 ETL을 재해석하지 않았다. 두 실행의 주파수는 10 MHz.
| 관측 | 05 | 06 |
|---|---:|---:|
| 사용자 제출 frames | 144 | 144 |
| 첫 제출 QPC | 88054573168 | 107392067756 |
| 두 번째 제출 QPC | 88054575910 | 107392071100 |
| terminal QPC | 88054575960 | 107392071149 |
| 첫→두 번째 제출 | 274.2 us | 334.4 us |
| 두 번째 제출→terminal | 5.0 us | 4.9 us |
| accepted/published frames | 0/0 | 0/0 |
| state/reason/fault packet | 6/6/1 | 6/6/1 |

두 제출의 간격은 명목 72/48000=1.5 ms보다 짧다. 첫 QPC는 ReleaseBuffer 호출 직전이고 callback timestamp가 아니다. 따라서 실제 최초 timer/ACX callback 순서를 확정할 수 없다. 두 번째 호출 직후 오류라는 시간 근접성은 제출 분기를 우선 조사할 근거이지 확정 원인이 아니다. 정상 E02 R20 원본 SdLabTest.cpp는 pre-roll ReleaseBuffer→Start→event→ReleaseBuffer 흐름을 사용했다. 4회 4,320,000/4,320,000 frames 일치 기록은 정상 PCM 취득을 증명하는 기존 증거이며 ACX callback 인자·순서 자체를 증명하지 않는다.

## 2. 실제 코드 분기 대조
- 기존 정상 StreamEngine.cpp SetRenderPacket(819–846)에서 raw current 기준 late/overrun만 반환; ProcessPacket(851–869)은 ring index/offset으로 실제 payload를 취득한다. 현재 RenderCircuit.cpp 799–815의 wrapper는 Packet/Flags/EosPacketLength를 그대로 전달한다.
- 현재 StreamEngine.cpp 802–812는 base Run 전에 PcmStartSource, 851–872는 실제 current snapshot을 PcmSubmit에 전달하고 ProcessPacket에서 원래 ring/offset으로 payload 취득. timer completion은 ProcessPacket 뒤 current 증가 및 AcxRtStreamNotifyPacketComplete 순서.
- 현재 PcmDelivery.cpp 422–426, 571–612, 614–641: ReasonSubmissionInvalid와 알려진 fault packet 1을 만드는 후보는 PcmSubmit의 invalid state/EOS already, late(ahead/delta 및 running current), overrun, duplicate slot, flags, non-EOS length와 PcmPublish의 invalid generation/slot 또는 latched submissionFault이다. 각각 정확한 분기를 status에 구분 기록하지 않는다. PcmStartSource의 이전 submissionFault는 packet=Unknown을 기록하므로 이번 terminal의 직접 최초 종료 지점과 일치하지 않는다.
- 정상 단일 source가 ARMED에서 RUN으로 등록된 뒤 ProcessPacket(0)부터 연속 진행한다는 전제하에서, 최초 PcmPublish(1) 오류만으로 accepted=0은 설명되지 않는다. ProcessPacket(0)이 정상 수락되면 accepted가 증가하고, 유효성 실패면 먼저 packet 0 terminal이 latch된다. 단, 실제 source/epoch와 callback 순서는 미관측이라 PcmPublish(1)를 절대 배제하지 않는다.
- P1 accepted counter는 P2 credit dequeue/copy/complete 이전에 증가한다. 0 accepted 및 reason=6은 no-credit, 소비자 지연, P2 데이터 복사, protection, mapping/format fault가 직접 최초 종료 원인이라는 가설과 불일치한다. 기존 명칭/빌드/설치 성공 역시 PCM 공급의 증거가 아니다.
- 현재 소스의 정적 정상 경로(pre-roll 0→RUN→submit 1→publish 0)는 존재하지만 실제 callback이 그 순서를 따른다는 입증이 없다. 특히 두 사용자 제출과 raw ACX 번호를 1:1로 가정할 수 없다. 중복 raw packet 1/slot, 예상과 다른 current/next/running, flags가 포함된 실제 조건이 우선 후보이며 현재 증거로 순위를 확정하거나 gate를 삭제하지 않는다.

공식 근거(2026-12-10 확인): [EVT_ACX_STREAM_SET_RENDER_PACKET](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming). zero-based packet, pre-roll, 정상 current+1, 완료 통지에 따른 번호 변화, 허용 flags=0/0x200 및 EOS 길이 정의. 문서가 해당 현장의 실제 인자를 제공하는 것은 아니다.

## 3. 최소 진단안 (미구현/미실행)
기존 SDPCM_SYNTHETIC_TRACE 빌드와 기존 P1 ETL provider/세션을 그대로 사용. P1 event ID 2/PCM 비교/검증 gate는 불변. 같은 provider의 별도 metadata-only 이벤트(예: ID 3)로 다음을 기록한다. 일반 제품에는 컴파일되지 않도록 기존 매크로로 격리. PCM 내용, 주소, 사용자 정보는 기록하지 않는다.
- PcmSubmit 진입·승인/거부, PcmStartSource 등록 결과, PcmPublish 최초 검사와 실패, 필요 시 PcmStopSource 초기화 경계. 첫 8개 정도의 초기 전이 및 최초 오류 이벤트만 기록하며 첫 오류는 제한에 관계없이 보존한다.
- 동일 gLock 아래 sequence/QPC, phase/branch ID(각 실패 조건을 구분), raw packet, current snapshot, nextPacket, running, packetCount, slot index/valid/raw generation, flags, eosBytes, packetBytes, blockAlign, eosSubmitted/submissionFault, session ID, accepted count, reason 및 반환 NTSTATUS. slot 미할당은 명시 sentinel 사용, 무효 index 접근 금지. PcmPublish의 검사 전 값을 보존하여 nextPacket 갱신에 의해 원인이 사라지지 않도록 한다.
- 원자료는 기존 P1.etl에 보존. 우선 기존 ETL 도구로 raw metadata 확인; 해석 불가 시 기존 PcmStep04Test의 기존 ETL callback에 별도 ID3 출력만 최소 확장하는 안을 별도로 승인받는다. 신규 시험기나 비교 gate 변경 금지. 정상 제품·공개 ABI·데이터 공급 처리 불변.
- 한 번의 동일 48k PCM16 stereo 72 frames 시험에서 최초 실패 분기와 초기 callback 전이를 확정하는 것이 목적. 진단 실패나 ETW 손실 시 원인 확정 금지. 진단 빌드는 최종 지연 검증용이 아니다. 이후 원인에 해당하는 최소 수정만 별도로 결정.

## 4. 구현자 자체검수 및 진행
제품 소스/스크립트 변경 0, 신규 계측기/시험기 0, 추가 빌드/설치/실행 0. 현재 제품·스크립트 SHA 유지. FIXED DSDPCM Sound Device / DSDPCM (Sound-Device) / Sound-Device / DSDPCM 및 내부 식별자, 기존 ABI, 명칭/리소스, 성공 EXE/캐시/복구 보존. 설계자의 최신 역할 지시: 빌드·빌드 수정은 구현자와 설계자가 직접 담당, 검증자는 검증만 담당한다. 본 진단안은 기존 중단 지시를 해제하거나 현장 실행을 승인하는 문서가 아니다. D-STEP04-09 FAIL/OPEN, D-STEP04-01 HOLD, STEP04 HOLD, STEP05 미승인. 독립 검증자에게 원인 좁힘 및 최소 진단 범위 검토를 요청한다.
