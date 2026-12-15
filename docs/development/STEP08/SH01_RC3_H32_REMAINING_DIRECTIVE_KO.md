# SH01-rc.3 — 공유 H32 44.1kHz 협상 및 88.2kHz 클럭 회복 고도화 구현지시서
[English](SH01_RC3_H32_REMAINING_DIRECTIVE.md) · [rc.2 결과](https://github.com/jjh212/SoundDevice/blob/97e6f56c589bf41a6fd9a59b94d6950754f323ca/docs/development/STEP08/SH01_RC2_H32_EXCLUSIVE_REUSE_RESULT_KO.md) · [rc.2 지시](SH01_RC2_H32_EXCLUSIVE_REUSE_DIRECTIVE_KO.md)

2026-12-16 KST · 독립 검증자. 설계자 확정 목표 32f@48kHz 비례 H, 실제 S=H, 0.5ms 유지. 선제 완화 금지.

## 1. rc.2 독립 검수 및 판정
제품 3bab03b503fd7594a49da7c5d745736a104d9a59, SYS 4d984456c2d9d7ab6be3cf48faa227d7d48207fb9d6b8d25d8c885d530103833. 실제 Git 비교에서 제품 변경 4파일 StreamEngine.cpp/h, PcmDelivery.cpp/h. 독점 R3 40c1af2506a141348081195d11a6f4a7741f7967 대비 H32 timer 본문(4208 chars), ScheduleNextPass H32 본문(3997 chars), PcmH32RefillState 포함 구간 직접 문자열 일치, StreamEngine.h 동일 blob 4227a93e7b68dfe1a148503f61336f2050895d2e. 실제 StreamEngine.cpp H32 표현 조건 integer32/float32 stereo 및 integer16 stereo로 확장 확인. 시험기 0339337ae011d3166e05a121b471372904110af6의 IAudioClient3 요청 및 current 조회 확인. 비공개 SH01_rc2_8cell_independent_metrics.csv 8행 직접 대조. 7/8 실제 H=S float32 stereo, R3 B63 관측7/7, B67/B68 각각 1개/조건, B11/B13/B31=0, B69=119, B70=0. 보고된 취득 P1/P2 exact 40129402f. 원자료 archive materialization 권한 부재로 원시 PCM/ETL/실물 바이너리 직접 재검증 불가; 보고서·CSV·Git 소스 대조 범위의 판정. 실제 복구 성공 및 계약 DECLARATION_MATCH 보고 인정. 앱 route/priority 별도 후속.

| Fs/H | P01 | P2 rate % | peak/final internal debt ms |
|---|---|---:|---|
|44100/29|FAIL negotiation|—|—|
|48000/32|PASS|100.000966|34.4505/0|
|88200/59|HOLD|99.992576|16.0368/1.8148|
|96000/64|PASS|100.000284|8.7143/0|
|176400/118|PASS|100.002183|9.5894/0|
|192000/128|PASS|99.997893|7.2575/0|
|352800/235|PASS|100.000819|12.9187/0|
|384000/256|PASS|100.000006|8.4108/0|

6개 PASS 조건의 성공 알고리즘 및 실측 증거 보호 승인. rc.2 전체 채택/Golden 승격은 보류. rc.1과 같은 4개 정상 관측 조건 P1 >2T 2959→2087(-29.47%), P2 3495→5270(+50.79%), P2 short/T12/CPU 증가. P02~06 비교상 회귀는 후속 공급 안정성 최적화에서 다룬다. 새 P01 수치 gate 없음. 기존 독점 및 68f 공유 Golden 유지.

## 2. rc.3 구현 범위 — 두 미해결 조건만
- rc.2 제품 3bab03b503fd7594a49da7c5d745736a104d9a59 기반 별도 후보. 6개 성공 조건의 실제 R3 경로, 상수, lifecycle/refill/PCM/ABI 및 기존 증거 보호. 기존 독점 R3와 공유 Golden 패키지 변경 금지.
- 44.1kHz/29f: rc.1·rc.2 모두 native mix float32, min23/fundamental1/legal, rc.2 IsFormatSupported S_OK 및 MATCH_FORMAT=0에도 InitializeSharedAudioStream 0x88890016(AUDCLNT_E_BUFFER_SIZE_ERROR). 초기화 이전 실패이므로 R3 스케줄러 회귀와 구분. Microsoft IAudioClient3 문서 https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient3-initializesharedaudiostream (2026-12-16 확인): buffer는 요청 period로 계산, 합법 요청은 min/max 및 fundamental 만족. 해당 HRESULT의 내부 원인은 미확정. 실제 Initialize 단계별 결과, ACX AllocateRtPackets 호출 유무/실제 packet bytes/count/MDL/offset 및 반환 status, 실제 engine/mix/format/session/period 계약 증거에서 원인을 좁혀 필요한 최소 수정. 단순 형식 추측, 안전 검사 제거, Windows 설정 강제 변경 금지. 요청/실제 H29 그대로, 합법 범위 내 더 큰 H로 대체하지 않는다. 원인에 근거한 최소 요청 경로 수정은 허용, 실제 shared engine H=29와 ACX H=S29를 검증한다.
- 88.2kHz/59f: 30초 정상/PCM exact, B11/B13/B31=0; B53 1347, B55 13995, 실제 추가/회수 10694812/10676664hns, 종료 잔여18148hns(1.8148ms), P2 drift 2.227059ms. 실제 마지막 overdue/repayment 시계열 분석. 기존 R3 안전 간격/refill/lead/부채 정의 유지. 필요 시 기존 ASIO rc.4에서 성공한 T/4 제한 회수 기술을 이 조건의 실제 부채 회수에만 적용하는 단일 후보 허용(기존 ASIO 근거는 다른 경계·주파수로 이식 성공 보장 아님). T/8→T/4 변경은 건강한 notify, nonoverdue, 실제 부채 및 안전 여유 범위 내에서만, 정확히 88200/59 H32에 한정. 원인 분석상 부적합하면 R3 기존 회복 경로 내 최소 수정과 근거 보고. 타 조건 및 독점 코드의 동작 변경, 새로운 타이머/회수 구조, 전 조건 예방형 lead 변경 금지. PCM 공급 중단이나 P2 short 과도 회귀를 개선으로 가장하지 않는다.

## 3. 실측 및 제출
한 후보, 44100/29 및 88200/59 각 정상30초(합계60초), 한 명령·한 빌드/서명/설치·자동 순차 실행/복구/취합. 동일 호스트·환경·결정적 비영 신호·측정 경계, 실제 H=S 및 R3 분기/B67/B68, P01 full exact/정상 시간축/종료·복구, P02~06 전수와 rc.2 비교. 44.1 실패 시 원인 경계 및 HRESULT 기록하고 안전하면 88.2 계속. 성공 6개 재실측·48/64 계열·독점 재시험·외부 부하·별도 실행 승인·무한 재시도 금지. 동일 후보에서 8/8 실측으로 과장하지 않으며 기존 6개 증거와 신규 2개 증거를 별도 신원으로 보존. 실제 소스 diff로 성공 경로 보호 확인. 기존 계약/복구 및 native 7z -t7z -v400m Full/Review SHA256, 한영 보고서. 구현자는 검증 요청까지 진행. 목표 완화, Golden 승격, 최종 통합 및 제품 Requester 정책은 별도 판단.