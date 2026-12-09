# R09 — 제한된 위상 추격을 적용한 재생 완료 스케줄링 (2026-12-10 KST)
[English](R09_BOUNDED_CLOCK.md) | 한국어 | [R08-A](R08_A_TIMING_ANALYSIS_KO.md)

## 목적과 단일 변경
Bit-perfect 100% 절대상수, 디지털 불연속 0, PCM 공급 지터 감소. R08-A 29/30 타이머 PCM 불일치가 즉시 연속 완료와 연관되며 1건은 재귀 없는 짧은 간격에서도 발생했다. 고정 Microsoft SHA bc620750290b6bd463a8168ade5e54255ab9cac7의 CStreamEngine::ScheduleNextPass에 실험용 분기 추가. CRenderStreamEngine에서만 활성화하며 non-offload, PacketCount=2, PacketSize=196, bytesPerSecond=192000 조건에서만 적용. 원래 절대 기한은 유지하되 타이머 재예약의 상대 대기를 ceil(0.8*T)=8167 HNS 이상으로 제한한다. 늦은 기한에서 StreamPassCallback을 즉시 재귀 호출하지 않고 GlitchAdjust 재기준화도 하지 않는다. 재생 카운터, PCM, 버퍼 크기, 기존 완료 통지, 제출 승인 규칙, 저장 보호 및 R08 계측은 보존. 80%는 설계자가 확정한 최종 수치가 아니라 실험자가 선택한 비교값. 실제 기상 지연과 누적 위상 오차가 악화될 수 있다. [WdfTimerStart](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/nf-wdftimer-wdftimerstart) 고해상도 타이머 상대 음수 기한 계약 및 [ACX 제출 계약](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet)의 명목 실시간 진행 요구 확인.

## 실험과 판정
49 frames/48 kHz/PCM16 stereo/독점 event-driven, R08 동일 송신기·자극·이중 계측, 10초 1회. 추가 오프라인 분석: 실제 사용자 ReleaseBuffer QPC 창으로 콜백 연결, pre-roll ID 차이는 별도 보고, 재생 중 ID 차이·거부·연결 결함과 타이머 연속성, 0.75T 미만 간격/2T 초과 공백/GlitchAdjust 변화 집계. 정확 PCM 및 이러한 실험용 조건을 통과한 경우에만 PASS_10S_ONLY. Pre-roll 이상은 숨기지 않으며 제품 승인 아님. 취득 간격 P99/최대 및 명목 대비 편차, QPC 첫·마지막 신호 타이머 관측 사이의 실제 처리율, ppm, 누적 위상 범위 기록. 이는 실제 완료 통지 QPC나 물리 DAC 클럭 직접 측정이 아니다. R08 원자료 타이머 신호 구간 10002.6253ms vs 명목 9999.0625ms, +3.5628ms, -356.19ppm, 절대 주기 편차 P99 0.644367ms. R09에서 기존 대비 개선 여부 및 누적 지연을 별도 검토하며 수치 지터/드리프트 최종 허용한계 미확정. 10초×3 및 60초는 다음 단계. 출력 팝노이즈·DAC 클럭 지터 미측정.

## 실행 및 복구
Run_E02_R09_BoundedClock.ps1 SHA-256 475bee4b8a86686e3f9cd8881ca8fa8637a692c4a6590fd03487e3aebaff3177. 기존 R08 스크립트 기반, 기존 1ms 패키지·로컬 고정 소스 확인, E02만 증분 빌드·테스트 서명·설치, 시험 이후 finally에서 기존 1ms E02 패키지 복원 시도. 원본 파일 복원, patch/ETL/CSV/패키지 해시 보존. 시스템 장애 시 자동 복구 보장 없음. 기존 67 frames PASS 유지. Windows 컴파일/실제 실행 미검증. 스크립트는 채팅 산출물, 이 커밋에는 계획과 해시만 보존. 신규 시험 결과 없음.
