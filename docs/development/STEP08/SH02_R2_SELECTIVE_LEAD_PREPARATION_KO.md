# SH02-R2 — 384kHz 선택적 선행예약 구현·통합 실측 준비 및 독립 검증 요청
[English](SH02_R2_SELECTIVE_LEAD_PREPARATION.md) · [구현지시서](https://github.com/jjh212/SoundDevice/blob/2ad23afd46989015ff35888e49f3370c0a37fc59/docs/development/STEP08/SH02_R2_SELECTIVE_LEAD_DIRECTIVE_KO.md)

2026-12-16 KST · 구현자. **제품 변경 및 정적 대조 완료. Windows 일반/계측 빌드, 서명, 설치, 8조건 실측 및 복구는 아직 미실행. 실측 PASS 판정 없음.** 인수 SH02 HEAD `ae9503f97374d790cf2d3b0d32aedf0e0cf5d604`에서 단독 개발 브랜치 `codex/sh02-r2-selective-384` 생성. 제품 소스 커밋 `ce4635901ed3ca9a9a0f64b36d9e86b8909491a3`, 빌더 고정 커밋 `4dcec9b7f2091ebc6dd88c7eead9986756143422`, 통합 실행기 고정 커밋 `ff22696a608cc3c1f4ef6860029c5f4bf878adc8`.

## 변경과 계약
- 제품 변경은 `product/e02/audio/Acx/Samples/Common/StreamEngine.cpp`의 기존 선행 상한 분기뿐이다. 기존 `leadLimit=m_GlitchAdjust?cap:period/8`에서 `selective384=(m_H32Source->format.sampleRate==384000 && m_PacketSize==256ull*m_H32Source->format.blockAlign)`, `leadLimit=(selective384 && m_GlitchAdjust)?cap:period/8`로 변경.
- `m_H32Source` 활성 H32 계약에서 실제 `sampleRate`와 현재 패킷 바이트/`blockAlign`로 256f를 확인한다. 기존 `returned && !overdue && m_H32LeadEnabled && m_H32NotifyHealthy`, EWMA 상한 `min(period/2,5000hns)`, 실제 `slack/2`는 그대로다. 부채 0 또는 나머지 모든 주파수/프레임은 SH01 `T/8` 상한. 88.2kHz/59f 회수 `T/4` 및 다른 조건 `T/8` 회수 불변.
- SH02 공통 FIFO와 PCM 정확성, 포맷, 소유권, notify/refill/one-defer, absolute timer, 안전 floor, P1/P2/ABI, 0.5ms 선언은 무변경. RAW는 공유/독점 판별자로 사용하지 않는다. 실제 공유/독점 경계는 미입증이므로 본 후보는 격리 상태이며 독점/ASIO/68f Golden에 적용하지 않는다.
- 변경 제품 blob `c2db899fbf843640530cd75e7196348a91adfcf8` (기존 SH02 `be3bdabe4204c143848335da1ce1d1b3a692094a`). 변경 경로 외 제품 코드는 Git 비교상 불변. 빌더 blob `1c1b3064036cc550b4bd0d06cd065250b91e5a0d`, 실행기 blob `550318d1d70a69aa94a9b8e7509170e604466c27`.
- 기존 SH02 빌드 스크립트의 44개 소스 맵에서 StreamEngine.cpp 후보 blob만 갱신, 나머지 43개 항목 및 변경 3파일 기준 보존. 기존 동일한 비계측/계측 별도 빌드, 계측만 기존 서명, 실제 드라이버 설치/복구 로직 재사용. 실행기의 후보 SHA·빌더 고정 커밋·blob·3파일 검사·독립 `SH02_R2_H32_30` 결과 루트만 변경. 기존 누적 성공 기록과 이전 시험 자료 불변.

## 정적 검사와 실행 계약
실제 GitHub 원문 재조회 결과 제품 blob·빌더 blob·실행기 blob 확인. 8개 `44.1/29, 48/32, 88.2/59, 96/64, 176.4/118, 192/128, 352.8/235, 384/256`에서 확대 분기는 384/256 한 곳만 참. 추가 프레임 대조 384/128, 96/256은 거짓. 동적 healthy/returned/debt 조건은 실측 확인 대상. 실행기 8조건×30초, 44.1kHz PCM16 `MATCH_FORMAT`, 나머지 float32, 실제 H=S/PCM/종료/부채 B67/B68/FIFO B85/동일 레코드 경계/2T/short/지터/T12/CPU/메모리 결과 기록, 정상 복구, native 7z `-t7z -v400m` Full/Review 및 SHA256 포함. P0 미입증 T01/T02 `NOT_MEASURED`. 부하 시험, 독점 반복, 추가 후보 없음. 기존 일회성 실행 잠금 없음. 실제 Windows 빌드/서명/실행/압축 성공 여부는 실측 전 `NOT_EXECUTED`; 결과를 성공으로 표시하지 않는다.

## 현장 실행 — 관리자 PowerShell 단일 명령
고정 커밋 `ff22696a608cc3c1f4ef6860029c5f4bf878adc8`에서 실행기를 다운로드하고 Git blob으로 확인 후 기존 승인 시험 환경의 빌드·서명·8조건 자동 측정·복구·압축을 한 번에 수행한다. 완료 자료는 `D:\SoundDeviceLab\SH02_R2_H32_30` 및 생성된 분할 7z Full/Review, SHA256, 압축 test log에 남긴다. 실행 전후 원래 Golden/설치 신원과 복구 기능은 기존 실행기 기준을 따른다. 실제 실패나 복구 미완료는 실행 상태 그대로 보고한다.

## 검증 요청과 미결 항목
독립 검증자는 실제 8조건 실측 이후 동일 조건 SH01(rc.2/3/5), SH02 및 SH02-R2 원자료의 P01 정확성·연속성·잔여 내부 부채, P02~P06 안정성·지연·자원을 구분하여 종합 판정한다. 정상 terminal과 최종 debt=0은 별도 확인. 일반/계측 빌드 동일 정책의 실제 증거, 서명 및 설치와 복구, 유효 7z/해시도 확인한다. 본 단계는 **구현·정적 대조만 완료**이며 실측 데이터·성능 개선·Golden 승격은 주장하지 않는다.