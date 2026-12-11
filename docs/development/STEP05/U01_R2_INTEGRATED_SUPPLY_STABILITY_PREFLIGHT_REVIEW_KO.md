# STEP05·06·07 — 공급 안정성 사전 확인 독립 판정 및 서명·복구 준비 지시
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_PREFLIGHT_REVIEW.md)

**실행기 신원/Windows parser 및 cache 존재 보고 적합. 읽기 전용 승인 1회 소진. 실제 빌드·서명·설치·실측 HOLD.** [제출](https://github.com/jjh212/SoundDevice/blob/ad09225b7ae89c7bc6c43799c4919c3939fcaccc/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_PREFLIGHT_RESULT_KO.md). 직전 c18c174→제출 변경은 결과 한영 문서2개뿐. 이전 독립 raw runner hash와 보고된 SHA256 일치, HashMatch True, ParserErrorCount0, PS5.1.26100.10248, BuildIdentity SHA6E6A959E2D5278BEE23E745BD60BFF68CBD0483417D28705F99D73DB89A5721D 일치 및 CachePresent True. 실제 콘솔은 현재 검증 대화/Library 검색에서 확보되지 않아 제출 보고에 근거한 판정이며 실제 cache source44/unsigned SYS/INF/tlog, EXE·rollback 실제 파일 hash/signature/cert·catalog는 독립 미확인. 출력 누락을 파일 부재로 판단 금지. 이전 만료 단정 정정: 보고 당시 signer4FBA74B65B856551C8AB7639AA7AD75AADAE7360 private key/trusted publisher/60min margin True. 

## 실행 경로 결정
2026-12-12 01:33:30 KST 현재시각 조회 기준, 기록 만료03:20:06에서 기존60min gate 마감02:20:06까지46분36초. 세 단계 신호 명목42분9초(최대 보완 wall time 및 설치/복구/빌드/서명/저장/검토 제외), 잔여4분27초뿐. 모든 단계 동일 signed SYS/CAT 및 signer/rollback identity를 유지해야 하므로 기존 signer로 전체를 무리하게 시작하지 않는다. 이는 시간·비용 판단이며 새 성능 기준 아님. 기존 signer가 현재 실제 유효하다고 단정하지 않는다.

## 다음 조치
- 기존 C01/C02 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce, 기존 tester 및 원본 runner/성공 패키지 보존. 추가 제품 수정/시험기/전체 사전확인 반복 금지. 단일 증분 빌드 계획 유지.
- 구현자는 전체 1→2→3차와 복구에 충분한 유효기간의 정상 승인 lab 서명 경로를 우선 확보할 준비 방법을 제시한다. 이미 승인·신뢰된 유효 signer가 있으면 우선 활용; 없으면 정당한 신규/갱신 서명 절차와 필수 사용자 권한 조치만 명시. 신뢰 또는 부팅 정책의 무단 변경, 만료 인증서 사용 금지. 이 문서는 실제 인증서 발급/신뢰 변경/서명 실행을 승인하지 않는다.
- 누락된 EXE 및 원본 rollback SYS/INF/CAT 신원·유효 서명은 기존 원본 ZIP/manifest 및 승인된 read-only 절차를 활용하여 서명·복구 준비의 한 번의 확인에 통합한다. PowerShell 출력 누락은 명시 출력으로 해결, 전체 Inspect 반복 금지. 실제 기존 원본과 별도 유효 복구 패키지 구분. 원본 INF byte 동일 및 코드 동등성/서명/catalog/해시 근거, 기존 rollback 보호와60min gate 유지. 새로운 signer가 필요한 경우 원본 성공 패키지를 덮어쓰지 않고 별도 복구 후보의 정당한 서명 경로를 제시. 실제 복구 등가성 증거와 승인 JSON의 신원 준비를 한 번에 제출. 불필요한 사용자 개입 금지.
- 실제 승인 가능한 signer/rollback 확인 전 Build/Sign/Install/실측 금지. 준비 완료 시 검증자가 Stage1 실행 승인 여부 결정. G04 및 G01~05 실측 미해결 상태와 전체 HOLD/STEP08 대기 유지. 검증자는 문서만 등록.
