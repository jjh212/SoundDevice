# STEP04 — 현장 03 드라이버 빌드 성공 및 소비 프로그램 컴파일 수정 지시
[English](USER_BUILD_FIX.md) | 한국어

2026-12-10. 제품 73266da35bff3eb7caa43dc8e16f58c2a69b961a, 스크립트 blob 626671355bba9f6860ceb81315f9d6208c87e6db. 실제 실행 200254_25c3f5db. 수령 ZIP SHA256 B4654D9BEE8333EEEEA5EDAE067B638088E4DD37E4B4438CAB961C3B61765B6D, 내부 manifest 크기 및 SHA256 17/17 일치, 스크립트 blob 일치. SOURCE_RESTORED_COUNT=3, SOURCE_VERIFIED=44/44. Synthetic_MSBuild.log: 성공, 오류 0/경고 0, 8.70초. D-STEP04-04/05/06 해당 현장 재검증 PASS. 드라이버 SYS/INF 실제 바이트는 이번 ZIP 미포함(로컬 캐시 manifest 존재는 실행 경로로 확인, 실제 파일 해시 별도 확인 필요). USER_BUILD 실패, UpdateAttempted=false, Recovery=NOT_NEEDED, signing NOT_REACHED. 기존 설치 유지. STEP04 HOLD.

## 목적함수
D-STEP04-07: 실제 사용자 모드 컴파일 C2872 3건 해소. PcmClient.h 130행 두 참조 및 272행 한 참조의 Unknown을 sdpcm::Unknown으로 명시한다. Windows SDK winioctl.h _MEDIA_TYPE Unknown과 충돌. 실제 PcmReceiver.cpp 및 PcmStep04Test.cpp에는 별도 Unknown 참조 없음; 두 프로그램 모두 해당 헤더 포함. 다른 기능, ABI, 드라이버 소스, 비교 gate 변경 금지. 두 사용자 프로그램 전체 컴파일에 필요한 확인된 결함만 수정하며 오류 미확인 PASS 금지.

이미 성공한 드라이버를 다시 빌드하지 않는 경로를 준비한다. 새 제품 SHA에서 드라이버 빌드 입력 전체가 이전 제품과 동일함을 tree/blob 비교로 확인하고, 이전 리비전 DriverArtifacts_73266da35bff3eb7caa43dc8e16f58c2a69b961a.json의 도구/구성/소스 신원 및 SYS/INF 실제 SHA256 일치를 확인한 경우에만 재사용한다. 새 리비전의 manifest에 원래 빌드 제품 SHA 및 재사용 근거를 명시한다. 원래 manifest 변조, 검사 우회, 근거 없는 재서명/재빌드 금지. 불일치하면 설치 전 중단. 기존 캐시 경로 유지, 수정 사용자 도구만 빌드 후 기존 승인 Field 절차로 시험 서명, 설치, 이름 확인, P1/P2, 복구. 기존 서명 및 격리 조건 유지. 구현자는 수정 및 스크립트 준비만 수행하고 설계자/검증자가 실제 빌드·시험 실행. 변경 SHA 고정 후 독립 검증 요청.
