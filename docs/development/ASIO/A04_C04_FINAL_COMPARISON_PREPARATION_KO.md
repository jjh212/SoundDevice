# ASIO A04 — C04 동결 C03 알고리즘 H32·64·68 최종 비교 시험 준비
[English](A04_C04_FINAL_COMPARISON_PREPARATION.md)

2026-12-14 KST · 구현자 · 기준 f73fa221a2738cc4ca60e97ec2fcb7e8c36d3d24 · [C03 실측 및 비교 후보 동결](A04_C03_RECOVERY_FIELD_RESULT_KO.md) · [A04 승인](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE_KO.md). 설계자 확정: 고도화 종료 후 32/64/68 비교. 이번 준비에서 신규 제품 수정·빌드·실측 없음.

## 실험 EXP-ASIO-A04-C04
48kHz stereo PCM32LE, 동일 C03 DLL/기존 C02 host 및 C01 consumer, 동일 token/계측/추가 외부 부하 지정 없음, 실제 배경 부하 미통제. H32/64/68 순서 각180초(총540초), S68 고정. C03 최소 안전 기한 및 T/8 회수, 기존 PCM/ownership/IPC v2/data schema v1/68f rate mapping 유지. H32 기존 C01 공급 중단(5.54초, 미공급36f) 해소 가능성, H64와 H68의 공급 안정성·재분할·지연·자원 비교. H32 성공 보장 아님. H72 신규 시험 제외 및 C01 증거 보존. 기존 C03 H68 결과 보존; 설계자 지정 3후보 동일 조건 비교로 이번 H68 포함.

P01: 실제 협상 H/S/format, 생성/취득/독립 수신 전량 exact, 정상 180초/terminal/stop/dispose, 변형/누락/중복/역순/비정상 중단0. P02~06 기존 C01~C03 정의 및 분석 코드 그대로: clock/phase/회복, H/S별 >2T, jitter/버스트, P0/P1/P2 실제 QPC 지연, CPU 및 메모리(측정기 포함), R3Stats. P01만 성능 gate, 통과 후보에서 공급 안정성 우선, 지연·자원 종합 평가. P1/P2 지연 원인 분리 한계 및 단일 표본 한계 유지. 선택된 H는 호스트 대표 후보이지 S 정책 변경 또는 실제 앱 강제 아님. 이후 잔여 7rate·포맷·수명주기/부하, A05/A06, 권한·라이선스 OPEN.

## 실행기
내부 Run_ASIO_A04_C04.ps1 관리자 PowerShell 한 번. 성공 C03 실제 DLL, C02 host, C01 consumer 세 바이너리 SHA256 확인, C03 소스6 및 측정 소스5 신원 확인. 현재 보관된 C03 소스6 및 이전 runner를 실제 field 기록과 직접 재해시 일치 확인. 기존 C03 runner의 등록/시험/증거 흐름 재사용, 신규 빌드나 SDK 재설치/재검사 없음. 기존 세 실행 폴더 기본 경로, override 가능. 후보마다 새 호스트/독립 소비 프로세스, 15초 진행 표시, 실패 증거 유지 후 다음 후보. runner 예외 시 소유한 시험 프로세스가 종료되지 않았으면 해당 프로세스만 종료(기존 Job이 소비자 소유), 중복 진행 방지. 등록 충돌 거부, 임시 등록 정리, 실제 OS·전원·CPU·메모리 기록, 원자료 native 7z -v64m/test/SHA256. 압축 실패 원본 보존. 시스템 설정 변경, 일회성 잠금, 별도 사용자 타이밍 요구 없음. Python 정적 확인(3개 후보/180s, no build, split archive), PowerShell 실제 parser/Windows 실행 미검증. 고정 바이너리 해시는 기존 실행 기록 기반이며 현장 재해시 예정. 실제 비교 결과·제품 최종 채택은 아직 없음. SDK/제한 소스/바이너리/원 PCM 비공개.

## 고정 신원
| Artifact | SHA256 |
|---|---|
| Run_ASIO_A04_C04.ps1 | 0ace46a9573944f6d398dbbb86f00fdfa1fc8543bc3b77ef245d008c1adbda64 |
| Frozen C03 SoundDeviceAsio.dll | 453a660fa7c25a24719f0156d9176b87326b4b137272fd67d6c7ab4156dd03c8 |
| Reused C02 MeasureHost.exe | dd451711a7c0d7f7a7de68cb627037b63843ab7f65072f3697e3c1e61fbe6e97 |
| Reused C01 MeasureConsumer.exe | 0a59b0abcfd61b935f35751ccbdd4c95259d7fd8a015815ba77d29b872c0c55b |
