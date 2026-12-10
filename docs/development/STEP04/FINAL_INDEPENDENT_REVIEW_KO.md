# STEP04 — 최종 독립 검증 및 STEP05 진행 승인
[English](FINAL_INDEPENDENT_REVIEW.md) | 한국어

2026-12-10 KST. 검증 대상 보고 HEAD 3ba7251fc8690211762622d8f2865bf80a184122, 동결 제품 f766e19df9a11219de8543c4594bd9d0513e76e5, 성공 스크립트 7c12773492f1134dc1513c4cf8bb24ee42c50520 (blob 9a1e39d88fbc47ccf162c5b73fe39cede3b38edb). [헌법](../../../AGENTS_KO.md) · [일정](../../E02_DEVELOPMENT_SCHEDULE_KO.md) · [STEP04 지시](DIRECTIVE_KO.md) · [최종 제출](FINAL_REVIEW_REQUEST_KO.md).

## 판정
정상 PCM 취득/전달 구현과 제출된 정상 실행 결과 인정, 소스 검증 PASS, **STEP05 진행 승인**. 원본 바이트 독립 확인 HOLD, 간헐 중단 및 후속 안정성/호환성 OPEN. STEP04 전체 결함 종결 또는 제품 최종 PASS가 아니다. 헌법 제2조에 따라 후속 단계에 비차단 잔여를 분리 추적한다.

## 직접 확인
- 비절단 Git 트리 path/blob/mode 비교: 성공 제품, 실행 스크립트 커밋, 동결 HEAD 및 제출 HEAD의 product/e02/ 44/44 동일. 등록 ProductBlobs.csv 44/44 일치. 성공 스크립트 blob 동일. 재사용 수신기 빌드 0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b의 consumer/ 및 PcmContract.h 동일, 시험기 빌드 f3dcf2e13f3d9a0688616ae8c039cd8337a3cfa5의 consumer/·tools/·PcmContract.h 동일. 바이너리 자체 독립 확인은 아님.
- StreamEngine.cpp 850–885: ACX 반환과 PcmSubmit 분리, 실제 링 포인터/offset 전달. PcmDelivery.cpp 605–771: 초기 세대 예외를 pre-RUN/raw1/current=next=0/빈 두 슬롯/정상 제출로 제한, RUN 중 실제 중복 fault 유지. 보호/format/credit 및 MDL 검사 후 원본 bytes 복사, 잠금 밖 완료. PcmClient.h 실제 IOCTL/IOCP 및 논리 순서, STOP drain 확인. PcmStep04Test.cpp 260–357: 전수 P1/P2 비교, 헤더/순서/누락/중복/ETW 및 P0 token/tail, 정상 terminal gate 확인. Run_STEP04_Field.ps1 505–619,628–710: 재사용 manifest 및 해시 검증, 설치 신원/정확한 endpoint/실제 PCM gate/실패 복구/성공 유지 조건 확인.
- [FinalBoundary.csv](evidence/20261210/FinalBoundary.csv) 24개 전사 이벤트: 초기 branch3 세대0, RUN branch2 세대1, branch30 정상 publish 및 이후 연속 공급이 코드와 부합. [FinalResults](evidence/20261210/FinalResults.txt) 2001 records, 144072/144072 frames (144000+72 명시적 zero-tail), 변형/누락/추가/중복/역순/metadata/sequence/P0/ETW loss 0, execution_ok=1, terminal=5/3. 22:11 증분 빌드 4.64s 오류/경고 0/0, 22:17 동일 패키지 재사용 및 성공 설치 유지, exact live 이름 DSDPCM(Sound-Device)는 구현자 제출 근거. 새 컴파일/서명 실증으로 바꾸지 않는다.
- [이전 실패](evidence/20261210/PreviousFailureResults.txt) 동일 제품 1846 records/132912 exact prefix 후 execution_ok=0, terminal=6/6, branch13 보고. 성공 1회로 간헐 실패 종결 금지.
- 원본 ZIP 및 보존 묶음의 라이브러리 레코드를 찾았으나 raw-byte 접근 권한 제한으로 열 수 없었다. 원본 ETL/P2/바이너리/manifest/SHA256 재검증 HOLD. 공개 전사 및 소스만 독립 검토했다. 기존 원본의 별도 접근/보존을 추적하며 이 이유만으로 재실험하지 않는다.

## 후속 귀속
D-STEP04-01 정상 전달 성공 제출 인정, 실물 증거 독립 확인 OPEN/HOLD. D-STEP04-09 초기 pre-roll 정상 공급 인정, 동일 제품 중도 fault OPEN — STEP07 안정성에서 원인/재현·수정 검증. D-STEP04-02/03 전원/종료 경쟁, D-STEP02-01 EOS/전환 등 STEP07 OPEN; D-STEP02-02 실제 제품 trace/파일 제외와 D-STEP02-03 가상 마이크 제외는 소스 조치 및 최종 STEP09/10 설치·패키지 확인을 구분. 기존 STEP01 잔여 보존. STEP08 [공유 및 복수 앱](../STEP08/YOUTUBE_CONCURRENT_ACQUISITION_KO.md), [타 DAC 동시 재생](../STEP08/EXCLUSIVE_OTHER_DAC_KO.md) 3개 설계자 과제 OPEN 유지, 지금 수정하지 않음. 실제 원인은 미확정. STEP04 약 4h 설계자 보고(계획 2.5h), 초과 약 1.5h; 독립 시간 측정 아님. 최대 예산 및 일정 자체 변경 없음.

## 결정
[STEP05 착수 지시](../STEP05/START_KO.md) 승인. 성공 제품/스크립트/설치 상태 동결. 검증자는 소스 수정, Windows 빌드, 설치, 실행을 하지 않았다. 빌드·자체검수는 설계자와 구현자 담당. 기존 E02 preflight 성공 스크립트 재실행 금지. 후속 단계 고유 목적에 필요한 실측만 수행하고 원자료 보존. 최종 배포 및 성능/안정성/포맷/앱 검증 면제 없음.
