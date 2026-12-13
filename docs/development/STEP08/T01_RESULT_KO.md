# STEP08 — T01 YouTube Windows 공유 관측 시험 준비 및 결과
[English](T01_RESULT.md)

2026-12-13 KST. [T08 추가 개정 승인](START_T01_DIRECTIVE_KO.md) `669f423b6705c346ca7dc79ce0836a738811eb6b`. T01 우선, T02~T08 동일 승인 범위 보존. T08은 foobar2000/D2R 독점 먼저, TIDAL/Sound Device 독점 다음, 서로 다른 엔드포인트 동시 독점 및 혼입/종료 독립성 검증. 현재 T01 준비 단계, 미실측.

## 인수 및 범위
[최종 공급 성능 독립 승인](../STEP05/PROBLEM_REFINEMENT/FINAL_RESULT_KO.md): 68f PCM16 stereo exclusive/event 8/8 P01, 180초 각 1회, 제품 `1cc792f2c234e2e0985143571127f1b17b3d6677`, SYS `8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450`. 기존 STEP06/07 [포맷](../STEP06/DIRECTIVE_KO.md) 및 [수명주기/부하](../STEP07/DIRECTIVE_KO.md) 계약 유지. 최종 승인서는 전수 재감사 아님; 별도 기존 승인 증거의 완전성은 여기서 재확인하지 못함. [P01 결과](../STEP05/PROBLEM_REFINEMENT/P01_RESULT_KO.md), [복구 독립 검증](../STEP05/PROBLEM_REFINEMENT/P02_C02D_RECOVERY_INDEPENDENT_REVIEW_KO.md) 참조. 제품/ABI/서명 변경 없음.

## 구현과 자체검수
- 관측기 `product/e02/tools/PcmAppObserveTest.cpp` commit `3c460202c54064ae96ab7aba1559a661d17f7f40`, blob `07e47042d879a2ea8aa9723033568bc47dbc9e6b`. 기존 final tester 소스와 PcmClient.h, PcmContract.h 그대로 재사용; 별도 외부 앱 관측 진입점만 추가. P1 실제 trace 전체 헤더/PCM 및 P2 전체 헤더/PCM/연속 시퀀스 비교, 정상 STOP/drain/누락/FAULT/B11/13/31/trace loss 검증. 기준신호/독점 render 개설/loopback 없음. 실제 포맷/프레임 분포, 68f 매핑, Windows MixFormat/기본 출력, Chrome 세션 관측. 세션 조회는 수신 경로 밖에서 실행. 직접 ACX share-mode 플래그와 앱 원본 P0 미확인; T01/T02 지연 미측정, T12 실제 P1→P2, P1/P2 클럭·위상/간격/2T/지터, 자원 수치 기록. P2 비단조 시 해당 클럭값 미측정. 자원은 계측 프로세스이며 startup 포함. 앱 경로는 사용자 설정과 Core Audio 세션 증거의 결합이며 보호 우회 없음.
- [실행기](Run_STEP08_T01.ps1) commit `abbc6f0b46f03ec476dcdd2922a44c2bc536922e`, blob `cc3034722e868b4723e4d1d12fddbd53a7c7853a`. 기존 유효 패키지 및 복구 시험기 재사용, 설치/원복·신원·저널·즉시 보존·자동 압축. T01에서 의도적으로 변경한 기본 출력 역할 차이는 기록, 원복 완료라고 위조하지 않음. 장치 포맷/PCM/설치 신원 확인 유지. 기존 ARM 계약은 source RUN 전이어야 하므로 재생 정지 → ARM → YouTube 시작 → 연속 30초 관측 → STOP/drain → 탭 종료 → 복구. 30초는 구현자 제안 시간(별도 신규 성능 수치 합격 관문 아님), 시작 허용 45초, P2 미공급 3초는 관측기 중단/원인 기록용. 측정 완료 또는 명시적 실패 자료는 보존, 압축 재시도 시 재측정 없음. 원본 D:/SoundDeviceLab/STEP08_T01에만 보관, Review에서 PCM ETL/bin 제외. 실제 음원 원본 업로드/공개 금지.
- Windows 빌드, 실행, 실제 Chrome 공유 호환성, P01 판정, 68f 협상 일치 및 복구 모두 아직 미확인. T01 실패 재현 시 원인 경계 소스/로그 확인 후 최소 수정; T02~T08 미실측. 이 문서는 검증 요청 또는 PASS가 아님.
