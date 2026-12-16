# Sound Device 목적함수·일정·진행상황 점검

2026-12-16 KST 기준 검증자 브리핑. 공식 일정은 2026-12-16 승인 항목을 기준으로 하고, 진행 상태는 원격 Git의 고정 증거를 대조했다.

## 목적함수

Windows 재생 PCM을 드라이버에서 취득해 Sound Engine과 Sound Processor에 원본 그대로 안정적으로 전달한다. 시험 경계에서 PCM 비트와 프레임 순서를 보존하고 누락·중복 없이 전달하며 정상 종료를 확인한다. ASIO, WASAPI 독점, WASAPI 앱 공유, Windows 기본 공유에 48 kHz 기준 32f를 주파수 비례로 적용한다. 안정적으로 처리할 수 있으면 호스트의 실제 공급량 (H)와 전달량 (S)를 일치시킨다. 더 낮은 목표 주기를 탐색하지 않는다. 총 지연은 별도 계측 항목이다.

독점에서 안정성이 부족하면 앱과 더 큰 주기로 먼저 재협상한다. 협상이 불가하고 실제 (H) 패킷을 무손실로 취득할 수 있으면 온전한 패킷을 가변 배수 (k)로 묶어 (S=kH)로 전달한다. 공유는 연결 시 적응형 시험으로 요청할 주기를 정하고 실제 공급 (H)를 받아 (S=H)를 적용한다. 연결 요청부터 실제 H/S 확정까지 100ms를 목표로 한다. PCM 공급을 시작한 뒤의 적응 판단 및 첫 제어 변경 시점은 따로 기록한다.

[공식 목적함수](https://github.com/jjh212/SoundDevice/blob/c6f89f7f8bdcc221feb096f86b9253e37f37545d/README_KO.md#목적함수-및-우선순위) · [전체 구현지시서](https://github.com/jjh212/SoundDevice/blob/c6f89f7f8bdcc221feb096f86b9253e37f37545d/docs/IMPLEMENTATION_DIRECTIVE_KO.md)

## 일정과 확인 상태

| 단계 | 범위 | 원격 Git에서 확인한 상태 |
| --- | --- | --- |
| STEP 01–04 | 기준 소스, 드라이버 직접 취득 P1, 공개 PCM 전달 P2 | 기존 직접 취득과 독립 수신의 승인 근거를 계승한다. |
| STEP 05–07 | 무손실, 포맷·수명주기, 부하·복구 | 기존 시험 증거를 계승한다. 실패와 적용 범위도 보존한다. |
| STEP 08 | 최종 통합과 실제 앱 호환성 | 진행 중. SH03 48 kHz float32 stereo 32f 30초 P01은 통과했다. 최종 통합 신원, A06-03~06, 일반 빌드 실제 라우팅과 포맷 전환 근거가 남아 있다. |
| STEP 09 | 시험 배포 패키지 확정 | 최종 x64 시험 서명 패키지와 독립 수신기, 설치·제거 절차 및 해시 확정이 남아 있다. |
| STEP 10 | 시험 릴리스와 독립 판정 | 같은 패키지로 설치·재생·무손실 전송·정상 종료·제거를 확인하고 내려받을 수 있는 GitHub 시험 릴리스와 검증 근거를 고정한다. 완료 근거는 확인되지 않았다. |

12시간은 기존 WASAPI 작업 예산이다. 12월 16일 KST 시험 릴리스와 독립 검증은 설계자 목표다. 실제 소요 또는 남은 시간은 확인되지 않았다. 기존 상세표의 일부 대기 표기와 최신 승인 항목 사이에 시차가 있어 실제 진행은 고정 증거를 따른다. 정식 EV·WHCP는 별도 배포 일정이다.

[공식 일정](https://github.com/jjh212/SoundDevice/blob/c6f89f7f8bdcc221feb096f86b9253e37f37545d/docs/E02_DEVELOPMENT_SCHEDULE_KO.md) · [SH03 독립 판정](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md) · [A06 현장 준비](https://github.com/jjh212/SoundDevice/blob/0d0e7aff65a1985f9281af9372a9c9dcab66445b/docs/development/STEP08/STEP08_A06_FIELD_PREPARATION_KO.md)

## 현재 병목과 검증 우선순위

- 기존 여덟 주파수 근거는 ASIO 8/8, WASAPI 독점 8/8, 공통 공유 엔진 누적 8/8이다. Windows 기본 공유는 공통 엔진 근거를 계승한다. 해당 앱 경로 단독의 여덟 주파수 결과는 현재 검토한 Git에서 확인되지 않았다. 최종 패키지 판정은 해당 패키지의 신원과 통합 증거에 근거한다. [모드별 8주파수 근거](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md)
- 적응형 공급은 32f 근거 인수, 변수 정리, 후보 구현, 비교 실측 순으로 추적한다. 현재 소스 검증이 끝난 후보의 범위는 (S=H)에서 (T/x) 회수량과 선행 예약 조절이다. 독점 재협상, 가변 묶음, 공유 초기 유도값 선택과 100ms 목표 실측은 별도 근거가 필요하다. [3단계 독립 검증](https://github.com/jjh212/SoundDevice/blob/ed402122340627fc07252d5a814cac8c58e3f996/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE3_INDEPENDENT_REVIEW.md)
- 4단계 WASAPI 독점 후보는 설치 뒤 D3에서 Devices=1, Online=0으로 재생 전 중단됐다. 후보 P01과 안정성은 미측정이다. 기존 바인딩·기본 출력·포맷·복구 합성 PCM은 확인됐고 복구 후 실제 앱 라우팅·우선권 확인은 남았다. WPR 진단 실행기는 설치 직전 재확인과 추적 종료·손실 증거 보완으로 HOLD다. Online=0의 원인은 미확정이다. [독점 재실행 독립 판정](https://github.com/jjh212/SoundDevice/blob/f861cd81943ca89aa11ed5d74be745d2473c811c/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D3_RETRY_INDEPENDENT_REVIEW.md) · [WPR 독립 판정](https://github.com/jjh212/SoundDevice/blob/546cf871dd35063b0001c6be15ab0876332431ec/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_INDEPENDENT_REVIEW_KO.md)
- 검증 우선순위는 공식 일정대로 고정 정책의 최종 통합 후보를 확인하고, A06·실제 앱·라우팅·포맷의 필요한 현장 검증을 거쳐 STEP 09와 STEP 10을 닫는 것이다. 적응형 연구는 공식 일정에서 시험 배포와 병행한다. [승인된 제품 일정](https://github.com/jjh212/SoundDevice/blob/c6f89f7f8bdcc221feb096f86b9253e37f37545d/docs/E02_DEVELOPMENT_SCHEDULE_KO.md)

## English summary

Sound Device is at STEP 08 integration. The product objective is lossless, continuous PCM delivery from Windows capture to the independent consumer. The four modes retain the 48 kHz 32-frame proportional target, follow the period actually supplied by the host, and prioritize stability. Exclusive modes try a larger negotiated host period first and may group complete host packets when renegotiation is unavailable and lossless acquisition remains possible. Shared modes use the connection trial to select a request and match delivery to the supplied period. The 100 ms target covers connection-period selection. Runtime adaptive decisions and first changes are recorded independently.

Prior capture and mode evidence carries forward. Final integration identity, actual runtime, application routing and A06 ownership cases remain open before STEP 09 test packaging and STEP 10 release verification. The adaptive exclusive trial stopped before playback at the D3 online check. Candidate P01 remains unmeasured, the WPR diagnostic remains on hold for corrections, and the approved schedule places adaptive research in parallel with the test-release path.
