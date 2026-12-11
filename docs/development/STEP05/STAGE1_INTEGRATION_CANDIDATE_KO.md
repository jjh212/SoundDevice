# STEP05·06·07 — 1-1 통합 후보 소스 준비 보고 및 독립 검토 요청

[English](STAGE1_INTEGRATION_CANDIDATE.md)

2026-12-11 KST. 설계자 승인에 따라 소스 준비 착수. [40표현/384kHz 검토 요청](FINAL_05_07_FORMAT_EXTENSION_REVIEW_REQUEST_KO.md), [240초 결정](FINAL_05_07_SUPPLEMENT_240_FIX_KO.md), [60/180/180 지시](FINAL_05_07_60_180_180_DIRECTIVE_KO.md), [F-01~05](FINAL_05_07_PLAN_INDEPENDENT_REVIEW_KO.md) 및 R2 계획 유지. 설계자 진행 승인과 독립 현장 실행 승인은 구별.

## 1. 실제 등록 소스

- 연구 브랜치 `codex/e02-unified-four-mode-load`, 후보 [c68f4dfb4a4092319b1b3baddd4562c70767e6c6](https://github.com/jjh212/SoundDevice/commit/c68f4dfb4a4092319b1b3baddd4562c70767e6c6), tree a8e7b2680e6d2d4b4ba1344af34725358316720a. 직전 준비 소스 4fade9e35b0dc4336e7ca99f02f0adce6136a648.
- RenderCircuit.cpp blob 24722af2360a963fc6c381d4d3b8b623994c078c: 기존 44.1/48k PCM16 raw 등록 2개 유지, 8 rate × 5 native 표현 중 나머지 38개 등록 추가. PCM/float GUID, container/valid/align/avg/channel mask 명시. 실제 ACX/WASAPI 협상 미검증.
- PcmDelivery.cpp blob 1e69408a54a8de1737e81fa6a2af5d819466e0c2: cap 19200→307200B, v1 header96/8 credits retained2458368B 정적 확인. 기존 SourceValid/MDL/IOCTL/credit/정확 copy/권한/EOS 경로 보존. 실제 pinned/retained/RT/자원 비용 및 소비자 계약 미검증.
- PcmStep04Test.cpp blob f08b7764a0cc2eff3f65a2f338edea4033a1295d: 352.8/384k admission, 3초 native mode mapping, 기존 48k 연구 허용 범위 유지, 요청 frame 정확 협상 실패 gate, cap 및 caps.bin 증거, channel mask 대조. 기존 P0/P1/P2 토큰/ETL/clock 측정 경계 유지. WFX/plain fallback에서 실제 협상 mask 표현 차이는 현장 확인 필요.
- Device.cpp blob 3bb580dbe5bd34df10be5646dadb0342dda017b7, StreamEngine.cpp blob 65bc9dbd8e0b8dd21dae006647834a20384e57d1 그대로. 1ms 선언과 R5.2 저프레임 특화 및 일반 프레임 기술 보존, 384k에서 저프레임 기술 무근거 확대 금지. PcmContract.h/PcmClient.h/SaveData.cpp 변경 없음. 기존 제품 브랜치 코드/성공 바이너리 미변경.

## 2. 시험 매트릭스
[STAGE1_NATIVE_FORMAT_MATRIX.csv](STAGE1_NATIVE_FORMAT_MATRIX.csv): 39개 추가 행, 각각3초, 117초 순수 신호. 48k PCM16 A 네 모드로 대체; 40 native 표현/32 rate-mode 매핑을 산술 검증함. 384k 32-bit integer/float HQ 최대307200B, packed24/24-in-32/저지연 경계 포함. 160개 전체 조합의 실측 보장 아님. Ftarget=(F48*Fs+24000)/48000 정수 내림, 실제 협상 불일치 HOLD/명시 실패. 각 단계 동일 매트릭스; 1차 A4×60초, 2/3차 A4×180초, 보완 최대240초(117초 signal+123초 기타 가용). 240초 실현 가능성 미실증. 안전한 종료/복구 우선.

## 3. 잔여 및 진행 gate
본 커밋은 F-01/F-02 및 기존 정상 측정기의 소스 준비 일부. 아직 Windows compile/sign/install/실측 없음. F-03 실제 ACX full/partial/zero EOS 및 cancel/credit/invalid/close/power/reconnect 시나리오, 240초 deadline과 단계별 gate를 포함한 완성 runner, F-04 성능 기준/용량 승인, F-05 원자료 독립 재현/전수 대응표 완성은 남음. 180초/60초 실행에서 bit-perfect 및 성능 기준 전수 만족했다고 주장하지 않음. 기존 정상 WASAPI Stop/zero-tail은 실제 ACX EOS 증거가 아님. 실제 EOS를 유발하는 지원 경로 없이 가짜 신호/직접 함수 호출로 PASS 금지. 40표현의 제품 요구 최종 확인/실제 OS negotiation, 44개 blob 대비 통합 diff 및 보존 감사, cap 비용 및 소비자 호환성, 이전 branch13/종료 결함 개별 판정 필요. 독립 검증자에게 소스 범위/계약/사전 합격 기준 및 잔여 검토 요청. 완성 계획·소스·runner 검토 및 승인 전 현장 실행 HOLD. STEP08 선행 금지.

이 보고는 부분 구현 진행 보고이며 최종 제품 승인/빌드 성공 보고가 아니다.
