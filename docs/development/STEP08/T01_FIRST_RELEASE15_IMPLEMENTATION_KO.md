# STEP08 — SingleHost 정상 공급 복구용 최초 release 후보 구현
[English](T01_FIRST_RELEASE15_IMPLEMENTATION.md)

2026-12-13 KST. [개정 구현지시](T01_STARTUP_OWNERSHIP15_INDEPENDENT_DIRECTIVE_KO.md) 6128d06ef55b17818e75beb1a722a5a61e0b5622. 목적: 실제 Windows 공유 최종 PCM의 정상 무손실 공급 및 포맷 전환. T01 미완료/T02 보류.

## 구현
SingleHost 성공 제품 692245fc303cdd19f46dd5c038520330d9c33d12을 기반으로 실패 진단 추가분을 제거했다. 기존 이력은 유지하며 강제 초기화하지 않았다. 이전 대기 상태의 미반영 후보 c7c35b5707c60a03b807ec30d63c2b93baf27f71은 사용하지 않는다.
SingleHost 대비 제품 변경은 PcmDelivery.cpp/.h 두 파일뿐이다. StreamEngine.cpp/.h, RenderCircuit.cpp 및 MaxStreams=1, 스케줄러, 1ms 선언, 포맷, 기존 P1/P2 전달 계약과 보호 로직 보존. 기존 성공 pre-RUN raw1→gen0 등록 본문 동일. 기존 44.1/48/88.2/96/176.4/192/352.8/384kHz 매핑 62/68/125/136/250/272/500/544f 유지.
최초 release 가설: 새 두 슬롯 할당 후 실제 RUN 중 최초 성공 등록이 generation1이고 gen0 등록이 없는 경우에만, 현재/next=0, gen1 full valid, fault/EOS/protection 없음, SourceValid 및 단일 online source 조건에서 첫 미제출 render interval을 별도로 처리한다. Active consumer이면 StateArmed/accepted_records=0 및 동일 또는 미선택 source 조건도 요구. 기존 renderer 진행과 동일하게 nextPacket=1, PCM slot0을 읽거나 발행하지 않음. 이후 실제 generation1부터 기존 경로 그대로 공급. 최초 publish에서 일회성 상태를 닫고 pause/stop에서도 닫음. 이미 등록된 gen0, 실패 submission, 후속 누락, wrap, EOS, 보호 상태에는 기존 검사 유지. ARM 지연, slot 강제 등록, fault clear, 자체 합성/분할/재믹싱 없음.
이것은 미등록 interval과 실제 release 구분을 위한 제한된 후보이다. **slot0이 실제로 유효한 PCM이 아니었다는 사실은 아직 입증되지 않았다.** B32/SourceDiag13 및 실제 최초 acx_packet을 반드시 함께 검토. B32를 단순 성공 또는 전체 PCM 무손실 증거로 취급하지 않는다. 유효 PCM 누락이면 채택하지 않는다. 정상 P01 epoch/최종 믹서/전환 판정은 기존과 같이 별도 실제 근거 필요. 기존 관측기에는 kind13 수용 및 initial_unsubmitted_intervals 기록만 추가. 기존 ARM 억제/복귀, marker 및 P1/P2 검증 유지. KS preprocess 및 추가 startup 진단 제거. 미파싱 KS 요청 완전 해석은 선행 조건으로 삼지 않음. Chrome 기여/최종 mixer는 기존 계측으로 가능한 범위 확인하되 session/marker만으로 확증 금지.

## 자체검수
SingleHost 대비 제품2개, 관측기1개만 변경. Git blob 비교: StreamEngine.cpp 9e3d834c48d0a729a15a66ec621fd1a4b9bf7d47, .h 7f2660379b429da658ee73b9bce802a7f0b3b459, RenderCircuit.cpp 5e75359152752a38c2819e3388620c898ca8b1b1 동일. PcmSubmit initialPrime 이후 기존 등록 본문과 PcmPublish 기존 B30/B31 이후 전체 본문 일치. 빌드 manifest44/44 일치(P01 기준 변경6개). Linux g++17로 복사한 initialUnsubmitted predicate 및 one-shot 상태의 독립 모형 23 case PASS(8개 프레임 크기, 15개 거부 조건, 반복 차단). 실제 커널/PCM/동시성 시험이나 전체 소스 빌드가 아니다. Windows 빌드/서명/실측/독점 회귀 미수행.

## 실행 신원
- 제품/관측기 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16. PcmDelivery.cpp 1212ba84d60d8a82a8c137ba5d6aecb909b4e87d, .h 5a905d6262b23f082433ef73bc3e45f246f1e5fd, observer ad6bd504164c9af353403f0cae7e0319af7907e6.
- 기존 SingleHost build helper의 source pin 변경: 18bdc9266b2d18f540c3d37ce057d82d6862f995/blob af70f23e9d19a55659554df58853f64b77bf7ec5.
- [단일 실행기](https://github.com/jjh212/SoundDevice/blob/9916293433e666177b7b0adb05932b49db33860d/docs/development/STEP08/Run_STEP08_T01_FirstRelease15.ps1) 9916293433e666177b7b0adb05932b49db33860d/blob a441826b26c023527fb55aafea1732ea1939141e. 기존 증분 캐시 및 인증서 사용, 새 인증서 없음. 기존 6단계, 자유 주파수 선택, 자동 준비, Enter 이후15초, ESC, 복구, 7z 유지. D:\SoundDeviceLab\STEP08_T01_FirstRelease15. 이전 자료 불변. 실측은 동일 실패 반복이 아닌 실제 공급 경로 수정의 검증. 선택 주파수 매핑, B32/최초 release, P1/P2, 정상 공급 및 실제 전환과 최종 혼합 확인. 공급 전환 해결 후180초 및 호환성 검증. 중간 승인 요청 없음.
