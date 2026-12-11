# STEP05·06·07 — 서명·복구 준비 독립 승인 및 한정 확인 지시
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_SIGNING_RECOVERY_REVIEW.md)

**준비 방법 적합. 누락 증거 한정 확인 및 정당한 서명·복구 준비 승인. 실제 제품 빌드·설치·실측 HOLD.** [제출](https://github.com/jjh212/SoundDevice/blob/4923f62e2708d1dba97780b8431277732314f042/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_SIGNING_RECOVERY_PREPARATION_KO.md). 제품 후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce, 기존 시험기 및 long runner 동결.

## 독립 확인
- 392cce71→제출은 신규 Inspect 1개 및 한영 보고서 2개 추가뿐. 제품/기존 runner 수정 없음.
- Inspect_U01_R2_Stability_SigningRecovery.ps1 실제 원본 98행 전부 검토. Git blob 17431ec845c1ae3e81097ffc7f682c76e9bbb590, base64 원본 6289B, 독립 계산 SHA256 A2E63B784566EBE596695152F4BEEEF6C9F5BB8BB9D4AA64A0A43E6ABD70B19B. L6–13 고정 EXE/rollback/manifest/ZIP 값은 기존 승인 long runner와 일치. L55–85 원본 디렉터리 또는 검증된 ZIP의 대상5개만 임시 복사, manifest 대상4개 확인, L87–88 실제 원본4개 및 HQ02B rollback3개 확인, L94–98 명시 JSON 출력. L90–93 생성된 임시 디렉터리만 제거. 서명/설치/재생/신뢰/부팅 정책 변경 없음.
- Windows parser/실제 현장 결과는 미확인. 인증서 조회는 현재 사용자 My 및 기존 signer/TrustedPublisher 후보의 메타데이터에 한정하며 EKU·chain·실제 key 사용 가능성까지 입증하지 않는다. SignTool /pa 및 catalog membership의 성공은 kernel 수용·실제 복구 성공과 구별. 출력 Error=null이나 exit0만으로 승인 금지: 각 대상 Exists/HashMatch, signature/SignTool exit 및 catalog 결과를 개별 판단. 전체 manifest 재해시는 기존 long runner가 수행.

## 계속 진행 — 준비를 한 번에 묶는다
1. 위 고정 revision/해시 및 Windows parser 확인 후 한정 Inspect 1회 승인. 기존 전체 Inspect 반복 금지. JSON BEGIN/END 구간만 회수, 민감 경로 제거 가능. 실제 파일 누락/서명 실패는 숨기지 않는다.
2. 기존 승인·신뢰된 유효 lab signer 우선 사용. 충분한 유효기간은 3단계 동일 패키지/복구에 필요한 일정 여유로 판단; 제출의24시간/7일은 제안이지 추가 gate 아님. 없으면 정당한 lab 전용 코드서명 발급/갱신 및 필요한 공개 인증서 신뢰 설정의 구체적 승인 절차를 사용. **호스트 신뢰 설정 등 권한 변경은 실제 소유자/관리자의 명시 승인 없이는 실행 금지**. 기존 부팅 정책 변경/보안 우회/개인키 export 금지. 설계자 개입은 필요한 권한 승인에 한정.
3. 실제로 승인된 유효 signer가 확보되고 원본 파일 신원 확인이 통과하면, 별도 복사본의 복구 패키지 준비 방법을 승인한다. 원본 SYS/INF/CAT 불변, INF byte 동일, 서명 제거 비교용 별도 복사본 SHA 일치 및 실제 코드 동등성, 서명/새 catalog/member 검증. 불일치는 자동 수정하거나 완화하지 말고 HOLD. 새 signer의 권한 승인·적합성 확인 전 서명 실행 금지. 실제 원본/신규 해시, 동등성·서명 증거를 RollbackEquivalenceEvidence.json에 기록. 원본 복구 패키지와 신규 서명 복구 후보의 신원 분리. 제품 후보 빌드/설치 금지, 기존 복구 준비 외 서명 범위 확대 금지.
4. 별도 계획 보고 반복 없이 확인 결과, 실제 signer/rollback 준비 결과 및 고정 evidence SHA를 한 번에 제출하도록 한다. 사용자 권한 승인이 필요하면 그 필수 조치만 요청한다. 새 signer/복구 경로가 없으면 구체적 차단 사유 보고. 실제 설치/복구 동등성은 현장 검증 전 미확정. 검증자가 실제 증거 검토 후 Stage1 실행 승인 JSON을 확정; 본 문서는 그 승인 아님. 기존60분/12GiB/격리호스트 및 복구 gate 유지.

제품·시험기 추가 변경, 재빌드, 별도 시험 없음. G04 미해결, 전체 HOLD/STEP08 대기. 검증자는 문서만 등록한다.
