# STEP05·06·07 — R5.2 클럭 회복 보존형 공급 안정성 재고도화 실험설계서
[English](U01_R2_STAGE2_CLOCK_RECOVERY_EFFICIENCY_EXPERIMENT_DESIGN.md) | 한국어

2026-12-12 KST. 설계자 요청에 따른 실험설계 등록이며 별도 중간 승인 관문을 신설하지 않는다. [일괄 수행 지시](U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md)와 [2차 필수 관문](U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md)의 기술·안전 계약 유지. 1차 생략, 2차 FAIL/HOLD, 3차 금지, STEP08 대기.

## 1. 목적함수와 가설
기존 무손실·최저지연을 보존하면서 공급 지연의 발생량을 줄이고, 지연된 공급의 안전한 회복 능력을 유지한다. 타이머 호출 횟수 감소 자체는 목적이 아니다. 정확성, 연속성, 클럭, 지터, 지연, 종료 및 복구 모두 평가한다.
- H1: 실제 처리 보호와 선행 wake 예약을 분리해야 R5.2 보정 여유가 유지된다. 실패한 clamp를 제거하면 이번 회귀의 직접 코드 요소가 사라진다. 단일 비통제 run으로 수치 회복 보장 불가.
- H2: RT 예약 경로에서 반복되는 불변 포맷 조회와 주기/반주기 나눗셈을 사전 계산으로 대체하면 예약 경로의 실행 비용을 감소시킬 수 있다. 이것이 OS wake 지연의 주원인이라는 증거는 없고, 개선량은 미확정이다.
- H3: 기존 C02는 이미 결정한 deadline을 실제 arm 시점에서 상대시간으로 환산한다. B25 단기 개선 관측은 보존할 근거이나 재현·장기 효과 미확정이다.
- H4: P1 공급 불연속과 P2 수신 스케줄링 지연은 서로 다른 경계다. B31 미등록 generation과 HQ 지터를 위 가설로 해결했다고 가정하지 않는다. 기존 자료로 별도 원인 분리 후 근거가 있는 최소 수정만 단일 후보에 포함.

## 2. 기준 및 실패 사례
|역할|고정 SHA/자료|
|---|---|
|R5.2 기술 동결|[7b933bdb](https://github.com/jjh212/SoundDevice/commit/7b933bdb447f37055ef82d9d49b01ed0c0976ecb)|
|U01-R2 통합 동결|[1cc792f2](https://github.com/jjh212/SoundDevice/commit/1cc792f2c234e2e0985143571127f1b17b3d6677)|
|C01 원복/C02 유지|59e20316c12804b7e0e7493292f246f359afcd5c|
|작업 출발점: B25 포함, clamp 이전|[bbb0b60b](https://github.com/jjh212/SoundDevice/commit/bbb0b60bc1d60e93c238fde41edabfee7b4367fa)|
|실패 후보 동결|[53215489](https://github.com/jjh212/SoundDevice/commit/532154898b0440741345ec999798a68a61e8526c)|
|기존 측정기|f9db0a61f6a49137d9bf96bfddc85d07f9eae78e, EXE SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041|
|기록|[실패 및 해시 정정](U01_R2_STAGE2_AUTONOMOUS_FIELD_RESULT_KO.md), [기존 저부하](U01_R2_STABILITY_LOW_LOAD_RESULT_KO.md), [R5.2](R52_CLOCK_RESULT_KO.md), [R6.2](R62_RECEIVER_RESULT_KO.md), [R6.4](R64_TIMELINE_RESULT_KO.md), [고부하 최초 실패 경계](STAGE3_U01_R2_SUPPLY_ROOT_CAUSE_KO.md)|

A52 최초 저부하→직전→이번: >2T 1→1→5, P99 jitter .480067→.484167→.491967ms, max 1.109167→1.277467→1.331867ms, phase PP 4.4598→8.956033→1173.9099ms. 이번 B56 5770.323ms−B55 4607.8261ms=1162.4969ms vs drift1162.3496ms. R4의 장기 공급률 저하와 유사. 원인 관련 강한 증거이지 모든 wake 지연의 인과 증명은 아니다. B25 gap1→0/192002.843064Hz 단기, A4800 jitter P99 .6403→.7741ms. 이전 보고의 B01 등 9개 Ultra 단기 공급률 저하 및 B31 이력 유지.

## 3. 단일 후보 설계
|ID|소스·기술|구현 및 보존 조건|검증|
|---|---|---|---|
|E01|StreamEngine.cpp ScheduleNextPass 및 s_EvtStreamPassCallback|bbb0b60b 기준에서 clamp 없음. 선행 wake와 실제 callback floor 분리, cap4000HNS, EWMA1/8, floor7500HNS, B53/54/55/56/57/58 의미와 T/8 회수 불변. 첫 RUN/capture/legacy48 예외 보존.|실패 후보와 diff, 기존 보호 수식 대조, A52 및 B Ultra rate/drift/phase/debt/continuity|
|E02|StreamEngine.cpp/.h, GetBytesPerSecond 및 ScheduleNextPass 반복 불변 연산|검증된 render format/packet 확정 시 bytes/sec, period=floor(packetBytes*10^7/bytes/sec), halfPeriod=ceil(packetBytes*10^7/(2*bytes/sec)), floor 및 repay 상한을 동일 정수식으로 사전 계산할 후보. 최초 준비·실패·FreeRtPackets·재할당·format/epoch 전이 및 pause/resume 경계 감사. cache 불변성과 유효성 입증 불가 시 해당 항목은 원래 계산 유지. Capture/비정상 경로 fallback 원형 유지. 명목 절대 deadline의 전체 누적 byte→HNS 곱셈 후 나눗셈은 유지(반올림된 period 반복 합산 금지). B25 align 조회도 동등한 검증된 값 사용 가능할 때만 캐시. 추가 RT lock/alloc/I/O/wait/copy 금지.|40 표현/32 매핑 및 legacy 예외, 정수 경계/overflow/reset/lifecycle 동일 산출, source diff 및 실제 컴파일 결과. 호출/나눗셈 감소의 정적 근거와 실제 timing/resource 비교 분리. 컴파일러 최적화 감안, CPU 절감량 사전 단정 금지.|
|E03|C02 절대 target 환산|기존 A72/A480/A4800 및 B25 범위 유지, B25만 768000B/s·1152B·align4, 96k32 충돌 제외. 최초 RUN/Ultra/다른 포맷 확대 금지. arm 지연값을 명목 주기에 누적하지 않음.|A72/A480/A4800/B25 실제 지터/연속성/클럭/지연. B25 3s는 screen이지 장기 승인 아님.|
|E04|PcmDelivery.cpp PcmSubmit/PcmPublish/PcmDiagTimer, gLock, ACX notify, 기존 PcmClient/IOCP|기존 자료에서 P0 pre-release, B02 실제 등록, B30/B31, B50, B53~58, P1/P2 시간을 구분. synthetic 슬롯 비교 및 ETW 호출이 락 안에 있다는 소스 확인만으로 병목 확정 금지. 기존 진단/측정 정의·payload·로그 유지, 락 제거/로그 샘플링 변경/별도 계측 개발 금지. 입증된 불필요한 중복 비용만 수명주기/권한/slot 원자성 보존 근거와 함께 제거; 근거 부족이면 수정 없음.|기존 자료의 실패 창 및 정상 대조, exact prefix, credits, fault/control. B31 부재만으로 고부하 해결 판정 금지.|
|E05|HQ 경로(100ms) 및 공통 비울트라|A4800의 명목 QPC 대비 P1 간격/phase, B53/54/55, T12 및 자원 기록 분리. E02/E03 효과 검증, Ultra 보상 무단 확대 금지. 관측 근거 없는 별도 HQ 정책 수정 금지.|P99≤.6ms/max≤1ms, 기존 R2 전체 목표. A480 정상 경로도 회귀 금지.|

E02는 구체적인 신규 최적화 가설이며 아직 구현 전이다. E04/E05는 근거에 따른 선별 항목이지 강제 코드 변경 수를 채우기 위한 항목이 아니다. G01~05/B12/B25 각각 변경 위치·근거·잔여 한계를 결과에 연결한다. 기존 gLock의 권한/소유권 및 실제 P1→P2 direct copy1, completion 밖 락 계약, 7 credits NORMAL/Pro Audio, ABI·frame·1ms·40표현/32매핑 보존. R6.4 P2 지연 약87%는 Ready→switch-in 관측(인과 미확정). HIGH/CPU 인위 부하/전원 변경/late 허용/무음·stale 삽입/무근거 floor·lead·debt·timeout 조정 금지. 이전 C-S3-01 기각 유지; C-S3-02 in-flight 근거 및 안전성 없으면 미적용.

## 4. 기존 2차 실험계약 그대로
|시험|환경 및 범위|신호 시간|
|---|---|---:|
|A52 Ultra|48k PCM16 stereo exclusive/event, YouTube 별도 DAC + 웹서핑|180s|
|A72 LowLatency|동일|180s|
|A480 Media|동일|180s|
|A4800 HQ|동일|180s|
|B39+C01 2회|기존 고정 B39 및 C01 restart, 동일 부하|123s|
|기존 controls 3|의도한 cancel/no-credit 등 기존 exact-prefix/terminal 계약|보완 전체 상한180s에 포함|

정상 45개, 제어3, 총 명목 정상신호843초; A4 720초 및 B/C 전체 벽시계 보완 상한180초(신호 포함). 기존 runner matrix/controls/순서·측정기 EXE 불변. 새로운 실험군/반복 빌드/원복만 확인하는 별도 시험 없음. 신규 통합 후보 단일 증분 빌드·기존 인증서·동일 산출물. 실제 사용자 부하 기록, 비통제 단일 run 차이는 인과 보장 아님. 안전한 정상 시험은 기존 계약대로 완료, 필수 안전 중단 발생 시 후속 미실행 HOLD. 1차 재실행 금지.

## 5. 합격 목표 (기존 수치 유지)
|항목|Ultra A52 및 동일 Ultra 시간/ppm 목표|L72|M480|HQ4800|
|---|---|---|---|---|
|T01 P50/P99/MAX ms|2.04/2.66/3.48|3.1/3.5/4.1|20.1/20.5/21.1|200.1/200.5/201.1|
|T12 P50/P99/MAX ms|.036/.451/.758|.10/.50/1.0|.10/.50/1.0|.10/.50/1.0|
|T02 P50/P99/MAX ms|2.09/2.78/3.51|3.2/4.0/5.1|20.2/21.0/22.1|200.2/201.0/202.1|
|Jitter P99/MAX ms|.486/.953|.6/1.0|.6/1.0|.6/1.0|
|Abs ppm|9.25|20|5|5|
|Phase P-P ms|4.02|6|2|2|

R6.2 및 R2/F04 기존 기준 병기, 변경/완화 없음. 공통 exact100%, 변형/누락/추가/중복/역순/정상 FAULT/timeout/late/B31/공급중단/>2T/디지털 결함/ETW loss/malformed0, 정상 종료·복구. B39 3초 screen은 정상 협상/정확성/연속성 필수, Ultra 시간/ppm 목표 관측·미달 표기, 장기 성능 증명 아님. 모든 기존 필수 관문 적용, 기존 C02~04/실제 EOS/in-flight/C08/C09의 미입증 항목을 임의 PASS로 바꾸지 않는다. 목표가 미달이면 2차 HOLD/FAIL, 3차 금지. CPU/메모리 실제 동일 조건 비교, 임의 절대 예산 설정 없음.

## 6. 원인 분석 및 자체검수
기존 Trials/Clock/Timing/P0/P2_observations/Boundary/Resources/Results/terminal/manifest 활용. 명목 주기 T, P1 gap>2T, abs rate ppm, nominal phase PP, B56 추가−B55 회수와 drift 비교(비울트라 B53의 주기 포함 별도 산술), B54 extension은 부채와 동일시하지 않음, B57/58 해석. P0 pre-ReleaseBuffer는 등록 시각 아님. P1→P2가 정상인 gap을 수신기로 오인 금지. B01은 락 획득 및 synthetic 관측 뒤이므로 부재=callback 미호출 아님. 정상 trace window와 오류 flush의 실제 범위 확인. 정확성이 보장된 범위에서 existing raw 비교, 부족한 OS wake/dispatch/lock 정보는 미확정으로 표기, 신규 측정기·임의 실험 추가 금지.
빌드 전 동일 44개 제품 source map, 변경 파일 diff 및 캐시 유효성/정수 산술 대조, ABI와 tester hash, 기존 정상 및 control gate 보존 확인. 동일 입력에서 E02 산술 결과 동일성은 정적 검증으로, 타이밍 개선은 실측으로만 판정. 실패한 clamp 후보와 원본 동결 유지. 효과 분리는 코드 경계/기존 비교로 한정; 통합 1회에서 E01/E02 개별 인과 추정 금지.

## 7. 안전 복구 및 산출물
직전 종료는 oem104.inf/정확 SYS·INF/Running이지만 endpoint GUID 변경으로 RECOVERY_HOLD. 이를 정상 복구로 승격하지 않는다. 이전 검사(oem73.inf)를 현재값으로 재사용 금지. 기존 기록 및 현장 실행 직전 읽기 전용 신원 확인으로 실제 adapter/SYS/INF/CAT/published INF/live endpoint/라우팅 기준을 확정하고, 이미 staging된 유효 동일 signer 복구 패키지 재사용 가능성 우선 검토. 기존 패키지 동등성/서명/DriverStore/원래 endpoint 복구 조건 유지, endpoint 이름만 같다고 PASS 금지. 직전 GUID 회귀의 SetupAPI/기존 설치 기록으로 원인을 확인하고 안전한 복구 경로가 입증되지 않으면 설치만 HOLD; 소스/빌드 가능 작업 계속. 기존 7일 signer 0E68E3B06A37FF62454387597B7BB463242015CB, 60분 여유, 12GiB, 격리 및 관리자 권한/신뢰 확인, 신규 발급·강제 제거·boot/trust 변경·개인키 export 금지. 예전 HOLD 불변, 새 실행 전 실제 baseline과 복구 계약 신원 고정, 기존 복구 성공 기준 완화 금지. 
실험 설계, 실제 소스/runner SHA/diff, build log/binlog, signed/unsigned SYS/INF/CAT/EXE, 모든 원시 지표/manifest, ZIP 및 분할본의 실제 길이·SHA256, 결함 및 미실행, 복구 전후 신원과 결과를 보존. 원본은 공개 저장소에 민감정보 포함 상태로 올리지 않는다. Git에 결과·파생 CSV·해시 인덱스와 실제 업로드 가능한 산출물을 등록하고 대용량/권한 제한으로 미등록된 원본을 명시한다. 분할본은 실제 바이트 재해시 및 복원 ZIP·manifest 검증 후 등록, 수기 전사 오류 방지. 실험 완료 후 검증자 전달 제목과 고정 커밋 링크를 복사 가능하게 제공한다.
현재 설계만 등록; 신규 소스/빌드/실측/복구 준비 완료 주장 없음. E02 효과, B31/HQ 근본 원인, endpoint 복구는 미입증. 2차 전체 합격 및 검증자의 명시 승인 전 동일 바이너리 3차 진행 금지.
