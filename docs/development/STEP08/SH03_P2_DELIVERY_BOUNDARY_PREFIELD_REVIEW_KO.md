# SH03 — P2 전달 경계 진단 현장 실행 전 독립 검수

[English](SH03_P2_DELIVERY_BOUNDARY_PREFIELD_REVIEW.md) · 2026-12-16 KST

**판정 — 고정 소스·실행기 검수 PASS. 승인된 격리 Windows 시험 호스트에서 48 kHz float32 stereo, H=S=32f, 정상 재생 30초 단일 진단 진행 승인.** 실제 드라이버 빌드·서명·설치, SH03 실측 P01, 경계별 성능 및 실제 복구 판정은 현장 증거 대기다. 설계자는 구현자 보고서의 고정 실행 명령을 사용한다. [SH03 지시서](https://github.com/jjh212/SoundDevice/blob/d64e6c736bd0ad1fa8d218361290e67dcf264f7f/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_DIRECTIVE_KO.md) · [구현자 보고서 및 현장 명령](https://github.com/jjh212/SoundDevice/blob/94d6364cf44c8d261cea8f39ebf12cfe83cd5717/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_RESULT_KO.md#설계자-현장-실행-명령)

## 소스 및 관측 경계

- 기준 `277573779fe0a0fab1560ccfd28f4319241c65ad` → 제품 `738b55692537c565b2b4f29f31c242e8235dc2e9`는 1커밋, 제품 파일 3개 변경이다. `StreamEngine.cpp`, `RenderCircuit.cpp`, `PcmClient.h`, `PcmContract.h`, 드라이버 프로젝트의 Git blob이 각각 동일하다. FIFO 공통화와 48 kHz/32f의 선행예약·회수 상한 T/8, 88.2 kHz/59f 회수 상한 T/4, 공개 PCM ABI가 보존됐고 미채택 384 kHz 확대가 유입되지 않았다. [제품 diff](https://github.com/jjh212/SoundDevice/compare/277573779fe0a0fab1560ccfd28f4319241c65ad...738b55692537c565b2b4f29f31c242e8235dc2e9)
- 진단 빌드는 성공 공급 레코드에 한해 `WdfRequestCompleteWithInformation` 호출 직전 QPC를 저장한다. 완료 호출 및 기존 소유권 장부 처리 이후 세션·레코드·QPC만 시험 ETW에 기록한다. 사용자 P2는 기존 `GetQueuedCompletionStatus` 성공 반환 직후 QPC다. 시험기는 P2 원본의 세션이 Caps와 일치하는지 확인하고 ETW 표식을 같은 세션·레코드에 대응한다. WDF 호출 직전→IOCP 반환 직후 구간에는 프레임워크 완료·큐 대기·수신 스레드 스케줄링이 포함된다. 이 구간의 내부 원인 귀속과 계측이 전체 실행에 미친 영향은 OPEN이다. [완료 호출 소스](https://github.com/jjh212/SoundDevice/blob/738b55692537c565b2b4f29f31c242e8235dc2e9/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L184-L203) · [기존 사용자 P2](https://github.com/jjh212/SoundDevice/blob/738b55692537c565b2b4f29f31c242e8235dc2e9/product/e02/consumer/PcmClient.h#L226-L245)
- 과거 보고의 48 kHz/32f P2-only `>2T` 901·1,652·1,133건은 제출 집계의 산술 관계를 대조했다. 기존 소스에는 이번 pre-WDF 표식이 없음을 확인했다. 과거 로컬 원본 CSV는 이 검수자가 직접 재해시·재추출한 자료가 아니므로 개별 수치는 구현자 보고 범위로 유지한다. [과거 자료 분석](https://github.com/jjh212/SoundDevice/blob/94d6364cf44c8d261cea8f39ebf12cfe83cd5717/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_RESULT_KO.md#기존-실측-분석)

## 단일 조건, 복구 및 오프라인 검증

- 실행기 `089c1fb8fd9e52c17c2ef9142aea90e49564ea09`와 blob `96b58388840585df984f6eacaf7e1b20c7a013e8`를 대조했다. 고정 SH02 시험기 blob `cdffc1c9c3610293012941ca2003b8a17c03c41c`의 PCM 검증, 7 credits, Pro Audio MMCSS NORMAL을 재사용한다. 실행기는 48 kHz·H=S=32f 한 셀만 선택하며 시험기는 실제 Float32 stereo, 시작·종료 H, 실제 ACX S, 30초 관측창과 정상 종료를 검사한다. [고정 실행기](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Run_SH03_Diagnostic.ps1)
- 기존 서명자 검증, 정확한 롤백 패키지와 장치 신원 확인, 업데이트 전 복구 저널 저장, 활성 세션 확인, 완료·실패 시 복구 및 기존 PCM 기능 확인의 연결을 정적으로 검토했다. 장치 상태와 실제 복구는 현장 증거로 판정한다. 짧은 기존 복구 PCM 확인은 후보의 추가 실험 조건에 포함되지 않는다. [설치·복구 경로](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Run_SH03_Diagnostic.ps1#L475-L552)
- 실제 제출 분석기를 Windows PowerShell 5.1에서 독립 합성 fixture로 실행했다. 전량 대응 사례에서 인접 쌍 3개와 `>2T` 분류(완료 호출 전·후·복합 각각 1개)를 재현했다. 표식 누락 사례에서는 누락 3개, `PARTIAL`, 인접 대응 쌍 0개를 재현했다. 실행기의 종료 코드 0 또는 `PARTIAL`은 원인분리나 P01 PASS를 뜻하지 않는다. 대응 쌍이 없거나 증거가 불충분하면 촬영 범위와 관측 한계를 기록한다. 기존 합격 기준 유지. [분석기](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Measure_SH03_Boundaries.ps1)

현장 제출물에는 같은 패키지 신원, 정상 재생 조건, P01 일치·연속성·정상 종료, 별도 종료 내부 부채, 경계 대응률·인접 쌍 수·ETW 유실, 복구 결과와 Full/Review 볼륨 해시를 포함한다. P0 근거가 없는 T01/T02는 `NOT_MEASURED`다. 이번 판정으로 스케줄러 변경이나 공유 골든 승격을 승인하지 않는다.
