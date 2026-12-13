# STEP08 — T01 선행 요청 시험 기존 수동 YouTube 실행 절차 복원
[English](T01_REQUESTER_FIRST_MANUAL_CORRECTION.md)

2026-12-13 KST. 설계자 지시: 기존 YouTube 탭 사전 준비 → 드라이버 설치 → 기본 재생 장치 Sound Device 변경 → 48kHz 변경 → Enter → 측정 시작. 구현자가 임의로 추가한 Chrome 자동 실행과 별도 HTML/WAV 시험 페이지를 제거한다. 기존 495f1a9ea1dbeccb8bbf1fffdee27b67c5bded02 기록은 보존.

- 선행 요청 승인 f2abb00a72deac7167ef2fba1204270d4b73af13의 RUN=0 및 실제 68f 확인 조건 유지. 따라서 YouTube는 미리 열어 놓되 일시정지 상태에서 Enter. 68f READY: PLAY YOUTUBE NOW 안내 후 기존 탭에서 재생. 안내는 최초 출력 외에도 상태줄마다 반복. 특정 초에 맞추는 조작 금지. 130초 이후 일시정지 안내는 권장 사항, 미관측 조건은 미입증. 150초 요청 해제, 180초 종료, ESC 부분 저장, 자동 복구.
- 실제 YouTube 음원 사용으로 통제 Chrome 431/659Hz 신호의 독립적 신원 증거는 확보할 수 없다. 431/659 열을 exploratory로 변경, Chrome 신호로 해석 금지. 최종 믹서 PCM 소유권은 증거 부족 시 미확인. RUN/주기/P1/P2 무손실과 원래 순서 조건은 별도 검증. 기존 Chrome 선행 실패를 반복 성공으로 처리하지 않는다.
- 진단 드라이버 기존 서명 패키지 그대로, 재빌드/재서명 없음. 관측기 수정 bc58a4b41c578928a07f53310cd06c980021d94b blob 89e0266019e61a5cc169571a1b81d02096f4c33c; 실행기 blob 5ef353f1e3dcac7a41562c5252f0c7f446a8b97e. 이전 실험 및 복구 저널 보존을 위해 별도 Manual 루트 사용. 모든 압축 native 7z(-t7z), 기존 해시/복구 유지.
- 앞으로 기본 실행 절차를 유지하고 시험 목적상 필요한 차이만 사전에 설명한다. 브라우저 자동 실행 금지. 정적 확인 및 등록만 완료, Windows 빌드/실측/안내 화면 전달 미확인. 제품 변경 없음.
