# ASIO A06 — D3 공통 점유 경계 구현 및 T03~T08 통합 시험 완결 지시
[English](A06_OWNERSHIP_AND_INTEGRATED_COMPLETION_DIRECTIVE.md)

2026-12-15 KST · 독립 검증자 · [부분 구현 보고](A06_NATURAL_OBSERVER_AND_OWNERSHIP_AUDIT_KO.md) 851dc5c2f13a35fe76cffb7a3d9d1a0436935fe9 · [기존 A06](A06_INTEGRATED_30S_DIRECTIVE_KO.md).

## 1. 독립 검토
부분 구현 인정, A06 완료 미승인. 기존 지시→제출 1커밋, 시험 코드 3개 및 한영 문서 2개 추가, 기존 제품 소스 변경 없음. 공개 PcmDelivery.cpp blob 1212ba84d60d8a82a8c137ba5d6aecb909b4e87d 691~739행 PcmStartSource/PcmStopSource, StreamEngine.cpp blob 9e3d834c48d0a729a15a66ec621fd1a4b9bf7d47 1020~1050행 Run/Pause/ReleaseHardware 직접 대조: WASAPI 내부 running/consumer 상태와 수명주기 관리만 있고 ASIO 공통 활성 승인/거부 경계가 없다. NativeDriver.cpp 비공개 원본 및 patch 직접 검수 미수행, ASIO 점유 확인 부재는 제출 감사 근거. D3 집행 미구현으로 판단, 실제 동시 활성 및 실패 양상은 미실측. 별도 소비자 선택/관찰기 차단은 제품 점유 집행 아님.
공개 PcmA06Natural30Test.cpp blob a4e6acbf3092e75fe6440f9fa00b6afbeacc9fe5의 supervisor 자연 first P2 시작/30초 구간(1030~1045행), 구간 결과 및 진입 코드 직접 확인: 관찰기 단독 PCM 시작은 T04/T05 다중 앱 실제 준비나 T06 전환 전체를 보증하지 않는다. A06CrossQpcEvidence.py blob f0f1c32dfb197cfd740550d4e8cdcb6b23bb503b 13~69행 single epoch/seq/positive frames 및 non-overlap OPEN 정책 확인. 현 parser는 zero-frame terminal 및 다중 epoch를 그대로 처리하지 못하므로 실제 자료에 맞게 최소 정정 필요. 6개 및 40조건 자체검수는 구현자 보고 범위, Windows 미실측.

## 2. D3 기존 확정 계약의 최소 구현
설계자 확정 D3(첫 정상 활성 API 유지, 후발 API 정상 거부, 해제 후 새 epoch 복귀)의 실제 집행에 필요한 **점유 제어 경계에 한정한 별도 제품 후보 변경**을 승인한다. 기존 SYS/DLL 동결 성공본은 그대로 보존, 기존 WASAPI ABI v1 및 ASIO schema2/control3, PCM 공급 알고리즘, 68f/1ms 및 H=S, R5.2/R3, 기존 WASAPI 내부 독점/공유와 물리 DAC 독립성은 불변. 새 정책이나 설계 변경 승인이 아니다. 변경 범위는 실제 공통 제어·활성/해제 연결과 필수 안전/복구에 한정한다.
- 커널 WASAPI/사용자 ASIO 사이 동일 장치의 권위 있는 원자적 활성 승인/해제 경계 하나를 확보한다. 실제 정상 활성 요청에서 획득, 정상 거부를 API 결과로 전달하고 후발 PCM 공급 금지, 활성 전 실패 롤백, 정상 stop/pause/release 및 오류/프로세스 종료/장치 제거에서 안전한 해제 및 복구. 소유자·세대 식별, 동시 요청 race, stale release, 비정상 종료 및 기존 same-API 동작 보존. ASIO init 예약이나 소비자 연결만으로 활성 점유 판단 금지. 기존 ACX callback/IRQL/lock/lifetime/드레인 계약 보존; 타이밍/오디오 처리 경로에 불필요한 대기/IO 추가 금지. 실제 구현자가 적합한 최소 기술을 선택하고 근거 및 diff 기록. 기존 제품 무관 변경·새 ABI 의미 변경·보안 약화 금지. 범위 밖 설계 변경이 불가피하면 그 사유만 구분 보고한다.
- 기존 WASAPI/ASIO 성공 소스와 바이너리 보존, 변경 부분에 필요한 최소 자체검수와 양방향 소유권/해제 실패 사례 검증을 동일 통합 절차에 포함. 유효 서명/인증서 재사용. 신규 고도화 후보 경쟁이나 A04/A05 전체 재시험 금지. D3 후보 신원 및 기존 소스 diff 기록. 안전/복구 실제 확인 전 위험한 설치 금지.

## 3. 통합 실행 완결
기존 A06 승인 T03~T08 범위 그대로, 각 조건30초, 실제 앱 자연 재생(ASIO 출력 선택 후 원하는 음악/정상 앱 사용), 실제 협상값 자동 취득, 기준 WAV/기대 rate/H/비영 패턴/Enter/타이밍 강제 금지. 시험 전용 렌더 요청기 개입 금지. 다중 앱 준비 완료는 해당 앱들의 실제 route/활성 증거, 교차 거부는 실제 API 요청/결과 및 선점유 연속 공급, 복귀는 해제 후 실제 새 활성 epoch/정상 공급으로 확인. 첫 PCM 또는 QPC 비중첩만으로 모든 조건 PASS 판정 금지. 단일 실행기에서 필요한 설치/등록/관찰 준비 한 번, 기존 앱별 상세 안내, 실제 단계 시작·완료, 안전 복구 후 자동 진행 및 전체 native 7z -v400m full/review/해시 취합. 전환 전후 각 epoch 및 정상 zero-frame terminal을 보존·분리 처리하고 QPC 도메인/제품 신원/실제 route 확인. 양방향 D3 및 타 DAC 독립을 승인된 T03~T08 내에서 관측, 별도 인위 부하/임의 매트릭스 추가 금지.
P01 절대조건 및 기존 P02~06, 앱 지원/원본 접근 OPEN 유지. 관측 불가/미지원은 명시, 실제 제품 결함과 절차 결함 구분. Windows 빌드·실측·통합 결과 보고는 한 번의 실행 및 한영 통합 검증 요청으로 완결. 중간 단계별 별도 검증 요청/재승인/명령 분할 불필요. 실제 안전 미복구 또는 필수 설계자 조치만 즉시 보고. 검증자는 문서만 등록, 제품 직접 수정/빌드/실측하지 않았다.
