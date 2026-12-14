# ASIO A03 — C03·C04 독립 검증 및 C05 완료 소유권·종료 계약 최소 수정 지시
[English](A03_C05_INDEPENDENT_REVIEW_DIRECTIVE.md)

2026-12-14 KST · 독립 검증자 · [제출 고정 커밋](https://github.com/jjh212/SoundDevice/blob/b6dff28f8321e8e94d352e945993675ee3dab696/docs/development/ASIO/A03_INDEPENDENT_REVIEW_REQUEST_KO.md).
[헌법](../../../AGENTS_KO.md) · [A03 지시](A03_KO.md) · [A04](A04_KO.md).
**판정: C03 정상 동기 경로 및 C04 기대 오류·복구 결과는 제출 증거 범위에서 인정. A03 전체 HOLD, C05 최소 수정 착수 승인. A04 착수는 C05 통합 검증 후 결정.** 기존 성공 경로 및 설계 동결, 추가 장기 시험/별도 설계자 승인 없음.

## 1. 독립 확인 및 한계
- 제출 직전 5c9511873a0b43767fd13f6086f1a58fee4d8ed9 대비 1 commit, 한영 요청서 두 파일만 추가. A02 실측 제출 ddc8cf861fcc8e53656764c35202c2732353dd92 대비 7 commits, 공개 ASIO 공급/공유 큐/시험 및 문서 추가, product/e02 변경 없음. SYS/비공개 DLL 실제 바이너리 해시 직접 확인은 아님.
- 공개 AsioSupply.h, AsioSharedQueue.h, 각 Test.cpp와 CMakeLists.txt 검토: 68f rate 매핑 호출, 원본 byte 재분할, generation/offset/sequence/QPC provenance, short tail, bounded 64-slot/credit acquire-release, 포화 overwrite 금지, 정상 terminal 검증. 이 계층은 전달받은 P1의 정확성을 전제로 하며 host 완료 소유권 자체를 증명하지 않는다. C01 48조합 3,603,680f, C02 128,000f 보고는 시험 코드/산술과 일관; 별도 재빌드·재실행하지 않음.
- C03: Windows 실제 기준 host/독립 EXE, H128/S68 48k PCM32LE stereo, 3초×2, 143488+143872=287360f=2298880B, 2111+2116=4227 records, 8/52f short tail, 6339 spans. P01 exact 100% 및 정상 stop/restart는 제출 보고 범위 인정. P1 2T 초과0, P2 172+180=352건은 H/S 경계가 다른 단기 관측; 공급 성능 독립 gate 또는 PCM 손실로 해석 금지.
- C04: 8/8 기대 오류/복구, P1 20096f, P2 관측 19440f, 차이656f. 정상 복구 4096+3840=7936f. 오류 경로 exact prefix를 전체 무손실로 인정하지 않는다. 정상 복구/중복 거부/pipe 정리는 보고 범위 인정. C03/C04 제출 원자료 7z, 실제 SDK 연동 소스, 바이너리 및 C05 반례 원본은 현재 접근 불가(파일 검색에서도 확보되지 않음). 구현자의 재해시·전수 비교·실행 결과를 독립 실행으로 주장하지 않는다. 기존 유효 자료 보존, 불필요한 재제출·재시험 없음. 최종 필요한 독립 확인은 허용 원자료로 통합.
- C05 요청서의 OwnershipCounterexample.cpp SHA256 한영 불일치: KO eb48c33a6c342a424788e3c05b2cdd719b4df7f093a986e7b80fa8 / EN eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8. 어느 값도 임의 채택 금지. 실제 파일 재해시 후 한영 정정 이력 기록. C05 반례는 보고된 합성 재현이며 독립 재현/실제 앱 장애 아님.

## 2. C05 구현지시 — 목적함수 직접 해결
**호스트가 유효하게 넘긴 PCM만 P1으로 승인하고 그 전량을 P2에 전달하며, 실패는 정상 종료로 위장하지 않는다.** C03 동기 완료 성공 경로/기존 WASAPI SYS·ABI v1/ASIO S=68f 고정 보존. 구현자는 실제 SDK 2.3.5 계약과 기존 코드에 따라 최소 변경 선택.
1. 완료 소유권: generation/half/epoch, prefill, callback, outputReady, 재사용 및 terminal 경계의 소유권을 명시한다. 명시적 완료와 표준 double-buffer의 계약상 시간 제한 인도를 구분한다. 예정 switch·callback return·임의 대기·바이트 동일성만으로 실제 완료를 입증하지 않는다. 제출 반례의 미완료 데이터를 명시적 완료 또는 정상 무손실로 오인하는 경로를 해소하고, 검출 가능한 불확정/오래된/중복/잘못된 완료는 fault로 종료한다. 표준 준수 host의 deadline 인도와 계약 위반 host의 실제 미완료 검출 가능 범위를 명시한다. 일반 ASIO에 generation 인자/필수 outputReady가 있다고 가정하지 않으며, 임의 host의 미통지 쓰기를 모두 검출할 수 있다는 불가능한 보증이나 host 전용 수정 요구 금지. no-ready/async/late 호환 후보는 SDK에 적합한 실제 근거로 지원하거나 명시적 제한/OPEN으로 분리; 일반 앱 정상 호환은 A05에서 실측. 지원 불확정 경로를 정상 PASS로 승격하지 않는다. 실제 사용된 buffering과 ASIO latency getter의 일치 검토; 명목 H/S 또는 P2 지연으로 대체 금지.
2. 제어/권한: 기존 SID/session/PID, local-only, 최소 handle 권한·읽기전용 data page, 단일 소비자 보존. grant/ACK 실패 및 peer가 살아 있는 경우의 handle 소유권을 명확히 하여 실패 시 안전하게 회수/정리할 수 있는 최소 설계 적용; 재사용된 타 handle을 임의 닫지 않는다. pipe 단절과 peer death 구분. 정상·fault·drain timeout/peer exit의 producer/consumer 관측과 accepted/published/read frame/record count가 모순되지 않도록 terminal/ack 의미를 확정한다. 동일 사용자 악의적 peer에 대한 포괄 보안 보증 추가 금지.
3. 최소 검증: 기존 C05 부분 쓰기 반례와 완료 세대 오인/중복·terminal 사례, grant 전송/ACK 실패(살아 있는 peer 포함), drain 실패/peer exit, 정상 복구 및 해당 변경 영향만 검증. SDK 계약상 실제 검출 불가능한 host 위반은 반례와 지원 한계로 정확히 기록한다. 권한 거부는 실제 가능한 대상 환경에서 확인하고 별도 계정/remote 미실행은 OPEN; 기존 정책 검토와 실제 필수 보안 조건 구분. 변경 영향이 있는 동기 정상 경로만 짧은 회귀에서 P0/P1/P2 exact 100%, 정상 terminal 및 독립 소비 확인. 기존 성공 C03/C04 전체 반복, 새 180초 시험, 타이머 강제 변경, 무음/패딩/프레임 삭제, 별도 복구 승인 및 일회성 실행 잠금 금지.
4. 합격/진행: A03 필수 독립 소비 경로 P01 100%, 정상 종료·복구, 안전한 완료/권한 계약 및 변경 범위의 직접 증거. 지원 불가/미검증 일반 host 및 장기 성능 등 비차단 잔여는 명시적 OPEN으로 A04/A05에 이관 가능하나 잘못된 정상 완료·필수 안전 결함은 해소한다. 별도 P02~06 수치 gate 없음. A04 32/64/68/72f 각180초 및 실제 지원 rate, A05 실제 앱, A06 교차 점유, 라이선스 서명/외부 배포 OPEN 그대로. 자체 복구 후 계속. 원자료 native 7z, 허용 범위 내 보존/해시, 실제 변경·결과·실패/OPEN·한영 해시 정정 포함 단일 통합 검증요청서와 고정 커밋 링크 제출.
본 지시는 검증자 범위 내 최소 수정 승인으로 제품 소스/설계 직접 변경 없음. 신규 실측 PASS 또는 배포 승인 아님.
