# Sound-Device 고도화 STEP 03 — ASIO Native DSD 공통 전송

[English](STEP03_ASIO_NATIVE_DSD_DIRECTIVE.md) | 한국어

**착수 승인.** [Windows PCM 통합 검증](STEP05_06_WINDOWS_PCM_HIGH_RATES_INDEPENDENT_REVIEW_KO.md)의 경로별 판정과 기존 ASIO PCM 기준을 계승한다. STEP 03은 [Native DSD 12개 조합](NATIVE_DSD_SCOPE_KO.md)의 공통 전송 경로 구현이다.

1. STEP 02에서 통과한 ASIO PCM 소스를 기준으로 고정한다. Native DSD 송신을 지원하는 플레이어가 Sound-Device의 **ASIO 출력 채널**에 기록한다. Sound-Device는 협상된 비트열을 기존 출력과 독립적인 **DSD를 이해하는 소비 인터페이스**로 전달한다. 첫 검증 소비자는 독립 수신 도구다. Sound-Scope는 이 계약으로 연결한다. 임의의 타사 앱에서 ASIO 입력 또는 WASAPI 캡처 장치로 소비하는 기능은 이 STEP의 지원 범위 밖이다.
2. ASIO I/O 모드 선택과 채널 타입 질의를 구현하고, 44.1/48 kHz 계열별 16·32·64·128·256·512배를 공통 처리한다. 실제 협상한 샘플 타입, 채널별 비트 순서, 호스트 버퍼 단위, 유효 비트 및 바이트 길이, 시퀀스·위치 단위를 계약과 코드에 함께 기록한다. 버퍼 환산은 협상 단위가 정해진 뒤 기존 시간 기준을 적용한다. 원본 DSD에 디더, 리샘플링, DSD→PCM 변환을 적용하지 않는다.
3. 기존 PCM 수신 ABI와 동작을 보존한다. Native DSD 세션에서는 지원을 명시한 수신기가 DSD 레코드를 해석하고 지원하지 않는 수신기는 세션을 명시적으로 거절하도록 한다. PCM↔DSD 및 DSD 계열 전환은 기존 세션의 종료·배출과 새 세션의 협상을 거친다.
4. 합성 송신·독립 수신 경로에서 포맷 식별, 채널별 비트 보존, 정상 중지, 재시작, 전환 시 이전 세션 혼입 0을 확인한다. STEP 04의 레이트별 30초 실측에 쓸 후보와 도구를 고정하고, 실제 변경 SHA, DLL과 수신 도구 해시, 구현자 검증 결과, 미실행 항목의 고정 GitHub 링크를 제출한다.
