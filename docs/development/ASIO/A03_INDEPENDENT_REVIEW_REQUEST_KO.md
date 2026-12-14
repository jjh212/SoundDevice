# ASIO A03 — C03·C04 통합 결과 및 완료 소유권·권한 계약 독립 검증요청
[English](A03_INDEPENDENT_REVIEW_REQUEST.md)

2026-12-14 KST · 구현자 · 기준 5c9511873a0b43767fd13f6086f1a58fee4d8ed9, codex/asio-development.
[A03 지시](A03_KO.md) · [A02 독립 승인](A02_C04_R1_INDEPENDENT_REVIEW_KO.md) · [C01/C02](A03_DATA_PLANE_PROGRESS_KO.md) · [C03](A03_C03_FIELD_RESULT_KO.md) · [C04](A03_C04_FAULT_RESULT_KO.md).
정상 동기 완료와 오류/복구 경로 PASS 제출. A03 전체 완료/다음 단계 자체 승인 아님. 기존 A02, WASAPI product/e02, SYS 및 ABI v1, C03 성공 DLL/consumer/소스 변경 없음.

## 1. 확정 증거
- C01: 합성 48 rate/H 조합 3603680f exact. C02: 독립 POSIX 프로세스 128000f exact. 이번 감사에서 기존 두 Linux 시험 실행 파일 재실행 exit0, 동일 결과.
- C03: 실제 Windows 기준 COM host, 독립 소비 EXE, 48k stereo PCM32LE H128/S68, 3초×2. 287360f/2298880B exact P0/P1/P2, 4227 P2 records, tail 8/52f, 6339 provenance spans, 정상 종료·재시작. QPF 10MHz. P1 2T 초과0, P2 352건; 시간축 성능 PASS 아님.
- C04: 8/8 기대 오류·복구 PASS, 관측 P2 19440f exact prefix, 정상 복구 7936f exact, fault 경로 P1/P2 차이656f 정상 무손실로 인정하지 않음. 실제 consumer 강제 종료/credit 포화 후 복구, 중복 연결 거부 2/2, pipe 제거 8/8.
- C03/C04 제출 7z SHA256 이번 감사에서 직접 재계산 일치: c0c2edc82f6e026547f1c21bcba56f01fc593b74c53e74ee61c61c2f78410c99 / 5f68e62dbd86bb81f50dd31ae90efc6a30c80c1770f72a41748a5f0534c5782c. C03 내부 소스 10개 기존 해시 재확인. NativeDriver 87bf363298c7dfa82c5179245926f08c2d4b5d4fb94495ee619cb2d48194850b, AsioBufferAdapter 0b2279379ecb20cc5146a4965ea6726a9c81b4b6478e31d8ed86ffb2ff7642fa, WinTransport e17843053796f69deb4741eaff3d85684fe67e1c9dd38e60e1f31c20550fb7c7. Binary hashes는 제출 기록 일치, 실제 바이너리 미제출로 독립 재해시 미실행. 원자료/SDK 연동 소스 비공개 보존.

## 2. 완료 소유권 계약 감사 — 반례 확인
실제 제공 SDK 2.3.5 common/asio.h의 ASIOStart/Stop, ASIOCallbacks, ASIOOutputReady 선언 및 주석 직접 확인. start 이전 B prefill 계약, stop 반환 후 callback 금지, directProcess는 즉시 처리 제안이지 동기 완료 증명 아님. 다음 bufferSwitch는 이전 출력 half의 예정 사용 시점을 표시하지만 호스트가 제시간에 채웠음을 보장하지 않음. outputReady는 host 완료 통지이나 세대/half 인자가 없고 overload 지연 가능. SDK는 optional 지원 및 latency 반영을 요구함.
C03 adapter.beforeSwitch는 pending_을 priorHalfReleased로 복사. driver.run은 예정 switch만으로 이 함수를 호출. 따라서 정상적인 제시간 처리 host에서는 prior-half 경로를 사용할 수 있으나 미완료/지연 쓰기까지 무손실 보장할 수 없음. 별도 내부 EXP-ASIO-A03-C05-OWNERSHIP-AUDIT 합성 반례: H128, prefill 정상, half0에서 각 channel 512B 중 앞256B만 의도 값으로 기록한 후 다음 switch 호출. 실제 동시 쓰기 없이 128f를 accepted로 반환하고 1024B 중 512B가 완성될 의도 데이터와 다름. Proof::priorHalfReleased. 이후 미완료 tail stop 거부는 앞선 잘못된 취득을 소급 제거하지 못함. 실제 Windows/일반 앱 장애 관측이 아니라 완료 증거 부족의 재현 가능한 합성 반례. 동기 explicit completion C03 성공 경로 반박 아님.
실제 SDK 헤더 + 동결 C03 adapter/core 그대로 GCC C++20 -O2 -Wall -Wextra -Wpedantic -Werror 및 Clang C++20 -O1 -g -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined 빌드/실행 각각 exit0, 동일 출력:
COUNTEREXAMPLE: scheduled switch accepted 128f with 512/1024 bytes not matching intended completed block; no completion proof beyond deadline
내부 OwnershipCounterexample.cpp SHA256 eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8. 테스트 실행 성공은 제품 합격이 아니라 반례 재현 성공. 공개 SDK/연동 소스 없음. C03 제품 수정 없음.
추가 정적 확인: C03 outputReady inactive probe ASE_OK, callback lane 및 inCallback 검사, 중복 ready 거부. 다른 thread/지연 통지 C04 거부 확인. 그러나 동일 lane의 다른 세대 통지를 구별할 인자가 없고 latency getter는 frames_ 고정. 일반 async/late/no-ready 정상 지원 및 latency 계약 OPEN. 미확정 최종 half를 가짜 완료로 만들지 않음.
## 3. 권한·종료 계약 감사
WinTransport는 현재 user+SYSTEM protected DACL, local-only pipe 및 remote reject, 실제 PID/동일 SID/session 확인, 별도 anonymous data/credit, 제한 access handle 전달. C03 data write map 거부, C04 bad hello/second peer/peer death/full recovery 실측. 다른 user/session/remote 부정 시험은 없음. 동일 사용자 악의적 peer를 막는 완전한 보안 경계 아님. grant 전 duplicate 실패 시 revoke, grant 전송 시작 뒤 peer 소유권으로 넘기므로 ack 실패 또는 수신 전송 실패 때 살아 있는 peer가 일부 remote handles를 남길 수 있음; 실제 누수량 미측정. pipe 연결 해제만으로 peer 사망 판정 불가. 정상 terminal publication이 awaitDrain보다 앞서므로 drain 실패 시 producer stop 오류와 consumer terminal 관측을 구분할 필요. 해당 정적 잔여 사항이 C03/C04 정상 실측을 무효화하지는 않음. 권한/종료 계약 전체 PASS 아님.
## 4. 독립 검증 요청
1. 기존 C03 정상 동기 완료 무손실 및 C04 기대 오류/복구 결과를 검증된 범위에서 인정 요청.
2. C05 반례와 SDK 계약을 검토하여 일반 호스트 지원 범위 및 추가 완료 소유권 설계를 결정 요청. 제안: 명시적 완료 소유권이 성립하는 검증 호스트 경로를 보존하고, 실제 완료 증거 없는 경로를 정상 무손실로 인정하지 않음. 단순 대기/다음 switch/콜백 반환/데이터 동일성만으로 완료 추정 금지. 정상 호스트 호환성 A05에서 검증하되 사전 명시된 제한과 실제 지원 필요 조건을 검증자/설계자가 결정. A03 전체 합격 또는 A04 착수는 임의 승인하지 않음.
3. ACL/handshake 실패 handle 정리 및 terminal/drain 합의의 추가 검증 범위 확정 요청. 기존 정상 시험 반복 대신 필요한 경우 해당 경계만 새 시험.
4. 기존 A04 32/64/68/72f 및 180초/rate/성능, A05 실제 앱, A06 cross API, 계약 서명·배포 권리 OPEN 유지.
구현자 판정: C03·C04 PASS 범위 보존, 일반 완료 소유권/전체 권한 계약 미확정으로 A03 전체 완료 판정 보류. 새로운 Windows 실측 또는 제품 변경 없음.

## 정정 이력 — C05
실제 보존 원본 1289 bytes를 재해시하여 eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8 확인. 이전 KO eb48c33a6c342a424788e3c05b2cdd719b4df7f093a986e7b80fa8는 오기, EN은 일치. 기존 제출 고정 커밋 보존. [C05 수정 후보](A03_C05_FIELD_PREPARATION_KO.md).
