# SH01-rc.1 — 공유모드 0.5ms 계약 및 24조건 실측 결과 독립 검수 요청
[English](SH01_SHARED_PERIOD_CONTRACT_MATRIX_RESULT.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/13b81bfadcb62228252d871888822f3784101805/docs/development/STEP08/SH01_SHARED_PERIOD_CONTRACT_MATRIX_DIRECTIVE_KO.md) · [제품 변경](https://github.com/jjh212/SoundDevice/commit/98540ef6b512fa67be6d9455a35388505b1fbad6)

2026-12-16 KST · 구현자 · 현장 20261216-014045_f95e3d73. 24조건 finalized, 23 초기화, 19 PCM exact/정상30초 관측, 5 협상/공급중단. **48계열 정상관측 7조건 모두 정상 시간축 실패. 64계열 8/8 PCM 정상 관측 및 최우수 공급 안정성, 그러나 내부 종료 부채 직접 계측 없음.** 구현자 보수 판정: 1 PASS*(64/352800 trace 회복 근거), 11 HOLD(잔여 trace 부채/회복 미확정), 12 FAIL(협상1/중단4/실시간 공급7). PASS*는 관측 회복 근거이며 내부 부채 직접 확인이나 검증자 최종 승인 아님. 새 수치 gate 없음. Golden 자동 승격/추가 시험 없음.

## 신원·무결성·복구
Fix01의 실제 PowerShell runner/builder parser PASS, 이전 구문오류로 실행되지 않은 원본의 중복/절단 수정만. WDK/MSVC Release x64 build 및 기존 인증서 sign/verify/cat membership PASS, mapping24/24, 측정기 C4996 sscanf 경고 1건. 제품 소스 98540ef6b512fa67be6d9455a35388505b1fbad6, 공유 Golden 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16. 44개 build source pins, Device.cpp 하나만 변경. SYS/INF/CAT 실물 직접 SHA256 및 후보 설치 복사본 일치. unsigned SYS 및 전체 제품 소스/기존 Golden 보존은 build receipt 근거, 바이너리 실물/모든 제품 소스의 직접 비교 아님. 측정기 4개 소스 실제 Git blob 재계산 일치. Full 3 volume 981668037B, Review 18489452B, SHA256 4/4 직접 일치; 전체 추출 3058/2970 files, 3607215080/100393651B. 공통 2970/2970 바이트 SHA 일치, 내부 24 manifest 총2838/2838 크기/hash, 24 Complete receipt 계약·row·manifest 일치.
P1 ETL provider event2 실제 104-byte TraceChunk 및 P2 96-byte Record+QPC spool 직접 읽어 576670 records/100721286 frames 전량 헤더/PCM exact, missing/duplicate/header/sequence/payload errors0; ETL event3 boundary 507747개와 CSV multiset 24/24 일치. 23조건 PCM 존재, 1 무PCM; 실패 부분까지 받은 PCM 무손실이며 공급중단/속도실패와 별개. 정상 관측19조건 PCM matched94980825f, steady observed94960226f. P0와 믹서 후 대응 미확정, T01/T02 NOT_MEASURED; T12만. 정상 관측 외 부분 구간 지표는 비교 참고용. 복구 실제 SYS/INF/CAT 직접 hash 423b0d835d128c24cb6f4b5a08f9cf18a5c3127b4d7ae00322534cf0e1efc0cb/f712d708fc787f1a700e6387062ca0969d9d04a2502acc6526469f4824b53ded/159c9ece32fbe3f27cf9d92c675f98f134710dcefa8db84b9b8f71a48ec6e428 일치; 144072f 3초 복구 PCM 측정기 PASS, 기본 역할/형식 복구 receipt, 최소주기10204hns 복귀, journal 없음. KS property recovery 비교 OPEN, 로드 메모리 및 실제 앱 route/exclusive priority 직접 미검증. 원본 자료 D:\SoundDeviceLab\SH01_SharedPeriodContractMatrix30 및 split archives 비공개.

## 계약 및 형식
역사적 공유 Golden min H 45/48/89/96/177/192/353/384 → 후보 23/24/45/48/89/96/177/192. 8rate fundamental1, default=max 441/480/882/960/1764/1920/3528/3840. 모든 24 목표 합법. 설치 직전 실제 44.1/48k만 재확인, 나머지6 proposed capability HRESULT0x88890008; 역사적 값과 분리. GetDevicePeriod10204→5215hns. KS unique adapter AUDIO list base/RAW/DEFAULT5000hns raw 관측하나 topology exact alias match0/runner DECLARATION_OPEN; 계약 원문 직접 귀속/복구 비교 미완결. 실제 23 target engine H/ACX H/S 일치 관측(중단4 포함; runner full targetMatch19). 44.1/29 InitializeSharedAudioStream0x88890016. 44.1/44·59 실제 PCM16 integer encoding1(요청/engine float32와 별도), 나머지21 실제 float32 encoding3. PCM32 integer 비교로 가장하지 않음. 44.1/59 형식 목표 미충족.

## P01–06 24조건
T=actual H/Fs. Trace debt B53+period, B56 adjustment, B55 repayment, B54 temporary extension 제외, zero-initial reconstruction; internal final debt 직접 계측 아님. CPU는 one logical core 기준(두 프로세스 별도); 자세한 P50/P95/P99/max, P2 raw phase/gaps/T12/메모리 및 검수 상태는 private derived CSV. 총 P2 endpoint span601.8211348s(부분 실패 포함, 720s 예정 관측과 다름). P01 HOLD는 실시간 복구 불확실성에 대한 구현자 권고이며 새 성능 수치 관문 아님.
| Family/Fs | Target H | Actual S | PCM bits/encoding | P1/P2 rate % | Peak/residual trace debt ms | P1/P2 >2T | P2 short | P2 jitter P99 ms | T12 P99 ms | Receiver/render CPU one-core % | P01 |
|---|---:|---:|---|---|---|---|---:|---:|---:|---|---|
| 32_44100 | 29 | — | — | —/— | —/— | —/— | — | — | — | 0.000/— | FAIL negotiation |
| 32_48000 | 32 | 32 | 32/3 | 99.9756/99.9745 | 50.6029/7.8967 | 797/884 | 70 | .7527 | .1398 | 4.631/.677 | HOLD |
| 32_88200 | 59 | 59 | 32/3 | 99.1585/99.1846 | 2.7780/1.7891 | 6/8 | 3 | .8240 | .2447 | 4.321/0 | FAIL interruption |
| 32_96000 | 64 | 64 | 32/3 | 99.9983/99.9989 | 14.0349/.0214 | 735/907 | 127 | .7422 | .1683 | 4.006/.781 | HOLD |
| 32_176400 | 118 | 118 | 32/3 | 99.9995/99.9998 | 7.5041/0 | 436/474 | 26 | .7202 | .1244 | 5.090/.736 | FAIL interruption |
| 32_192000 | 128 | 128 | 32/3 | 99.9980/99.9969 | 7.5376/.0727 | 666/810 | 83 | .7284 | .1483 | 4.526/.989 | HOLD |
| 32_352800 | 235 | 235 | 32/3 | 99.9978/99.9983 | 26.8554/.3649 | 761/894 | 52 | .7465 | .1318 | 5.671/.729 | HOLD |
| 32_384000 | 256 | 256 | 32/3 | 98.7823/98.7749 | 56.4960/56.4960 | 202/225 | 6 | .8110 | .1369 | 3.933/.327 | FAIL interruption |
| 48_44100 | 44 | 44 | 16/1 | 96.9167/96.9161 | 184.7116/183.1202 | 12/11 | 17 | .5229 | .1554 | 2.569/.766 | FAIL interruption |
| 48_48000 | 48 | 48 | 32/3 | 83.8444/83.8446 | 4845.8117/4845.8117 | 727/582 | 33 | 1.0409 | .4668 | 3.485/.937 | FAIL rate |
| 48_88200 | 88 | 88 | 32/3 | 79.2554/79.2557 | 6224.3758/6224.3758 | 935/797 | 120 | 1.0570 | .4687 | 2.861/.469 | FAIL rate |
| 48_96000 | 96 | 96 | 32/3 | 82.0962/82.0958 | 5370.8003/5370.2903 | 964/793 | 30 | 1.0524 | .4668 | 5.358/1.094 | FAIL rate |
| 48_176400 | 176 | 176 | 32/3 | 83.9295/83.9291 | 4820.1898/4820.1898 | 799/642 | 107 | 1.0509 | .4661 | 4.734/1.094 | FAIL rate |
| 48_192000 | 192 | 192 | 32/3 | 81.4901/81.4890 | 5553.4401/5553.3151 | 840/696 | 29 | 1.0517 | .4663 | 3.955/.521 | FAIL rate |
| 48_352800 | 353 | 353 | 32/3 | 80.6385/80.6391 | 5808.0815/5808.0815 | 761/635 | 17 | 1.0600 | .4662 | 4.267/.885 | FAIL rate |
| 48_384000 | 384 | 384 | 32/3 | 82.6564/82.6570 | 5204.4780/5204.3530 | 653/514 | 23 | 1.0439 | .4646 | 4.683/.729 | FAIL rate |
| 64_44100 | 59 | 59 | 16/1 | 99.9965/99.9976 | 66.0329/.7157 | 5/6 | 73 | .7120 | .4635 | 3.381/.625 | HOLD |
| 64_48000 | 64 | 64 | 32/3 | 99.9337/99.9348 | 97.8966/18.8145 | 5/6 | 87 | .7272 | .4645 | 3.226/.677 | HOLD |
| 64_88200 | 118 | 118 | 32/3 | 99.9926/99.9938 | 123.6547/.6875 | 1/3 | 141 | .7667 | .4657 | 3.695/.625 | HOLD |
| 64_96000 | 128 | 128 | 32/3 | 99.9273/99.9262 | 197.2068/20.6774 | 6/6 | 110 | .7244 | .4641 | 3.903/.885 | HOLD |
| 64_176400 | 235 | 235 | 32/3 | 99.9832/99.9842 | 77.8953/5.5420 | 3/4 | 113 | .7884 | .4645 | 4.683/.677 | HOLD |
| 64_192000 | 256 | 256 | 32/3 | 99.9587/99.9597 | 23.6594/11.2250 | 2/6 | 158 | .8060 | .4544 | 3.798/.521 | HOLD |
| 64_352800 | 470 | 470 | 32/3 | 99.9994/100.0007 | 59.5251/0 | 8/10 | 165 | .7764 | .4641 | 4.838/.677 | PASS* |
| 64_384000 | 512 | 512 | 32/3 | 99.9608/99.9619 | 491.2571/10.3624 | 7/8 | 410 | .7821 | .4678 | 5.047/1.093 | HOLD |

## 결론 및 원인 분리
32계열: 44.1/29 협상 실패, 88.2/59 B13 0.2293s, 176.4/118 B13 21.0474s, 384/256 B11 4.6233s; 모두 reason6 submission invalid. 정상4조건 P2 >2T3495/평균873.75. 48계열: 44.1/44 B13 reason6 5.9329s; 정상7조건 P2 rate79.2557–83.9291%, residual trace4820.1898–6224.3758ms, P2 >2T4659/평균665.57; P0 제출량 역시 명목량보다 부족하고 render timeout0, 실제 제출/소비 연동의 단서이지 원인 확정 아님. P1/P2 rate 동반 하락, 전달 경계만의 문제 아님. 64계열: 정상8조건 P2 rate99.9262–100.0007%, P1/P2 >2T37/49, 평균P2 6.125; 잔여 trace0–20.6774ms, peak23.6594–491.2571ms. 352.8/470만 정상30초+trace0, 7조건 잔여 회복 검토. 64계열을 안정성 우선 후속 기준으로 권고, 32/48 정책을 즉시 폐기하거나 64 최종 채택하지 않음. 48계열 심각한 시간축 실패 원인 분석 및 32계열 fault 원인 분리, 44.1 형식/협상 문제 별도. 설계자/독립 검증자 지시 전 소스 수정·재실측·승격 없음.
| Artifact | SHA256 |
|---|---|
| Fix01 runner | b1696291405ab074dfe3bd137abad8f27a8d9b465f74d8299b0576d45411d3a3 |
| Builder | dd0df7403717418d5c8b0c823a9ebc564d5c12ed62e5dc1b1b00886f251a890f |
| Tester source | fe02c667c33c3376089fc5e4c6f4df944520252d0bec3a80a20d0be56a233a3f |
| Tester EXE | 8927d5f7f42150fe2f53f29dee254a3075cdc31044fce938cbbc731bf234b979 |
| Unsigned SYS (build receipt) | ea65853a9cd718efce070636d056e631c9c9aa67fb79adade172df4cb472f290 |
| Signed SYS | a57cc21b1f025682b8e870bf32f5352847d6e45dd9b8d117f1393c41fc851fd4 |
| INF | 754e37aa63f8faa347ffda3ff94294a4fe4ade6d7635213ad564f4deb4716e9e |
| CAT | e1aa5e19e0d958c5bbcafb34853e2e1f1f333e6269fec2850f38cae968e309f8 |
| Full .001 | ef41a305eb739d6e0ae2a7622559b2d675b0fc369b05acfc55dca8c2d797e1d8 |
| Full .002 | 125ee071c2f2748c7650653c317cd7c7a771e68178805375dcf5ac9e417cb850 |
| Full .003 | 2348c502e6603145bcdb377dc1c5bfb48da6acbb5b11a40dd7ea13b11252abe9 |
| Review .001 | 290545a4a475b4b577c8640c5cea65c74402e4a8fd0762b1feb570f7ba6f4e66 |
| Derived 24-cell CSV (private transfer) | 3a2fe9cbf46ba445f4c36a9221d798d9ecf93d7b3eea54d8ab3de50ba25a731c |
