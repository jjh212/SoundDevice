# Sound-Device 고도화 STEP 05·06 — Windows PCM 독립 검증

[English](STEP05_06_WINDOWS_PCM_HIGH_RATES_INDEPENDENT_REVIEW.md) | 한국어

2026-12-18 KST. **STEP 05 독점 2/2 PASS. STEP 06 공유 지원 범위 확인 완료.** 두 공유 경로의 705.6/768 kHz 정확 협상은 모두 미달이며 실제 44.1 kHz 전달은 4/4 PASS다. [고정 검증 요청서와 증거 매니페스트](https://github.com/jjh212/SoundDevice/blob/6a63ff65dfb76aff0ceb52bf90e0ba54ae636bfb/docs/development/UPGRADE/STEP05_06_WINDOWS_PCM_HIGH_RATES_REVIEW_REQUEST_KO.md)

| 경로 | 요청 레이트 | 실제 수신 | H=S | 수신 프레임 · 시간 | 요청 레이트 / 실제 전달 |
| --- | ---: | --- | ---: | --- | --- |
| WASAPI 독점 | 705600 Hz | 705600 Hz 스테레오 PCM32LE | 1000 | 22,584,000 · 32.005477초 | PASS / PASS |
| WASAPI 독점 | 768000 Hz | 768000 Hz 스테레오 PCM32LE | 1088 | 24,581,184 · 32.005251초 | PASS / PASS |
| 앱 직접 선택 공유 | 705600 Hz | 44100 Hz 스테레오 PCM16LE | 441 | 1,413,405 · 32.040320초 | 미달 / PASS |
| 앱 직접 선택 공유 | 768000 Hz | 44100 Hz 스테레오 PCM16LE | 441 | 1,413,846 · 32.049355초 | 미달 / PASS |
| Windows 기본 출력 공유 | 705600 Hz | 44100 Hz 스테레오 PCM16LE | 441 | 1,413,846 · 32.049709초 | 미달 / PASS |
| Windows 기본 출력 공유 | 768000 Hz | 44100 Hz 스테레오 PCM16LE | 441 | 1,413,846 · 32.049576초 | 미달 / PASS |

**공유 실측 상한은 기존 검증 조합 중 384 kHz다.** SH01 RC2 및 SH02 R2 원자료에서 공유 초기화 성공, 실제 장치 수신 384000 Hz, `H=S=256`, 30초 관측 구간과 P1/P2 일치를 확인했다. 이번 후보의 기본 형식 목록도 384000 Hz까지였으며 그 위 두 시험값의 공유 정확 협상은 `S_FALSE`였다. 이번 후보의 공유 데이터 시험은 44100 Hz였으므로 기존 384 kHz 원자료를 인용한다. 384 kHz를 모든 Windows 및 장치의 일반 한계로 적용하지 않는다.

고정 매니페스트의 원자료 75개와 후보 패키지·시험 도구 해시를 대조했다. 독립 오프라인 검사에서 여섯 P1 ETL과 P2 전체 헤더·PCM을 맞추고, 프레임 시퀀스, `S=H`, 종료 카운터, 연속 32초 이상의 수신 범위를 재확인했다. 공유의 바이트 비교는 믹서 이후다. Windows의 실제 믹스는 44.1 kHz float32이고 장치에서 관측한 PCM은 44.1 kHz 정수 16비트였다. 독점의 합성 입력 전체와 채택된 첫 영점 블록은 수신과 일치했다. 마지막 영점 블록 1000f·1088f는 P1에 채택되기 전에 중지된 범위로 기록한다.

**소스·빌드·시험 패키지.** 고정 커널 소스에서 두 레이트 목록의 변경만 확인했고, Release x64 빌드 원본 로그와 실기 패키지 해시를 대조했다. 현장 시험 서명 카탈로그가 SYS·INF를 포함하며 로컬 신뢰 검사에서 검증됨을 확인했다. 배포용 Microsoft 루트 정책 검사에서는 시험 서명으로 거절됐다. 현재 후보의 기존 레이트 전체 회귀와 ASIO 교차 실기는 미실행이다. [고정 커널 소스](https://github.com/jjh212/SoundDevice/commit/7a451dde2989c084335dbb5d4ec3ff544bbb6abc)

**원복 PASS.** `oem133.inf`와 SYS·INF·CAT 해시, 세 기본 출력 역할 및 저장 포맷이 전후 일치했다. Sound-Device의 엔드포인트 ID만 재생성됐으며 해당 장치 포맷은 복원됐다. 44.1 kHz 원복 점검 로그의 합성 기준 132,300프레임 일치와 최종 유휴 상태를 확인했다. 새 설치나 라이브 시험은 실행하지 않았다.

**다음 작업 승인.** 확정된 PCM 결과를 보존하고 [STEP 03 ASIO Native DSD 공통 전송](STEP03_ASIO_NATIVE_DSD_DIRECTIVE_KO.md)에 착수한다.
