# Sound-Device 고도화 STEP 03 — ASIO Native DSD 독립 검증

[English](STEP03_ASIO_NATIVE_DSD_INDEPENDENT_REVIEW.md) | 한국어

**STEP 03 PASS.** 고정 소스 `2942f0a6891ae8e88edfbb80ec755c18aeb79f82`, 후보 DLL SHA-256 `885980AAB6E5334554F91AB56F717E69397DEB68E545776F9E0F7CAE6E9A058F`. 12개 조합의 약 2초 합성 실측과 호환성 시험을 판정했다. [고정 검증 요청 및 증거](https://github.com/jjh212/SoundDevice/blob/35b718002c347c4b3fa44461a9007abbb7578013/docs/development/UPGRADE/STEP03_ASIO_NATIVE_DSD_REVIEW_REQUEST_KO.md)

- **소스·계약 PASS.** `ASIOSTDSDInt8LSB1`은 채널별 1바이트에 시간 순서대로 8비트를 담는다. 샘플레이트는 채널당 초당 비트 수이고, `H`, `S`, 위치와 span은 채널당 비트 샘플 단위다. 스테레오 전송의 `H/4`바이트는 좌우 바이트를 교차 배치하며 입력 바이트를 보존한다. DSD 제어 스키마 5와 레코드 스키마 3을 확인했고, PCM 스키마와 레코드 크기는 기존 계약과 일치했다. [ASIO 데이터 단위](https://sources.debian.org/src/sndobj/2.6.7%2Bds1-4/src/asio/asio.h) · [고정 전송 계약](https://github.com/jjh212/SoundDevice/blob/35b718002c347c4b3fa44461a9007abbb7578013/docs/development/UPGRADE/STEP03_ASIO_NATIVE_DSD_CONTRACT_KO.md)
- **빌드 PASS.** 고정 소스에서 Release x64 후보·호스트·수신기와 계약 시험 도구를 독립 빌드했다. PCM 계약 60개, 공급 큐 정상 60개와 최소 미만 20개, 선호 버퍼 및 PCM·DSD 연결 시험을 재검사했다. 로컬 전송 테스트는 동일 사용자 프로세스 간 매핑이 허용된 환경에서 통과했다. PCM 전용 요청 거절 후 DSD 수신기가 같은 세션에 연결했다. 실기 판정에는 해시를 검증한 제출 후보의 원자료를 사용했다.
- **합성 실측 및 호환성 PASS.** 매니페스트와 원자료 252개의 크기·해시를 대조했다. 독립 검사에서 합성 입력 패턴을 재생성하고 12개 조합 모두에 대해 `S=H`, 절대 위치, 시퀀스, 정상 종료 카운터 및 연결 이후 좌우 비트 전체를 대조했다. 불일치·누락·중복은 각각 0이었다. 서로 다른 PCM/DSD 모드에 같은 숫자 레이트를 사용한 양방향 전환에서도 epoch와 포맷이 바뀌었고 이전 세션 혼입은 0이었다. 변경 전 수신기의 48 kHz/32f PCM 1,679,648프레임도 전량 일치했다. 독립 분석 JSON SHA-256 `CF1EDBF4EFD3E10197A6C586B8C71CC0FAD05B669E669A40574A3E1093B5F038`.

**STEP 04 착수 승인.** 12개 레이트 각각의 30초 연속 실측, 실제 플레이어와 Sound-Scope 연동은 아직 미검증이다. 후보를 계승해 [STEP 04 실측 지시서](STEP04_ASIO_NATIVE_DSD_FIELD_DIRECTIVE_KO.md)에 따라 판정한다.
