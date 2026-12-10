# E03 — 실제 증거 ZIP 수령 및 구현자 무결성 확인
[English](ARTIFACT_RECEIPT.md) | 한국어

원본 E03_Preparation_20261210-145026_EvidenceRecovery_20261210-145210.zip, 393842 bytes, SHA256 55C4A9C50A4EA269503B3AFED3C0A6DC6480B2DC3C1D2E875488A28A37BA105A. 설계자 제공 콘솔의 값과 실제 수령 ZIP 재해시 일치. ZIP CRC 검증 PASS, 파일 66개(자체 해시 제외한 manifest 65개+manifest), 중복/미기재 대상 없음(자기 자신 제외). FileHashes.csv 7005 bytes, SHA256 0F42601B484B27E275AE1D13BC25712A9F22F431B16DE2F3F9A68A25600A1B13. 65개 파일의 길이와 SHA256 전수 대조 65/65 PASS. 원본 PreparationStatus.json은 READY_FOR_INSTALL_REVIEW, ExitCode=0, original contract, DriverInstalled=false, PcmMeasured=false, upstream 58f72a6abc0aec3672561c4c81c6618344f64643, frozen common 7747bda8dc5c2c42958f9a85456f3fd719532aed. 원래 부분 manifest도 실제 ZIP에 보존됨. 실제 로그에서 빌드 및 /pa 서명/카탈로그 확인 성공 기록 확인. 새로운 Windows 서명 검증이나 독립 검증자 승인을 수행하지 않았음.

원본 archive의 37개 소스 파일을 고정 upstream Git blob과 비교: 32개 그대로 일치, 5개 CRLF→LF 정규화 후 일치. 계측 적용 소스 37개와 archive 비교: driver/adapter.cpp, driver/driver.cpp 두 파일만 변경, 나머지 35개 바이트 동일. 원래 계약 패키지임. SYS/INF/CAT 실제 파일 전체 해시 별도 [수령 검증표](ARTIFACT_RECEIPT_HASHES.csv). 실제 Windows 로드, Endpoint 관계, 공통 시험기 컴파일, 1ms 계약, PCM 실측 미검증.

## 공개 증거와 원본 보존
저장소 public, 원본 ZIP에는 로컬 사용자 경로가 포함된 로그/JSON, PDB 및 4 OBJ가 있음. 헌법에 따라 원본 ZIP은 공개하지 않고 실제 수령본 및 사용자 로컬 원본을 보존한다. 공개 파생본 E03_Preparation_20261210-145026_PublicEvidence.zip, 156659 bytes, SHA256 D1D3D60063D038F0B1966F8AD450F3190016BC8CF3FA64447ECD0774ADB2289B, 64개 파일: 원본 바이트 50개(원본 manifest 포함), 경로 비식별 11개, 분류표/공개 해시표/안내문 3개. PDB/OBJ 5개 제외. 실제 시험 SYS/INF/CAT 및 라이선스·소스 archive와 계측 소스는 바이트 변경 없이 포함. 공개 파생본은 원본 ZIP과 별도 SHA, 원본 해시는 비식별 로그의 해시로 사용하지 않음. 테스트 서명 시험용 자료이며 정식 드라이버 배포/릴리스 아님.

현재 연결된 GitHub 작업 도구는 첨부 파일 바이트를 직접 업로드하는 파일 참조 인자를 제공하지 않으므로 공개 ZIP 바이너리 Git 등록은 아직 미완료. 설계자가 공개 ZIP을 이 실험 폴더에 업로드한 뒤 실제 Git 객체 해시 확인 필요. 원본 ZIP을 공개하지 않음. 독립 검증 요청, 설치/PCM HOLD.
