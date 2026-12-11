# R6.4 전체 추적 검증 및 공급 간격 분석
[English](U01_R2_R64_FULL_TIMING_RESULT.md) | 한국어

2026-12-12 KST. 전달된 ZIP 176,398,665바이트의 실제 SHA-256 `2AF14F27463FC40AC902BA17F41AEB5D6FF2E9B1D3765E0AE24386ED141D77ED`가 별도 전달 CSV와 일치했다. ZIP 내부 manifest 9개 항목을 실제 길이와 SHA-256으로 전부 검증했다. 유일한 추가 항목은 manifest 자체였다. 2,592,178,082바이트 전체 텍스트는 ZIP에서 바로 읽었다. Git에는 파생 자료만 등록한다. 이 10초 R5.2 48kHz/52프레임 추적은 180초 제품 통합 시험과 별개다.

## P1 전체 간격 대조

온전한 신호의 연속 P1 간격 9,229건을 전수 분석했다. 52프레임, flags 0, 마지막 프레임 480000 이내, QPC 10MHz를 적용했다. 최대 간격은 2046.8μs, 2T 초과는 0건이다. 후행 P1 −8~+100μs에서 유일하게 대응한 수신 ReadyThread의 발행 CPU를 사용했다. 스레드 역할은 기존 자료에서 추론했다. 큰 간격일수록 요청 관측 시간이 길어지는 편향을 줄이기 위해 직전 P1 이후 100~750μs 고정 창으로 비교했다. KernelChangeInternal의 5000/5013 HNS는 fine, 9973/10000/10026/15000/15039 HNS는 coarse로 분류했다. 전체 추적 162,336건의 500047 등 나머지 요청값은 별도 취급했다. P99는 nearest-rank 방식이다.

| 고정 창의 요청 | 간격 수 | T+486μs 초과 | 간격 P99 μs |
|---|---:|---:|---:|
| coarse만 관측 | 1008 | 75 (7.44%) | 1835.0 |
| fine만 관측 | 2503 | 2 (0.08%) | 1405.9 |
| 두 종류, 마지막 fine | 862 | 2 | 1341.3 |
| 두 종류, 마지막 coarse | 7 | 0 | 1506.8 |
| 일치 이벤트 미관측 | 4845 | 26 | 1543.3 |
| CPU 대응 불가 | 4 | 0 | 1029.5 |

같은 CPU로 좁혀도 경향이 남았다. CPU 1은 coarse 5/35, fine 0/90, CPU 2는 coarse 10/115, fine 0/222였다. 기존 정렬 오차 양 끝에서 coarse 표본은 979~1058건으로 변했으나 긴 간격은 양 끝에서 각각 75건이었다. P1 전체 간격을 창으로 쓰면 분류의 정렬 민감도가 더 컸다. 요청 미관측 구간에도 긴 간격이 있었다. 요청값으로 실제 클럭 해상도를 확정할 수 없고, ReadyThread 발행 CPU는 타이머 실행 CPU의 직접 관측이 아니다. 연속 표본의 시간 상관과 다른 타이머에서 발생한 요청 가능성이 남는다. T+486μs는 비교용 양의 꼬리 기준이며 통합 지터 합격값 판정과 별개다. [파생표](evidence/U01_R2_R64_FullTiming_20261212.csv)

## 타이머 식별 및 다음 오프라인 확인

커널 해상도 요청 608,260건, 해석된 TimerDPC 1,820건을 확인했다. TimerDPC는 루틴을 기록하지만 특정 스트림의 타이머 객체는 식별하지 않는다. PerfInfo UnknownEvent의 0x50 23,681건, 0x53 7,500건, 0x68 15,738건, 0x69 13,792건은 공개 hook 매핑상 각각 expiration-start, one-shot set, KTimer2 set, KTimer2 expiration에 해당한다. 현재 텍스트에는 이 행의 이벤트 메타데이터와 MOF 길이만 있어 해당 Sound Device 타이머의 객체·예약·만료를 연결할 수 없다. [PerfInfo GUID](https://learn.microsoft.com/en-us/windows/win32/etw/nt-kernel-logger-constants) · [DPC 스키마](https://learn.microsoft.com/en-us/windows/desktop/ETW/dpc) · [이벤트 형식](https://geoffchappell.com/studies/windows/km/ntoskrnl/inc/api/ntwmi/wmi_trace_packet/hookid.htm)

같은 ETL에서 xperf의 PerfInfo 공급자와 `-add_rawdata`로 CPU 2 큰 간격 1617(2083214~2095262μs), 같은 CPU의 fine-only 정상 대조 1872(2360295~2371380μs)를 좁혀 추출한다. 이 옵션이 실제 이벤트 payload와 타이머 식별자를 내보내는지 먼저 확인한다. 타이머 식별과 예약·만료·콜백 대응이 확보돼야 지연 경계를 판단한다. 해당 필드를 얻을 수 없으면 이 xperf 경로의 반복 추출을 종료한다. 새 추적이나 재생 시험은 필요하지 않다. [xperf 옵션](https://learn.microsoft.com/en-us/windows-hardware/test/wpt/dumper)

제품 기준은 1cc792f2다. 이번 결과는 타이머 가설을 좁혔으며 타이밍 파라미터·전역 해상도·직렬화 변경의 직접 근거는 아직 없다. 테스트 2는 기존 실패 상태이며 3차는 2차 통과 이후에 진행한다.
