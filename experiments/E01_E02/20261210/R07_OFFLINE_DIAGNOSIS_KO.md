# R07 — E02 기존 실패 추적 오프라인 분석 (2026-12-10 KST)

[English](R07_OFFLINE_DIAGNOSIS.md) | 한국어 | [기존 실험](REPORT_KO.md)

- 실행: Analyze_E02_Existing_Traces.ps1, OfflineDiagnosis_20261210-043645; VS2026 18.10.3 컴파일 성공, DIAG_EXIT=0. 입력 R06의 6개 ETL 및 submission CSV. PCM 재생, 드라이버·시스템 변경 없음.
- [실행 콘솔에 표시된 DiagnosisSummary.csv](R07_DiagnosisSummary.csv) 전사. 파일별 packet_diagnosis CSV 및 ETL 자체는 아직 로컬에 있어 미입수.
- 절대상수: 49 frames / 48kHz / 1.020833 ms / 독점 PCM16 stereo에서 기존 6/6 실패 유지. 58,776 관측 이벤트(각 9,796), 186 불일치 이벤트, 9,114 불일치 프레임. tuned 80/3920, affinity 106/5194. 186/186 이전 PCM 토큰 시퀀스(stale); future/zero/mixed 각 0. 실제 물리 팝노이즈 미측정.
- 이전 패킷의 프레임 번호가 기대값보다 작고 연속 토큰이 검증된 경우 stale로 분류. 제출 전/중/후는 예상 제출의 사용자 QPC 및 ReleaseBuffer 반환 QPC 대비 취득 QPC 기준. 186 모두 반환 이후이며, 이 사실만으로 커널의 정확한 패킷 번호·승인·버퍼 소유권을 입증하지는 않는다. 짧은 직전 취득 간격 < 0.25T(0.255208 ms) 직후 0, 긴 직전 취득 간격 > 1.5T(1.53125 ms) 직후 151/186(81.18%). 전체 긴 간격 횟수 미집계, 위험비 및 인과관계 미확정. 즉시 연속 처리 자체가 모든 불일치의 직접 원인이라는 가설은 지지되지 않음.
- 다음 분석: 기존 packet_diagnosis.csv의 delta_frames 분포, 예상/관측 패킷 번호, 제출 대비 취득 QPC. 버퍼 슬롯 재사용 및 OS 제출/드라이버 소비 번호 불일치 가설 검토. 신규 시험 불필요.
- 설계 후보: [ACX SetRenderPacket 계약](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet)에서 제출 패킷 번호 확인 가능. 성공 반환, 슬롯 수명, 첫 패킷/EOS/정지/재시작/DRM 및 오류 처리 조건을 검토한 후 취득과 재생 완료 시점을 분리하는 방식 검토. [완료 통지 계약](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nf-acxstreams-acxrtstreamnotifypacketcomplete)은 별개 유지. 구현/실측 승인 아님. 기존 67 frames 60 s PASS 보존. 공급 지터와 디지털 불연속을 별도 확인하며 물리 DAC 클럭 지터로 해석하지 않음.
