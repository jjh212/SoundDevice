# STEP05·06·07 — B01 증분 빌드 성공 및 기존 인증서 서명 준비
[English](U01_B01_BUILD_RESULT.md)

2026-12-12 KST. [독립 실험 지시](https://github.com/jjh212/SoundDevice/blob/946441d79b21ab139b9d57507b91488b27383e71/docs/development/STEP05/U01_D01_APC_LIFECYCLE_INDEPENDENT_REVIEW_KO.md). 제품 6453b2a1876d1ed5f639b869f18f1edad36ec951, 실행기 fc0ca6e7dd0f0ef57cecf44008046932a3753442. 실제 콘솔 MSBuild18.10.1, WDK10.0.28000.0, Release x64 compile/link 성공, DriverVer=12/12/2026,20.6.13.283. 제출 SoundDevice_PhaseB01_20261212-200557_4ef014be_UnsignedBuild.zip 32498B, 실제 SHA256 A838F23D09A1C505C6A0935DB4121DBC821FFEB301C43865637AF8E139FB78C2 콘솔 일치. 4개 항목 CRC 정상. AMD64 PE32+ SYS, security directory (0,0), unsigned. BuildIdentity의 SYS/INF 해시 실제 일치. 제출 source map 44행, 변경 2개 일치; 빌드 실행기의 44개 후보 map을 Git tree와 대조하여 일치 확인. 상세 MSBuild log/binlog 미수령, 현장 보존.

|Artifact|Bytes|SHA256|
|---|---:|---|
|AudioCodec.sys|57856|AD86F7A80365747B1DD47E93D05D3858C237303CA2D515F9C4F616ED2625DA37|
|AudioCodec.inf|4272|E94784AA98F783B6BE5D42082F2229BD52A22B55CE6463E4535CAD84774C9EF9|
|BuildIdentity.json|994|2F7F3D89A30A51EA839E3A3E974936C16A5869233FCD7FCF8046EA6A7BB00CAC|
|SourceBlobs.csv|6215|DFE702B975DAC6470456BBDE5042CABA7F3C374C6B10340F805A256ACD68CD16|

기존 [서명 실행기](Sign_R2_MappedArmLabPackage.ps1)의 후보 및 ZIP/파일 해시와 출력 명칭만 갱신. 기존 0E68E3B06A37FF62454387597B7BB463242015CB 인증서, PE 정규화 동등성 및 catalog 검증 유지. 서명 성공 후 승인된 A52 180초 1회만 수행. 새 시험기, 추가 원인 계측, 전체 2차 반복 없음. D01/기준 제품 동결. 아직 서명·설치·성능 및 PCM 미검증. 2차 FAIL, 3차/STEP08 금지.
