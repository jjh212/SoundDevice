# STEP04 — 현장 04 설치 성공 및 SYS 버전 리소스 연결 수정 지시
[English](RESOURCE_BUILD_FIX.md) | 한국어

2026-12-10. 제품 0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b, 드라이버 빌드 제품 73266da35bff3eb7caa43dc8e16f58c2a69b961a, 스크립트 blob 42b5f7b1cc84e17d7afaba4eca3e76bf5959740e. 현장 실행 201544_64f45cbf. 수령 ZIP SHA256 048DA8670EF7797332B983C81560A597BFDB067BAE8A8CE4CB8717895A3F1B5C, manifest 크기 및 해시 40/40 일치, 실제 스크립트 blob 일치. SOURCE_VERIFIED 44/44, DRIVER_BUILD_PERFORMED=false, 기존 unsigned SYS/INF 및 두 EXE 해시를 원래 manifest와 대조 확인. PcmReceiver.exe 및 PcmStep04Test.exe 컴파일 완료, D-STEP04-07 PASS. 시험 서명 및 CAT membership 로그 성공, 실제 설치 성공, 동일 ROOT MEDIA 0002의 Running 서비스 및 설치 SYS/INF 파일 해시 일치. 새 signed SYS BFEC5972759020289807197303967203F242A09EF5DD049C73EECE8B26D4FC27, INF 80365B44CEAE171FD2893CFD2D4824D70FB33CD50CCAFA487EE6C1983BB99F22. 실제 PnP FriendlyName/DeviceDesc DSDPCM (Sound-Device), DriverDisplayName Sound-Device, Manufacturer/Provider DSDPCM 확인. 렌더 endpoint 실제 이름은 시험 미진입으로 미확인.

DISPLAY_IDENTITY 중단: InstalledDisplayNames.json FileDescription/CompanyName/ProductName/InternalName/OriginalFilename 모두 null. 실제 unsigned 및 signed SYS의 PE resource data directory RVA=0,size=0 확인. GitHub 실제 AudioCodec.vcxproj에 ResourceCompile Resources.rc 항목 없음. 기존 R20 SYS도 resource directory 없음. 명칭 소스 등록 시 프로젝트 연결 누락, 독립 소스 검증에서도 발견하지 못함. 제품 동작 결함으로 추정하지 않는다. TestExit=null, PCM 시험 미실행. 기존 SYS/INF 해시 및 Running 서비스 복구 확인. STEP04 HOLD.

## 목적함수
D-STEP04-08: 기존 Resources.rc를 실제 드라이버 빌드에 연결하고 확정 SYS 버전 리소스 5개 항목을 실물 바이너리에 포함시킨다. AudioCodec.vcxproj의 ResourceCompile 등록 등 필요한 최소 변경만 수행. 실제 WDK 리소스 컴파일 및 링커 입력/출력 경로 확인. 기존 RC의 확정 문자열, INF, 내부 식별자, PCM 소스, ABI, 시험 gate 보존. 명칭 검사 완화 또는 제거 금지. 새 SYS의 리소스 존재/값 검사를 설치 전에 수행하도록 절차에 반영하여 불필요한 장치 교체를 예방한다.

기존 동일 캐시에서 드라이버 리소스 컴파일/필요한 증분 링크만 수행한다. Clean/Rebuild 및 일반 제품 별도 빌드 금지. 이미 성공한 두 EXE는 새 리비전에서 사용자 빌드 입력 불변 및 기존 manifest/실물 해시 일치 확인 후 재사용; 원래 빌드 SHA 및 근거 기록. 변경된 SYS에 필요한 서명/CAT 생성, 기존 승인 Field 설치/명칭/단일 P1/P2 시험/복구 유지. 기존 증거 및 안전 조건 보존. 구현자는 수정/실행 준비만 수행, 설계자와 검증자가 실제 실행. 수정 SHA 고정 및 독립 검증 요청. STEP05 불승인.
