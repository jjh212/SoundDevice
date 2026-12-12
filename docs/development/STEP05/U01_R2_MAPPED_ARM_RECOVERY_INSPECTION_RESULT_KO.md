# STEP05·06·07 — Mapped-arm 후보 현장 복구 신원 검사 결과
[English](U01_R2_MAPPED_ARM_RECOVERY_INSPECTION_RESULT.md)

2026-12-12 15:24:46 KST. 기존 [인수인계](U01_R2_SUPPLY_HANDOVER_20261212_KO.md) 및 [읽기 전용 검사기](https://github.com/jjh212/SoundDevice/blob/2c47e2a12ccd5ca678e7a8a89426d0fc85e679fa/docs/development/STEP05/Inspect_R2_MappedArmRecovery.ps1), blob 3f38d6daa7fc361e03f25a55b61e1510d4285d13. 설계자 제출 콘솔 전사 확인; JSON 파일 직접 재해시는 미수행. 보고 SHA-256 D27F01D7CDEB24CBA362F0DB48FEA5BB334CE90DCDDD1F51CC5149681980F425. 현장 원자료 보존. 검사 오류 0, 장치·신뢰 변경 false.

## 관측
- 기준 1cc792f2, 후보 e2a0cb67. 현재 ROOT/MEDIA/0002, oem104.inf, AudioCodec Running. SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED로 직전 rollback과 일치. 실제 loaded-memory 및 PCM 성능 확인 아님.
- 기존 GUID 690a1ba6-c779-42bb-9a53-acd1e2563c37: registry 부재, PnP 미조회, 비활성. 복구 후 GUID 372faa0a-b579-472d-9701-c0b90083d497: registry 존재, DeviceState 1, PnP OK, 토폴로지 일치. 실제 앱 routing 미확인. 원래 GUID의 단순 비활성화가 아니라 현재 조회 경계에서 부재 확인. 원래 GUID 복원 불가능이라고 단정하지 않는다.
- DriverStore의 원본 및 직전 rollback 각 1개 정확 SYS/INF/CAT hash 일치. rollback signature/catalog 검증 true. 후보 ZIP SHA256 8E685DAB84170867C9CA22A3F85CBF8888B06DD490898F099F12262179B9EF31, 내부 SYS/INF/CAT 및 signature/catalog 검증 true. 기존 인증서 0E68E3B06A37FF62454387597B7BB463242015CB, private key 보유, Root/Publisher 및 60분 여유 true, 만료 2026-12-19 01:43:22 KST.
- 후보 제품 diff는 기준 대비 StreamEngine.cpp/.h 두 파일로 직접 Git 비교 확인. 이전 실패에서 GUID 재생성의 직접 원인 미확정.

## 판단 및 후속
Microsoft [Default Audio Endpoint Selection](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/default-audio-endpoint-selection) 및 [Endpoint ID Strings](https://learn.microsoft.com/en-us/windows/win32/coreaudio/endpoint-id-strings), 확인일 2026-12-12: 드라이버 제거/재설치, KS reference string/pin ID 변경 등은 endpoint 재생성 및 사용자 설정 손실을 유발할 수 있고 일반 endpoint ID는 업데이트를 가로질러 안정적이지 않을 수 있다. 이는 일반 기술 근거이지 본 사건의 직접 원인 입증이 아니다. 이전 실행의 DiagnosticEndpoint.json, AfterStagingEndpoint.json 및 SetupAPI 해당 설치 구간을 기존 FileHashes.csv와 대조하여 변경 최초 경계를 확인할 필요가 있다. 원래 GUID를 레지스트리로 강제 복원하거나 새 GUID를 원래와 동일하다고 처리하지 않는다. 지원되는 앱 선택/라우팅 복원은 안전 대안 후보이나 기존 정확한 GUID gate를 변경하는 결정은 설계자 권한이다. 설계 변경 없이 진행 가능한 소스 작업은 계속한다. 기존 검사 반복·재빌드·재서명·복구 목적 반복 설치 금지. 현장 설치는 HOLD, 2차 FAIL 유지, 3차 및 STEP08 금지. 새 후보의 성능은 미측정.
