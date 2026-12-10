# STEP04 — SYS 리소스 연결 독립 소스 검증 및 증분 실행 승인
[English](RESOURCE_BUILD_FIX_REVIEW.md) | 한국어

2026-12-10. 검토 HEAD ec6d25c4c77ad6d9489d49eeccec322f6b87b406, 수정 제품 021614ae722d5e23dad35bc5f86e7248296d4587, 기존 사용자 도구 빌드 제품 0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b, 실행 스크립트 9ea0b400a6d5b1eb9d3479df32af9171dead56f0 / blob c96c8fe86f9754cf4c172cf6098fea8e296deb6e.

독립 확인: 비절단 product/e02 tree 44/44, AudioCodec.vcxproj 1개 변경, 43개 동일, 추가/삭제 없음. 실제 프로젝트의 추가 ResourceCompile ItemGroup 제거 시 이전 파일 문자열 동일. Resources.rc blob 04205adb76e36de8d669a4d8581f2c2f8f45e8a3 보존. HEAD 제품/스크립트 일치. 실제 스크립트 diff 확인: 두 제품 tree 대조, 기존 사용자 manifest 및 EXE 해시 검증/복사/원래 신원 보존, 사용자 재빌드 제거, 동일 캐시 및 단일 MSBuild /t:Build, Resources.res 경로/해시 기록, unsigned/signed PE resource directory 및 5개 버전 문자열 검사, 기존 설치/시험/복구 경로 유지. .res 실제 경로 및 RC/LINK 실행, SYS 버전 리소스 값, 캐시 실물, Windows 실행은 미확인. .res 자체는 ZIP에 복사하는 것이 아니라 로컬 경로 및 해시를 기록한다.

**조건부 Field 재개 승인.** FIELD_APPROVAL_KO.md 전제 유지. 고정 스크립트 blob과 PowerShell 구문 검사 후 1회 실행. 선행 신원/버전 검사 실패 시 설치 금지. 기존 EXE 재사용, 필요한 증분 빌드, 시험 서명, 명칭 검사, 단일 P1/P2 시험, 기존 드라이버 복구. ZIP/콘솔 제출. D-STEP04-08 실제 확인 전 OPEN, STEP04 HOLD, STEP05 불승인. 검증자 제품 변경 0건.
