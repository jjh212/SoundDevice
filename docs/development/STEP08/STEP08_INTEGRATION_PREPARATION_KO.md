# STEP 08 통합 준비 및 독립 검증요청서

[English](STEP08_INTEGRATION_PREPARATION.md) | 한국어

STEP 08용 R3 일반 x64 SYS와 D3 점유를 결합한 비공개 ASIO v1.1.0 x64 DLL을 빌드하고 신원을 고정했다. 공유 정책은 별도 판정 대기다. 이번 제출은 두 바이너리와 통합 선행 조건의 독립 검증을 요청한다. SH03의 48kHz float32 stereo, H=S=32f, 30초 단일 진단에서 P01과 기본 기능 복구가 통과했다. 해당 진단은 공급 정책 변경이나 동일 시험 반복 없이 종료했다. [후속 구현지시서](https://github.com/jjh212/SoundDevice/blob/76113824bb9c2c11d15877992cb8f3cc95c1383b/docs/development/STEP08/SH03_POST_FIELD_IMPLEMENTATION_DIRECTIVE.md) · [SH03 독립 검증](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md)

## 고정 소스와 바이너리

| 구성 | 고정 신원 | STEP 08 적용 범위 |
|---|---|---|
| WASAPI R3 커널 기준 | 제품 `40c1af2506a141348081195d11a6f4a7741f7967`, 서명 SYS `43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10` | 독점 0.5ms H32 8/8조건 증거 인수. |
| 보호 WASAPI 1ms 기준 | 제품 `05fd22f02a3ed4922431f785ab950bbd4ac005dc`, 서명 SYS `95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8` | 독점 H64/H128/H256 8주파수 합계 24/24 증거 인수. 해당 바이너리의 결과다. |
| 앱 직접 선택 공유 및 Windows 기본 출력 공유 | 제품 `3f0e864c160ef55df78dc6bc2cd0c86dd001ec16`, 서명 SYS `5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC` | 공통 패키지의 두 모드 승인을 각각 보존. DJMAX 앱 경로 68f 180초, YouTube/Chrome 기본 경로 68f 15초 단일 epoch 성공. 두 시험 모두 기존 시험용 requester 조건을 포함했다. |
| 보호 ASIO v1.0.0 DLL | `9DF26707C31F923F94EA6AE88DED001CDA502C298BB5847745E9A5CF36585FF6` | 해당 DLL의 A04/A05 증거를 인수하고 기존 바이너리 기준 보존. |
| 이번에 준비한 R3 일반 SYS | 위 R3 원본 소스, 무서명 SYS `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542` | 비계측 컴파일·링크 및 오프라인 D3 정책 모델 확인. 런타임 미측정. |
| 이번에 준비한 ASIO v1.1.0 및 D3 DLL | 무서명 DLL `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD` | 비공개 통합 입력 목록 SHA-256 `7CA522FB57987495D1340E188188446280F6821EF7A18AC1CA01DD41FEF3ECDD`. 오프라인 검사 7개 통과. 런타임 미측정. |

증거 JSON에 실제 SYS/INF/CAT, 기존 ASIO DLL·소스 해시, 새 빌드와 테스트 해시 및 현장 증거 폴더 `D:\SoundDeviceLab\STEP08_D3_IntegrationPrepare_20261216-165324`를 고정했다. 비공개 소스와 패치 내용, SDK, DLL은 실험실 경로에 보존했다. R3 소스는 위 고정 리비전에서 확인할 수 있다. [빌드·테스트 신원](STEP08_INTEGRATION_PREPARATION_EVIDENCE.json) · [승인 기준 관리대장](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/CAPTURE_MODE_GOLDEN_REGISTRY_KO.md) · [독점 알고리즘 동결](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/EXCLUSIVE_ALGORITHM_GOLDEN_FREEZE_KO.md)

## 공통 빌드 및 소스 범위

- **커널.** R3 소스의 Git blob 66개 원본을 검증하고 `SdpcmSyntheticTrace=false` 및 무서명으로 Release x64를 빌드했다. 컴파일·링크 로그와 Release·패키지 SYS의 해시 일치를 확인했다. 기존 D3 모델은 수명주기·오래된 토큰·취소·오프라인·토큰 소진 및 직렬화한 두 스레드 경합 1,000회를 통과했다. 공개 PCM 계약 헤더는 R3, 보호 68f, H32 기준과 SH03에서 동일 blob `4635c4f17110a094595bc2a0a93dab2aa759f5d4`다. SH03 전용 타이밍 이벤트는 진단 소스에 보존했다.
- **ASIO.** 44.1kHz/29f는 rc.4 예방 예약과 T/4, 192kHz/128f는 rc.2 부채 시에만 선행예약과 T/8, 384kHz/256f는 rc.4 부채 시에만 선행예약과 T/8을 적용했다. 48kHz/32f와 88.2kHz/59f를 포함한 나머지는 기준 T/8로 유지했다. 기존 D3 점유 수명주기를 비공개 DLL 소스에 결합하고 R3 커널의 엔드포인트·획득 제어와 대조했다. rc.4 대비 변경 범위는 정책 선택, D3 병합 및 시험 코드 두 파일이다. schema 2/control 3 전송과 버퍼 계약을 보존했다. [ASIO 채택 정책](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md) · [기존 D3 구현 근거](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A06_D3_CANDIDATE_IMPLEMENTATION_KO.md)
- **자체검수.** Release x64 DLL의 오프라인 검사 7개가 통과했다. 정책 검사는 대표 32조건과 실제 주파수·프레임 쌍 32,768개를 대조했다. 기존 직접 공급 시험이 승인 최소값 미만의 입력에서도 시작 성공을 기대해 실패했다. 시험을 수정해 해당 20개 입력의 거부와 유효 60개 입력의 전량 일치를 확인했다. 두 바이너리의 AMD64 PE 신원을 확인했다. ASIO 빌드에는 C4324, C4996, LNK4104 경고가 남았다. 이 조합으로 서명·드라이버 설치·ASIO 등록·실제 재생은 진행하지 않았다.

## 준비한 조합의 잔여 독립 검증

| 범위 | 재사용 근거와 필요한 확인 |
|---|---|
| A06-03 ASIO 실제 앱 단독 재생 | A05 A-T01 독립 exact 기준과 A-T02 foobar2000 실제 라우팅·44.1kHz/128f H=S·정상 종료를 인수한다. A-T02는 독립 P1 원본 전량과 일치하는 P0 근거가 없다. 새 DLL의 실제 활성, 협상된 rate/format/H, P1→P2 전수 일치 및 연속성을 자연 재생에서 확인한다. [A05 결과](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A05_30S_INTEGRATED_RESULT_KO.md) |
| A06-04 WASAPI 독점 선점 | 실제 WASAPI 독점 활성과 선점 P01을 확인한다. 동일 QPC에서 실제 후발 ASIO start와 lease 거부를 기록하고 후발 PCM 미게시를 확인한다. 과거 T03은 WASAPI 단독 앱의 경로를 관측했고 실제 독점 개설은 미확인이었다. [A06-04](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A06_04_KO.md) · [T03 독립 검토 범위](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A06_T03_R2A_INDEPENDENT_REVIEW_HS_AUDIT_KO.md) |
| A06-05 ASIO 선점 | 실제 ASIO lease 및 epoch, 후발 WASAPI 독점 요청과 명시적 거부, 동일 선점 소유자·epoch의 연속 PCM 일치, 후발 PCM 미게시를 확인한다. [A06-05](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A06_05_KO.md) |
| A06-06 해제와 새 epoch | A06-04/05에서 실제 앱의 해제·복귀 근거를 확보하면 해당 방향에 재사용한다. 미확인 방향에서는 정상 해제와 새 owner/generation/epoch, 실제 H=S, 이전 PCM 혼입 없는 전량 일치를 확인한다. 양방향이 필요하면 독립 조건으로 진행한다. [A06-06](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A06_06_KO.md) |
| 일반 빌드 런타임 및 STEP 08 호환성 | 선정 패키지의 실제 장치·DLL 신원을 확인한다. 지원 일반 앱의 비보호 콘텐츠를 대상으로 앱 직접 선택과 기본 출력 상속, 실제 협상 포맷 전환, 정상 terminal과 새 epoch를 확인한다. 기존 Stable180의 12 epoch·11 전환은 해당 바이너리의 호환성 증거로 인수한다. 복구 뒤 실제 앱 라우팅과 독점 우선순위를 기본 장치 역할·포맷·기본 PCM 복구와 별개로 확인한다. [SH03 복구 범위](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md) · [Stable180 독립 검수](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/STEP08/T01_STABLE180_INDEPENDENT_REVIEW_T02_DIRECTIVE_KO.md) |

모드별 기존 증거를 재사용하고 선정 바이너리에서 변경이 영향을 주는 경계만 추가 확인한다. 승인되는 잔여 A06 실측은 기존 30초 단일 조건 방식을 적용한다. P01은 관측된 P1→P2 전체 레코드 및 정상 종료로 판정한다. P02–P06은 비교 지표로 기록하고 T01·T02에는 대응하는 P0가 필요하다.

## 공유 정책 판정과 다음 인계

공유 H32 승격은 독립 판정에 올린다. SH01의 8조건 성공은 여러 빌드의 누적 근거다. SH02는 PCM 전량 일치 8/8, P01 PASS 5건·HOLD 3건으로 기록됐고 SH03은 48kHz/32f 단일 진단을 확인했다. 현재 근거만으로 일반 통합 패키지의 공유 H32 승격까지 입증하기 어렵다. 승격을 보류하면 기존 68f 공유 기준의 시험 배포 적용 여부를 설계자에게 판정 요청한다. 보호 68f는 두 모드의 근거를 따로 보관한다. R3의 장치 최소 주기 선언은 0.5ms이고 승인된 68f 공유 패키지는 1ms다. 이번 R3 조합이 승인된 68f 협상을 보존한다는 실측 근거는 없다. 공유 H32 진단 소스와 68f 기준 소스에는 R3의 D3 커널 점유 경로가 없으므로 커널 전체를 교체할 수 없다.

준비한 SYS·DLL의 신원, 승인 ASIO 정책 선택 및 기존 D3 수명주기 재사용, 남은 현장 검증 순서와 공유 정책을 독립 검토해 주십시오. 이 판정 후 단일 STEP 08 패키지와 STEP 09 패키징으로 진행한다. [증거 목록](STEP08_INTEGRATION_PREPARATION_EVIDENCE.json)
