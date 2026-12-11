# STEP05·06·07 — 공급 안정성 읽기 전용 사전 확인 결과 및 독립 판정 요청
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_PREFLIGHT_RESULT.md)

[독립 사전 확인 승인](https://github.com/jjh212/SoundDevice/blob/c18c174e62da6f7e7ce2209e34139438443fd5d3/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_RUNNER_REVIEW_KO.md). **승인된 읽기 전용 확인 1회 실행 완료. 실행기 hash/Windows parser PASS, 기존 signer 시간 조건 및 cache 존재 확인. 실제 EXE·rollback hash/signature 출력 부재로 실행 준비 전체 HOLD.**

## 사용자 제공 콘솔 직접 확인
- 고정 revision 04d37f3e745d20fbd48287baf85fbae03c2371b1의 두 파일 다운로드 및 SHA256 비교 후 Inspect 실행. 오류/throw 없이 PowerShell prompt 복귀. Inspect SHA256 96557822DA378B9B4F8AE9F90EC1AF5DD992220B7A0065029D419539CC62BE53는 호출 측 gate를 통과한 기록; 실제 Inspect hash 값 별도 출력 없음.
- RunnerSHA256 0E71ABD6CB5D1958BC4F797DE76F0BA6710FAD676CCF871D1F96D94B9144A6CE, HashMatch True, ParserErrorCount 0, PSVersion 5.1.26100.10248.
- 기존 signer 4FBA74B65B856551C8AB7639AA7AD75AADAE7360, NotBefore 2026-12-10 03:10:07 KST, NotAfter 2026-12-12 03:20:06 KST, HasPrivateKey=True, TrustedPublisher=True, TimeMargin60=True. 출력 당시 기존 60분 조건 충족; 만료됐다는 앞선 준비 보고 정정. 마지막 허용 시각은 엄밀히 2026-12-12 02:20:06 KST 이전. 검증/승인/빌드/서명/3단계 전체 수행 가능 시간 보장 아님. 명목 신호만 42분9초, 별도 설치/복구/빌드/저장/검토 소요 및 각 gate 재확인 필요. 새 signer 출력 없음; 현재 유효성은 다시 확인해야 함.
- BuildIdentitySHA256 6E6A959E2D5278BEE23E745BD60BFF68CBD0483417D28705F99D73DB89A5721D 일치. BuildRoot basename IntegratedBuild_20261211-212612_3f36aff0, CachePresent=True. 실제 source44/unsigned SYS/INF/tlog/clone 적합성 검증은 아님.

## 남은 증거 및 판단
Inspect 마지막 foreach에서 EXE와 rollback SYS/INF/CAT의 실제 hash 및 SYS/CAT signer/status 결과가 콘솔에 표시되지 않았다. BuildIdentity 출력 후 여러 빈 줄이 있다. 서로 다른 형식의 객체가 동일 PowerShell 자동 table 출력으로 처리된 가능성은 있으나, 파일 존재/부재나 내부 명령 성공을 이 출력만으로 확정하지 않는다. 기존 원본 ZIP/manifest의 역사적 해시와 현재 실제 파일 검증은 구별한다. 원본 폴더의 BuildIdentity는 조회됐으나 실제 EXE/rollback path는 미확인. 사전 확인 재실행 및 새로운 현장 명령 제공 없음(승인된 1회 사용 완료).
기존 signer가 실제 현재 유효하며 원래 rollback의 SYS/INF/CAT bytes, 동일 signer 및 catalog/trust와 60분 조건이 확인될 때에는 원본 동일 복구 경로를 우선 검토할 수 있다. 새 서명/동등 복구 패키지는 아직 확보·승인하지 않았다. 기존 원본과 동일 해시로 복구한다는 주장, 전체 3단계 가능성 및 설치 승인은 미확정. 신규 runner의 별도 승인 JSON/rollback 증거 hash, 현장 source/package/signature 및 안전 gate 모두 유지. 다음 조치의 필요성과 범위는 독립 검증자가 판단. 사용자에게 추가 실행 요구 없이 제출.
제품 f4aeed9a055d5c8e96be52bdca382d199235f5ce, tester 및 두 runner 동결. 빌드/서명/설치/실측0, G04 미해결, 전체 HOLD/STEP08 대기.
