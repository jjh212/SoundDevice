# ASIO A06 — T03 R2A 독립 검증 및 모드별 H/S 공급 계약 소스 감사 지시
[English](A06_T03_R2A_INDEPENDENT_REVIEW_HS_AUDIT.md)

2026-12-15 KST · 독립 검증자 · [제출](A06_T03_R2A_FIELD_REVIEW_REQUEST_KO.md) 7df51fd03c0cdfa8a33fff73b038748c53120bd6 · [기존 STEP08](../STEP08/DIRECTIVE_KO.md).

## 1. T03 판정
실제 30초 관측 완료 및 정상 종료 인정. TIDALPlayer, Windows 기본 Acer X34 P, 앱 직접 Sound Device, Exclusive ON/Max 설정. 실제 IAudioClient share mode는 OPEN. ASIO 등록·요청 없음. 따라서 WASAPI 단독 자료이며 A06 교차 점유 검증 결과가 아니다.
P1 publication→P2 유효 epoch 비교: 116736/116736 + 1591296/1591296 = 1708032/1708032 exact(준비/drain 포함), modified/missing/extra/metadata/sequence errors 0; 측정기 보고 범위 무손실 PASS. 30초 관측 1306624f/638 records, 실제 PCM24 stereo 44100Hz S2048f, T46.439909ms. 정상 공급 연속성 전체 HOLD: source5 STOP→source6 RUN 49.9457ms, RUN→첫 P1 372.016ms, P1 간격440.122ms, P2 간격440.106ms, ARM→P2 34.8444ms, source6 packet0 unsubmitted/1~3 submitted/7 최초 publication 관측. 포맷 통지0, 동일 포맷, 의도적 재개설 여부 OPEN. 마지막 tail24.5223ms 및 측정 종료 후 빈 cleanup epoch 분리. 단순 마지막→첫 패킷 간격은 손실 프레임 수나 아날로그 무음 길이 증명 아님. P02~06 제출 수치 보존, epoch 내부 >2T0, P05 P0 OPEN. 별도 교차 점유 OPEN. 복구 기존 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, 144072/144072 PASS.
직접 확인: 고정 GitHub 보고서, 실제 콘솔 붙여넣은 텍스트(1)(20261215-083139).txt 11~13행 범위 수정/replay/파생 SHA, 375~430행 부근 실제 설치/30초 완료/observer exit0, 550행 부근 복구 exact PASS 및 후속 7z test/전체 종료. Full/Review 원본 Library 존재와 크기 확인; raw-byte materialization 경로 미허용으로 독립 재해시·ETL 재디코딩 불가. 547/547 manifest 및 PCM 비교는 구현자 제출/Windows 측정기 결과에 근거. 재제출·재시험 요구하지 않는다.

## 2. 최신 설계자 공급 계약 및 T03 해석
ASIO와 WASAPI 독점 S=H, Windows 공유와 앱 공유 S=68f(48kHz 기준, 실제 rate round-half-up 매핑), H는 실제 호스트 협상값을 따른다. 공유 S와 H는 독립. H는 해당 계약의 실제 호스트 버퍼를 의미하며 ACX packet, WASAPI 앱 버퍼, engine period 및 P2 record를 혼동하지 않는다. 2048f는 독점 S=H가 확인된다면 결함 아님. 실제 독점 개설 및 H의 직접 근거 미확인으로 S=H 적합성 OPEN. 62f 강제, 2048f 축소 목적 고도화 금지. 기존 전 모드 68f 규범의 해석/일정 개정 필요.
공개 고정 제품 05fd22f02a3ed4922431f785ab950bbd4ac005dc 소스 검토: StreamEngine.cpp AllocateRtPackets에서 실제 PacketSize 저장(170~173), CRenderStreamEngine::AllocateRtPackets에서 m_PacketSize/format.blockAlign 및 PcmConfigureSource(979~992), ProcessPacket→PcmPublish(1109~1111). PcmDelivery.cpp PcmConfigureSource(913~922), PcmSubmit(1063~1067), PcmPublish(1191~1217)에서 packet byte 및 실제 제출 길이/format 기준 헤더 생성. 이 경로는 ACX 취득 packet 크기 보존의 근거이며 WASAPI 앱 H와 실제 독점의 동일성, 별도 공유용 재구성/정책 분기 완결의 증거는 아니다.

## 3. 다음 작업 — 기존 소스/자료 감사만
ASIO 일정에 WASAPI 단독 시험을 혼입한 검증자 오류를 정정한다. T03 자료는 WASAPI STEP08에 인계; 추가 WASAPI 단독 시험을 A06에서 수행하지 않는다. ASIO 기존 A04/A05 성공 자료 및 S=H, D3 첫 활성 API 유지·후발 거부·해제 복귀·별도 DAC 독립성은 보존한다.
후임/현 구현자는 현 제품 실제 코드에서 네 취득 경로의 H 결정/협상, 실제 공유/독점 식별 가능 경계, S 결정과 PCM 전달 경계, H≠S 시 분할/결합/remainder/EOS/epoch 처리 및 기존 T01/T02 68f가 H=S 협상 결과인지 독립 S 구현인지 확인한다. 공유 H>S에서 작은 S가 취득 이전 지연을 줄인다는 주장 금지. 기존 ABI/포맷/바이트/순서/안전/1ms 선언 보존. 기존 T03 자료에서 440ms 전환의 실제 소스 종료/재개, ARM 재연결 시점과 초기 미취득 구간을 분석하고 관찰기 늦은 연결/제품 결함/앱 전환 미확인을 구별한다. 증거 없는 원인 추정 금지. 실제 mode 식별 불가능하면 안전하고 지원되는 식별 방법과 한계를 제시한다. 감사 결과로 필요한 최소 구현 차이와 다음 단일 시험을 제안한다.
이번에는 소스/기존 자료 감사만 진행. 제품 소스 수정·빌드·설치·실행·재측정·추가 부하·사용자 설정 변경 금지. 기존 A06 복합 시험 및 T03 재실행 지시 정지. 일정 개편안은 STEP08 공급 계약/소스 감사→필요 구현 및 단일 검증→A06 교차 점유 단일 조건→STEP09/10; 상세 일정 및 상위 문서 개정은 설계자 확정 후 반영. 감사 결과 한영 고정 링크 제출. 검증자는 제품 소스를 변경하지 않았다.
