# ASIO A05 — A-T02 44.1kHz 기준 PCM 비교 완결 실행 준비
[English](A05_AT02_44100_PREPARATION.md)

2026-12-15 KST · 구현자 · [독립 승인/완결 지시](A05_30S_INDEPENDENT_REVIEW_KO.md) · 기준 dfac8d77966815854503bc3ad183303daa08ed17. [기존 실측](A05_30S_INTEGRATED_RESULT_KO.md).

## 기존 자료 우선 확인
기존 Full archive 직접 SHA256 재확인 74ed7fafcb8516cb3586249408c9de815aefa6c847c45837ac47db81b66b48a7. 이전 추출 원자료의 실제 WAV는 48000Hz signed16 stereo 14400000f, 실제 앱 P2 전체 1510528f 44100Hz PCM32LE. 기존 24bit 인덱스 fixture의 modular inverse 9121617을 이용하여 전체 P2에서 원본 signed16 left-aligned 값의 가능한 source index를 직접 대조: 개별 가능한 index 235913개, 연속한 두 프레임이 원본 index+1로 일치하는 경우 0. 실제 재생 파일/설정의 독립 증거 없음(기존 OperatorInstruction는 요청값일 뿐). 이 결과는 서로 다른 rate 및 실제 media 미확정 하의 원자료 비교 가능성 분석이며 드라이버 PCM 변조 판정 아님. 변환/보정/허용오차로 우회하지 않는다. 기존 자료로 exact 완결 불가. 지시된 A-T02 단독30초 1회만 준비.

## 구현 및 검수
기존 Run_ASIO_A05_Integrated30.ps1 및 6 embedded source SHA 직접 검증. 동결 DLL, MeasureHost/Consumer 및 17 source identity 기존 그대로, 실행기 검증 후 observer/WindowTest만 빌드. A-T01 승인 재실행 코드 제거. 기존 test-only transport/queue 및 CMake byte 동일. AppObserver, WindowTracker, WindowTest만 수정. 44100Hz signed16 stereo 300초 deterministic WAV(프레임 index를 24bit 순열로 부호화) 생성, 실제 WAV SHA256 생성/재생 후 고정 해시 검증. 실제 관측 H=S 자동, 강제 없음. 기존 prefill 및 leading zero 제외, 실제 44100 및 비영 PCM 전체 단일 record의 reference index/모든 바이트 exact 확인 후 자동 30초 QPC 구간 시작. 첫 비일치 nonzero record 하나는 부분 startup 경계로 기록하고 다음 nonzero record만 확인; 두 번째 불일치 또는 실제 rate 불일치 시 미완료 marker, 자동 재시험 없음. nonzero 시도 후 조기 정상 종료도 실패로 확정. 측정 시작 후 모든 연속 record(침묵 포함) 수집. 실제 미일치 내용은 최종 전수 비교로 판단. 준비 시간 제한 없음/Enter 없음. 30초 경계 포함 양끝 frame count 및 실제 QPC 기존 정의 유지.
비교기는 기록된 source_first_frame과 first_seq로 실제 생성 WAV의 해당 구간을 직접 읽으며 헤더/rate/format/length contract 및 결정적 generator consistency 확인. signed16을 signed32 left-aligned (×65536, 수치 변환/DSP 아님)으로 표현해 전량 비교. 일치/불일치 frame·sample 수, 최초 불일치 offset, source offset, expected frames, MATCH/UNMATCHED/OPEN, 실제 및 기대 Window*.pcm SHA256 출력/manifest 보존. 중간 mismatch에서 조기 성공/조기 비교 중단 없음. 원본 파일 없음/비교 불가 시 OPEN. 앱 내부 독립 P1 raw/P0 완료 시각/T01/T02 OPEN 유지, publication→P2 및 media→P2 비교와 구별. 정상 terminal/실제 공급시간 및 P02~06 관측 기존 유지.
GCC/Clang C++20 -DNDEBUG strict warnings 및 Clang ASan/UBSan WindowTest PASS(5H의 30초 경계, 44.1 fixture 전체 record identity/offset, corruption rejection). 실제 비교/생성 함수 동일 소스 추출하여 GCC portable test: 44100 WAV 헤더/13230000f 확인, 1323264f source offset17408 exact 100%, actual/expected digest 동일; 한 샘플 1bit 변경 후 1323263f exact, mismatch frame/sample1, 최초 mismatch offset100, UNMATCHED exit1. 합성 시험이지 현장 PASS 아님. 6 embedded source hash 확인. Windows parser/build/실제 앱 실행 미수행.

## 설계자 안내 및 보존
이전 실제 foobar2000 2.25.8.0 DarkOne x64, D:/11.Music/foobar2000-DarkOne/foobar2000.exe; 현재 실제 버전 자동 기록. 사용자 스크린샷의 정확한 표시명 **ASIO+DSD : DSDPCM (Sound-Device)** 사용. A-T02 준비 표시 이후 Ctrl+P > Playback > Output > Device 선택/Apply/OK; 필요한 경우에만 DSP Manager Active DSPs 없음, ReplayGain None/preamp0, 볼륨0dB. ASIO+DSD로 PCM 그대로, DSD 변환하지 않음. 메뉴의 상세 변환 옵션 실제 값은 미확인, 추정 금지. File > Add files에서 실제 콘솔 경로의 A05_AT02_KnownPCM_44100_16bit_300s.wav만 선택하여 재생; 다른 기존 음악 재생 금지. 실측 시작/경과/완료/불일치 marker 콘솔. 30초 완료 또는 미완료 판정 안내 후 Stop, 소유권 미해제 시 File > Exit 정상 종료; 외부 앱 강제 종료 없음. Windows 기본 출력 자동 관측, 현재 시험 대상이 기본 출력이면 실패 자료 보존 후 중단(시스템 설정 변경 없음). 원래 승인 범위 외 부하/재실측/다른 버퍼 강제 없음.
기존 registry collision 방지, 소유권 해제 후 임시 등록 정리, native7z -v400m full/review, SHA256 및 실제 경로 제출 안내. Review raw PCM/WAV 제외. 기준 WAV/WindowActual/WindowExpected/raw 로컬 비공개. 원본 접근 제한 숨기지 않음. A05 최종 판단은 실제 제출 후 독립 검증; A06 보류.

| Artifact | SHA256 |
|---|---|
| Run_ASIO_A05_AT02_44100_30.ps1 (79039 B) |8da36f8400d7f5c54afa00d8c31dd66cfbf398cb3ccd21c7272a4e61781b8b37|
| AppObserver.cpp |6869b7b0222662c38589074df5a3d91e528ea887e6f1f2c70be8eb2ab46d98bf|
| WindowTracker.h |e24e5c7e55d6a3cc2c47220fcf2d619541d6c956b1e64d17dbe566ce025c6f6d|
| WindowTest.cpp |80bece1e6679d334a063e67bc3e8365d121ce12c89df5f39e2620ea6a20a16da|
| ObserveTransport.h (unchanged) |e9589af43a7c96a8c51080d91819d08aab3c34d310e5583fb7403795cb3dc4a6|
| ObserveQueue.h (unchanged) |28c2c65acbca51c99a42deb1c37cb3839f7d689ae353c2db8a675c46a10640f4|
| CMakeLists.txt (unchanged) |a737e6d25680ecb8393f68c459063a3b883aa0d099028d296afba39a280a5c95|
| Deterministic 44100 WAV (52920044 B, 13230000 frames) |a80c60c5ccc5388b2ff4a7e4a276888cbe53d49f7beeb2b8e4fec9b6185b3388|
| Adopted DLL |9df26707c31f923f94ea6ae88ded001cda502c298bb5847745e9a5cf36585ff6|
