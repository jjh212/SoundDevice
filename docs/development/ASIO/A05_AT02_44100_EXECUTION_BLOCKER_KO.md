# ASIO A05 — A-T02 기준 주파수 불일치 및 자동 재생 절차 결함 기록
[English](A05_AT02_44100_EXECUTION_BLOCKER.md)

2026-12-15 KST · 구현자 · [완결 지시](A05_30S_INDEPENDENT_REVIEW_KO.md) · [준비](A05_AT02_44100_PREPARATION_KO.md).

설계자 제출 콘솔 ASIO_A05_AT02_44100_30S_20261215-153518_d2c2bd93: Configure/BuildObserver/WindowTest/Fixture exit0, 실제 foobar2000 DarkOne 2.25.8.0 PID2452, complete=0; rate mismatch: expected44100, actual48000. 30초 관측 미완료, 전체 성공=False. Full/Review 생성 및 7z 자체 test OK 콘솔 기록, archive bytes 3505057/40481, Review 콘솔 SHA256 FA45E0B64820770392C483FE2903B2547F625E882A3CA7B4D435D40FEDAE73FB. 이번에는 콘솔만 제출되어 원자료 직접 검수 미수행. 실제 선택 파일 및 rate 차이 원인은 미확정; PCM 변형 검출로 판정하지 않는다. 기존 A-T01 승인과 A04 성공 증거 보존.

구현자 절차 결함: 실행기가 생성한 WAV 경로를 알고 있으면서 설계자에게 파일 선택 및 재생/정지를 요구했다. foobar2000 명령줄은 파일 인자, /play, /stop을 지원한다(https://wiki.hydrogenaudio.org/index.php?title=Foobar2000%3ACommandline_Guide). 기존 실제 실행본 D:/11.Music/foobar2000-DarkOne/foobar2000.exe 확인, 정확한 파일 자동 지정/정상 정지, 실제 route/rate/reference identity 검증을 실행기가 책임져야 한다. 앱 설정이 실제 미충족인 경우에만 필요한 조작 안내. 기존 재생 목록이나 다른 재생을 무단 변경하지 않는 방식으로 제어할 필요가 있다. 현재는 자동화 방법 확인 및 절차 결함 기록 단계이며 신규 실행기 구현/Windows 검증은 하지 않았다. 승인된 1회 시험 결과 보존, 자동 재시험 없음. 제품 수정 없음. A05 기준 PCM 비교 OPEN, A06 보류.
