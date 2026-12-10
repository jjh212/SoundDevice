# STEP 02 — 기존 E02 직접 취득 적용 확인 및 독립 검증요청
[English](RESULT.md) | 한국어

2026-12-10 KST. 인수 HEAD 및 검증 대상 제품 소스 `5cc243f9772d5d39210c4c414c0f359550d76cf8`, 브랜치 `codex/e02-product-development`. [개정 지시서](DIRECTIVE_KO.md) · [전체 구현지시서](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [STEP01 진행 승인](../STEP01/PROGRESSION_KO.md). 기존 제품 소스 그대로 채택; 새 구현을 추가하지 않는다.

## 실제 자체검수
- 지정 인수 HEAD 확인. STEP01 성공 기준 e9f17440b470903353c3358d7d1b35f9d2e2d28f와 Git 트리 직접 비교: product/e02/ 전체 38/38 경로·Blob 동일(기반 36, 패치·출처 2).
- [Device.cpp 262–289](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp#L262-L289): 기존 렌더 회로 등록 및 패킷 조건 유지. [RenderCircuit.cpp 734–775](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp#L734-L775): 실제 ACX RT 렌더 스트림 생성·기존 콜백 연결. [StreamEngine.cpp 115–172](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L115-L172): ACX 할당 nonpaged packet 및 실제 크기·offset 보존.
- [StreamEngine.cpp 559–582](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L559-L582): timer callback → ProcessPacket → 완료 통지 → 다음 주기. [819–870](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L819-L870): 기존 SetRenderPacket late/overrun 검사, 실제 P1 ProcessPacket에서 currentPacket modulo packet count, 첫 패킷 offset 반영, m_PacketSize 원본 byte 범위를 SdLabTrace에 전달. QPC 취득 시각, sequence, byte count 기존 관측. 샘플 변환 없음; P1은 실제 렌더 패킷 취득 지점이며 WASAPI Loopback 아님.
- [SaveData.cpp 39–65](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Common/SaveData.cpp#L39-L65): 기존 ETW 계측(테스트용, 보호 제한 유지). [StreamEngine.cpp 713–740, 761–815](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L713-L815): ACX 협상 포맷 취득 및 기존 DRM CopyProtect guard. ETW 및 기존 샘플 파일 저장은 제품 P2 계약이나 무손실 전달로 인정하지 않는다.
- [RenderCircuit.cpp 316–339](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Common/RenderCircuit.cpp#L316-L339), [AudioFormats.h 30–119](https://github.com/jjh212/SoundDevice/blob/5cc243f9772d5d39210c4c414c0f359550d76cf8/product/e02/audio/Acx/Samples/Inc/AudioFormats.h#L30-L119): 렌더 RAW list에는 44.1/48 kHz PCM16 stereo 2개 등록. 실제 기존 실측은 48 kHz PCM16 stereo exclusive event-driven만. packet size는 ACX 전달값 사용, 모든 포맷 72 frames 강제 없음. 기존 shared 호환/추가 포맷은 미검증.

## 기존 실제 P0→P1 성능의 재사용
[R20 실제 결과](../../../experiments/E01_E02/20261210/R20_originals/Results.csv) 및 [클럭](../../../experiments/E01_E02/20261210/R20_originals/Clock.csv), [시험기](../../../experiments/E01_E02/20261210/R20_originals/SdLabTest.cpp) 직접 확인. [독립 재검증 02](../STEP01/REVIEW_02_KO.md) 보존.
- 48 kHz PCM16 stereo exclusive event-driven, 72 frames(1.500ms 명목), 10초×3 + 60초×1, 4/4 PASS. 전체 기준 프레임 4,320,000/4,320,000 일치; missing_tail, wrong_position, nonzero_outside, sequence_gaps, malformed_events, trace_loss, flagged_events 각 0. 시험기는 합성 프레임 전체 비교, 시작 marker 및 outside 검사, ReleaseBuffer 직전 QPC 사용. 10초 종료 부분은 패딩된 full packet; partial EOS 별도 검증 아님.
- 60초 T01 P50/P99/max 3.0421/3.4749/4.0785ms; 공급 주기 평균 1.500000ms; 절대 공급 지터 P95/P99/max 0.4648/0.5522/0.9919ms; 실효 47999.992480Hz; 2T 초과 0. 기존 임시 클럭 스크린 PASS, 최종 지터 기준 아님.
- 실제 SYS 신원은 기존 DriverIdentity.csv의 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C package/installed-file 일치 기록. 새로운 빌드·로드 이미지·서명 검증 아님. STEP01 원본 보존 OPEN은 유지. [증거 대장](../STEP01/EVIDENCE_KO.md).

## 변경 판단과 한계
정상 연속 full-packet 취득의 제품 소스 연결 및 기존 유효 증거가 이미 존재하므로 개정 지시서에 따라 소스 수정·재빌드·재시험 불필요. 신규 실험, 빌드, 설치, 설계자 현장 조치 0건. 실제 전체 경과시간 별도 계측 없음. P1→P2 선행 구현 없음. ETW를 공개 소비 계약으로 채택하지 않는다.
- D-STEP02-01: SetRenderPacket은 Flags/EosPacketLength 미사용, ProcessPacket은 고정된 현재 m_PacketSize 전량 취득하고 제출 성공 상태/partial EOS를 따로 전달하지 않는다. R20 정상 full-packet 조건에서 실패가 관측된 것은 아니며, 미제출·늦은 제출·partial EOS·전환에서 stale/extra PCM 위험은 미검증. STEP03에서 오류/종료 계약을 정의하고 STEP04에서 실제 연결에 반영, STEP07에서 전환·오류·복구 검증 필요.
- D-STEP02-02: ETW provider 활성·성공에 의존하며 EtwWrite 결과 무시, 기존 WriteData는 샘플 파일 저장 경로이고 초기화 실패를 성공으로 되돌리며 저장 버퍼 부족 때 쓰기를 생략할 수 있다. 이는 P2 보장으로 사용할 수 없다. 정상 R20 P1 근거와 별개로 STEP03/04 전달 계약/구현에서 실제 오류 노출 및 불필요한 파일 I/O 제거·격리 검토; 보호 제한 유지. STEP06 추가 포맷, STEP07 안정성, STEP08 실제 앱 검증 별도.
- 기존 STEP01 산출물 결함은 독립 검증자가 비차단 OPEN 승인한 그대로 유지한다.

**구현자 결론:** 개정 STEP02의 기존 정상 취득 경로 적용·확인 및 기존 증거 활용 완료 후보. 기존 정상 취득 범위 이외의 성능·동작 PASS 주장 없음. 독립 검증자가 잔여 사항의 단계 귀속 및 STEP03 진행 여부를 판정하도록 요청한다. 신규 소스/바이너리 산출물 없음; 실제 기존 증거 링크를 활용한다.
