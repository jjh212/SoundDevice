# ASIO A02 — C04-R1 Windows 실측 결과 및 독립 검증요청
[English](A02_C04_R1_FIELD_RESULT.md)

2026-12-14 KST · 구현자 · [A02 지시서](A02_KO.md) / [R1 수정](A02_C04_BUILD_R1_KO.md) / [현장 시험 설계](A02_NATIVE_FIELD_PREPARATION_KO.md).
기준 72a19e4d1f99164f9d9dc6edbbaeffa780fb7f13, codex/asio-development. 기존 WASAPI 소스/SYS/ABI v1 변경 없음.

## 1. 원본 및 신원
설계자 제출 ASIO_A02_20261214-150117_0e6faefe.C04_R1_20261214-150951_a6829750.7z, 1,171,538 bytes, SHA256 B50B769E35512BCF41F1D72DF1B64FA40AAAC4A91C66D89ED7D989D168BDA656. 콘솔 보고와 일치. Linux libarchive로 9개 파일(빈 파일 2개 포함), 2,419,266 bytes 전체 읽기 성공, 오류 없음. 내부 원본은 비공개 보존, SDK/연동 소스/바이너리 및 raw PCM 공개 등록 없음. 최초 실패 7z는 미수신, Context의 해시만 계승.
SDK ZIP ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6; R1 runner 60c213d24db7e97db4575c545e8028f599a7aae9b8d51af365d82a782c93566f. 원본 드라이버 5cf92eb4069033bf1799cf1fb34a1d0cb2aeea944fd60ab24168e149b6d9069d; R1 3c0c53a6ec371664c314b3e0593cecd554460efe4aa2ddcf4edc545510a0cdb4. SourceHashes 8개 모두 내부 보존 소스와 재계산 일치. BinaryHashes의 순서상 DLL 1B4BDF277E7520C82B2E292CE0C678402C634620A3B6407BE81B26BBC517EECA, HostTest EXE 1BCC29F24D376B146F62039C9D0309EA7A3C686C0D35B109F9147E08D4472CEB: 실행기 순서 기준 귀속이며 경로 출력은 잘림, 바이너리 미수신으로 직접 재해시하지 않음.
Windows x64, VS18/MSVC 19.51.36260.0, Windows SDK 10.0.28000.0(이전 configure), MSBuild 18.10.1. 15:09:51.6017814~15:10:06.7003446 KST. Build exit=0, HostTest exit=0, Context Result=True 및 임시 등록 cleanup checked 기록. 레지스트리 실제 재확인은 미실행. Build warning 7개(C4324 1, C4996 4, LNK4104 2), stderr 두 파일 공백, 오류 0. 빌드 캐시 재사용. 실제 명령은 관리자 PowerShell에서 Run_ASIO_A02_FixR1.ps1; cmake --build 기존 private-build --config Release, HostTest.exe 절대 DLL 경로. 부하 조건 미기록, 외부 플레이어 사용 없음.

## 2. 실측 및 독립 재계산
기준 host CoCreateInstance 성공, stereo PCM32LE, 48kHz, H=128f, min/max/preferred/granularity=32/4096/128/1 선언. 선언은 다른 프레임 실제 협상 증거 아님. 각 3초, cycle 0 bufferSwitch, cycle 1 bufferSwitchTimeInfo, 동기 outputReady 및 prefill. HostTest source로 시험 목적/소유권 및 시간 필드 확인.
| 항목 | cycle 0 | cycle 1 | 합계 |
|---|---:|---:|---:|
| 블록 | 1126 | 1127 | 2253 |
| 프레임 | 144128 | 144256 | 288384 |
| 원본 일치 바이트 | 1153024 | 1154048 | 2307072 |
| 변조/누락/중복/순서 오류 | 0 | 0 | 0 |
| prefill/explicit completion | 1/1125 | 1/1126 | 2/2251 |
| stop 반환 | 0 | 0 | 정상 |
| 결과 | PASS | PASS | PASS |
원본 CSV 2253행: epoch별 generation 0부터 연속, first_frame=generation*128, half=1-generation%2, frames=128, exact=1. 양 QPC 단조 증가, P1>=P0 모든 행. P1.pcm 전체 little-endian uint32 576768개를 HostTest token 수식 (frame*2654435761 mod 2^32) XOR 채널 0x62ed149b/0x93bde741, cycle마다 frame 0부터 재계산하여 전수 비교; 잘못된 word/frame 0. 288384f/2307072B 전량 소비, 잔여/부족 0. HostTest expected=generation 및 stop/dispose 재시작 PASS 보고와 일치. P0 기준은 fixture가 실제 버퍼 쓰기 종료 후 찍은 QPC이며 원음원 전체/물리 DAC 시점 아님.
시간축 원본 단위 ticks:
| 항목 | cycle 0 | cycle 1 |
|---|---:|---:|
| P1 span | 29978992 | 30001459 |
| P1 gap min/p50/p95/p99/max | 1210/26545/31194/33256.6/38373 | 1038/25973.5/30749/32475.75/36279 |
| P1-P0 min/p50/p95/p99/max | 0/2/7/9/163 | 0/1/6/9/196 |
NumPy percentile linear. 초기 prefill→첫 callback 간격 포함; 정상 반복 cadence와 혼동 금지. QPC frequency가 원자료에 미기록되어 ms/2T/절대 지터/드리프트 확정 금지. 실제 표본 간 차이만 기록. P2, P02~P06 종합 측정 미실행; 180초 검증 A04/A05 대상. P1 fixture exact PASS, P1→P2 P01 PASS 아님.

## 3. 독립 검증 범위 및 잔여 과제
C04-R1 구현자 판정 PASS(Windows 빌드/COM load/기준 host 협상/동기 완료 취득/정상 stop/restart/dispose, raw 재비교). DLL은 SdA02Attach 내부 fixture 연결 없이는 start 거부; 독립 consumer transport는 A03. 일반 호스트 직접 선택 후 재생, async/late outputReady 및 no-outputReady 실제 host와 미확정 tail, 다른 버퍼·rate/장기 시험, 교차 API 점유, DLL/EXE 해시 재검증, 실제 QPC frequency 기록은 OPEN. 현재 결과는 이 제한 범위이며 일반 앱 사용 가능/제품 출시/계약 체결/P01 종합 PASS 아님. 독립 검증자에게 A02 기준 host 경계와 잔여 A03/A04/A05/A06 과제를 검토하여 다음 단계 판단 요청. 구현자 임의 단계 승인 없음. SDK 및 자체 연동 코드 배포 권리/서명 미확정.
## 4. 내부 파일 해시
| File | SHA256 |
|---|---|
| BinaryHashes.txt | 027351f12ab14dd88e1fa70ed0ce55539e16f27c814dfaef6c7e631bc46868cf |
| Build.stdout.txt | 3e0ec072053b69107ee3b532cc3d54ce0163406522bc5d96736715778733dcde |
| Context.txt | 63b065e7969289bd6f704f9bebd7191bee4132dc0cf6946df1119f97f4573af4 |
| HostTest.stdout.txt | 2ca39c1c598554948698dec6f5ed9703f014e470d0ef7ff3bccd44d63936c730 |
| P1.csv | 4bb7f28bae889a607d174c7a7b60992fb7b9e5b84c393fd93b26a2067797568d |
| P1.pcm | 321556d14cef51b5c5963ce5fc4599e5a0861ba3f7161825d406aaa97237493f |
| SourceHashes.txt | 6f29c1c017b288b0f3d566a70a3620a6c36a0eedd8ec5ac05a6beee5d5e85ae6 |
| Build.stderr.txt / HostTest.stderr.txt (empty) | e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 |
