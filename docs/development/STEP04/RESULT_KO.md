# STEP 04 — 구현 결과 (소스 후보 / 실제 실행 HOLD)
[English](RESULT.md) | 한국어

2026-12-10 KST. [지시서](DIRECTIVE_KO.md) · [STEP03 승인 계약](../STEP03/CONTRACT_KO.md) · [독립 검증 및 착수 승인](../STEP03/REVIEW_KO.md) · [증거](EVIDENCE_KO.md) · [검증요청](REVIEW_REQUEST_KO.md).

## 확정 신원
- 저장소: jjh212/SoundDevice, 브랜치: codex/e02-product-development.
- 인수/독립 승인: `be596949562260d6947472737d87f31089c17123`.
- 기존 제품: `5cc243f9772d5d39210c4c414c0f359550d76cf8`.
- STEP04 구현 후보: [`8be6e8fa9f1d207958ee165fccac5e8acff19c70`](https://github.com/jjh212/SoundDevice/tree/8be6e8fa9f1d207958ee165fccac5e8acff19c70/product/e02).
- 목적함수: P1에서 취득한 PCM을 P2 독립 소비 프로그램까지 무손실·최저지연으로 전달하는 기능 완결.

**판정: 소스 후보 등록, 자체 정적 확인 일부 완료, Windows 빌드 및 실제 P1/P2 비교 HOLD. 목적함수 완결 및 STEP05 진행 승인 요청 아님.**

## 실제 소스 변경
| 대상 | 구현 내용 |
|---|---|
| PcmContract.h | 공개 v1 IOCTL 5개, 고정 크기 구조체 4개, 모든 필드 오프셋 정적 검증 |
| PcmDelivery.h/.cpp | 별도 WDF Control Device, 제한된 manual RECEIVE queue, 사전 MDL 매핑, 승인된 단일 핸들·단일 epoch·단일 RUN 소스, GET_CAPS/STATUS/ARM/STOP, 상태·오류·종료·요청 소유권 |
| StreamEngine.h/.cpp, RenderCircuit.cpp | 기존 ACX ProcessPacket 연결, 제출 슬롯·raw 번호·길이·EOS 및 wrap 처리, 실제 ACX MDL 범위 확인, 포맷 메타데이터, 권한 콜백 연결, 스트림 수명 연동 |
| Device.cpp, Driver.cpp, AudioCodec.inf | 실제 ACX 장치 수명·D0 상태 결합, 기존 캡처 회로/INF 노출 제거, 일반 제품의 ETW 등록 및 PCM 파일 저장 경로 제거 |
| SaveData.cpp, 빌드 프로젝트 2개 | 기존 R20 ETW provider 재사용; 명시적 합성 시험 빌드에서만 실제 P1 레코드/바이트 취득. 기본 제품에서는 호출·등록 없음 |
| consumer/PcmClient.h, PcmReceiver.cpp | 독립 Windows SDK 수신기: OVERLAPPED/IOCP, 길이·포맷·시퀀스 검사, 논리 순서 소비, 실제 P2 QPC, 종료 후 전수 completion drain. 기본 예제 PCM 저장/출력 없음 |
| tools/PcmStep04Test.cpp | 기존 R20 결정론적 신호·독점 이벤트 협상·ETW 세션·QPC를 활용한 제한된 연결 시험. 전체 P1/P2 헤더 및 원본 PCM 바이트 전수 대조, 실패·원자료 보존 |

실제 Git 트리 대조: 변경 9, 추가 6, 삭제 0, 동일 334개 파일, product/e02 외 변경 0. 동결 원본·연구/실험·기존 라이선스·provenance 및 전임 독립 기록 보존.

## 계약 적용과 결정
- 제품 payload는 승인된 P1 슬롯에서 사전 매핑한 사용자 출력 버퍼로 한 번 복사하도록 작성. RT에서 consumer 대기·동적 할당·파일 I/O 없음. 실제 복사·지연·안정성은 미검증.
- GET_CAPS 구현 후보 상한 16,384 payload bytes, 8 requests, 총 출력 131,840 bytes, ARM 최소 2. 현재 E02 44.1/48 kHz PCM16 stereo의 72 frames/288 bytes 성공 기준을 수용하는 유한 예산이며, 16 KiB를 넘는 실제 ACX packet은 공급 FAULT. 페이지 매핑 정렬에 따라 최악 6개 4 KiB 페이지/요청, 8개 최대 192 KiB의 출력 페이지 범위; I/O manager 선행 pinning과 WDF 내부 비용은 별도. 예제 소비자는 상한보다 낮은 6 credits를 사용하여 완료/재등록 경쟁 여유 확보. 실측 최적값이나 모든 PCM 포맷 지원을 의미하지 않는다.
- 승인된 v1 ABI 유지. 제어 장치 경로와 제품 표시명 구분. ACL 기본 SYSTEM/Administrators, 원격/Everyone 허용 없음, 사용자 요청의 핸들·PID·session 검증. 일반 승인 SID 설치 정책 및 실제 접근은 후속 설치 검증 대상.
- 단일 CDO는 실제 ACX 장치 등록/해제 및 D0에 결합. 복수 장치/소스, D0 손실, 보호 금지, no-credit, 제출 오류는 명시 종료. ARM은 실제 장치 D0 및 source 비RUN을 요구하므로 예제 시험은 렌더 클라이언트를 먼저 준비하되 RUN은 ARM 이후. 기존 전원 정책을 임의 변경하지 않음.
- WDF queue purge는 별도 PASSIVE work item, completion은 spin lock 밖에서 수행. 보호 적용은 사용자 페이지에 쓰기 전에 잠금으로 직렬화하고, 기존 합법적 완료가 진행 중이면 보호 callback 반환 전에 해당 완료를 기다리도록 작성. 미지정 초기 ACX 권한은 기존 일반 스트림 의미를 유지하며, 전달된 malformed 권한 또는 금지 권한은 fail-closed. 실제 WDF/ACX 보호 및 경쟁 조건 미검증.
- STEP04 공급 입장은 현재 event-driven 2-packet 슬롯만 허용한다. 1-packet, 큰 packet 및 추가 포맷 호환성은 미지원/미검증으로 분리하며 STEP06/08에서 실제 확인. 특정 공유 모드 강제, 64 frames 재탐색, 별도 DSP·물리 출력 개발 없음.
- P1 취득 QPC와 P2 성공 완료 관측 QPC를 기록한다. 합성 시험 ETW의 부가 비용을 최종 제품 지연으로 전용하지 않는다. 성능 판정은 STEP05.

## 자체 확인 결과
- 공개 ABI 실제 blob에 대한 독립 자연 정렬 계산: 크기 4/4, 오프셋 50/50, CTL_CODE 5/5 (총 59/59 일치).
- 동일 blob의 x86_64 Linux g++ 14.2.0 C++17 컴파일 및 실행: 크기 16/48/96/104, 포함된 크기·오프셋 static_assert 통과. Windows WDK/MSVC 빌드의 대체 아님.
- 실제 SYS/INF/CAT, Windows 수신기 EXE, 실제 P1/P2 원자료 및 실측 결과 없음. WDK/ACX 런타임이 없는 환경에서 신규 드라이버를 설치하거나 보안 설정을 변경하지 않았다.
- D-STEP02-01/02/03은 소스 조치 후보만 등록, 독립 검증 및 실제 동작 확인 전 OPEN 유지. 기존 STEP01 OPEN 유지. 신규 실제 실행 결함이나 성공을 만들지 않았다.

**STEP04 완료 조건의 실제 읽기 및 전체 시퀀스 100% 일치, 변형·누락·중복·역순 0, 정상 스트림 제어는 HOLD.** [검증요청](REVIEW_REQUEST_KO.md)에 실제 미확인 항목을 명시한다.
