# R08-A — 상세 CSV 인과 경로 분석 (2026-12-10 KST)
[English](R08_A_TIMING_ANALYSIS.md) | 한국어 | [R08 결과](R08_RESULT_KO.md)

## 입력 및 분석 방법
설계자 제공 R08_Detail.zip, SHA-256 f4ea1df52d3aef1e298af14c2694d4e024527c9c732ca480c913937510a2f017. 내부 E02_49_dual_r1_dual_packets.csv SHA-256 f87bc09c7a47fe2e7019cba1cab7cd2c6174103ff04ea52d53917eac9ad292a6 (19595행); E02_49_dual_r1_submissions.csv SHA-256 5fa5c98536980758363d0db80803462437f68d69fe2a4c10d45bea42ec69ab3d (9796행). QPC 10 MHz. pandas로 원본 읽기, kind=2 타이머를 순서대로 정렬하고 연속 QPC/GlitchAdjust 차분, matched_signal_frames<expected_signal_frames 판정. 제출 kind=1은 packet ID로 조인하지 않고 실제 submit_qpc <= callback qpc <= release_return_qpc 시간창으로 대응. 결과 [집계 CSV](R08_A_timing_summary.csv). 원본 ZIP은 설계자가 제공한 대화 첨부이며 이 커밋에 미포함.

## 관측 결과
- 신호 제출 9796개 모두 시간창 내 콜백 하나와 대응. 정상 ID 승인 9759, 동일 ID late 거부 6, 실제 사용자 순번보다 1 큰 ID 승인 31(시작 1, 재생 중 30). 재생 중 +1 ID 실제 사용자 순번 집합과 타이머 불일치 ID 집합이 정확히 동일. 타이머 30개/1470 frames 불일치. 초기 사용자 패킷 0 콜백이 ID1로 기록된 별도 현상; 타이머 0의 PCM은 정확.
- GlitchAdjust 증가 29회 전부 타이머 간격 0.0021~0.0176ms이고 모두 다음 타이머 패킷이 불일치(29/29), 전체 불일치 30개 중 29개(96.67%). 나머지 packet 1012는 직전 1010→1011 간격 0.4427ms로 짧았으나 GlitchAdjust 증가 없음. 따라서 단순 재귀 제거만으로 충분하다는 보장은 없다. 누적 GlitchAdjust 39897 HNS = 3.9897ms.
- 최초 재생 중 이상: timer 370 seq743, timer 371 seq744 (간격 0.0067ms, GlitchAdjust +155 HNS), 사용자 index372 제출 시 callback seq745는 ID373/slot1, 49/49 불일치; 다음 사용자 index373 callback seq746도 ID373이며 49/49 일치. timer372 seq747(slot0)은 0/49 일치. 첫 사용자 제출부터 381.4665ms. 기존 R07의 -98 stale 분석과 일치하는 메커니즘이나 R08 CSV에 실제 토큰 오프셋이 없으므로 R08의 -98 자체는 재입증하지 않음.
- 거부 6건 모두 status 3221225533=0xC000003D STATUS_DATA_LATE_ERROR, Packet=current_before. 해당 6개 ID의 타이머 PCM은 모두 일치. 거부를 모두 실제 PCM 손실로 해석하지 않는다. [공식 SetRenderPacket 계약](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [NTSTATUS](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-erref/596a1078-e883-4972-9bbc-49e60bebca55).
- QPC 기준 실제 사용자 순번을 사용하는 것이 기존 packet-ID 조인의 음수 지연/잘못된 상관을 설명한다. 시간창 분석은 사용자/커널 ID의 연관성을 보여주지만 ACX 내부 포인터·메모리 주소나 OS의 내부 원인까지 관측한 것은 아니다.

## 결정 후보
고정 [StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp)의 ScheduleNextPass 재귀 즉시 완료 및 절대 기한 추격이 우선 개선 대상. 가상 장치에서 완료 통지 간격의 하한을 확보하고 위상 추격을 제한하는 정책, 재생 시계/보고 위치 일관성 및 long-run drift를 함께 평가한다. 49 frames에서 동일 경계·포맷을 유지해 단일 변경으로 10초 시험한 뒤 통과 시 10초×3/60초. 0 PCM 불일치/중복/거부 및 공급 주기 분포, 실측 유효 샘플률과 드리프트를 확인. 명목 주기보다 무조건 느리게 재생하여 PASS 만들지 않는다. 강제 승인, 버퍼 확대, 추가 프라이밍, PCM 변형 금지. 지터 합격 수치 미확정. 기존 67 frames PASS 보존. 본 기록은 오프라인 분석만이며 신규 빌드·실행·제품 승인 없음. 실제 출력 팝/클럭 지터 미측정.
