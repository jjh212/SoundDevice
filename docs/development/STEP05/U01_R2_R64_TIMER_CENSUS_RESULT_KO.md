# R6.4 타이머 전수 분석 및 STEP05·06·07 적용 범위
[English](U01_R2_R64_TIMER_CENSUS_RESULT.md) | 한국어

2026-12-12 KST. 사용자 Windows에서 ba512271의 오프라인 추출기 빌드·실행 성공. 전달 CSV 1,168,085바이트, SHA-256 DCD5BED204EB7C3203534A3052D346DD35F036AEF3ADA402BB3513FDD2F8ECB4 일치. 예약 11,525/만료 11,524/취소 1. 같은 due/latest due 쌍의 만료 전수에서 대응 예약을 찾았으며 만료되지 않은 예약 1개와 종료 뒤 취소 1개가 있다. 만료 선두 QPC로 정렬한 각 만료는 자체 ETW 헤더보다 앞서며 다음 만료 이전의 드라이버 표식과 1:1 대응했다. P1 9,232, B58 2,292. 35건은 기존 5μs 시간창 밖으로, 전체 순서와 각 만료의 선두·헤더 경계를 확인해 대응했다. 이 근거는 기존 R6.4 48kHz PCM16 stereo 52프레임 10초에 한정한다.

온전한 연속 P1 간격 9,229건 중 명목+486μs 초과 105건, 2T 초과 0건. 긴 간격 100/105는 사이에 B58 재예약이 없었고 59/105는 예약 기한이 직전 P1+750μs보다 이미 앞이었다. 750μs 대조 기준은 P1이며 실제 보호 기준은 notify 반환 후 750μs여서 동일 시점으로 해석하지 않는다. P0 pre-ReleaseBuffer 시각은 105건 모두 직전 P1 이전이었으나 드라이버 등록 완료의 증거로 확대하지 않는다. [파생 수치](evidence/U01_R2_R64_TimerCensus_Summary.csv)

타이머 기한→만료 선두 QPC는 긴 간격 중앙 1092.3μs, 이후 P1까지 중앙 0.8μs다. 만료 기록 CPU의 clock-interrupt를 고정 축으로 대조하면 긴 간격에서 기한→첫 clock 중앙 779.1μs, 마지막 clock→만료 중앙 223.9μs다. 나머지 간격은 각각 420.4/4.5μs다. 두 중앙값을 더해 개별 간격으로 해석하지 않는다. 105건 중 48건에서 첫 clock 대기가 해당 만료 지연의 80% 이상이었다. 많은 사례에서 첫 clock 대기 외에 clock 이후 타이머 처리도 지연됐다. Windows 내부의 각 처리 비용이나 원인을 직접 구분한 결과는 아니다. 단순 arm 앞당김, B58 제거, P2 우선순위 변경을 후보로 채택할 근거가 부족하다.

## 제품 적용 범위

[전체 구현지시서](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/IMPLEMENTATION_DIRECTIVE_KO.md)와 [일정표](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/E02_DEVELOPMENT_SCHEDULE_KO.md), STEP [05](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/DIRECTIVE_KO.md) · [06](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP06/DIRECTIVE_KO.md) · [07](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP07/DIRECTIVE_KO.md)을 다시 대조했다. 05·06·07은 통합 수행이며 분야별 완료 조건을 모두 적용한다.

기준 1cc792f2는 44.1/48/88.2/96/176.4/192/352.8/384kHz × stereo 5개 PCM 표현 = 40개 등록을 보존한다. 독점은 앱 실제 협상 포맷, 두 공유 경로는 해당 장치 기본 포맷을 따르며 Sound Device는 실제 PCM을 원형 공급한다. 48kHz 울트라/저지연/미디어/고음질 52/72/480/4800프레임에서 기준 소스와 기존 시험기의 nearest half-up 변환으로 8×4=32개 모드·주파수 매핑을 얻는다. `F=floor((F48×rate+24000)/48000)`. B39와 A4의 합집합이 이 32개를 모두 포함함을 계산 확인했다. 이는 시험 설계 범위이며 모든 모드×표현 실측 합격을 뜻하지 않는다. USB/DAC나 DSP 주파수로 이 PCM 계약을 대체하지 않는다. [4모드 설계값](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/MODE_FRAME_SELECTION_FIX_KO.md) · [보완 매트릭스](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE1_NATIVE_FORMAT_MATRIX.csv)

단일 52프레임 추적으로 A72의 B53, A480/A4800 지터, 다포맷 B05/B12/B25, 고부하 A52 B31을 종결할 수 없다. 후보 평가의 범위를 이 기존 실패 및 영향받는 32개 매핑에 맞추고, 이번 R6.4는 A52의 타이머 경계 근거로만 적용한다. 1차는 설계자 지시로 생략한다. 시험 2는 A4 각 180초 및 보완 조건을 모두 평가하며, 통과 후 동일 바이너리로 시험 3에 진입한다. 신규 제품 수정·실측·합격은 이 제출에 포함되지 않는다. [2차 필수 관문](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md)
