# ASIO A03 — C05 독립 검증 및 A04 공급 성능·포맷 검증 착수 승인
[English](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE.md)

2026-12-14 KST · 독립 검증자 · [고정 제출](https://github.com/jjh212/SoundDevice/blob/eb4ffe841b94920f5c431ff7174018226cb999fb/docs/development/ASIO/A03_C05_FIELD_RESULT_KO.md).
[헌법](../../../AGENTS_KO.md) · [C05 지시](A03_C05_INDEPENDENT_REVIEW_DIRECTIVE_KO.md) · [A04 기존 지시](A04_KO.md).
**A03 필수 범위 PASS 인정(제출 증거 범위, 명시적 동기 완료 기준 host). A04 착수 승인.** 일반 ASIO 호스트 호환성 및 전체 제품·배포 완료는 미승인. 기존 A03 HOLD/일정 상태보다 본 판정 우선.

## 1. 독립 검토
- C05 승인 5e292a86351cb34fe72ba05fef873ae6e42de473 대비 제출 2 commits: 준비·결과 한영 4개 문서 추가, 기존 요청 한영 해시 정정. 공개 제품 소스 변경 없음. 제한 소스의 별도 C05 후보 변경은 준비 문서의 설명 및 해시 기록으로 확인, 실제 비공개 diff/바이너리 재해시 아님. 원래 제출 커밋 보존 및 양언어 OwnershipCounterexample.cpp 정정값 eb48c33a6c342a424788e3c05b2cdd719b4df7f86b5a1bf5f093a986e7b80fa8 일치 확인. 
- 48k PCM32LE stereo H128/S68, 정상 두 250ms 회귀 및 복구: 12416+12032+4096=28544f=228352B, exact 100%/정상 stop·terminal/독립 소비 보고. 전체 P1 29056f=232448B, P2 28884f=231072B, 426 records/636 spans 산술 일치. 비정상 세 사례 P1 512f/P2 340f, 차이172f 정상 무손실 아님. 정상 tail 40/64/16f 확인(보고 수치). 부분 쓰기 미확정 generation 게시0, duplicate/offlane fault, 복구4096f; OwnershipTest 4개 assertion group PASS 보고. C03 정상 287360f 및 C04 기대 오류/복구8/8 이전 인정 유지. 
- IPC v2: named Local nonce 객체 및 peer 자체 handle open/RAII 정리로 remote handle 삽입/강제 회수 문제 제거하는 설계, 데이터 schema v1 유지. TransportTest 6/6 보고, disconnect/badack/noack에서 살아 있는 consumer handle 61→61, badack/noack 객체 소멸 확인, disconnect 객체 직접 부재 미시험. drain 실패/peer exit의 normal commit 거부, recovery normal commit 확인. read credit는 메모리 copy 및 validator 승인이지 파일 flush 아님. 검증된 범위에서 이전 필수 수정 목적 충족; 모든 handle 누수/악성 동일 사용자 보안 보증 아님.
- 보고된 configure/build/4개 실행 exit0, 오류0, 경고42(36 C4324/4 C4996/2 LNK4104). 원자료 7z(112002B, SHA256 c1c44e3fa40f32df7df78246aca98fb9d639e563692444e5f85f0f7b20202070), 비공개 SDK 연동 소스, 실제 바이너리 현재 파일 검색·컨테이너에서 미확보. 따라서 독립 byte 전수비교, 재빌드/실행, 직접 해시·레지스트리/ACL 실측 미수행. 구현자 원자료 검수 및 실측 보고의 범위에서 단계 진행 승인; 독립 확인 범위를 최종 통합 검증에서 사실대로 기록한다. 중복 제출/시험을 진행 관문으로 만들지 않는다.
- C05 strict explicit synchronous 경로는 기존 부분 쓰기 반례를 차단. B prefill/host 정당한 완료 통지의 계약 의존 및 same-lane 거짓 ready 검출 한계는 정당한 제한으로 기록. 표준 host deadline 인도 및 optional outputReady(no-ready/async/late)의 정상 지원, 실제 앱 latency 적합성은 A05 OPEN. 일반 호스트를 수정하도록 요구하지 않으며 필요 시 SDK 적합한 최소 호환 구현 및 영향 회귀. 다른 계정/remote 음성 시험 등 미실행 권한 확인은 통합 필수 범위 내 OPEN으로 추적; 기존 필수 안전 조건 면제 아님. P2 >2T 단기 23/19/5건은 A04 비교 자료이며 별도 합격 관문 아님.

## 2. A04 착수 구현지시
**P01 PCM 무손실·정상 공급 100% 유지 조건에서 실제 공급 안정성, 지연 및 자원 효율 비교·고도화.** 기존 [A04](A04_KO.md) 및 최신 설계자 결정 전부 적용. C05 성공 후보를 새 기준으로 고정하고 C03/A02 성공 산출물 및 WASAPI 제품/SYS/ABI v1 보존. C05 제어 v2/데이터 schema v1 유지.
1. 48kHz stereo PCM32LE, 동일 기준 ASIO 호스트·신호·부하·제품 조건에서 실제 host H=32,64,68,72f 각각 180초(명목 H 0.666667/1.333333/1.416667/1.500000ms). P2 공급 S=68f 고정. 실제 getBufferSize(min/max/preferred/granularity), createBuffers, callback H/P1 및 P2 S를 별도 증거로 확인. 네 H 지원이 구현 가능한 범위에서 기존 코드 활용 및 최소 수정, 다른 협상값 대체 PASS 금지. 128f 추가 필수 후보/최저 프레임 경쟁 금지. 일반 호스트 미검증을 기준 호스트 시험으로 대체 주장하지 않는다.
2. P01 P0/P1/P2 전량 exact, 변형/누락/중복/역순/비정상 중단0, 실제 정상 terminal·tail·독립 수신 확인. P02 clock/phase, P03 공급 간격 및 2T, P04 jitter, P05 T01/T12/T02(실제 P0 기준과 P1/P2 관측 및 공통 QPC/QPF), P06 CPU/메모리 전수 측정·기록·비교. H와 S의 2T 별도, reblock residue/residence/burst와 실제 포맷/position/시간축 구분, P0 시각 미확인 시 해당 지연 미측정. 명목 주기나 host getter를 실측 지연으로 대체 금지. 기존 유효 WASAPI 비교 자료 활용(동등 경계/조건만 직접 비교). P01만 공급 성능 합격 관문; P02~06 별도 수치 gate 없음. P01 충족 후보 중 공급 안정성 우선, 지연/자원 종합 비교.
3. 기존 8 rate 44.1/48/88.2/96/176.4/192/352.8/384kHz 및 실제 지원 PCM sample type/유효 bit·정렬·endian 확인, rate별 S=floor(rate*68/48000+0.5). 대표 실제 협상 경로별 180초. 유효한 48kHz 네 후보의 대표 관측 재사용(별도 중복 180초 불필요), 나머지 지원 rate 검증 및 실제 포맷 매핑 검증. 비트·채널 원본 보존 가능한 조합은 기존 계약 내 지원·확인, 수치 변환/SRC/DSP/가짜 패딩 금지; 불가능/미지원/미측정 분리. 실사용 부하 및 정상 stop/restart/reset/포맷 변경/복구는 기존 A04 요구 범위에서 유효 증거 재사용·변경 영향 검증. 승인 없는 시스템 설정·타이머 변경 금지.
4. 실행기는 가능한 하나로 통합, 기존 승인된 환경·도구·인증서 재사용. 일회성 잠금/재생 타이밍 요구/추가 복구 승인/불필요한 절차 금지. 실패는 원인별 최소 제품 수정 및 자체 복구 후 계속. 측정값/조건/모든 성공·실패·중단 기록, 소스/산출물 고정 신원, 원자료 native 7z 및 해시·비공개 보존. 한영 통합 결과 및 검증요청서 고정 커밋 제출. A05 A-T01/A-T02 및 A06 T03~T08 순서 유지; 라이선스 계약/외부 배포 OPEN.
본 결정은 승인된 일정의 A04 착수 승인이다. 제품 소스/68f 공급 정책/설계 임의 변경 및 신규 성능 PASS 없음.
