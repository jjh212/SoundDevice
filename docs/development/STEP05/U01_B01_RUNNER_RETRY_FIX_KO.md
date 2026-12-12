# STEP05·06·07 — B01 실행 잠금 폐지 및 A52 실험 재개

[English](U01_B01_RUNNER_RETRY_FIX.md)

2026-12-12 KST. 설계자 콘솔 제출: STEP07_PhaseB01_A52_20261212-201701_346f5d7c, runner e9767d3f916e62c40c103128a0e84d2efb396e70, ZIP SHA256 보고 7F44464C6B60FDE2CA8EC27242BA4EE6362842C60E1C392B8DBDF9103995FF02 (ZIP 미수령). 후보와 rollback 서명 및 catalog 검증 성공. EXACT_SIGNED_PACKAGE_REUSE 단계에서 Stage execution already consumed로 중단. EXIT=2, NORMAL=0/1, RECOVERY=NOT_NEEDED. 이번 호출에서는 설치/실측 미수행; 이전 marker가 가리키는 실험의 실제 완료 여부는 미확인.

설계자 지적: 180초 시험에 약 2시간 소요, 일회성 실행 제한으로 지연. 실행 잠금은 구현자의 잘못된 해석. 개정 헌법 4-1 및 설계자 진행 지시에 따라 영구 .used 검사/생성/소진 조건을 삭제. 기존 파일은 삭제하지 않고 무시한다. 실행별 독립 결과 폴더와 ExecutionRecord.json을 보존하되 재실행 제한으로 사용하지 않는다. 동시에 서로 다른 프로세스가 드라이버를 교체하는 것만 예방하기 위해 OS가 자동 해제하는 임시 배타적 파일 핸들을 유지한다. 파일 존재는 실행 차단 조건이 아니다. A52 48k16 stereo exclusive/event 180초 1회/호출, 자동 반복 없음. 동일 B01 제품 6453b2a1876d1ed5f639b869f18f1edad36ec951, 기존 signed ZIP/인증서/시험기/rollback 사용. 측정 함수와 자동 복구 본문 byte-identical 확인. 기존 필수 설치 전 파일·서명·바인딩·복구 검증 유지. 추가 빌드/서명/승인/사용자 입력 없음. 수정 실행기는 Windows 미실행. 기존 전체 2차 FAIL 및 3차/STEP08 금지.