# ASIO A05 — 각 30초 FIX 및 자동 측정·현장 안내 정정 완료
[English](A05_30S_CORRECTED_PREPARATION.md)

2026-12-15 KST · 구현자 · [정정 지시](A05_30S_EXECUTION_CORRECTION_KO.md) · 기준 65a095487a2641e37e8355e4c7c03b6866928881. [이전 준비](A05_INTEGRATED_PREPARATION_KO.md).

기존 실행기 6bf9dd1a2ed5485c3640c19589e758c7002592c3bd05676c5b82d53143465c17 및 6개 embedded source 실제 해시 일치. 기존 후보 MeasureHost 실제 소스의 30/180 허용 확인. 동결 DLL/측정기 재빌드 없음. 기존 C03/WASAPI 및 A04 증거 유지. 신규 실행기 74714B, 180초 실행기 대체. A-T01 48k H=S64 30초 자동, A-T02 실제 H=S 및 rate 30초 자동, 합계60초. 준비/정리 제외. 기존 observer transport/queue 및 CMake 동일, AppObserver/WindowTracker/WindowTest 세 시험 소스만 변경. 신규 측정기/부하/제품 수정 없음.

A-T01 기본 출력 수동 설정 및 Enter 제거. 기존 reference 실행 인자 30; 시작 안내, 실행 경과(프로세스 준비/종료 포함), 종료 후 HostMeta의 실제 begin/end QPC 및 실측 초 출력. 동결 host가 실제 시작 QPC를 종료 시 기록하므로 중간 실측 시간을 추정해 표시하지 않음. 안전 소유권 해제 후 A-T02 진행. A-T02 기존 endpoint/session 자동 조회; DSDPCM 가상 장치가 현재 기본 출력으로 확인되는 경우에만 실제 endpoint 목록과 mmsys.cpl 재생 탭 변경/원복 안내, 변경 실제 관측으로 진행. 자동 시스템 설정 변경 없음, endpoint 미확인 OPEN.

기존 사용자 앱으로 foobar2000 x64를 이번 실제 앱으로 선정(정확한 현장 버전은 실행 전후 process path/FileVersionInfo, 설치 후보 별도 기록; 설치/컴포넌트/로컬 UI 실제 확인 전). 공식 ASIO component https://www.foobar2000.org/components/view/foo_out_asio 및 일반 Output 메뉴 https://wiki.hydrogenaudio.org/index.php?title=Foobar2000%3APreferences%3AOutput, 참고 설정 https://audioabsolute.md/en/good-to-know/setting-up-foobar2000-musicbee-and-roon/ . 콘솔 실제 WAV 전체 경로, File > Preferences > Playback > Output > Device ASIO: DSDPCM (Sound-Device), Active DSPs 비움, ReplayGain None/preamp0, volume0dB, File > Add files, Play, 30초 완료 후 Stop, 필요한 경우 File > Exit, 설정 원복 명시. 기존 올바른 값 유지, ASIO H 강제 없음. 다른 앱 메뉴 추측 금지. 외부 앱 자동 stop은 정확한 인스턴스/다른 재생 영향을 보장하지 못해 수동 Stop 한 번만 필요 시 안내; 소유권 미해제 시 정상 종료 안내, 강제 종료 없음.

관찰기 준비부터 자동 arm QPC, prefill/선행 all-zero 제외한 최초 유효 nonzero record에서 자동 시작, 이후 침묵 포함 전 레코드 단일 epoch 연속성, P1 QPC로 최초→마지막 >=30초(블록 경계 초과분 기록). Enter/Read-Host/Arm.txt 제거. 5초 실제 PCM QPC milestone, start/done distinct marker, 미완료/연결 실패 별도 표시, 대기 시간 제한 없음 및 Q 취소, 재시험 없음. 실제 media fixture는 기존 300초 WAV 유지(측정 시간 아님). P1 독립 raw 및 P0 실제 시각 OPEN, publication→P2 copy 및 media→P2 exact 구분. T01/T02 실제 P0 없으면 미산출. 제품 소유권 안전 확인 후 등록 정리 및 full/review native -v400m, 실제 결과 폴더/모든 volume 및 SHA256 경로, 콘솔 전달 안내. 미복구 소유권 남으면 임시 등록 보존 및 실패 기록, 외부 앱 강제 종료 없음.

변경된 30초 WindowTracker 단위시험 GCC/Clang C++20 -DNDEBUG strict warnings, Clang ASan/UBSan PASS: 5H 관측 경계, automatic startup exclusion, 시작 이후 silence 포함, sequence/frequency/QPC/overflow 거부. 기존 assert 기반 Release 실행 위험(검사 제거 및 loop 정지 불능)을 명시적 CHECK로 수정. 기존 80조합/5555000f observer queue 증거 재사용. 6 embedded source SHA256 실제 확인, 180/Read-Host/Arm.txt 실행 참조 없음 정적 확인. Windows PowerShell parser 및 Windows observer 빌드/실행 미수행. 실제 앱 메뉴의 설치 버전별 차이는 현장에서 확인, 미표시/미감지 안내 포함. 기존 DLL 및 측정기 변경 없음; A05 PASS 사전 주장 없음. A06 보류.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A05_Integrated30.ps1 |e94145d5f582110a85df82dac40c71215db3dc9f670de3fe69a02485a50f393d|
| AppObserver.cpp |277ba42d6c2265049f23afb1409b9ee318ee0a5de20854796d04d6bf179ce7e6|
| WindowTracker.h |636635c3baa4d9210868b1b10ef4d51abbe589c64c97eca40e5bd00ebfc28e33|
| WindowTest.cpp |c6c6f48574e2c97e1cfe4eca38ca187ca16a162cc1326a26d647efbbe71c5527|
| ObserveTransport.h (unchanged) |e9589af43a7c96a8c51080d91819d08aab3c34d310e5583fb7403795cb3dc4a6|
| ObserveQueue.h (unchanged) |28c2c65acbca51c99a42deb1c37cb3839f7d689ae353c2db8a675c46a10640f4|
| Test-only CMakeLists.txt (unchanged) |a737e6d25680ecb8393f68c459063a3b883aa0d099028d296afba39a280a5c95|
| Adopted adaptive DLL |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
| Frozen MeasureHost.exe |bd116408e73349e174ccf7a7f5735c716baf3a09105bef7ec884a57b48f6f465|
| Frozen MeasureConsumer.exe |40176b7af40b414e544c81acb8f1831d3dde2ae3e7dfddcec3848b33a658a260|
