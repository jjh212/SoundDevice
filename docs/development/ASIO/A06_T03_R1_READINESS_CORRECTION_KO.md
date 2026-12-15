# ASIO A06 — T03 첫 실행 결과 및 유휴 D0 준비 순서 정정
[English](A06_T03_R1_READINESS_CORRECTION.md) · [T03 지시](A06_ONE_CONDITION_T03_DIRECTIVE_KO.md) · [이전 준비](A06_T03_EXECUTION_PREPARATION_KO.md)

2026-12-15 KST · 구현자 · T03 단독 범위 유지.

## 실제 실행과 복구
ASIO_A06_T03_30_20261215-170959_e0880262, 17:09:59.2404643~17:13:02.1388398 KST. Full 1053030 bytes SHA256 9660a0f09598b645daa7bc41e40085d4fc2c287311914cd5d771607ba0be04b0, Review 58911 bytes SHA256 62fe17e39db236e2a2ce93ee12a52d07fbbce51ca90296c147b4944efdae7f04. 직접 hash 및 libarchive 전량 추출, Full manifest 82/82 길이·해시 일치, 공통 81파일 byte 일치. Full에 기존 3초 복구 PCM/ETL만 포함; 실제 TIDAL 실측 미실행. 원자료 설계자 제출 및 로컬 보존.
실행기 파생 SHA256 B3FB5F5ED68883DDBA7629F87D6ADD720A2D93882AFF224D8653203BB578199D. 커널 05fd22f02a3ed4922431f785ab950bbd4ac005dc 컴파일·링크·서명 성공; 기존 C3861 재발 없음. SigningIdentity.json SHA256 67973239401AE5E655E2D3FAC3650EDA2EF566F4065285780799E071931D1728, Signed SYS 95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8, INF A3684C425EEFEAB8913213ABF488DCFD72D692FFFF41B88141F0D472130E5A1B, CAT 9CFADEFE45AE058F72FB034DF7A0006377E7A2B5F4D99E1E8419D62C0AA3E54A. 후보 설치 및 topology endpoint 확인, 이후 Query-D3에서 'D3 sole online device unavailable' 발생, T03 준비/조작 안내 및 실측 미실행.
복구 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, CAT 159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428 원래 binding과 동일. 기본 출력 role 복구 확인, 기존 승인 3초 복구 검사 P1/P2 exact 144072/144072 PASS. JournalRetained=False. loaded-memory attestation OPEN. T03 P01/P02~06/D3 실제 판정 미실행.

## 수정 근거 및 재개
동일 커널 Device.cpp 328~352행 D0Entry/Exit에서 PcmDevicePower TRUE/FALSE, PcmDelivery.cpp 869~880행 online=전원 상태, 627~632행 D3 query에서 devices/online 별개. 기존 실행기 Query-D3는 devices!=1 또는 online!=1을 동일 오류로 처리, 실제 값 미기록. 유휴 D0 이탈 가능성과 장치 수 불일치 구분 불가; D0가 실제 원인이었다고 단정하지 않는다. D0 이전에 TIDAL 안내가 차단되는 절차 문제를 정정. 정상 1개 장치에서 online=0이고 active=running=0인 유휴 상태만 허용, 잘못된 수/상태 및 offline 활성은 계속 실패, raw snapshot 기록. TIDAL 출력/독점 ON 자연 재생 안내 먼저, 실제 D0/RUN 및 TIDAL route 자동 확인 후 기존 관찰기 시작(기존 ARM after RUN 지원, PcmDelivery.cpp 1145~1155행), fresh PCM 자동 gate 및 30초. 재생 시각/Enter 강제 없음. 실제 독점 증거와 P01 별도. 제품 코드/정책/서명 변경 없음.
채팅 전달 Run_ASIO_A06_T03_R1.ps1 8445B SHA256 3459CEB1610B174F0C1B4F9310D0287C3771AB0826D93A7FC4289C376056AE0C. 이전 실제 파생 실행기 해시 일치 파일을 최소 변경, 현장 Windows AST 검사 및 파생 SHA 기록; 로컬 Windows 구문 실행 미수행. 성공한 서명 패키지 및 R2 사용자 모드 바이너리 실제 해시 고정 재사용, 새 빌드/서명/ASIO 등록 없음. 기존 안전·원복 절차 및 native7z -v400m 유지. T03 한 조건만, 다음 조건은 별도 지시. 결과 준비 기록, 최종 합격 아님.
