# R07-A — 이전 세대 패킷 오프셋 확인 (2026-12-10 KST)

[English](R07_A_STALE_OFFSET.md) | 한국어 | [R07](R07_OFFLINE_DIAGNOSIS_KO.md)

설계자가 기존 OfflineDiagnosis_20261210-043645 결과의 *_packet_diagnosis.csv를 PowerShell Import-Csv, Group-Object delta_frames로 집계했다. 콘솔 결과: Name=-98, Count=186. 추가 PCM 재생 없음.

48 kHz / 49 frames: 186/186 불일치가 기대 프레임 위치보다 정확히 98 frames(2 packets, 2.041667 ms) 이전의 연속 PCM이다. 2패킷 구조에서 동일 슬롯의 이전 세대 데이터라는 해석과 일치한다. 다만 실제 커널 제출 packet ID, status 및 timer 시점의 slot generation은 아직 관측하지 않았다. 정확한 경합 지점 및 stale의 물리적 원인은 미확정. 절대상수 49 frames FAIL 유지; 67 frames 60 s PASS 보존.

공식 근거(2026-12-10 확인): [ACX Streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming), [SetRenderPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet), [NotifyPacketComplete](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete). 제출 콜백은 release된 packet index를 전달하며 초기 preroll, EOS 및 PASSIVE_LEVEL 계약을 갖는다. 재생 current packet은 제출 ID로 덮어쓰지 않는다. 다음 구현 후보는 제출 시점/타이머 시점의 신원·승인 상태를 대조하고, 제출된 PCM을 독립적으로 취득할 수 있는지 검증하는 것이다. 원본 [StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp) 참고. DRM, 버퍼 수명, 정지/재개 및 오류 계약 유지. 새 구현 및 실행 결과 없음. 개별 상세 CSV 원본은 로컬에 있다.
