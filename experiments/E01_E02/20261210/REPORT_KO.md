# E01·E02 — PCM 취득 실험 성공·실패 통합 기록 (2026-12-10 KST)

[English](REPORT.md) | 한국어

## 0. 절대상수와 상태

절대상수 Bit-perfect 100%. 이번 계측 경계 P0→P1, 48kHz/16bit/stereo/WASAPI 독점 event-driven. E01 SimpleAudioSample (PortCls/WaveRT), E02 AudioCodec (KMDF/ACX). 두 후보 모두 기존 144 frames/3 ms 설정에서 180초 8,640,000/8,640,000 정확 일치. 1ms 제약 개정 후 E01 48 frames는 336/480000 일치, 위치 불일치 479664, nonzero_outside 100512, flagged_events 1로 FAIL; 시험기는 HOLD_OR_FAIL 및 탐색 중단으로 기록. E02는 67 frames에서 10초 3/3 및 60초 2,880,000/2,880,000 PASS. 최소 안정 단위 전역 확정 및 최종 기반 선정은 HOLD. P1→P2 독립 소비·전달, 공유 모드 PCM 실측 미완료. ASIO 1.4 ms와 동등 경계 실측 우위 미입증. 명목 PCM 시간과 T01 구분.

## 1. 환경·준비 및 실패 이력

- 고정 Microsoft Windows-driver-samples SHA bc620750290b6bd463a8168ade5e54255ab9cac7. B000 환경([기록](../../B000_BASELINE_BUILD_KO.md)): Windows 11 Pro x64, VS2026 Community MSBuild 18.10.1, SDK/WDK 10.0.28000.0. 실제 실행은 설계자가 선택한 로컬 Windows, 격리 VM 아님. Secure Boot/VBS/HVCI/BitLocker 기존 OFF, Test Signing 활성화 후 재부팅 확인. 정식 서명 아님. 종료 후 시험 장치·인증서 제거와 Test Signing 복구 미확인.
- 최초 비관리자 조회 실패(권한 및 BCDEdit 인자 오류), 관리자 조회로 해소. 원본 패키지 E01/E02 SYS/CAT 테스트 서명·생성 PASS, E01 설치/구동 PASS (TestPackages_20261210-032006).
- Prepare.ps1 E01 컴파일·링크/SYS 생성 후 INF 검증기 x86 InfVerif.dll 0x8007007E, ApiValidator aitstatic exit 193 / MSB3721 실패. 원본 소스 복원. Prepare_R2.ps1에서 x64 MSBuild 사용해 E01/E02 검증·빌드·서명·설치 PASS (E01_E02_Acquisition_20261210-032631). E02 엔드포인트 최초 목록 미표시, 이후 실제 활성 확인.
- R01 E01 144/240/480/960 frames 3초 각 1회: 이벤트 0, 일치 0. 계측 미성립 HOLD이며 드라이버 성능 탈락 아님. 원본 adapter.cpp의 g_DoNotCreateDataFiles 기본 1 및 ReadBytes 조건 확인. R02 레지스트리 DoNotCreateDataFiles=0 일시 적용/장치 재시작으로 144 frames 3초 및 180초 PASS, 종료 후 복원 및 재시작 확인.
- R03 3ms 미만 협상 거부; R04 최소 패킷 제약 1ms 등록 후 기존 계측 구조 유지, 양 후보 증분 빌드/서명/설치 PASS, 기존 3ms 패키지 보존. LF→CRLF 경고는 빌드 실패 아님.
- 설계자 개정 조건: 최소 탐색 10초×독립 3회, 최종 지속 60초, 최소 지원 설정 우선·필요 시 이진 탐색, 목표 1ms 전후 및 팝노이즈/지터 주의. E000 기존 규정 전체 수행을 주장하지 않는다. 144 frames 최초 통과를 최소값으로 오인한 이전 보고는 정정한다.

## 2. 실행별 증거와 결과
| ID | Run ID / local folder basename | Script | Evidence |
|---|---|---|---|
| R01 | PCM_Test_20261210-033328 | Run_Acquisition.ps1 | [3ms_results.csv](3ms_results.csv) rows 1–6 |
| R02 | PCM_E01_Retest_20261210-034025 | Run_E01_Retry.ps1 | same CSV rows 7–8 |
| R03 | PCM_Sub3ms_Capability_20261210-035322 | Probe_Sub3ms.ps1 | negotiation table below |
| R04 | E01_E02_1ms_20261210-035959 / PCM_Sub3ms_Capability_20261210-040020 | Prepare_1ms.ps1 | negotiation table below |
| R05 | PCM_1ms_Search_20261210-040341 | Run_1ms_Search.ps1 | [console](1ms_search_console.txt), [CSV](1ms_search_results.csv) |
| R06 | PCM_E02_49_Tuned_20261210-042019 | Run_E02_49_Tuned.ps1 | [console](49frame_tuned_console.txt), [CSV](49frame_tuned_results.csv), [sender timing](49frame_sender_stats.txt) |

| Configuration | E01 exclusive min | E02 exclusive min | E01 shared mix | E02 shared mix | Requests at 48kHz exclusive |
|---|---:|---:|---|---|---|
| Before R04 | 3 ms | 3 ms | 480/480 fundamental, 48k/32/2 | 441/441 fundamental, 44.1k/32/2 | Both 1,48,67,96 rejected 0x88890020; 144 opened |
| After R04 | 1 ms | 1.0204 ms | min 48, fundamental 1 | min 45, fundamental 1 | E01 48,67,96,144 opened, 1 rejected; E02 48,1 rejected, 67,96,144 opened; R05 49 opened |

| E02 frames | 10 s PASS | 60 s | Position mismatches per failed trial |
|---:|---:|---|---|
|49|0/3|not run|1666,1519,1176|
|58|0/3|not run|638,348,928|
|62|0/3|not run|124,62,62|
|63|1/3|not run|63,63|
|64|3/3|FAIL|64 (60 s)|
|65,66|not run|not run|—|
|67|3/3|PASS|0|
|49 tuned|0/3|not run|1568,1029,1323|
|49 tuned + affinity|0/3|not run|1715,1813,1666|

| Metric (E02 67 frames, 60 s) | Value |
|---|---:|
| Matched/expected frames | 2880000/2880000 |
| Native block min/P50/max | 67/67/67 |
| Initial acquisition ms | 1.8935 |
| T01 min/P50/P95/P99/max ms | 1.4964/2.6910/3.1562/3.3211/3.6448 |
| Recurring min/mean/P50/P95/P99/max ms | 0.4551/1.395835/1.5093/1.7994/1.9697/2.4074 |
| Recurring SD ms | 0.270971 |
| Absolute nominal jitter P95/P99/max ms | 0.444767/0.613733/1.011567 |
| Gaps > 2 periods / trace loss | 0/0 |


## 3. 실패 원인 분석과 미해결
R05 E01 48 frames 이벤트 10010, 블록 48/48/144, 평균 이벤트 간격 1.207479 ms; 336 일치가 스트림 중단을 입증하지 않는다. R05 E02 실패의 위치 불일치는 패킷 크기 정수배이며 missing_tail=0, trace_loss=0. 누락/중복/덮어쓰기의 세부 원인은 아직 구분 불가. 64 frames 60초 1패킷 불일치; 65/66 및 다른 하위 설정 미검증. 이진 탐색 단조성 미입증. 67은 시험한 최소 60초 PASS, 절대 최소 아님.

R06 드라이버 수정 없이 MMCSS Pro Audio/Critical 성공 필수, PCM 사전 생성/일괄 복사, 콘솔 분리. affinity는 논리 CPU19 고정이며 격리 아님. 49 frames 6/6 FAIL; 기존 67 PASS 보존. 송신 wake_to_submit P99 0.0120–0.0128 ms, ReleaseBuffer P99 0.0693–0.0716 ms; 제출 주기 절대 명목 편차 P99 tuned 0.883333–0.906433 ms, affinity 0.900467–0.912133 ms; 취득 주기 편차 P99 tuned 0.609367–0.625067 ms, affinity 0.670667–0.682767 ms. CPU 고정 개선 없음. 취득 간격 약 0.002 ms 관측. [ACX StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp#L595-L638)의 지연 시 즉시 StreamPassCallback 재호출과 패킷 불일치의 관련성은 가설; 인과 미입증. 기존 제출/취득 타임스탬프와 불일치 패킷을 먼저 대조. 추가 실험이나 드라이버 변경은 이 기록 등록 범위 밖.

## 4. 증거 한계
3ms CSV는 설계자가 대화에 제공한 콘솔 CSV 수치의 전사(숫자 표기 정규화). 1ms 및 tuned 콘솔은 제공된 텍스트 전체에서 사용자 홈 경로만 익명화; CSV와 sender stats는 해당 콘솔에서 추출. R03/R04 협상은 대화 로그 전사. 실제 ETL, 프레임별 원자료, 제출·native-event CSV, 스크립트 원본 및 SHA, 패치, 빌드 전문/바이너리 SHA는 로컬에 있으며 이 등록에 미포함/미확인. QPC 계측 오버헤드 및 정확 비교기 자체검증 별도 입증 없음. 팝노이즈는 PCM 불연속 위험만 관측, 아날로그 팝/물리 DAC 클럭 지터 미측정. 시험용 인증서 비밀/개인 경로 미공개. 독립 검증 승인 아님.
