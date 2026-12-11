# STEP05·06·07 — U01 R5.2 일반화 및 C06 최소 수정 구현 완료·독립 사전검토 요청
[English](STAGE1_ULTRA_R52_REFINEMENT_RESULT.md)

## 목적함수 및 신원
[고도화 지시서](STAGE1_ULTRA_R52_REFINEMENT_DIRECTIVE_KO.md) @ 9b5c97f895db9c6df5c322c4899b476ac22c641b. 기존 성공 R5.2 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 및 1차 실측 후보 328624d1e6ae041f04bc3368060633b8246ceffa 보존. 연구 branch codex/e02-unified-four-mode-load @ fc0725dbb2c2169a4dd204060da290e3aeaefb8c. 제품/시험기 source f9db0a61f6a49137d9bf96bfddc85d07f9eae78e; [통합 실행기](https://github.com/jjh212/SoundDevice/blob/fc0725dbb2c2169a4dd204060da290e3aeaefb8c/docs/development/STEP05/Run_Integrated_60_180_180.ps1) blob 732a0c19166d2101660f93b53e27a528b8bb65e4. [전체 diff](https://github.com/jjh212/SoundDevice/compare/328624d1e6ae041f04bc3368060633b8246ceffa...fc0725dbb2c2169a4dd204060da290e3aeaefb8c). 제품 개발 branch 기존 제품 소스 변경 없음.

## 구현 결과
|파일|변경|blob|
|---|---|---|
|StreamEngine.cpp|+36/-5|df3415d7b429a86ea05afa921677d39461d350e7|
|StreamEngine.h|+2/-0|ebbc8f4af0f57a3a98fc5626d70dc4625feb4764|
|PcmStep04Test.cpp|+44/-21|39020080957d44d3c49fd900e399be376ce4ba6b|
|Run_Integrated_60_180_180.ps1|+43/-11|732a0c19166d2101660f93b53e27a528b8bb65e4|

U01: CRenderStreamEngine::AllocateRtPackets에서 기존 m_PcmSource.formatValid, 실제 stereo native format, 할당 MDL 유효성, blockAlign과 packet 정렬을 재사용. 8개 rate/5개 representation만 분류. mapped=(52ull*Fs+24000)/48000, frames=packetBytes/blockAlign, period=floor(packetBytes*HNS_PER_SEC/avgBytesPerSec) >=10000. 64bit 곱셈으로 계산; 지원 범위 52*384000+24000 및 최대 ULONG packetBytes*10^7은 uint64 범위. m_R52LowFrameCandidate/m_R52WakeLeadAllowed 2개 bool을 할당 성공 시 갱신, FreeRtPackets에서 기존 detach/configure 후 clear. 기존 Run reset(debt/last notification/floor/due/lead)은 그대로. ScheduleNextPass는 두 cached flag만 읽음. 기존 48k16 48/49/52의 valid allocation 조건에서 lowFrame true, 48 wake lead false, 49/52 true. 타 native 48/49를 추가 연구 예외로 확대하지 않음. 7500 HNS floor,4000 cap,EWMA1/8,debt period/8,callback guard 및 기존 branch53–58 유지. RT 추가 allocation/I/O/wait/copy 없음. 기존 non-Ultra 및 capture scheduling 수식 변경 없음. PcmDelivery/Device/RenderCircuit/consumer/ABI/측정 산출 코드 보존.

정적 자체검수: 실제 소스 조건을 확인하고 동일 정수 매핑 식을 모든 rate×representation×4모드(160조합)로 대조. 40/40 Ultra true, 120/120 non-Ultra false. 32개 rate-mode frame mapping 그대로. 44개 product blob/source map 일치, tester 별도 blob 일치, 39 B matrix 동일. 이 검사는 수식/조건 및 Git 정적 대조이며 컴파일 또는 실제 협상/실시간 측정이 아님.
|rate|Ultra|Low|Media|HQ|
|---:|---:|---:|---:|---:|
|44100|48|66|441|4410|
|48000|52|72|480|4800|
|88200|96|132|882|8820|
|96000|104|144|960|9600|
|176400|191|265|1764|17640|
|192000|208|288|1920|19200|
|352800|382|529|3528|35280|
|384000|416|576|3840|38400|

C06: 기존 runNoCredit, event/packet loop, 4800-frame active cancel 조건, 3 credits, 기존 actual RUNNING status/정확 CancelIoEx, prefix/terminal gate 보존. activeCancel에서만 observer thread를 Start 전 준비(첫 completion 대기); producer는 Start 즉시 기존 wait/packet loop 진입. observer는 first 및 cancelTarget만 소유, 별도 IOCTL status, 실제 RUNNING 1 accepted/published 및 queued2→1, error995/0 bytes 조건 유지. 정상 producer는 observer 종료를 기다리지 않고 제출. Stop 후 join 및 증거 저장, exception_ptr 기록; 예외 시 StopGuard 후 JoinGuard로 정리하고 기존 ControlRequest RAII drain 유지. 파일 기록은 공급 종료 후, no-credit/idle 기존 측정 및 판정 경로 유지. observer 실패를 숨기지 않고 gate 실패. 실제 queued cancel의 타이밍 성공/후속 packet 정상 여부 미검증. in-flight race 증거 아님. PcmDelivery 취소 경로 변경 없음.

## 목표 연결 및 시험 범위
기존 measured CSV의 R6.2 목표와 R2를 독립 비교 필드(UltraR62Goal/Exceeded, UltraR2Observation/Exceeded)로 연결, abs ppm/유한수/무결성/연속성. T01 2.04/2.66/3.48, T12 .036/.451/.758, T02 2.09/2.78/3.51, jitter P99/MAX .486/.953, abs ppm9.25, phase PP4.02, >2T0/exact100%. 기존 R2 정상 기준과 상대 회귀 비교 유지. B3s SHORT_OBSERVATION, 장기 승인 금지. 목표 초과는 측정 결과로 기록하며 기존 안전 종료 기준 및 후속 실행 순서 보존. 기존 Resource.csv 및 R6.2 process CPU2.9893%, WS29433856/private20262912B 비교 참고; 절대 자원 기준 신규 설정 없음.

기존 A4×60s, B39×3s, C01 2×3s, 제어3종, supplement240s, 기본363s/최대 시험480s(안전 종료·빌드·설치·복구 별도). 실패 A52/B01/B20/B24/B28/B32/B35 및 성공 Ultra B05/B06/B12/B16 우선 비교, 나머지 72/480/4800 및 384k max native payload 보존. HQ ppm 미달은 기존 비교 관측만. 기존 진단 및 preflight/manifest/rollback/무부하 증거 그대로. 이전 R6.2 60초 목표의 재현 및 40 표현 장기 성능은 현재 미입증; 1차 통합 단기 확인 이후 추가 검증은 독립 필요성 판단에 따름.

## 자체검수 및 인수
44/44 source map, 제품/시험기 SHA, 39행 matrix, 기존 보정 상수, legacy 조건, observer join/실패 처리, 새 목표 배열 및 잠금 정적 확인. 코드 수정 4파일만. 실제 Windows parser/WDK/C++ compile/sign/install/field 미수행. 최초 일반화만으로 A52 및 모든 rate 성능 해결을 보장하지 않음. branch53–58/clock/debt 근거로 평가, 추가 parameter sweep/프레임 변경 금지. 기존 EOS/in-flight/C08/C09/과거 raw HOLD. runner entry는 unconditional REVIEW HOLD, FieldApproval=false, Stage2/3 잠금. 새 독립 사전 승인 전 실행 금지. 독립 검증자에게 최소 diff·목표·실행 범위 사전검토 요청; 최종 채택/단계 승인 아님.
