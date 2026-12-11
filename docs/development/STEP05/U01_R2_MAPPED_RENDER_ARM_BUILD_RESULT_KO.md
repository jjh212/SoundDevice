# 일반 렌더 예약 보정 후보 Windows 빌드 검증
[English](U01_R2_MAPPED_RENDER_ARM_BUILD_RESULT.md) | 한국어

2026-12-12 KST. 설계자가 e2a0cb67 후보를 WDK 10.0.28000.0, synthetic trace 사용, Release x64 증분 Build로 실행했다. 제출 콘솔에 SamplesCommon의 StreamEngine.cpp 컴파일과 AudioCodec.sys 링크가 기록됐다. 보고된 MSBuild는 18.10.1이다. 전체 로그·binlog는 설계자 보존 상태이며, 이번 검토는 제출 콘솔 발췌와 ZIP 자체를 확인했다.

| 산출물 | 바이트 | SHA-256 |
|---|---:|---|
| 서명 전 빌드 ZIP | 32215 | 063FBCAAE1413FB211C097EF3DBAC92F95D9E111364CF3E37414AC3E208A75A1 |
| AudioCodec.sys | 57856 | 6CC8050EF33140736E285003FBA0F862FBA7A0E8D53F210CCECFC9027F6C4834 |
| AudioCodec.inf | 4272 | 0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018 |
| BuildIdentity.json | 994 | 4BBFD53357C030B68FBF26A73E97C16A094052FAA37A5C24B76B84DA7FC41845 |
| SourceBlobs.csv | 6215 | D366FE168B5C860AC0449791B3B63648A88198EA3E99F8003EDDE4F430BA6E81 |

4개 파일의 CRC를 검증했다. SYS는 PE32+ AMD64이며 내장 인증서 테이블은 비어 있다. 경로와 blob SHA 44개를 1cc792f2 및 e2a0cb67 Git 트리와 전수 대조했다. 제품 변경은 StreamEngine.cpp와 StreamEngine.h 두 파일이다. 패키지 INF와 원본 템플릿의 차이는 WDK의 DriverVer(12/12/2026,5.25.19.691), amd64 및 KMDF 1.31 치환과 마지막 개행 형식이다. CAT 생성은 없었다.

**빌드와 산출물 신원 검증 완료.** 이번 제출에서 서명·설치·재생 시험을 수행하지 않았다. 실측 성능 개선, 테스트 2 통과 또는 3차 진입 승인은 없다. [후보 범위](U01_R2_MAPPED_RENDER_ARM_CANDIDATE_KO.md)는 지정된 일반 렌더 모드이며 A52 만료 지연과 고부하 B31 미등록은 별도 미해결이다. 서명 전 산출물을 후속 후보 검증에 재사용할 수 있도록 보존한다.
