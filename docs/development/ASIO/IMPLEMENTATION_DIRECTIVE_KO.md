# DSDPCM Sound Device — ASIO 전체 구현지시서
[English](IMPLEMENTATION_DIRECTIVE.md)

## 2026-12-15 설계자 최종 개정 — 현행 적용 규범 (아래 역사적 규범보다 우선)
**목적함수: WASAPI 독점모드와 ASIO 모드에서 실제 호스트가 제공하는 H 프레임 PCM을 S=H 계약으로 무변형·무손실·정상 연속 공급한다. 공급 안정성을 우선하고 취득·전달 지연과 자원 비용을 최소화하며, 동일 Sound Device의 D3 선점유·후발 정상 거부·해제 후 새 epoch 복귀를 검증한다.**

[개정 일정표](SCHEDULE_KO.md) · [A06 개정 지시](A06_KO.md) · [최초 착수 A06-01](A06_01_KO.md).
이번 승인 범위는 WASAPI 독점 S=H 수정 및 WASAPI 독점/ASIO 검증만이다. 종전 T03~T08 복합 통합 및 전 모드 감사/공유 개발 지시를 취소한다. T03은 기존 자료로 보존; A06은 승인된 독점 공급 개편으로 재구성한다. 기존 STEP08 공유 관련 잔여는 폐기하지 않고 별도 OPEN/범위 외로 둔다. 다음 단계 자동 시행이 아니라 현재 단계01 착수, 후속 단계는 독립 검증 후 순차 진행. 아래 과거 시간/68f/Enter/통합/상태 표현은 역사 기록이며 본 개정이 우선한다.
## 공통 고정 조건
- 공유모드 2종은 기존 S=68f(48kHz 기준, 실제 rate round-half-up 매핑) 계약 및 기존 성공 코드 보존. 이번 공유모드 재구성 개발·단독 시험 금지. 미검증 공유 경로는 기존 STEP08 OPEN으로 유지한다.
- WASAPI 독점 및 ASIO S=H. H는 실제 호스트가 완료하여 전달한 블록의 계약상 프레임 수; 앱 전체 버퍼 용량, 엔진 period, ACX packet 및 P2 record를 자동으로 동일시하지 않는다. 실제 API/협상과 P1/P2를 연결하여 확인한다. 종료 시 실제 유효 tail은 원래 길이로 보존하고 임의 패딩/삭제/무음 삽입 금지. H/포맷 변경 시 실제 epoch를 보존한다. 고정 H/rate/WAV/패턴/Enter/재생 시각 강제 금지.
- WASAPI ABI v1, ACX 1ms 선언, 실제 PCM 포맷/채널/바이트, ASIO schema2/control3, adaptive R5.2/R3, 기존 WASAPI 내부 독점>공유 및 타 물리 DAC 독립성, D3 공통 점유 제어 보존. SDK/비공개 소스 공개 및 보호 콘텐츠/보안 우회 금지.
- P01: 실제 활성 epoch의 전체 P1→P2 정확 일치 100%, 변형·누락·중복·역순·비정상 공급 중단 0. 정상 소스 종료와 전환은 별도 기록, 원인 불명은 OPEN/HOLD. P02 클럭/위상, P03 간격/2T, P04 지터, P05 T01/T12/T02, P06 CPU/메모리 전수 기록·비교(실제 H/rate 기준, P0 미확인은 OPEN). 별도 수치 합격 관문 없음. 실제 API 요청/결과, 포맷·H/S·QPC·epoch·원본/공급 시퀀스 증거; 관측기 선택/설정 화면만으로 실제 점유 또는 독점을 입증하지 않는다.
- 각 실측 30초, 한 번에 한 조건, 한 명령으로 해당 조건의 필요한 준비·증분 빌드/서명/설치·등록·관측·복구·자료 취합. 교차 시험에서는 두 앱이 필요한 조건이므로 정확한 순서와 거부 결과를 안내하되 타이밍 강제 없음. 첫 정상 활성 후 필요한 후발 요청을 실제 확인하고 30초 정상 공급을 관측; 거부 실패도 그대로 기록. 다른 조건의 설정을 요구하지 않는다. 기존 유효 서명·바이너리·시험·원자료 재사용. ASIO 단독 기존 성과가 변경 영향 없이 유효하면 재실행하지 않는다.
- 실행 명령 전에 해당 조건의 실제 앱/메뉴/출력/독점 설정, 정상 재생·정지 순서, 자동 측정 시작·경과·완료, 복구 및 제출 파일 위치를 구체적으로 안내. 이미 올바른 설정 반복 요구 금지. 추가 인위 부하, 후보 경쟁, 불필요한 검문/중간 승인/명령 분할 금지. 실제 안전/복구 조건 유지, 정상 자체복구 후 계속. 실패도 보존, native7z -t7z -v400m 및 SHA256, 한영 고정 GitHub 결과 요청. 다음 단계는 해당 단계 검증 결과에 따라 검증자가 지시한다.


---

## 이전 이력 / Historical record

2026-12-14 KST. 설계자 결정: WASAPI T02까지 통과한 상태에서 ASIO 개발 브랜치를 분기하고 ASIO가 동일 검증 수준에 도달한 후 T03부터 통합 시험한다.
[헌법](../../../AGENTS_KO.md) · [기존 전체 구현지시서](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [일정표](SCHEDULE_KO.md) · [기존 STEP08](../STEP08/DIRECTIVE_KO.md)

## 1. 목적함수 및 인수 기준
**ASIO 호스트가 재생하는 PCM을 직접 취득하여 독립 소비 프로그램 및 DSDPCM Sound Engine/Processor에 무변형·최저지연으로 공급한다.** 정확성 및 정상 공급 연속성 절대조건; 공급 안정성 우선, 지연·자원 최소화.
- 개발 브랜치 codex/asio-development; 분기/독립 승인 SHA `9f7131eda2214f4363cbfca97d1bb505ce8322cd`.
- WASAPI 성공 제품 `3f0e864c160ef55df78dc6bc2cd0c86dd001ec16`; SYS SHA256 `5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC`. T01(YouTube 공유), T02(DJMAX 앱 공유) 정상 공급 PASS 공식 계승. [T02 실측](../STEP08/T02_REQUESTER_PREPARATION180_FIELD_RESULT_KO.md), [독립 승인](../STEP08/T02_68F180_INDEPENDENT_REVIEW_T03_DIRECTIVE_KO.md). T02 48kHz68f 180초, 9,833,888f exact, 2T 초과0. T01/T02 포맷 전환 등 미검증 잔여는 별도 OPEN 유지.
- 기존 WASAPI 소스, 실험, 서명, 복구, 공개 소비 ABI v1 동결 기준 유지. 이전 T03 착수 승인은 실행 순서만 보류; ASIO 추격 PASS 후 T03~T08 재개.

## 2. 설계 계약
호스트가 직접 선택하는 Native ASIO 가상 렌더 드라이버 → 완료된 호스트 출력 버퍼의 실제 PCM(P1) → 무손실 공급 → 독립 소비자가 읽을 수 있는 PCM(P2). Windows Audio Engine/WASAPI를 경유하는 래퍼, 물리 DAC 출력, 가상 마이크, DSP·SRC·게인·DSD 변조, 신규 제품 UX 금지. 실제 PCM 지원 범위만 주장한다.
- ASIO 드라이버는 호스트 내부 사용자 모드 DLL/COM 등록 모델을 우선 검토; x64 우선. 실제 인터페이스, bitness, 수명·등록, 채널별 버퍼, 콜백 및 outputReady 지원을 SDK로 확인. 다른 구조가 목적에 유리하면 근거 제시. 단순 로드 성공은 PCM PASS 아님.
- 기존 product/e02/audio/Acx/Samples/Shared/PcmContract.h(v1, Record 96B), Common/PcmDelivery.h/.cpp, consumer/PcmClient.h(Direct I/O/IOCP, DevicePath, acx_packet 연속성)를 활용한다. 커널 전용 PcmPublish/ACX 필드를 ASIO에서 직접 호출할 수 있다고 가정하지 않는다. 공통화 가능한 계약/측정/소비 로직 재사용, 실제 연결(별도 사용자 모드 transport/adapter 또는 최소 확장) 및 ACL/소유권을 A01에서 설계. 기존 ABI 의미/경로를 묵시 변경하지 않으며 변경 불가피 시 설계자 승인. 소비자는 비공개 Processor/Engine에 의존하지 않는다.
- ASIO planar와 소비 interleaved의 차이는 채널별 원본 바이트 재배열만으로 해결 가능한지 입증한다. 정수/float, endian, 유효 비트 위치/패딩을 명확히 기록. 수치 변환/양자화 금지. 표현이 계약으로 무손실 보존 불가능하면 미지원 또는 설계 승인 대상. PCM 우선; DSD/native DSD/DoP 전달 구현을 임의 추가하지 않는다.
- 기존 48kHz 기준68f FIX, 실제 rate에서 floor(rate*68/48000+0.5) 매핑 유지. ASIO host buffer size, callback cadence, P1 취득 블록, P2 공급 단위를 별도 기록. getBufferSize(min/max/preferred/granularity)와 createBuffers의 실제 협상 존중. 68f 지원을 가정하지 않는다. 필요한 무손실 reblocking의 잔여/종료 처리와 추가 지연 실측; 원본 누락/삽입/패딩·가짜 시각·강제 timer 변경 금지. 호스트 제약으로 계약 충돌 시 실제 근거와 대안 제시 후 설계자 결정. 기존 ACX 1ms 선언 유지; ASIO에 WASAPI 선언을 복제하지 않는다.
- 단일 소비자/단일 활성 소스/epoch 계약 유지, 동시 소스 혼입 금지. ASIO와 WASAPI의 동일 제품 점유·경합·거부·해제·복귀를 검증. 기존 WASAPI 독점>공유 정책 유지. ASIO와 WASAPI 독점 간 상대 우선순위는 아직 미확정; A01에서 대안 비교 후 설계자 결정, 임의 선점 금지. 서로 다른 물리 엔드포인트의 독립성 보존.

## 3. 측정 및 합격
P0 실제 기준 데이터/시각이 있을 때만 T01(P0→P1), T02(P0→P2) 지연 산출(시험 ID T01/T02와 구분). P1은 호스트가 출력 버퍼 쓰기를 완료해 드라이버가 유효 소유권을 확보한 실제 시점; P2는 독립 소비자가 읽을 수 있는 실제 관측. host callback 호출 순간을 쓰기 완료로 가정하지 않는다. 공통 QPC, ASIO sample position, buffer generation, 실제 포맷, 원본 PCM과 시퀀스 보존.
P01: P1→P2 전체 시퀀스 exact 100%, 변형·누락·중복·역순 및 비정상 중단0. 기준 호스트가 있으면 P0→P1도 전수 비교. 실제 앱 원본 미확인은 별도. P02 클럭/위상, P03 간격/2T, P04 지터, P05 T01/T12/T02, P06 CPU/메모리 전수 측정·비교. P02~P06 신규 수치 합격 관문 금지. 68f/host period 등 서로 다른 기준으로 계산한 2T를 구분. 제품/호스트/소비자 부하 귀속 기록. 명목 buffer latency를 실측 지연으로 대체 금지.
실제 지원 PCM bit-depth/rate, 정상 시작·정지·재개·reset·오류·종료, 포맷 전환 epoch 및 디지털 팝·틱 귀속은 기존 STEP08 규범을 적용. 미지원/미검증 구분. 기존 8주파수×180초 검증은 ASIO 실제 지원률과 동일 성능 계약에 적용하며 유효한 A04/A05 자료 재사용. 사용자 임의 전환에 고정 타이밍·횟수 강제 금지.
A-T01 독립 ASIO 호스트 정상 취득, A-T02 실제 ASIO 앱 직접 지정 정상 공급 각 180초. 기존 YouTube/DJMAX가 ASIO를 지원한다고 가정하지 않는다. 실제 지원 호스트 선정은 A01. ASIO 추격 PASS 후 T03~T08 동일 통합 제품으로 수행(기존 WASAPI 앱/목적 유지 + 지원 ASIO 대응 및 교차 경합 검증). 기존 PASS의 불필요한 반복 금지, 변경 영향 회귀만 검증.

## 4. 라이선스·배포·작업 규범
Steinberg 공식 [개발자 페이지](https://www.steinberg.net/developers/), [SDK 2.3.5 발표(2026-12-10)](https://forums.steinberg.net/t/asio-2-3-5-sdk-released/1048398), [독점 라이선스 FAQ](https://forums.steinberg.net/t/asio-sdk-proprietary-licensing-faq/1044024), [Microsoft ASIO 참고 구현](https://github.com/microsoft/low-latency-audio) 확인일 2026-12-14. SDK는 GPLv3/독점 라이선스 선택형; 제품/저장소 라이선스 및 배포 조건 적합성 확인·설계 승인 전 SDK 소스 도입/재배포 금지. Microsoft 참고 코드의 라이선스는 ASIO SDK 권리를 부여하지 않는다. SDK 버전·해시·조항·상표 표시·별도 라이선스 절차 및 비용을 A01에서 기록한다. 현재 사용권 승인/비용 확정 아님. SDK 의존물 공개 여부를 실제 권리로 판단한다.
실험은 정상 공개 API 및 비보호 PCM, 격리 Windows 환경에서 진행. 기존 서명 재사용 가능 여부 확인; 무단 서명/보안 설정 변경 금지. ASIO 등록/제거는 제품 소유 키만 변경, 기존 WASAPI/타 ASIO 보존, 충돌/복구 검증. 사용자 모드 DLL과 커널 드라이버 서명 요구를 분리한다.
기존 단일 실행/자동 준비, 설계자 설정 시간 제한 없음, 준비 후 Enter 180초, 재생 타이밍 요구 금지. 자체 복구 후 계속, 별도 승인 분절·일회성 잠금 금지. 7-Zip native 7z, PCM 로컬 보존, 공개 비음원 원자료 및 SHA 기록. 한영 고정 링크로 보고. [일정표](SCHEDULE_KO.md) 및 해당 STEP 지시서 적용. 기존 브랜치와 승인 문서 역사 보존. 신규 코드/실측/ASIO PASS는 아직 없음.

## 리듬게임 및 장치 계약 추가 — 2026-12-14
[장치 표시·ASIO 단일 점유·리듬게임 시간축 검증 규범](RHYTHM_GAME_CONTRACT_KO.md)을 적용한다. DJMAX 64f/EZ2ON 32f/128f 사용자 사례를 실제 협상과 분리하고, A01 설계·A04 계측·A05 실제 지원 앱 검증에 반영한다. 기존 WASAPI 68f FIX와 P01 절대조건 보존. ASIO↔WASAPI 선점 정책 및 ASIO 공급 버퍼 변경은 A01 설계자 결정 대상이다.

## ASIO 개발 목적 정정 — 2026-12-14
[정정된 장치·리듬게임 계약](RHYTHM_GAME_CONTRACT_KO.md)의 최종 정정 규범을 적용한다. 호환성 확대가 목적이며 기존 68f 공급 기준과 P01을 보존한다. 32/64f 최소 버퍼 경쟁은 현재 개발의 필수 범위에서 제외한다. 32f 사용자 싱크 제보를 PCM/클럭 오류 증거로 사용하지 않는다. 실제 지원 호스트 버퍼만 필요한 범위에서 검증한다. 기존 T02 인수와 A05 이후 T03 재개는 유지한다.

## 설계자 결정 확인 — 2026-12-14 (최신)
설계자가 D2 ASIO 독립 취득·공급 구조 및 D3 ASIO↔WASAPI 첫 활성 점유 유지 정책을 이미 확정했다고 명시하였다. 재승인 요청을 철회하고 두 결정의 상태를 확정으로 정정한다. 이전 문서의 미확정 표기보다 본 정정이 우선한다. D2: native x64 ASIO DLL과 별도 transport/schema 및 독립 소비 adapter, 기존 WASAPI ABI v1 보존. D3: 동일 제품의 첫 정상 활성 API 유지, 후발 API 정상 거부, 해제 후 재개 및 새 epoch; 기존 WASAPI 내부 독점/공유 정책과 타 DAC 독립성 보존. 실제 집행에 필요한 최소 제어 변경은 근거를 확인하며 기존 SYS 변경 자체가 승인된 것은 아니다. A02/A03 독립 경로 및 A06 통합 검증 순서 유지.
D1은 미결(설계자 설명 요청). 공식 Steinberg FAQ https://forums.steinberg.net/t/asio-sdk-proprietary-licensing-faq/1044024 를 2026-12-14 재확인: 개인 계약 가능, 표준 신청/계약/다운로드/갱신/개발자/제품/판매단위/매출 수수료 없음; 계약 처리 중 내부 개발 가능, 외부 배포 전 양측 서명 필요, 계약 주체 단위 다제품 적용, 법인 변경 시 사전 연락. SDK 자체 재배포 제한, 실제 계약/상표 지침 우선. 2.3.5 최신 계약 원문/SDK 해시 및 자체 코드 공개 범위는 미확인. D1 결정과 적용 권리 확인만 A02 착수 전 잔여 사항. 32/64/68/72f 비교 시험 및 기존 68f 공급 기준 유지. 제품 코드 변경 및 실측 없음.

## A01 최종 설계 승인 및 A02 착수 — 2026-12-14 KST
설계자 확정: "DSDPCM은 Proprietary 라이선스를 채택". D1 Proprietary, D2 독립 ASIO 취득·공급 구조, D3 ASIO/WASAPI 선점유 유지 정책 모두 확정. A01 설계 PASS, A02 착수 승인. 이전 HOLD 및 미결 표기보다 본 결정 우선. 라이선스 선택 승인과 계약 체결/실제 사용권 검증은 구분한다.
- A02 첫 작업으로 공식 Steinberg SDK 2.3.5 원본, SHA256, 최신 계약/사용 지침과 적용 권리 확보·확인. 적법한 내부 개발 허용 범위에서 진행하며 양측 계약 서명 대기만으로 내부 개발을 중단하지 않는다. 실제 권리 확인 전 SDK 소스 반입·사용 금지. SDK 원본/권리 제한 코드 및 미허용 산출물 공개 금지; 외부 배포는 계약 체결 및 배포 권리 확인 후. 개인 계약 신청/서명은 설계자 본인 수행 사항; 구현자가 신청 양식 및 공식 경로를 준비하고 필수 조치만 요청. 계약 체결 완료로 표시하지 않는다. 공식 원본 접근 불가 또는 권리 불명확 시 원인과 적법한 대안을 보고하며 SDK 비의존 작업은 계속한다.
- Native x64 in-proc DLL/COM, DSDPCM (Sound-Device), 초기 stereo PCM32LE, 실제 호스트와 SDK에 따른 버퍼 완료 소유권(P1), prefill/terminal tail, callback/position/QPC, 정상 생성·시작·정지·재시작·해제 검증. 실제 32/64/68/72f 후보를 A04에서 시험할 수 있게 설계; 강제 협상/미지원값 PASS 금지. 기존 WASAPI 및 ASIO P2 68f 기준 유지. P1 원본 보존과 독립 transport 연결 인터페이스 준비; A03에서 P1→P2 전수 검증.
- 기존 WASAPI 성공 소스·SYS·ABI v1 불변. A02/A03 독립 경로 우선, A06 전 승인된 점유 정책 실제 집행. 기존 SYS 변경의 포괄 승인 없음. 기존 헌법, 복구·서명·증거 규범 유지. 단일 실행/설정 시간 제한 없음, 불필요한 승인 관문 추가 금지.
- 결과는 한영 문서와 고정 SHA로 제출. A02 실제 Windows 빌드/호스트 로드/P1 소유권 및 PCM 증거, 실패·OPEN 포함. 이번 승인 자체는 제품 변경, 라이선스 체결, 실측 또는 성능 PASS가 아니다.

## 설계자 변경 결정 — 2026-12-15
[ASIO A04 — 48kHz 기준 H64/S64 비례 매핑 및 실측 구현지시서](A04_H64_S64_DIRECTIVE_KO.md)를 적용한다. ASIO만 48kHz 기준 64f, 그 외 rate 비례증감(round-half-up); 이전 ASIO S68/대표 H68 목표보다 우선한다. C03 알고리즘 및 기존 WASAPI 68f 정책 보존. 추가 후보군 탐색 종결 유지. 실측 및 A04 독립 승인 대기.

## 최신 ASIO 설계 변경 — 2026-12-15
[직접 공급 S=H FIX 지시서](A04_SH_DIRECT_SUPPLY_DIRECTIVE_KO.md)가 이전 고정 S64 정책보다 우선한다. 48k 64f는 대표 기준이며 실제 공급은 협상 H와 동일. WASAPI 직접 공급은 추후 별도 검증, 현재 성공본/ABI 불변.
