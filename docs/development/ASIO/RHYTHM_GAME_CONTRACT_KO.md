# ASIO — 장치 표시·단일 점유 및 리듬게임 시간축 검증 규범
[English](RHYTHM_GAME_CONTRACT.md)

2026-12-14 KST. 설계자 제공 정보 및 검증자 기술 검토. [전체 지시서](IMPLEMENTATION_DIRECTIVE_KO.md).

## 1. 장치 표시 및 취득 방식
| 앱/환경 | 예상 선택 항목 |
|---|---|
| ASIO 및 WASAPI 독점/공유 지원 앱 | [ASIO] DSDPCM (Sound-Device); [WASAPI] DSDPCM (Sound-Device) - Exclusive; [WASAPI] DSDPCM (Sound-Device) |
| WASAPI 공유만 지원 앱 | [WASAPI] DSDPCM (Sound-Device) |
| Windows 기본 출력 설정 | DSDPCM (Sound-Device) |

공식 이름 DSDPCM (Sound-Device) 유지. 접두·접미사, 목록 순서, 모드 UI는 호스트가 결정; 실제 앱에 따라 별도 모드 옵션으로 표시될 수 있다. Native ASIO는 Windows 기본 출력 목록에 별도 표시하지 않는다. ASIO는 WASAPI와 같은 표준 공유/독점 구분이 없으며 본 제품은 단일 클라이언트 점유로 설계, ASIO 공유 모드 별도 개발 제외. 두 번째 ASIO 소스는 정상 거부하고 기존 소스 보존. 사용자 관점 네 경로(ASIO, WASAPI 앱 독점, 앱 공유, Windows 기본 공유). 실제 공유 믹서는 두 WASAPI 공유 경로에 공통이다. ASIO>WASAPI 독점>앱 공유>Windows 공유 순위는 검증자 제안이며 ASIO와 WASAPI 사이 선점/거부/복귀 정책 확정은 A01 설계자 결정. 앱 직접 지정만으로 Windows 공유 스트림 우선권을 가정하지 않는다.

## 2. 리듬게임 정보 — 초기 제보 및 해석(아래 정정 우선)
설계자 제공: DJMAX 최소 버퍼 64f, EZ2ON 최소 32f, 리듬게이머 일부가 128f 사용; 32f에서 음악이 빨라졌다 느려지는 경험 보고. 실제 사용자 제보이며 발생률/원인/모든 버전 지원은 미검증. 참고 사용자 자료 [ASIO 지원 리듬게임 세팅](https://t.bpc.blue/28), [DJMAX/EZ2ON 64/32 사용자 사례](https://www.reddit.com/r/djmax/comments/1gucqlt), [DJMAX 설정 사례](https://note.com/lahis_d/n/ndeb3e35dbca2); [Steinberg 버퍼 설명](https://helpcenter.steinberg.de/hc/en-us/articles/206111444-Audio-card-latency), 확인 2026-12-14. DJMAX/EZ2ON 실제 지원 버전/ASIO 장치 선택/버퍼 요청·협상 확인. 128f는 경험적 비교 기준이지 확정 최적값 아님.

| frames | 48kHz 명목 블록 시간(ms) | 초당 블록 |
|---:|---:|---:|
|32|0.666667|1500|
|64|1.333333|750|
|68|1.416667|705.882|
|128|2.666667|375|

앱 내부 버퍼 설정, ASIO host negotiated buffer, P1 block, P2 공급 매핑은 별개. WASAPI 68f FIX 보존. ASIO 32/64/128f는 우선 검토/비교 후보; 68f는 실제 지원할 경우 비교. 실제 협상 지원되지 않는 값 강제 금지. ASIO 공급 정책 변경은 A01 근거 및 설계자 결정. 명목 주기를 전체 지연으로 표기 금지.

## 3. 검증 가설 및 방법 — 초기 연구안(아래 정정 우선)
H1 누적 sample clock rate error가 실제 재생 속도 편차를 유발할 수 있음; H2 callback/공급 jitter, deadline miss/underrun 및 클럭 회복이 국소 시간축 불안정을 유발하거나 게임 동기 보정을 촉발할 수 있음; H3 ASIO sample position/timeInfo 불연속 또는 앱 내부 A/V 동기 제어/샘플레이트 불일치가 원인일 수 있음. 설계자 가설이며 원인 확정 아님. 공급 jitter만으로 실제 음속 변동을 단정하지 않는다. DAC/소비 버퍼가 흡수할 수 있다.

A01에서 독립 기준 ASIO 호스트 및 DJMAX/EZ2ON 실제 지원 확인, A04 기존 시험기에 다음을 통합:
- 동일 48kHz/포맷/부하/호스트/제품에서 실제 지원 32/64/128f와 가능한 68f를 우선 비교. 최소 필요 탐색, 유효 기존 관측 재사용. 180초 기준 확인; A05 실제 앱 관측 중복 금지. 지원하지 않는 값/앱 미실행 명시.
- P0 known reference tone/시간 마커와 P1/P2 원본 전체 exact; 공통 QPC, callback 요청/완료, samplePosition/timeInfo, host generation, 실제 packet size, 누적 frames, elapsed seconds. 평균 effective sample rate/ppm, phase P-P, rolling 10ms/100ms/1s(샘플 밀도 부족 구간 미측정) 국소 frame/time slope, jitter P99/MAX, deadline miss, underrun/overrun, queue occupancy, 회복 전후 공급 간격, frame drop/duplicate, discontinuity, 시간축 이상 횟수 기록. 기존 P01~06과 통합, 신규 수치 gate 없음. host cadence/P2 cadence 별도 2T.
- 실제 기준 마커/신호 시간·주파수·샘플 위치 확인과 전달 정확성으로 PCM 시간축 이상과 scheduling burst 구분. 180초 전체 평균이 국소 오차를 숨기는지 확인. P0 없는 실제 게임은 원음 템포/실제 재생속도 미확인, P1/P2·호스트 시간축만 검증. 물리 DAC 아날로그/최종 실제 청감 속도는 별도 출력 시계/측정 없이는 미입증.
- 32/64f 안정 공급을 기술 목표로 검토하되 무손실/연속성 100% 우선, 128f 안전 대안 검토. 최소 버퍼 숫자만으로 채택 금지; 유효 결과로 비교. 실제 실패 원인별 최소 수정, no DSP/SRC/time-stretch, 무음 삽입/프레임 삭제/가짜 samplePosition 금지. 기존 안전·복구·보호/안티치트 규범 유지; 허용된 실제 게임 환경 아니면 독립 호스트 검증과 실제 게임 미실행 분리.

## 정정 및 설계자 확정 방향 — 2026-12-14
추가 사용자 설명에 따르면 32f의 "소리가 너무 빠름"은 음악 재생 속도 오류가 아니라 게임과 오디오의 싱크 불일치를 뜻한다. 실제 PCM 누락/반복, 클럭오차, 재생 속도 변화는 입증되지 않았다. 앞선 사용자 증언 해석은 정정한다. 128f는 리듬게임의 기본 설정값이라는 사용자 제보이며 FMOD 제공 설정이라는 설명도 있다. FMOD 내부 DSP 블록, 게임 설정, 실제 ASIO 호스트 버퍼, P1 취득 및 P2 공급 단위를 동일시하지 않는다. FMOD 공식 문서에는 플랫폼에 따라 내부 믹서 기본 블록 512/1024 사례가 명시된다: https://www.fmod.com/docs/2.04/api/managing-resources-in-the-core-api.html 및 https://www.fmod.com/docs/2.04/api/core-api-system.html (2026-12-14 확인). 전체 게임/사용자 100% 사용 또는 FMOD 공통 기본값 128f 주장은 근거 부족으로 채택하지 않는다. 개인 대화 원본·신원 공개 없음.
**ASIO 추가 목적은 취득 호환성 확대이며 최소 버퍼 경쟁이 아니다.** 기존 WASAPI 48kHz68f FIX 및 P01 100%를 보존한다. ASIO도 기존 공급 기준을 목표로 하되 호스트의 실제 지원·협상과 별개로 관리하고 충돌은 A01에서 설계자에게 보고한다. 32/64f 저지연 탐색 및 128f 비교를 일률적인 추가 시험·합격 관문으로 요구하지 않는다. 호환성 확인에 필요한 지원 버퍼 검증만 수행; 32/64f 안정 공급 가능성은 향후 연구 대상으로 보존하고 현재 개발을 지연시키지 않는다. 기존 P01~P06 계측과 실제 필요에 따른 시간축 진단은 유지한다. 기존 오류 은폐/클럭 가설은 일반적인 기술 가설로만 보존하며 해당 게임의 관측 결함으로 취급하지 않는다. 이 정정은 이전 32/64f 최저지연 탐색 지시보다 우선한다. T02 통과 이력과 A05 후 통합 T03 재개는 변경하지 않는다.
