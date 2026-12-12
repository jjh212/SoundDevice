# STEP05·06·07 — D01 컴파일 오류 수정 및 증분 빌드 재개
[English](U01_D01_BUILD_HEADER_FIX.md)

2026-12-12 KST. 설계자 제출 실제 콘솔 기록: Build_20261212-192554_34aad946, MSBuild 18.10.1-1.26427.6+3cd27c13e, WindowsKernelModeDriver10.0. 기존 D01 39275f2e 빌드, runner 5b39226b. StreamEngine.cpp L616 C3861: ZwWaitForSingleObject 식별자 없음. exit1, unsigned ZIP 생성 전 중단. 설치/서명/실측 없음. 상세 log/binlog는 기존 현장 폴더 보존, 이번에는 콘솔만 수령.

원인: 실패 시 thread handle을 기다리는 문서화된 API의 선언은 ntifs.h에 있고 기존 Private.h의 wdm.h/ntddk.h에 없다. [Microsoft API 문서](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ntifs/nf-ntifs-zwwaitforsingleobject) (2026-12-12 확인). StreamEngine.cpp 최상단에 ntifs.h 포함(Private.h 이전). 수정 제품 SHA 8e067ed7f3dce4b82b91557686fde1c46fcb7b15; cpp blob d5d08fa44cbeb063798d7b9b781a1c48195eec85. 함수 본문, 정상/실패 경로 동작, 보호, 수명주기, E02 및 시험기 불변. 선언 임의 재작성 없음. 기존 증분 빌드 스크립트의 후보 SHA와 cpp blob을 갱신하고 기존 DeadlineD01Build_39275f2e2572 캐시를 그대로 사용. 해당 cpp의 직전 실패 blob만 교체 전 허용하며 빌드 전후 전체 후보 source map 검사는 유지. 새 실행기/재빌드용 캐시 복제/인증/입력/승인 없음. Windows 재컴파일 및 이후 서명·실측 미수행. 기존 2차 FAIL, 3차/STEP08 금지.
