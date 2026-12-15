# 독점 취득 알고리즘 Golden 동결 및 독립 버전 관리
[English](EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE.md) · [ASIO 종결](ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md) · [WASAPI 독점 동결](ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE_KO.md)

2026-12-16 KST · 설계자 승인: 두 독점모드의 알고리즘 Golden 지정 및 독립 버전 관리. 세부 미실측 H 시험은 추후, 공유모드 설계 논의 우선. 기준 1979aca049ac4cd2aa56060ee4b64d88102e5932.

## 현행 알고리즘 Golden
|모드|독립 알고리즘 버전|동결 정책|성공 증거|
|---|---|---|---|
|ASIO|v1.1.0|rc.1 29조건, rc.2 1조건, rc.4 2조건의 채택 정책|누적 P01 32/32, 종료 debt0|
|WASAPI-EX|v1.0.0|A06-02-R3 H32 및 기존 H64/128/256 성공 경로 보호|누적 P01 32/32, 종료 debt0|

ASIO는 승인된 고도화에 따라 MINOR 상승. WASAPI-EX는 기존 승인 알고리즘의 변경이 없으므로 v1.0.0 유지. 알고리즘 Golden은 선택 정책과 성공 소스·증거의 동결 기준이며 단일 신규 DLL/SYS 또는 배포본의 실측/서명 승인과 별개.

## 공통 계약
48kHz 32f 최소 기준, Hmin=round-half-up(32*Fs/48000). 실제 협상된 H를 S=H로 무변형 취득·공급, 고정32f 또는 대표 시험 프레임만 허용하는 계약 아님. 실제 지원은 API/장치 협상에 따름. 최소 매핑 29/32/59/64/118/128/235/256f (44.1/48/88.2/96/176.4/192/352.8/384kHz). 대표 실측은 32/64/128/256f@48k의 비례 매핑 32조건씩. 48k H=S=48f 등 중간 H의 세부 정상 공급 실측은 추후; 과거 ASIO C07 H48/S68은 해당 S=H 성공 근거 아님. WASAPI R3 0.5ms 계약 및 실제 H32 PCM32 stereo/two-slot/<1ms 적용 범위, 기존 1ms 성공 경로와 다른 실제 H의 검증 여부를 구분한다.

## 동결 신원
ASIO v1.1.0: [채택 정책표 및 rc.1~6 현장 DLL 해시](ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md). 44.1k/29 rc.4 preventive500us+T/4, 192k/128 rc.2 debtOnly500us+T/8, 384k/256 rc.4 debtOnly500us+T/8; 나머지 baseline T/8. rc.4 전체 DLL을 그대로 채택하지 않음(48k/32,88.2k/59 baseline 복원). 기존 ASIO v1.0.0 DLL SHA256 9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6는 역사적 바이너리 Golden/복귀 기준으로 보존. 최종 v1.1.0 단일 DLL 통합 및 신원 확인 OPEN.
WASAPI-EX v1.0.0: R3 제품 40c1af2506a141348081195d11a6f4a7741f7967, SYS 43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10, 기존 1ms 24조건 SYS 95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8. R3 실제 generation/refill defer, 안전 floor 및 부채 분리/회수/제한적 선행 예약 보호. [독립 판정과 실제 범위](ASIO/A06_02_R3_H32_INDEPENDENT_REVIEW_FREEZE_KO.md). 단일 SYS 전수 실측 및 다른 H 실측 OPEN. 각 모드의 서로 다른 성공 바이너리 합산 근거를 단일 후보 전수 실측으로 표기하지 않는다.

## 관리 규칙 및 다음 작업
독립 MAJOR.MINOR.PATCH 관리, 변경 후보 rc.N, 승인된 알고리즘 변경 시에만 버전 상승. 기존 성공 신원/실패 이력 보존. 공통 코드 변경으로 타 모드 자동 승격 금지. 제품 소스 수정, 신규 빌드/태그/서명/설치/시험 없음. 현장 해시 및 제출 원자료의 검수 범위/접근 제한은 기존 독립 기록 인수. P01 절대 관문, P02~06 비교 측정 기준 유지. 세부 실측/최종 바이너리 통합/A06-03~06은 후속 승인. 공유 Golden WASAPI-SH v1.0.0, WIN-SH v1.0.0 및 68f 성공본 유지; 공유모드 신규 설계 논의 착수.
