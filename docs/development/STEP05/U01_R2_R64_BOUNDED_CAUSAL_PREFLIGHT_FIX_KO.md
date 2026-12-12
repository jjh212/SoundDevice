# STEP05·06·07 — 한정 원인 계측 사전 컴파일 실패 및 최소 수정
[English](U01_R2_R64_BOUNDED_CAUSAL_PREFLIGHT_FIX.md)

2026-12-12 KST. 기존 [계측 승인](U01_R2_E02_PERIOD_CACHE_INDEPENDENT_REVIEW_KO.md) @ cff1527b7b2dd31c3384f073bcd17c41aa2673c8. [이전 실행기](https://github.com/jjh212/SoundDevice/blob/45053ca68363308115a147a9ab1023f755335ab0/docs/development/STEP05/Run_R2_BoundedCausalTrace.ps1). 현장 결과 STEP07_R64_BoundedCause_20261212-180307_192380d9.zip, 512762 bytes, SHA256 21738FC6DCD5D784454883F4F69EA83887E611AF6A46EBE91EFFF19C2C070D69 실제 재해시 일치. 37 ZIP 항목, FileHashes.csv 제외 36개 모두 길이·SHA256 일치, manifest SHA256 32E201BD47DCC099FC42163203DD6F026C9C21CC95470F7777AC2AE6E4617655. 원자료 비공개 보존.

## 실패 및 영향
Windows SDK 10.0.28000.0 MSVC C2664, Export_R64_BoundedTiming.cpp L77 ProcessTrace(&t,1,nullptr,nullptr): const TRACEHANDLE*를 가변 PROCESSTRACE_HANDLE*로 전달할 수 없음. L73의 const 한정자가 원인. 기존 runner의 SAFETY_AND_WPR_PREFLIGHT 컴파일에서 중단. RunStatus ExitCode=2, Collection=INCOMPLETE_HOLD, Captures=[], Recovery=NOT_NEEDED. ZIP에 Update.log, SingleExecutionAuthority.json, 실제 계측 데이터 없음. 소스 순서상 컴파일 성공 이후에만 marker 생성 및 devcon update 수행. 따라서 실제 원인 계측 미개시, 승인된 1회 계측 권한 미소비. 사전 기존 rollback SYS/INF, oem104.inf, ROOT/MEDIA/0002, Running 및 endpoint 4190cc45… 확인. 이후 live 상태를 별도로 관측한 것은 아님. 기존 실패 결과 불변.

## 수정
오프라인 변환기 한 줄 const TRACEHANDLE → TRACEHANDLE; 기존 ProcessTrace API에 가변 핸들 주소 전달. exporter blob 7ca4311481e57fa6a836237c4e2f89adf2f29707로 runner의 고정 hash 한 곳만 갱신. 제품/시험기/서명 바이너리/계측 시간·방식/복구/부하/성능 기준 불변. 다른 로직 변경 없음. Windows 컴파일 재검증은 아직 미수행. 기존 한정 계측 권한으로 수정된 실행기 재호출 가능하되 현장 marker 및 모든 안전 관문 유지. 실제 2차 반복 또는 계측 자동 연장 아님. 2차 FAIL, 3차 및 STEP08 금지.
