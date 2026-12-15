# ASIO A06 — 첫 Windows 빌드 결과 및 D3Watch 헤더 누락 수정

[English](A06_INTEGRATED30_R1_BUILD_CORRECTION.md)

2026-12-15 KST · 구현자 · [통합 실행 준비](A06_INTEGRATED30_EXECUTION_PREPARATION_KO.md).
실행 ASIO_A06_INTEGRATED30_20261215-164524_4352242e, 16:45:24.4027225~16:46:24.2037371 KST.
Full SHA256 f407bd511ec7ebbdc424426afd7d6c76e3fb7345be53661ac9e31bdf8a9cb1ff (15511B), Review 4fb5ed1de3e2544f1da47944a9e297d8f0d10fe53c1dbb5d02fd7f8f74b745f2 (7542B). 양쪽 직접 hash 확인 및 libarchive 전량 추출 25/25 파일 66152/40324B. Full manifest 24/24 실제 size/hash 일치, 공통 24파일(manifest 포함) byte 동일. 비공개 patch만 Full, ReviewScope만 Review. 원래 실행기 SHA256 ef8be2c857ee18a605eae1406d580efa8d0806a9b3d231f8b1bdb2aa1ed34e7b 일치.

현장 원본 package 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, CAT 159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428. 기존 서명/카탈로그 확인 성공. VS18/MSVC19.51.36260 SDK10.0.28000.0. FrozenSourceCheck 17개 확인, NativeDriver/관찰기 후보 source identity 기록. ASIO DLL, AppObserver, WindowTest, NaturalWindowStartTest, StageWindowTest 빌드 성공; 3개 테스트 PASS, 자연 PCM40조건 PASS. PcmA06Natural30Test.cpp 컴파일/링크 단계 성공(후속 D3Watch 컴파일 도달, batch errorlevel 검문 통과). D3Watch.cpp line38 C2039/C3861 std::to_wstring 미정의. BuildPublic exit1. D3OwnershipTest 및 kernel candidate 빌드 미실시, SYS/DLL 설치/등록 및 T03~T08 측정 미실시, JournalRetained=False. 실행기는 설치 전 실패 경계에서 정상 차단. 원래 package post-run 직접 재해시 증거 없음; 소스 실행 순서 및 현장 RunStatus로 변경 미실시 확인. P01/D3 현장 판정 없음.

원인: 표준 <string> 직접 include 누락. 수정 커밋 2c2d5ca23f073a3b3badb7751e234bda4a82c246에서 D3Watch.cpp에 <string>, <cstddef>, <cwchar> 명시. 기존 blob 450576e2b3df0f1a06c89da7512c1b5fcc623122 → 8e39fa05ab6587946bbea288baa5b4476caec1f3. 관찰기 실행 로직 및 제품 수정 없음. 신규 Windows 컴파일 미확인.

교체 실행기 Run_ASIO_A06_Integrated30_R1.ps1 173132 bytes, SHA256 5e4f5917a49cfde72522fd4227bba1d51f6554043987c12df658981312a77cba. 기존 실행기에서 publicRev 및 D3Watch blob 고정값 두 곳만 교체, 역치환 후 byte exact 확인. D3 커널 후보 6c59c0e19e0d6b2716ca902a9ae0170150a904b1, ASIO 후보 및 모든 다른 source/hash, 설치 전 검사 및 복구 규칙 불변. 실제 Windows build/검사/서명 전제 유지. 이번 실행은 실측이 시작되지 않았으므로 수정된 단일 실행기에서 정상 preflight 후 최초 T03~T08 관측을 진행한다. 성공한 실측 반복 없음, 중간 승인 요청 없음. 빌드 환경은 기존 검사 재수행, 승인된 제품 보존.
