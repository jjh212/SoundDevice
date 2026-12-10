# E03 — PCM 취득 실험계획 (72 frames 시작)
[English](PLAN.md) | 한국어

2026-12-10 KST. 설계자 구현지시서의 최종 정정: 72→68→64→60→56→52→48→44→... 양수 범위에서 4 frames 하향, 최초 비통과 종료. 최초 지시 인수 05c52902 이후 E01 제외 기록 0eb4f81a906d85bd6f6bbac9994ce18afd1416aa를 실제 인수. E01 제외 확정, E02 정상 구현/기록/장치 보존, E04~E07 작업 금지. 원본 Cableloom 58f72a6abc0aec3672561c4c81c6618344f64643, MIT 및 원본 고지 보존. B000 E03 3.32초 원본 빌드 PASS 재사용, 원본 재빌드 금지.

## 소스 근거
[adapter.cpp](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/adapter.cpp#L39-L105), [core.hpp](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/core.hpp), [stream.cpp](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/stream.cpp), [driver.cpp](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/driver.cpp), [INF](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/cableloom.inf). 기존 1ms ExSetTimer, FrameClock QPC 소수 누적, 정수 PCM decode/encode, DelayLine overwrite/underflow/reset. 원본에는 명시적인 Constraints2 등록 없음; Windows 실제 최소값 미측정. P1=Adapter::tick의 render DMA decode 완료, DelayLine push 전의 동일 PCM16 값을 기존 encode로 바이트화하여 실제 tick 단위 ETW 기록. 한 tick의 마지막 decode 직후 QPC를 블록에 부여; 앞 프레임에는 보수적 상한, E02 P1 시간 불확도 구분. elapsed>limit 분기에서 실제 read 없이 위치 전진하는 경우 별도 skip 이벤트. 큐 후단 손실은 P1과 별도; render-only 큐 overflow는 자연 발생 가능, P1 손실로 자동 분류하지 않음. 원본 timer/queue/stream/notify 수정 금지. ETW 계측 부하 미확정.

## 순서 및 비용
(1) 읽기 전용 환경 확인, 기존 E03 장치/서비스 없음, pinned source/toolchain/cert 확인. 격리 시험환경 및 복구/스냅샷 설계자 확인 전 설치 금지. (2) 별도 source copy에 계측 patch, 원본 계약 유지, 시험용 빌드/서명/카탈로그/검증 후 E03 하나만 설치. 원본 manager add/remove는 위치값 설정 필수: ROOT\\CABLELOOM\\0001, SPDRP_LOCATION_INFORMATION=1. 기존 보안 설정/인증서 신뢰 변경 금지. 원본 계약 query-only로 최소값 확인. (3) min<=10000hns 기존 유지; 더 크면 해당 E03 렌더 KSCATEGORY_AUDIO/RenderWave에 PcRegisterSubdevice 전 Constraints2 1ms 등록하는 최소 패치 검토/빌드 및 격리 환경에서만 재설치; 실제 query 재확인. 실패 시 근거 보존, 원래 계약에서 72 frames 시험 가능 여부 판정. [Microsoft Constraints2](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2). (4) 48kHz PCM16 stereo exclusive event-driven, idle Balanced/Optimal(overlay 별도 확인), 10/10/10/60, 실제 할당 정확 일치, 기존 bit-perfect/ETW/임시 clock gate. T01 full-frame count/mean, raw PCM/ETL/CSV 보존. 각 블록 최초 nonpass stop, FAIL/HOLD/UNSUPPORTED 구분. 기존 E02 72 frames와 동등 조건 여부 별도 확인. 최대 18개 블록(72→4), 각 90초, 27분 명목 신호 최대; 72→48 전부 통과 10분30초, 44에서 협상 거부 시 추가 신호 없음. 준비/빌드/서명/설치/분석 별도, 환경에 따라 사용자 실행 2~3회 제안(환경 확인 1회, 설치/시험 1회, 계약 변경 필요시 1회 추가), 추가 설치 경로 도구 확인 후 확정. 종료시 새 E03 장치와 해당 실험 패키지만 정리, 기존 E01/E02/인증서/보안 상태 변경 금지; 강제 종료/커널 장애 자동 복구 보장 불가.

## 현재 단계
[환경 확인](scripts/Probe_E03_Environment.ps1), [계측 source 준비](scripts/Prepare_E03_Source.ps1), [기존 분석기 기반 공통 시험기](../../common/SdLabTest_Common.cpp) 등록. 소스 준비 및 1ms patch 후보는 정적 검토만, Windows 빌드/서명/설치/실측 미실행. 설치·정리 실행기는 환경 결과 후 확정. 독립 검증 미완료.

## 공통화 승인 반영
독립 검증자 승인 7d3b095c 기반. [공통 시험기](../../common/SdLabTest_Common.cpp), [공통 실행기](../../common/Run_Common_Acquisition.ps1), [CSV 규격](../../common/CSV_SCHEMA.md), [P1 규격](../../common/P1_BOUNDARIES_KO.md), [E03 설정](../../common/candidates/E03.json). 기존 E03 시험기 소스는 공통 위치로 전환; 고정 HEAD의 원본 보존. 실제 Endpoint ID는 설치 및 식별 후 제공. E04~E07 config/P1 연결 미확정, 실행 금지. 공통 실행기는 설치/계약 변경을 수행하지 않는다. 이번 승인 범위는 공통화뿐, 현장 실행 미승인.

## D-COMMON-01 및 설치 단계 필수 조건
포맷 협상 실제 HRESULT 보존 및 UNSUPPORTED/HOLD 구분 수정. 측정/분석 공식과 CSV 열 유지. E03 설치 시 실제 시험 패키지 해시·서비스·PnP instance 및 해당 렌더 Endpoint ID의 소속 관계를 증거로 확인한 뒤 공통 시험기에 정확한 ID 전달. 이름 일치만으로 판정하지 않음. 이 설치 검증은 미구현/미실행이며 본 지정 결함 수정 범위 밖으로 유지. 원본 EX_TIMER_HIGH_RESOLUTION 보존, Windows 타이머/HPET/전원/기타 시스템 설정 변경 금지. 독립 검증 및 현장 준비 승인 전 PCM 실측 보류.
