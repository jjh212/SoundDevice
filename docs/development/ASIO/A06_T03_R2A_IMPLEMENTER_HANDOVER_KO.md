# ASIO A06 — T03 구현자 교체 및 R2A 실행 직전 인수 지시
[English](A06_T03_R2A_IMPLEMENTER_HANDOVER.md)

2026-12-15 KST · 설계자 교체 결정 · 인수 HEAD c4cb7263548f6aacc03f0dc5a66c2b4cb51d7b54.
[헌법](../../../AGENTS_KO.md) · [T03 단독 지시](A06_ONE_CONDITION_T03_DIRECTIVE_KO.md) · [R1 관측 실패](A06_T03_R2_PROCESS_IDENTITY_CORRECTION_KO.md) · [최종 R2A 정정](A06_T03_R2A_PATCH_SCOPE_CORRECTION_KO.md).

## 1. 교체 사유와 인수점
설계자는 반복되는 실행기 오류로 구현자 교체를 결정했다. 최종 수정 실행기를 다운로드한 상태에서 인수한다. 설계자 메시지에는 Run_ASIO_A06_T03_R2.ps1로 표시되었으나 최신 GitHub 정정 문서에는 R2A 파일명이 명시되므로 실제 다운로드 파일의 해시로 구별한다. 최종 R2A 실행/측정 완료 증거 없음. 이전 R2는 설치 이전 오류로 중단했다. 기존 승인 결과 및 실패 증거 모두 유지, 새 실험 설계 금지.

## 2. 기존 확인 결과와 반복 오류
첫 T03에서 커널 05fd22f02a3ed4922431f785ab950bbd4ac005dc 빌드·링크·서명 및 설치 성공, signed SYS SHA256 95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8. 유휴 D0 상태를 잘못 판정하여 첫 측정 차단. R1에서 실제 TIDALPlayer.exe PID18764(app-2.48.0), Sound Device 활성 세션93회, D3 snapshot 129개 중 online=1/running=1/active=0 92개, WASAPI RUN/STOP 성공 보고. 실제 앱 식별을 ^tidal$로 제한하여 PCM 관측 시작 실패. 실제 독점 개설/협상 PCM/P01~06 OPEN. R1 복구 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, 3초 복구 exact144072/144072 성공 보고, journal 없음. 원자료 재해시 미수행.
이후 R2는 T03 Run-Simple 3개와 미실행 Run-Cross(T06) 2개를 구분하지 않고 전체 파일의 정규식 발생 수 3개를 요구하여 설치 전 중단. Library 이전 R2 실행기 13~16행에서 전체 body 3개 강제 및 전체 치환 코드 직접 확인. 전체 5개 자체는 구현자 보고 근거. 최신 R2A는 Run-Simple 범위만 3개 변경, 외부 2개 보존 및 모의검사 보고. 제품 소스, 바이너리, 서명, 복구 계약 변경 없음. Windows 실행 미확인.

## 3. 후임자의 첫 작업
- 최종 제공 실행기 Run_ASIO_A06_T03_R2A.ps1, 8260B, SHA256 ED3FAF07075D543581EC1FA3E6DA1952300FF1FBE6583B833187B5A6E4466734. 이전 R2 7390B SHA256 40C7AA69F6A88B08DD475E29C184B05767A481BB8EA0B1FD4D13F0AD063DFAA9는 사용하지 않는다. 설계자가 이미 다운로드한 파일의 실제 이름/해시를 기존 명령 안에서 자동 확인하고 일치한 최신 파일을 재사용한다. 이번 인수에서 다운로드된 최신 원본 바이트를 직접 확인하지 못했다. 새 파일 다운로드나 신규 실행기 제작을 불필요하게 요구하지 않는다.
- 원본 R1 파생 SHA256 32F66546B93576D5B8E4FD6E6CDBEF691F8A139E7D832E3A048BFA052251E8A9 및 기존 서명 후보/사용자 모드 바이너리 재사용. 새 빌드/서명/ASIO 등록 불필요. R2A의 실제 적용 범위와 기존 129개 snapshot replay 검사를 활용하여 실행하지 않는 함수 또는 전체 문자열 개수 때문에 T03을 차단하지 않도록 확인. 필요한 실제 안전 검사는 유지, 추가 형식적 검문/패치 체인/실행 명령 분할 금지.
- 사용자 확인 완료: Windows 기본 출력 Acer X34 P, TIDAL DSDPCM(Sound-Device), Exclusive ON, Max. 올바른 설정은 유지하고 다시 변경/확인 요구하지 않는다. 실행 전 실제 필요한 조작과 콘솔 안내만 정확히 설명: 단일 명령, 정상 음악 재생, 자동 30초 측정, 완료 후 필요한 정상 정지. 기대 주파수/기준 WAV/Enter/다른 앱/추가 부하 없음. T03 단독, T04~T08 진행 금지.
- 실제 관측 가능한 P1/P2 exact 및 정상 공급, P02~06, 실제 독점 경로/협상/terminal 및 복구 기록. 미확인 OPEN 유지. 실패 시 기존 증거로 원인 수정 및 자체복구 후 계속, 반복되는 실행기 결함을 설계자 조작 탓으로 돌리지 않는다. native 7z -v400m/해시/한영 결과 고정 링크. 이번 인수인계는 제품 소스 변경, R2A 실행 또는 실측 PASS 인증이 아니다.
