# SH01-rc.5 — 공유 H32 44.1kHz/29f 하드웨어 FIFO 선언 계약 해결
[English](SH01_RC5_H32_44100_FIFO_DIRECTIVE.md) · [rc.4 결과](https://github.com/jjh212/SoundDevice/blob/72406571edcc1bd2719597fd3dc24c65f15be1ab/docs/development/STEP08/SH01_RC4_H32_44100_NEGOTIATION_RESULT_KO.md)

2026-12-16 KST · 독립 검증자. H32 목표 및 0.5ms, S=H 유지. 단일 조건 44100/29.

## 1. rc.4 판정
제품 757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d, signed SYS 73d554eb016d7b086ad272a3b8ba2715fd47138ca9bd2c10f941bd84d8e89936. 보고서/비공개 SH01_rc4_1cell_independent_metrics.csv/rc.3 대비 변경4파일 실제 소스 직접 대조. 변경은 초기화 trace 및 callback 계측, 비44100 trace lock 조기 제외; R3 및 88200/59 T/4 회수 정책 유지. 원자료 materialization 권한 부재로 raw ETL/PCM/실물 독립 재검증 불가. P01 FAIL negotiation, 정상30초 미실행. 기존 rc.2/3 누적7/8 유지(동일 바이너리 아님). 기존 성공 정책 보호 및 복구 보고 인정.
명시 PCM16 stereo 44100, blockAlign4, valid16, mask3, avg176400, MATCH_FORMAT=1, 실제 ACX PCM16/RAW 일치. min23/fundamental1/H29 legal. B75~88 총22 이벤트 보고, allocation116B×2/MDL4096B×2/offset3980,0/bounds2/2/status0. GetHWLatency status0, FIFO128B, Delay0. 이후 FreeRtPackets, InitializeSharedAudioStream 0x88890016(20.5563ms). Prepare/Release 미관측은 부재 입증 아님. P1/P2=0, actual running H/S 미성립. 포맷 불일치는 실패 필수 조건이 아님.
실제 CStreamEngine::GetHWLatency StreamEngine.cpp L536–545 고정 128B/0. 44100 PCM16 H29=116B, FIFO128B=32f, 단일 packet보다12B/3f 큼. 기존 rc.1 44100 H44/59 실제 PCM16 정상 공급 관측 packet176/236B, 48k H32 float32 packet256B. 유력 가설이나 Windows 내부 거부 규칙 및 인과 미확정. Microsoft 공식 문서 확인: https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_get_hw_latency ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-ksrtaudio_hwlatency ; https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming . FIFO는 실제 하드웨어 데이터 경로 FIFO bytes, Delay는 100ns. 소프트웨어 packet/refill/consumer queue를 하드웨어 FIFO와 혼동하지 않는다.

## 2. 단일 원인 수정
rc.4 소스 기반. 실제 가상 render 경로의 FIFO 존재/소비·위치 계약과 고정128의 출처/사용처를 먼저 확인한다. 별도 실제 하드웨어 FIFO가 없음을 소스로 확인하면 44100/29 대상 render 경로의 GetHWLatency를 FifoSize=0, Delay=0으로 반환하는 단일 후보를 구현한다. 실제 존재하면 실제 크기/지연에 근거한 수정만 허용하고 이유 명시. 단순 min(128,packetSize) 또는 116B, 112B 등 임의 조정 금지. 원인 검증 단계에서는 기존 성공7조건 및 독점/기타 포맷의 latency 반환값을 보존한다. 초기화 시 이미 확정된 실제 rate/format/allocated H 및 안전한 모드 경계에 한정; 공통 base 변경으로 다른 경로에 영향 금지. 해당 경계에서 공유/독점 분리 불가능하면 영향 범위 명시 및 해당 H29 후보의 제한된 격리 검증, 제품 전체 채택 금지. 최종 범용 hardware latency 계약은 후속 별도 판단. 진단 값이 실제 반환과 일치해야 한다.
동일 rc.4 명시 PCM16 stereo/MATCH_FORMAT=1/44100/29, 사용자 mix 설정 변경 없음. 기존 B75~88 및 R3 관측 보존. 다른 수정·회수 정책 변화·H 확대·패딩·rechunk·새 보호 완화 금지. 성공 시 기존 R3 공급 동작 그대로 30초 정상 관측; 실패 시 다음 실제 경계 보고, 추가 후보 자동 시험 없음. 이미 얻은 rc.4 128B 실패가 비교 기준이므로 반복 불필요.

## 3. 실행·판정
한 명령, 단일 후보 build/sign(기존 인증서)/install 1회, 자동 44100/29 정상30초 또는 초기화 실패, 복구/증거 패키지. 실제 반환 FIFO/Delay, HRESULT, engine H29/ACX H29/S29 및 실제 format, P01 exact/연속 공급/종료·복구, B63/B67/B68, P02~06 전수 측정. P0 미입증 T01/T02 NOT_MEASURED. 성공7조건/독점/H48/H64 반복, 외부 부하, 중간 승인, 사용자 수동 타이밍 금지. 한영 결과, source diff, 제품·측정기·실행기·signed package 신원 SHA256, native 7z -t7z -v400m Full/Review SHA256. 원자료 비공개. 목표 완화/Golden 승격/범용 계약 변경 및 적응형 연구는 별도 결정.
