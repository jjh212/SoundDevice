# 가상 오디오 케이블을 거쳐 Sound Device를 만든 이유

[English](VIRTUAL_AUDIO_COMPARISON.md) | 한국어

초기 Sound Device 시제품은 VB-CABLE을 사용했습니다. VB-CABLE과 Virtual Audio Cable은 재생·녹음 장치를 통해 기존 앱끼리 오디오를 연결합니다. Sound Device는 취득 PCM을 프로그램으로 직접 공급하는 데 초점을 둡니다. 공개 WASAPI 수신 계약과 C++ SDK를 통해 PCM과 프레임 번호·타임스탬프·카운터를 함께 받아 전달 성능을 검증할 수 있습니다. [VB-CABLE](https://vb-audio.com/Cable/) · [Virtual Audio Cable 매뉴얼](https://vac.muzychenko.net/en/manual/principles.htm) · [공개 PCM SDK](https://github.com/jjh212/SoundDevice/blob/a9e7677e215bc0b19981854caec8b979644d7646/product/e02/consumer/README_KO.md)

| 프로젝트 시험 | 측정 경계 | 결과 |
| --- | --- | --- |
| **초기 VB-CABLE 시제품 공유** | 기준신호 제출 → 취득, 44.1 kHz | 재시험 두 건의 평균은 **79.68 ms**, **76.69 ms**였습니다. 샘플 정확 일치율은 각각 **77.0685%**, **77.0843%**, 오차는 16비트 기준 ±1 LSB 이내였습니다. 시험 환경에 일시정지된 TIDAL 세션이 남아 있어 오차 원인은 확정하지 못했습니다. |
| **초기 VB-CABLE 시제품 독점** | 기준신호 제출 → 취득, 16비트·44.1 kHz, 지연 표본 300건 | 최소·평균·최대 **48.498 / 50.006 / 51.614 ms**. 기준 **264,600샘플 전량 일치**. |
| **Sound Device, DJMAX WASAPI 공유** | 드라이버 취득 → 독립 수신기(P1→P2), 실제 플레이 180초 | 최소·평균·최대 **0.008 / 0.057 / 0.736 ms**. 평균 공급 간격 **10.00 ms**. 준비·종료를 포함해 독립 대조한 **10,482,570프레임 전량 바이트 일치**. |
| **Sound Device, DJMAX ASIO** | 드라이버 취득 → 독립 수신기(P1→P2), 실제 플레이 180초 | 최소·평균·최대 **0.003 / 0.015 / 1.198 ms**. 48 kHz·64프레임에서 평균 공급 간격 **1.33 ms**. 관측 구간 프레임·순서 누락 0건, 명목 주기 두 배 초과 1건. 이 실행의 독립 바이트 일치는 미판정. |

2026년 12월 9일 시제품 시험은 VB-CABLE 드라이버 **3.5.2.0**에서 진행했습니다. 별도 TIDAL 독점 시험에서는 **1,536샘플** 설정에서 지속 취득에 실패했고, **6,144샘플** 설정에서 제어판 경고 없이 51초 동안 연속 취득했습니다. 이 설정값은 버퍼 용량이며 TIDAL의 절대 취득 지연은 측정하지 못했습니다.

시제품은 소스 제출부터, DJMAX는 드라이버 취득부터 시간을 쟀습니다. 각 수치는 해당 측정 구간과 개발 이력을 보여줍니다. 속도 배수, 현재 VB-CABLE 버전의 성능, 청감 우열을 판단하려면 같은 조건과 경계로 검증해야 합니다. [Sound Device 현장 실측](https://github.com/jjh212/SoundDevice/blob/d9f7eda03fbb32b8a93cd8eaf4c72bae9fc0bce4/README_KO.md)
