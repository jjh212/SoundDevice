# SH01-rc.1 — 공유모드 0.5ms 계약 구현 및 24조건 통합 실측 준비
[English](SH01_SHARED_PERIOD_CONTRACT_MATRIX_PREPARATION.md) · [승인 지시서](https://github.com/jjh212/SoundDevice/blob/13b81bfadcb62228252d871888822f3784101805/docs/development/STEP08/SH01_SHARED_PERIOD_CONTRACT_MATRIX_DIRECTIVE_KO.md)

2026-12-16 KST · 구현자. **소스 및 실행기 등록 완료. Windows 빌드, 서명, 실제 협상 및 24조건 실측 미실행.** 별도 codex/sh01-rc.1-product 브랜치, 공유 Golden 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 기반. Golden SYS 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC 보존. 독점 Golden 통합/수정 없음.

## 구현 및 확인
제품 diff는 Device.cpp 한 파일의 SdLabPacketConstraints base/RAW/DEFAULT 10000→5000hns만 변경. 기존 StreamEngine의 실제 AllocateRtPackets 및 PcmDelivery의 실제 packet bytes/blockAlign 사용 확인. 기존 68f 관련 합성 진단은 제품 S를 강제하지 않으므로 보존. 실제 Windows H 및 S=H는 실측 전 미확정. 기존 공유 스케줄러, PcmSubmit/PcmPublish/ABI 변경 없음. 44개 소스 핀을 기존 공유 빌더에서 계승하며 Device.cpp만 신규 blob으로 교체. 별도 캐시와 기존 서명자 사용, 현장 서명/카탈로그/PE 신원 확인 및 원본 보존. 원본 공유 Golden과 현장 설치된 rollback 패키지는 구분.

측정기: 기존 T02 관측 소스 8259da43cdb12f37be11cc4382de7462fdfc381b/PcmAppShared180Test.cpp 및 기존 PcmFinal68f180Test/PcmClient/PcmContract 재사용. 실제 엔드포인트 식별, 기존 수신기 ARM 선행, 7 credits 및 Pro Audio NORMAL 보존, 결정적 비영 stereo 신호. IAudioClient3 MATCH_FORMAT 스트림 요청으로 주파수 협상 시도, 실제 mix의 32bit stereo 표현 유지, 지속적 OS 설정 쓰기 없음. 이 방식은 구현자 선택이며 OS가 요청을 수락한다는 보장 없음. 다른 형식/잠금/거부는 로그에 기록, 대체 형식/프레임/강제 종료 없음. 시작 및 종료 시 engine period와 format, ACX packet bytes/blockAlign 및 P1/P2 record, 준비/정상 관측/드레인 별도 기록. 단일 실행 32→48→64 계열 순서 각각 8rate×30s, 목표 매핑 산술 24/24 별도 대조 완료. Windows C++ 기능검사 및 PowerShell parser 미실행.
P1/P2 실제 header/bytes/seq/channel/order/terminal 전수 대조, ETW 및 B11/B13/B31, P02~06 공급률/위상/2T/short/max gap/jitter P50/P95/P99/max, T12 및 양 프로세스 자원. P0 source bytes/submit timestamp 보존하되 믹서 대응 증거 없음: T01/T02 NOT_MEASURED. B53+period 및 B56 적립, B55 회수, B54 임시 연장 별도. zero-initial trace reconstruction은 내부 종료 부채로 표시하지 않음. P01 및 실제 H 성공은 독립 실측 판정. 후보의 실제 P0/PCM/CPU 및 H32 합법성 미확인.

## 현장 실행 및 제한
동일 실행기에서 현장 기존 설치 패키지 baseline 8rate capability, 후보 build/sign/install 1회, 후보 capability 8rate, 24조건, 기존 rollback 복구 및 기능 확인. 현재 실제 설치 패키지의 capability는 공유 Golden의 역사적 capability와 구분. 활성 세션 확인은 공개 Core Audio 관측이며 독점 D3 상태를 가장하지 않음. 공유 Golden에는 D3 제어 인터페이스 없음. 예상 rollback 신원/서명/복구 journal 불일치나 실제 활성 세션, cleanup 미확정 시 설치/계속 금지. 안전한 협상 실패는 기록하고 다른 조건 진행. 기존 회복 3초 PCM 기능검사 1회는 복구 검증, 독점 성능 재실측 아님. 기본 출력 및 지속적 형식 쓰기 없음, 복구 후 원래 속성 확인. D: 12GiB 운영 여유 요구(24조건 raw/분할 보관). native 7z -t7z -v400m Full/Review, volume SHA256, 각 조건 manifest. 원자료 비공개. 기존 완료 조건 재사용; 기존 승인/성공 바이너리 보존. Windows SDK/MSVC/WDK/실행은 현장 전 미검증. 실제 계약이 불일치하면 목표 성공 주장하지 않음. 후속 STEP03/Golden 승격/독점 통합 금지.
| Artifact | Fixed commit | Git blob |
|---|---|---|
| Device.cpp product | 98540ef6b512fa67be6d9455a35388505b1fbad6 | f6d5cd0807c110f132a9eb73a85a292d8c25a1fa |
| PcmSH01MatrixTest.cpp | 82240b682c83d7ea068cc85abf1afacbeff7935e | b3d457edabfc574d30f6f4a017c79b7823f1d843 |
| Build_SH01_Contract05ms.ps1 | f74051d3559ffca73e9ef1a187c532d33c640821 | 7b8862a2308a6b36a6869be375e5d82621a21322 |
| Run_SH01_SharedPeriodContractMatrix30.ps1 | f3da021b2fc62a0573ac6e4985a6389856e26eae | d001b66d020dc32d1f178f8bb526718b574c554c |
