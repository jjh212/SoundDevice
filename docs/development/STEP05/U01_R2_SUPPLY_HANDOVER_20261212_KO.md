# Sound Device STEP 05·06·07 공급 안정화 인수인계

2026-12-12 KST · [English](U01_R2_SUPPLY_HANDOVER_20261212.md)

## 현재 상태

제품 대조군은 [1cc792f2](https://github.com/jjh212/SoundDevice/commit/1cc792f2c234e2e0985143571127f1b17b3d6677)이다. 일반 렌더 예약 보정 소스 [e2a0cb67](https://github.com/jjh212/SoundDevice/commit/e2a0cb67ef8c2c6b177a6b716522ea9f932c96d7)는 Windows x64 빌드와 실험실 서명까지 검증했다. 후보 장치 설치와 공급 실측이 남아 있다. 시험 1은 설계자가 생략했다. 최신 현장 결과는 시험 2 **FAIL**, 장치 복구 **HOLD**다. 시험 3과 STEP 08은 대기한다. [빌드 검증](U01_R2_MAPPED_RENDER_ARM_BUILD_RESULT_KO.md) · [서명 검증](U01_R2_MAPPED_RENDER_ARM_LAB_SIGN_RESULT_KO.md) · [53215489 현장 독립 검토](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_AUTONOMOUS_FIELD_REVIEW_KO.md)

## 구현 계약과 제어값

STEP 05·06·07을 통합하여 드라이버 공급의 정확성과 연속성을 확보한다. 독립 P2 소비자가 P1의 PCM, 포맷 메타데이터, 프레임 수, 순서를 전수 일치로 받아야 한다. 지터, 지연, 장기 공급률과 위상, 고부하 공급도 각각 승인 기준을 만족해야 한다. 앱 독점은 실제 협상 포맷을 사용한다. 앱 공유와 Windows 공유는 Sound Device 엔드포인트 기본값을 사용한다. 장치 경로는 받은 PCM을 그대로 공급한다. [전체 구현지시서](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/IMPLEMENTATION_DIRECTIVE_KO.md) · [일정표](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/E02_DEVELOPMENT_SCHEDULE_KO.md) · [STEP 05](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/DIRECTIVE_KO.md) · [STEP 06](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP06/DIRECTIVE_KO.md) · [STEP 07](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP07/DIRECTIVE_KO.md)

| 주파수 kHz | 울트라 | 저지연 | 미디어 | 고음질 |
|---:|---:|---:|---:|---:|
| 44.1 | 48 | 66 | 441 | 4410 |
| 48 | 52 | 72 | 480 | 4800 |
| 88.2 | 96 | 132 | 882 | 8820 |
| 96 | 104 | 144 | 960 | 9600 |
| 176.4 | 191 | 265 | 1764 | 17640 |
| 192 | 208 | 288 | 1920 | 19200 |
| 352.8 | 382 | 529 | 3528 | 35280 |
| 384 | 416 | 576 | 3840 | 38400 |

셀은 패킷당 스테레오 프레임 수다. 48 kHz 기준 프레임에서 `floor((F48 * rate_hz + 24000) / 48000)`을 사용한다. 등록 표현은 스테레오 정수 PCM 16/16, packed 24/24, 32/24, 32/32와 32/32 float이며 주파수별 5개, 총 40개다. A4와 B39가 합쳐서 32개 주파수·모드 매핑을 커버한다. 포맷별 전체 조합 장기 검증 여부는 실측 회차별로 판단한다. 1 ms 선언과 실제 명목 주기 `T = frames / rate_hz`를 구별한다. ABI와 기존 보호 조건을 유지한다. [B39 매트릭스](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE1_NATIVE_FORMAT_MATRIX.csv)

## 실험 결과와 남은 원인

| 증거 | 확인한 결과와 활용 범위 |
|---|---|
| R5.2와 기존 고도화 | `7b933bdb` 성공 이력, `f4aeed9a` C01/C02, `59e20316` C01, `bbb0b60b` B25, `53215489` 후속 고도화 이력을 보존한다. 새 제품 작업의 비교 기준은 위에서 지정한 `1cc792f2`다. |
| R6.4 타이머 전수 | 48 kHz PCM16 스테레오 울트라 52프레임 10초. 예약 11,525, 만료 11,524, 취소 1. 온전한 P1 간격 9,229건 중 105건이 명목+486 μs 초과, 2T 초과 0건. 105건 중 100건에 B58 재예약이 없었다. 긴 간격에서 기한→만료 중앙값 1,092.3 μs, 만료→P1 0.8 μs다. 이 자료로 Windows 내부 원인이나 장기 시험 결과를 확정할 수 없다. |
| 기준 시험 2 | 전체 기준 실행의 A52에서 2T 초과 1건. 선택 6회차 147,306개 간격에서는 2T 초과 0건이며 A72/A480/A4800 P99/최대 지터는 0.5011/0.9531, 0.5929/1.0427, 0.6299/1.1022 ms였다. B05/B12/B25는 각 3초 자료다. 일부 B54는 긴 간격의 후행 P1 뒤에 발생했다. 이 추출본에는 직접 확인할 타이머 arm·만료 시각이 없다. |
| `53215489` 시험 2 | A52의 2T 초과 5건, 공급률 약 47,692.0254 Hz, 드리프트 약 1.162초. A52 PCM 전수 직접 비교는 일치했다. B58 제거만으로는 합격할 수 없다. 예약을 처리 floor 뒤로 미룬 clamp를 같은 형태로 재실행하지 않는다. 복구 시 SYS/INF 복귀가 보고됐으나 엔드포인트 GUID가 `690a…`에서 `372f…`로 바뀌어 원래 라우팅은 미입증이다. |
| 기준 시험 3 | A52 약 172초에서 B31 중단. 직전까지 일치한 프레임 8,256,040개. B50(158769)→B31 953.5 μs, generation 158770 슬롯 미등록. P0는 `ReleaseBuffer` 전이며 B01은 lock 이후다. 생산 지연과 등록 진행 중 상태를 분리할 증거가 부족하다. C-S3-01의 무조건 대기는 기각됐다. |

[R6.4](U01_R2_R64_TIMER_CENSUS_RESULT_KO.md) · [S2 selected timing](U01_R2_S2_SELECTED_TIMING_RESULT_KO.md) · [53215489 현장 독립 검토](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_AUTONOMOUS_FIELD_REVIEW_KO.md) · [기준 3차 결과](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_RESULT_KO.md) · [C-S3-01 타당성 검토](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_C_S3_01_FEASIBILITY_KO.md) · [실험 및 지시서 보관 트리](https://github.com/jjh212/SoundDevice/tree/c2e5962867d50041afd9e66cdfeb541cd6888e55) · [1cc792f2 조사 브랜치](https://github.com/jjh212/SoundDevice/tree/codex/step05-07-supply-1cc792f2)

## 현재 후보와 재사용할 산출물

후보의 제품 diff는 `StreamEngine.cpp`와 `StreamEngine.h` 두 파일이다. 유효한 notify가 있는 정상 렌더 경로에서 기존에 선택한 기한을 `WdfTimerStart` 직전의 상대 대기값으로 다시 계산한다. 기한 경과나 계획 범위 이탈 시 기존 계산 결과를 사용한다. 저지연·미디어·고음질의 8개 주파수와 5개 표현, 총 120개 조합이 대상이다. 울트라 A52, 저프레임 특례, B53, 캡처와 750 μs notify 후 보호 조건은 기존 경로를 따른다. 산술 모델 12,320건을 확인했다. A52 만료 지연, 비울트라 실측 지터, 고부하 B31 해소는 아직 확인되지 않았다. [후보 설계](U01_R2_MAPPED_RENDER_ARM_CANDIDATE_KO.md)

사용자가 WDK 10.0.28000.0과 synthetic trace를 사용하여 Release x64 증분 빌드를 실행했다. 서명 ZIP 13개 항목의 CRC와 SYS/CAT 및 CAT 내 SYS/INF 검증 기록을 확인했다. 최초 스크립트의 CAT 파일 탐지 메시지는 대소문자 검사에서 발생했다. 수정은 [ca163fc1](https://github.com/jjh212/SoundDevice/commit/ca163fc1cf2d74d7a58b1e53d36f3f0ee12da591)에 있다. 서명은 타임스탬프가 없는 실험실 인증서이며 기록상 2026-12-19 01:43:22 KST에 만료된다. 현장에서는 시험 시점의 유효성과 기존 60분 여유 정책을 다시 확인한다. [빌드 검증](U01_R2_MAPPED_RENDER_ARM_BUILD_RESULT_KO.md) · [서명 검증](U01_R2_MAPPED_RENDER_ARM_LAB_SIGN_RESULT_KO.md)

| 산출물 | SHA-256 |
|---|---|
| `SoundDevice_MappedArm_20261212-052504_2c36227a_UnsignedBuild.zip` | `063FBCAAE1413FB211C097EF3DBAC92F95D9E111364CF3E37414AC3E208A75A1` |
| `SoundDevice_MappedArm_20261212-053044_ffc2d863_LabSigned.zip` | `8E685DAB84170867C9CA22A3F85CBF8888B06DD490898F099F12262179B9EF31` |
| `Signed AudioCodec.sys` | `24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8` |
| `AudioCodec.inf` | `0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018` |
| `AudioCodec.cat` | `64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E` |

## 후속 실행 순서

1. 현재 시험 장치의 설치된 SYS/INF, 서비스, 엔드포인트 GUID와 바인딩, 실제 출력 라우팅을 읽기 전용으로 확인한다. 현재 복구 경로로 원래 엔드포인트와 라우팅까지 재현할 수 있는지 검증한다. 이전 복구 점검 스크립트와 러너는 당시 패키지에 고정돼 있다. 최신 패키지 확인 후 현장 명령을 만든다.
2. 현재 후보의 남은 A52 및 고부하 위험을 검토한다. 시험 2 러너를 준비할 때 해당 후보의 SYS/INF/CAT와 복구 패키지, 기존 시험기 신원을 고정한다. 보고용 ValidBits 보정 [d2f5e318](https://github.com/jjh212/SoundDevice/commit/d2f5e3184eab10076b73bcf3d8d474be25cc7f66)를 검토한다. 이 수정은 Ultra 검증 불리언이 포맷 값을 덮어쓰는 문제를 바로잡으며 현장 러너 통합은 남아 있다. 격리, 서명 및 60분 여유, 디스크 여유, 일회용 실행 표식, 정상 복구 조건을 적용한다. 설계자가 Windows에서 실행한다.
3. 시험 2는 별도 물리 출력의 YouTube 재생 및 웹서핑 상태에서 48 kHz PCM16 A52/A72/A480/A4800을 각 180초, B39, C01 2회 및 대조 3회를 기존 지시에 따라 측정한다. P1/P2 전수 비트·메타데이터·순서 일치와 공급 결함 0건, 정상 종료·복구가 필요하다. 공통 지터 P99/최대 ≤ 0.6/1.0 ms, 울트라 ≤ 0.486/0.953 ms, 울트라 절대 공급률 오차 ≤ 9.25 ppm 및 위상 P-P ≤ 4.02 ms를 포함해 기존 모드별 조건을 적용한다. 울트라 T01 P50/P99/최대 한도는 2.04/2.66/3.48 ms, T12는 0.036/0.451/0.758 ms, T02는 2.09/2.78/3.51 ms다.
4. 시험 2 실패 시 원본을 보존하고 원인을 좁힌 뒤 수정 후보로 같은 계약을 적용한다. 시험 2 독립 합격과 검증자의 명시 승인 후에만 같은 바이너리로 시험 3을 진행한다. foobar2000 + oxmuseEngine의 실제 DSD512 처리와 웹서핑을 함께 구동하고 기존 A/B/C 조건을 적용한다.
5. 실험 신원과 결과, 해시, 실패 및 복구 기록은 Git에 남긴다. 원자료는 사용자 시험에서 전달받는다. 자료가 500 MB를 넘으면 분할압축하고 각 볼륨과 복원 파일의 SHA-256을 기록한다.

[2차 필수 관문](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md) · [일괄 수행 지시](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE_KO.md)
