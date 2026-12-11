# STEP05·06·07 — 서명·복구 준비 방법 및 누락 증거 한정 확인
[English](U01_R2_INTEGRATED_SUPPLY_STABILITY_SIGNING_RECOVERY_PREPARATION.md)

[독립 계속 지시](https://github.com/jjh212/SoundDevice/blob/392cce713acd82d9b5d7f1d923043fa81d90a3dd/docs/development/STEP05/U01_R2_INTEGRATED_SUPPLY_STABILITY_PREFLIGHT_REVIEW_KO.md). 기존 signer로 3단계 전체를 시작하지 않는다. 기존 제품 f4aeed9a055d5c8e96be52bdca382d199235f5ce, tester, 원본 및 신규 long runner 동결. 빌드/서명/설치/실측 미승인.

## 1. 단일 누락 증거 확인
[한정 확인 도구](Inspect_U01_R2_Stability_SigningRecovery.ps1)는 기존 Inspect 전체를 반복하지 않고, 인증서 후보의 현재 메타데이터 및 누락된 EXE/복구 파일의 해시와 서명만 명시 JSON으로 출력한다. 신규 인증서/신뢰/부팅/드라이버/재생 변경 없음. 원본60s 디렉터리에서 pinned manifest(994행) 및 네 대상 항목을 확인; 대상이 없으면 정확한 380663693B 원본 ZIP SHA 확인 후 임시 디렉터리에 5개 항목만 복사하고 종료 시 그 임시 복사본만 제거. 전체994 파일 재해시는 기존 실행기에서 수행, 이번은 대상4개에 한정. 기존 HQ02B rollback 실제 세 파일도 대조한다. 기존 WDK SignTool verify /pa /v 및 catalog membership /c의 반환값만 기록. 서명 실패/출력 누락은 숨기지 않음. private key export/개인 경로 출력 의도 없음(오류 문자열에는 경로가 포함될 수 있어 공유 전 개인 경로 삭제 가능). 실제 Windows parser/현장 실행은 아직 미수행; 호출 전 parser 및 고정 script hash 검사. 출력은 JSON BEGIN/END 구간만 회수한다.

## 2. 정상 lab signer 확보 우선순위
기존 [Prepare_R2](https://github.com/jjh212/SoundDevice/blob/392cce713acd82d9b5d7f1d923043fa81d90a3dd/experiments/E01_E02/20261210/scripts/Prepare_R2.ps1) 및 [STEP04 실행기](https://github.com/jjh212/SoundDevice/blob/392cce713acd82d9b5d7f1d923043fa81d90a3dd/docs/development/STEP04/Run_STEP04_Field.ps1)는 이미 존재하는 lab certificate 및 TrustedPublisher를 사용하는 절차다. [서명 준비 문서](https://github.com/jjh212/SoundDevice/blob/392cce713acd82d9b5d7f1d923043fa81d90a3dd/docs/SIGNING_READINESS_KO.md)는 시험 서명을 승인 개발용으로 제한한다. 정식 배포 서명 경로와 별개.
- 현재 이미 승인·신뢰된 signer 중 private key, code-signing 용도, 신뢰 chain, 유효기간, 실제 서명 가능성 및 동일 signer로 candidate와 rollback 유지가 가능한 것을 우선한다. 24시간 잔여는 일정 여유를 위한 제안이며 기존60분 gate 변경이 아니다. 현재 실제 가용 signer 미확정.
- 없다면 담당자가 승인된 lab certificate 발급/갱신 절차로 충분한 유효기간(예: 7일)을 가진 코드서명 인증서를 마련한다. 새 thumbprint 및 기존 환경에서 요구하는 공개 인증서 신뢰 등록은 별도 권한 승인 후에만, 승인된 격리 시험 호스트에 한정한다. 개인키 내보내기/공유 금지. 기존 boot 정책 변경 금지. 새로운 인증서 발급/신뢰 변경/서명 명령은 본 제출에서 실행하거나 요청하지 않는다. 실제 조직/로컬 발급 권한 및 방법은 현재 미확인.

## 3. 복구 패키지 준비 (별도 실제 작업 승인 필요)
원본 rollback SYS/INF/CAT은 동결 해시 보존. 동일 원본과 유효 서명 조건을 충족하는 signer가 없으면, 별도 디렉터리의 복구 후보 복사본만 승인된 signer로 다시 서명한다. 기존 서명 제거가 필요한 경우 SignTool의 정상 서명 제거 기능을 **복사본에만** 사용하고, 원본과 후보의 서명 제거 비교용 별도 복사본의 SHA256을 대조한다. 일치하지 않으면 동등성 HOLD(PE checksum/서명 영역 차이만이라도 추가 근거 없이는 승인 주장 금지). 원본 INF byte 동일 강제, 기존 Inf2Cat으로 새 catalog 생성 후 SYS/CAT 서명과 catalog membership 검증. 실제 서명 결과, 이전/신규 해시, 비교용 unsigned/서명 제거본 해시, INF 일치, 실제 signer/유효기간, 도구 반환값, 원본 보존, 복구 대상 및 installed identity를 RollbackEquivalenceEvidence.json에 기록할 계획. 이 증거는 **실제 서명 및 비교 완료 후** 작성하고 SHA256 고정하여 검증자에게 제출한다. 현재 증거 JSON 없음, 동등성 미입증. 승인된 새 signer로 candidate도 동일 서명하며 이후 세 단계 동일 바이트 유지. 실제 복구 동작은 미검증이며 신규 실행기의 60분·원래 설치 신원·복구 해시·동일 signer/catalog·12GiB·격리호스트 조건 유지.
실제 Stage1 실행 승인 JSON은 검증자가 위 증거와 runner SHA256, candidate, signer, 복구3해시 및 evidence hash 검토 후 고정. 현재 생성하지 않음.

**현재:** 누락된 원본 신원과 현재 signer 후보 확인만 진행 가능. 실제 유효한 전체 3단계 signer/복구 경로 확인 전 빌드·서명·설치·실측 HOLD. G04 미해결, STEP08 대기. 추가 제품/시험기/기존 실행기 변경 없음.
