# STEP07 안정성 조사 — 연속 완료 통지와 Branch 13 충돌
[English](BURST_COMPLETION_ANALYSIS.md) | 한국어

2026-12-10. STEP05·06·07 통합 지시 caf149dd9d8532a6314ad1876156ce896df7f38c, 실패 A 보고 f5e91a410db86c46895e4154e01240aa2faf61bc. 성공 설치 제품 f766e19df9a11219de8543c4594bd9d0513e76e5. 연구 질문: 최초 성공 3초 경로가 60초에서 중단되는 공통 최초 조건은 무엇인가? 제품 소스 변경 및 현장 실행 없음.

## 원자료 전수 비교
원본 ZIP 213827, 221703 정상 2건 및 221159, 225739 실패 2건의 P2_observations.csv, Submissions.csv, Boundary.csv를 직접 읽어 동일 QPC 10MHz에서 분석. [간격 통계](evidence/STEP04_A_burst_intervals.csv), [실패 시각 전사](evidence/STEP04_A_burst_events.csv) (실패 직전 첫 P1 기준 상대 ms). P0는 ReleaseBuffer 직전, P1/P2는 각 계약 경계. P0 시각이 곧 콜백 진입 시각은 아니다. 두 성공에서는 0.1ms 미만 P1/P0 간격 0회, 두 실패에서는 각각 1회로 최초 중단 직전. 221159 P1 지연 2.4709ms 후 0.0266ms, P0 두 제출 0.0648ms, raw1847/current=next1846/slot1847. 225739 P1 지연 2.8004ms 후 0.0318ms, P0 두 제출 0.0572ms, raw7967/current=next7966/slot7967. 정상 취득 prefix는 정확. 이 자료의 상관은 강하나 인과의 최종 증명은 아니다.

## 소스 및 DDI 대조
- E02 e9f17440b470903353c3358d7d1b35f9d2e2d28f StreamEngine.cpp:819–870. 원래 SetRenderPacket은 current/next 범위에 따라 상태 반환, 정상 패킷 제출 세대의 별도 슬롯 유효성/중복 상태 없음. ProcessPacket은 실제 current ring index 및 first offset의 PCM 취득. StreamPassCallback 567–578, ScheduleNextPass 602 이하: 기한 경과시 glitch adjust 증가 후 StreamPassCallback 즉시 호출. 정상 72 frames R20 60초 실측 최소 간격 0.5081ms: 이번 극단 간격 미관측. 원본 60초 ETL 미확보.
- 현재 StreamEngine.cpp:569–631 및 851–881: 동일 ring 및 보정 경로, 완료 패킷 카운터 64비트 별도 m_CompletedPackets 사용(현재 낮은 패킷 번호에서는 동일 수치), SetRenderPacket이 PcmSubmit을 호출하되 ACX 반환은 독립. PcmDelivery.cpp:605–670은 초기 pre-RUN 예외를 제외하고 원시 번호를 세대에 직접 귀속, slot.valid에서 branch13 fault; :673–704 PcmPublish는 현재 세대의 유효 slot/순서를 요구한다. 최초 성공 STEP04와 취득/전달 코드는 동일.
- Microsoft Learn 2026-12-10 확인: https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet — OS가 방금 쓴 패킷 번호이며 완료 통지에 따라 번호를 건너뛸 수 있고 정상 무결함 조건의 current+1 규칙을 설명. https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming — 완료 통지가 공유 packet count/QPC 및 이벤트를 갱신하고 ReleaseBuffer가 SetRenderPacket으로 전달. https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete — 완료 번호 zero-based. 동일 번호의 두 독립 제출을 무조건 허용한다는 근거는 아님.

## 판정과 다음 조사
직접 확인된 중단 조건은 다음과 같다: P1 두 패킷이 밀착 완료 → 실제 두 P0 신호 패킷 제출 → 두 번째 콜백의 raw 번호가 이미 등록된 미래 슬롯 번호와 동일 → slot.valid branch13 → 공급 FAULT. 타이머 보정 분기 진입 및 첫 raw callback의 정확한 값은 현재 기록(정상 이벤트 처음 24개 한정)에 없다. 실제 두 제출이 어느 링 주소를 갱신했는지, OS 통지 번호와 물리 세대의 관계도 미확정. 기존 E02는 이 별도 fault gate가 없었지만 그 사실만으로 현재 두 제출 이후의 PCM이 정확하다고 확정할 수 없다.

우선 방향: 기존 P1 취득을 보존하고, 즉시 완료 경로와 ACX raw 번호의 세대 매핑을 검증. 단순 duplicate 무시, current로 강제 재매핑, 기존 타이머 보정 제거, 버퍼 증가, 오류 은폐는 근거 부족으로 채택하지 않는다. 기존 ABI §4 유효성 및 EOS/보호/권한, 단일 복사 계약 유지. 원인 판별에 기존 자료가 부족한 경우에만 기존 합성 trace를 확장하여 (a) ScheduleNextPass의 delay/glitch 보정 및 실제 완료 통지 status/번호/QPC, (b) SetRenderPacket의 raw/current/next 및 양 슬롯의 등록 상태와 반환 상태, (c) 합성 시험에서만 실제 링 양쪽 PCM의 제한된 비교 증거를 같은 QPC에서 수집한다. RT 동적 할당/파일 I/O/대기/공급 경로 변경 없이 합성 전용 진단; 보호 및 사용자 콘텐츠 금지. 반복 빌드보다 단일 원인 판별 시험 설계를 우선. 본 문서는 진단 계획이며 실행 승인/구현 완료/근본 원인 확정이 아니다. A FAIL, B/C 대기, STEP08 선행 금지.
