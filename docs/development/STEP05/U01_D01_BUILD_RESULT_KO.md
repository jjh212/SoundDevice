# STEP05·06·07 — D01 증분 빌드 성공 및 기존 인증서 서명 준비
[English](U01_D01_BUILD_RESULT.md)

2026-12-12 KST. 설계자 신규 스케줄러 실험 승인, [D01 방향](U01_R2_INTEGRATED_TIMING_TECHNICAL_INDEPENDENT_REVIEW_KO.md), [컴파일 수정](U01_D01_BUILD_HEADER_FIX_KO.md). 제품 SHA 8e067ed7f3dce4b82b91557686fde1c46fcb7b15, 빌드 runner a3067952fef8eac457f60bc5824feecfd61bba36. 실제 콘솔 MSBuild 18.10.1, WDK10.0.28000.0, Release x64, 증분 compile/link 성공. DriverVer 12/12/2026,19.31.17.149. 이전 C3861 해결. 제출 ZIP 33457 bytes, SHA256 43976A33431D2B983FF743564A5BD3CCD5BF0984E38C619E1C6561A0553FFF59 실제 해시 일치, CRC 정상, 4개 파일 확인. SYS AMD64 PE32+, security directory (0,0), unsigned. BuildIdentity JSON과 실제 SYS/INF SHA 일치, 소스 map 44개 및 두 변경 파일 일치. 상세 MSBuild log/binlog는 현장 보존, 직접 수령/검사하지 않음. 성능/수명주기/정확성/실제 설치 미검증.
 
|Artifact|Bytes|SHA256|
|---|---:|---|
|AudioCodec.sys|60928|058E93F4E39FDE38F24DB28E9336EC7658BB3D081B4C1CB56A5D226C3D30D9BC|
|AudioCodec.inf|4273|5260B006A1D9C8421A48844AD0BAC2559AA70BC86E28BCF18576929F08295AA7|
|BuildIdentity.json|994|BD37597260315A95F37454DCA806CD9DADE8BE21AACF4A46CCF833B7FBDF55F1|
|SourceBlobs.csv|6215|BF2AB43720E2F262A7CAE0BAA6E6F3E71AECD8CD16F2A146F236A09E26197C52|

기존 [서명 실행기](Sign_R2_MappedArmLabPackage.ps1)의 후보·ZIP 및 파일 해시·출력 명칭만 변경하여 사용. 기존 0E68E3B06A37FF62454387597B7BB463242015CB 인증서 및 PE 정규화 동등성/카탈로그 검증 유지. 재발급·제품 빌드 반복·설치 없음. 기존 일괄 권한으로 실제 signed SYS/INF/CAT 신원 확보 후 2차 수행. 신규 서명 결과 미확보. 2차 FAIL, 3차/STEP08 금지.
