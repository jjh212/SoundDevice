# ASIO A06 — T03 R2 패치 범위 정정 (R2A)
[English](A06_T03_R2A_PATCH_SCOPE_CORRECTION.md) · [R2 원인 기록](A06_T03_R2_PROCESS_IDENTITY_CORRECTION_KO.md)

2026-12-15 KST · 구현자 · T03 단독.
R2 실행기 SHA256 40C7AA69F6A88B08DD475E29C184B05767A481BB8EA0B1FD4D13F0AD063DFAA9. 설계자 콘솔에서 line14 'Expected three TIDAL identity sites'로 설치 이전 중단. 원인: Run-Simple 3개(기존 1개 + T03/R1 추가 2개) 외 미실행 Run-Cross에 2개(원본 206, 211행)가 남아 전체 파일은 5개. 제품 변경/설치/실측 미수행.
R2A는 원본 R1 파생 SHA 검증 유지, Run-Simple과 Run-Cross 경계의 고유성 확인 후 Run-Simple 내부 3개만 수정. 외부 2개 및 미실행 T06 함수 그대로 보존. 원본 Library 텍스트 및 기존 T03/R1 패치 삽입부 대조로 3+2 확인, 범위 치환 모의검사 3개 변경·0개 잔존·외부 2개 유지. R1 실제 fixture 3파일 SHA 재확인 완료. 기존 AST 및 실제 게이트 재생 자체검사 유지. Windows PowerShell 런타임은 여기서 실행 불가하므로 설치 전 현장 자동 검사에서 실제 결과 확인. 제품 소스, 바이너리, 서명, 복구, 관측 조건 변경 없음.
채팅 전달 Run_ASIO_A06_T03_R2A.ps1 8260 bytes SHA256 ED3FAF07075D543581EC1FA3E6DA1952300FF1FBE6583B833187B5A6E4466734. 신규 빌드/서명 없음. T03 외 시험 없음. Windows 기본 출력 원하는 물리 장치, TIDAL 내부 Sound Device/Exclusive ON, 정상 재생 및 완료 후 정지. 이 기록은 설치 전 실행기 오류와 정정이며 실측 합격 아님.
