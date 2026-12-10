# STEP04 — 사용자 모드 컴파일 수정 독립 검증 및 재개 승인
[English](USER_BUILD_FIX_REVIEW.md) | 한국어

2026-12-10. 검토 HEAD d0f2bedc4f5f7bf3071020b65614aa246b63179a, 수정 제품 0deeed892edeb2cc6e4369dcd8bb4eafdb47ae8b, 실제 성공 드라이버 제품 73266da35bff3eb7caa43dc8e16f58c2a69b961a, 실행 스크립트 68505bc6c483400f80f53bbcd42a8e34d1c210d2 / blob 42b5f7b1cc84e17d7afaba4eca3e76bf5959740e.

독립 확인: 비절단 양쪽 product/e02 tree 44/44, PcmClient.h 1개 변경, 43개 동일, 추가/삭제 없음. HEAD 제품 및 스크립트 일치. 실제 헤더 전체 문자열 비교에서 Unknown 3개를 sdpcm::Unknown으로 치환한 결과와 수정본 동일. 드라이버 빌드 입력, ABI, 기존 시험 비교 보존. 실제 스크립트 diff 확인: 기존 캐시 anchor, 이전/현재 44개 tree 비교, 원래 manifest 및 두 unsigned 파일 해시 확인, run-local 원본 복사·재사용 provenance 기록, 드라이버 빌드 호출 제거, 사용자 빌드/설치/시험/복구 경로 보존. 실제 캐시 파일 및 Windows 컴파일/실행 미확인.

조건부 Field 실행 승인: FIELD_APPROVAL_KO.md 전제 유지. 고정 스크립트 blob 및 PowerShell 구문 검사 후 1회 실행, 원래 manifest/파일 불일치 시 설치 없이 중단. 새 드라이버 빌드 금지, 수정 사용자 도구만 빌드, 기존 시험 서명 및 설치/실제 명칭 확인/P1→P2/복구 절차 유지. ZIP 및 콘솔 제출. D-STEP04-07 실제 빌드 전 OPEN, STEP04 HOLD 및 STEP05 불승인. 검증자 제품 소스 수정 0건.
