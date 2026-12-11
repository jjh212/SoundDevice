# 일반 렌더 예약 보정 후보 실험실 서명 검증
[English](U01_R2_MAPPED_RENDER_ARM_LAB_SIGN_RESULT.md) | 한국어

2026-12-12 KST. 설계자가 기존 실험실 인증서로 e2a0cb67 진단용 x64 패키지를 서명했다. 출력 ZIP SoundDevice_MappedArm_20261212-053044_ffc2d863_LabSigned.zip의 실제 크기는 40,363바이트, SHA-256은 8E685DAB84170867C9CA22A3F85CBF8888B06DD490898F099F12262179B9EF31이다. 13개 모든 항목의 ZIP CRC 통과 및 경로 중복 없음.

| 파일 | SHA-256 |
|---|---|
| 서명된 SYS | 24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8 |
| INF | 0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018 |
| 서명된 CAT | 64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E |

SYS와 CAT 내부 PKCS#7 서명 검증 및 실제 지문 0E68E3B06A37FF62454387597B7BB463242015CB 일치. 제출 SignTool 로그에서 SYS/CAT Authenticode 및 CAT의 SYS/INF 포함 확인 4건 모두 성공, 오류·경고 0. 내장 서명 영역과 PE 체크섬 정규화 후 SYS 이미지 57,856바이트가 서명 전과 완전 일치하고, INF와 빌드 신원 및 44개 소스 맵도 동일하다. 서명 인증서 만료는 2026-12-19 01:43:22 KST이며 타임스탬프는 없다.

스크립트의 마지막 ZIP 검사는 Inf2Cat이 작성한 audiocodec.cat 소문자와 기대 AudioCodec.cat을 대소문자까지 비교해 실패했다. 이 커밋에서 경로의 대소문자를 구별하지 않도록 수정하고 정확히 한 개의 항목 및 해시 확인을 유지했다. 이미 제출된 ZIP은 재서명·재포장이 필요 없다. 이번 확인은 실험실 서명·패키지에 한정한다. 실제 부팅 정책, 드라이버 설치·시작이나 원래 엔드포인트 복구를 검증하지 않았다. 테스트 2는 현재 장치·실제 복구 경로 확인 필요, 테스트 3은 2차 통과 후 진행.
