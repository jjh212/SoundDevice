# ASIO A04 — C01 호스트 버퍼 32·64·68·72f 비교 시험 준비
[English](A04_C01_FIELD_PREPARATION.md)

2026-12-14 KST · 구현자 · [A04 착수 승인](A03_C05_INDEPENDENT_APPROVAL_A04_DIRECTIVE_KO.md) · [A04](A04_KO.md) · [C05 성공 기준](A03_C05_FIELD_RESULT_KO.md).
기준 03dc15e700f6235e2d5419053b325aff6aa571b2, codex/asio-development. A04 진행 중, 신규 성능 실측 없음. C05 제품 DLL 및 13개 소스 동결, A02/C03 성공 산출물과 기존 WASAPI product/e02/SYS/ABI v1, ASIO 데이터 schema v1/제어 v2, 68f rate mapping 보존. 제품 수정/재빌드 없음. 새 측정용 EXE만 빌드.

## EXP-ASIO-A04-C01 가설·조건
동일 C05 strict explicit completion host 경로에서 H/S 경계가 공급 burst/residue/latency 및 CPU 비용에 영향을 줄 수 있다. H=S68이 재분할 경계상 유리할 가능성은 가설일 뿐 실제 순위 미확정. H32/64/68/72 각각 실제 createBuffers, getBufferSize, getSampleRate, sample type, callback position 및 독립 소비 확인. 48000Hz stereo ASIOSTInt32LSB (32-bit PCM LE), 동일 token 생성식 uint32(frame*2654435761) XOR 채널 상수 0x62ed149b/0x93bde741, H=32/64/68/72 순서, 각 180초, S=68f FIX. 각 후보 fresh COM host/consumer process, bufferSwitchTimeInfo와 동기 outputReady, B prefill. 부하: 추가 외부 부하를 강제하지 않는 기준 host 시험, 실제 환경 배경 부하는 미확정. 동일 runner 연속 시험, 기존 전원/타이머 설정 불변, powercfg 조회/CPU·메모리 환경 기록. 일반 앱/실사용 부하의 검증을 대체하지 않음. C05 NativeDriver는 32~4096f 범위 및 8 rate를 코드상 허용하고 getChannelInfo에서 ASIOSTInt32LSB만 제공; 이는 다른 조합의 실측 협상 증거가 아님. 16/24-bit 별도 sample type은 현 후보 미제공, 이후 실제 포맷 검증에서 명시. ASIO 라이선스 공개 제한 유지.

## 계측 및 판단 기준
- P01: 생성 P0 세대 수, 실제 P1/P2 전체 원본 바이트, frame/sequence/half/generation/span provenance, P2 validator, 정상 stop/dispose/terminal·child exit, short tail. 180초 정상 실행 및 원본 전량 exact 100%, 누락/변조/중복/역순/비정상 중단0만 성능 관문. 생성된 실제 완료 블록 수와 비교, 단순 180*rate를 P0 원본으로 대체하지 않음. 실패/중단도 원자료 보존.
- P02: P0.csv callback QPC·ASIO position/system timestamp·write-complete QPC 및 P1/P2 실제 QPC/QPF. 유효 callback 구간의 frame/time slope와 nominal phase residual, 누적/회복 관측. prefill 및 final short 별도. system timestamp 정밀도와 공통 QPC 구분.
- P03/P04: H/Fs와 S/Fs 기준 실제 간격, >2T 별도 집계, signed/absolute interval deviation 및 분포, reblock span offset/residue 및 burst. 모든 gap과 정상 full-record steady window 분리. 지터와 스케줄러/재분할 영향을 임의 귀속하지 않음.
- P05: T01=P1-P0 write-complete, T12=P2 pop-return minus corresponding span P1, T02=P2 minus corresponding host write-complete. span별 프레임 수 가중 분포/표본 수, prefill 별도; 실제 P0 미기록은 미측정. nominal/getLatencies는 실측 지연 아님. 
- P06: Resources.csv host 및 consumer 실제 kernel/user 100ns cumulative CPU, QPC, working/private/peak bytes, PID 및 valid flag, 논리 CPU 수. 약 1초 간격 + 시작/종료 sample; CPU는 측정 구간 차분을 QPC 시간으로 나누어 1 logical CPU 기준 및 전체 CPU 정규화, 메모리는 표본 분포/peak. host/consumer 전체(계측 포함) 비용이지 DLL 전용 비용 아님. 동일 rate에서 H32 최대 메타 용량/PCM 및 span capacity 동일하게 선할당, 시험 중 PCM/CSV 디스크 기록 없음(시작 메타 및 runner 진행 표시 제외). 종료 후 원자료 기록·전수 비교. 계측 오버헤드 남으며 직접 비교 가능한 기존 WASAPI 경계만 비교.
P02~06 별도 수치 gate 없음. P01 통과 후보 내 공급 안정성 우선, 지연/자원 종합 비교. C01 4후보 유효 결과에서 대표 H 선택 후 7개 나머지 rate 각180초, rate별 S 및 지원 sample type/수명주기·실사용 부하 검증. 48k 대표 결과 재사용, H128 추가 의무/최저 H 경쟁 없음. A05 실제 앱·A06 교차 점유 순서 유지.

## 구현 및 자체검수
새 MeasureHost.cpp, MeasureConsumer.cpp, Measure.h, CMakeLists.txt. 190초+8192f 용량, H32 기준 동일 allocation, P1 observer 실제 compact metadata+PCM copy, 독립 P2 pop 뒤 QPC·원본·span copy, post-run 파일 저장. Job object kill-on-close로 시험 child 소유권 및 host 비정상 종료 후 orphan 방지 후보(Windows 미실측). 각 H 새 프로세스, 실패 시 기록 후 다음 후보, 제품 수정/재시험은 결과 분석 후 필요한 최소 범위. 기존 C05 13개 실제 소스와 기록된 6개 산출물 해시를 runner baseline에 직접 일치 확인; 실행 시 실제 local hash 재검증. 4개 embedded source byte/hash 검증 완료. 8 rate ×6 H(32/64/68/72/128/4096) 용량 산술 검증. 기존 Linux C05 ownership 및 A03 supply/queue 실행 파일 재실행 exit0: partial-write/explicit/duplicate/terminal/stale epoch PASS, 48조합 3603680f exact, POSIX 독립128000f exact, stale nonce/full/prefix/abnormal terminal/invalid credit PASS. 새 측정 Windows 소스 및 PowerShell 실제 빌드/구문/실행은 도구 미보유로 미검증. 실제 C01 성능·협상 PASS 아님.

## 실행 및 증거
내부 Run_ASIO_A04_C01.ps1 관리자 PowerShell 1회. A02 SDK 및 C05 실제 hash 확인, Visual Studio CMake 자동 탐색, 별도 ASIO_A04_C01_* 폴더, 측정 EXE만 x64 Release 빌드, 기존 C05 DLL 임시 COM 등록(충돌 거부), 4후보 180초 자동 실행/15초 진행 표시, Matrix.csv·각 H raw P0/P1/P2/Resources 및 로그 보존, 임시 등록 정리, native 7z -t7z -v64m 분할/test/각 volume SHA256. 압축 실패 시 원자료 보존/압축만 재시도. 별도 재생 조작/시스템 변경/일회성 잠금 없음. 모든 volume과 manifest 제출 후 실제 P01~06 분석·필요 최소 수정. 비공개 연동 코드/SDK/바이너리/원자료 공개 등록 없음.
## 고정 시험기 신원
| File | SHA256 |
|---|---|
| CMakeLists.txt | f369fc56e5340e3a99b9b74b5423f93c861c24dc39b650b06b4b2013d1fbcb31 |
| Measure.h | 19832f7e6812209fd9d7e813d103746f5cd1e37e6520dc469a9d5bcf62fd745e |
| MeasureConsumer.cpp | 6d2da46dc6f64fc2a5e894da3413f7034e5ea7f4d048694f0b083a0ef838b8ec |
| MeasureHost.cpp | 174903d4c6cacbf3a68bca36475ed44e2e6a530ff4ae7bca5b75b6352ffe4c0b |
| Run_ASIO_A04_C01.ps1 | 715c3704acb724372c6922354badec56cfc0e5ea953a4f1d319b50db9034c76e |
