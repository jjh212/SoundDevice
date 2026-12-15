# ASIO A06 — T03 R2A 30초 실측 결과 및 독립 검증 요청
[English](A06_T03_R2A_FIELD_REVIEW_REQUEST.md) · [단일 조건 지시](A06_ONE_CONDITION_T03_DIRECTIVE_KO.md) · [R2A 정정](A06_T03_R2A_PATCH_SCOPE_CORRECTION_KO.md) · [인수 지시](A06_T03_R2A_IMPLEMENTER_HANDOVER_KO.md)

2026-12-15 KST. 구현 결과 제출. 다음 조건 착수 또는 제품 합격 승인을 의미하지 않는다.

## 1. 고정 신원 및 원자료
- Run: ASIO_A06_T03_R2A_30_20261215-172754_2f43e200. 17:27:54.3658625~17:31:28.8988893 KST.
- Adapter SHA256 ED3FAF07075D543581EC1FA3E6DA1952300FF1FBE6583B833187B5A6E4466734; 실제 console AST gate replay PASS(실제 R1 route/D3 + 합성 fresh-PCM 제어 입력만); 파생 SHA256 A0105156054537E350ED9D9986C299D0BFF62996B8681400CF897542E4F43049.
- Driver 05fd22f02a3ed4922431f785ab950bbd4ac005dc; signed SYS 95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8; INF A3684C425EEFEAB8913213ABF488DCFD72D692FFFF41B88141F0D472130E5A1B; CAT 9CFADEFE45AE058F72FB034DF7A0006377E7A2B5F4D99E1E8419D62C0AA3E54A. Public observer 859296f7fe7920b045a071c5c1707b0d9912a12d. 기존 서명·바이너리 재사용, 신규 제품 변경 없음, ASIO 등록 없음.
- Full archive basename ASIO_A06_T03_R2A_30_20261215-172754_2f43e200_20261215-173130_ed188ed4.7z.001: 21098604 bytes, SHA256 71aad903c054cb74489f12d6a7808afdab94ee628a08feba66c81c04c7f6ed69. Review 동일 basename + _Review.7z.001: 117263 bytes, SHA256 f126dec2a372dcbab93a5eb92c01c716a5e52430d4217ab936df0494a4cafee6. 두 native7z test 성공, 직접 libarchive 전량 추출 및 Full manifest 547/547 크기·해시 일치. 공통 540파일 byte 동일(Review manifest 539개 일치, P1.etl/P2.bin 8개 제외; ReviewScope 추가). 외부 SHA 목록은 이번 제출에 없으므로 독립 산출값 기록. 원자료 설계자 제출/로컬 보존. 음원/원시 PCM 및 사용자 경로를 공개 저장소에 추가하지 않음.
## 2. 실제 경로·관측
Windows 기본 roles 0/1 Acer X34 P, role2 DualSense. TIDALPlayer PID2000, app-2.48.0 설치 경로, 실행 파일 ProductVersion 3.1.5.0. Sound Device endpoint 활성 직접 지정 확인, 설계자 Exclusive ON/Max 설정 인수; 실제 IAudioClient Initialize share mode 직접 미관측(OPEN), RAW 모드 GUID는 독점 개설 증명이 아님. 최종 믹서 identity/앱 독립 원본/P0 OPEN. D3 단독 WASAPI RUN/STOP, 72 snapshots 중 running1/online1/active0 55, online idle13, offline idle4. 후발 ASIO 요청 없으므로 교차 점유 OPEN. 시작 QPC 219902800091, cutoff 220202800091, freq 10000000, wall 30000ms, 관찰기 exit0, failed_attempts=0, cleanup_unconfirmed=0.
## 3. P01 및 전환
측정기 P1 publication→P2 전수 비교(Windows 분석기의 Results.txt를 검토; Linux에서 ETL payload 독립 재디코딩하지 않음). epoch1: 57/57 records, 116736/116736 frames exact; epoch2: 777/777 records, 1591296/1591296 exact. 각각 modified/missing/extra/metadata/sequence errors=0, ETW_lost/malformed/B11/B13/B31=0, terminal_reason3. 합계 1708032/1708032 exact(준비·drain 포함), 관측 P2 57344+1249280=1306624 frames/638 records; 준비59392, drain342016. epoch3 측정 종료 이후 빈 cleanup epoch, 0frames, NO_PCM_UNPROVEN, terminal_reason2, analysis_exit3. 전체 P01=PASS_EPOCHS_PENDING_TRANSITION_REVIEW, 최종 합격 미확정.
관측 중 source5 STOP QPC219915518539 → source6 RUN219916017996 (49.9457ms), 새 첫 P1 219919738156(RUN 후372.016ms); 전환 이전/이후 동일 44100/24bit/stereo/2048f, format notices0. 이전 마지막 P1→새 첫 P1 440.122ms, P2→P2 440.106ms; ARM→P2 34.8444ms. source6 packet0 initial unsubmitted, 이후 packet1~3 제출 관측, packet7 최초 새 P1/P2; 재연결 전 미취득 구간 존재, 의도적 앱 전환 여부 직접 증거 없음. 정상 소스 terminal과 RUN은 확인하였으나 비정상 공급 중단 여부/미취득 귀속은 검증자 검토 필요. 전환 경계 P1/P2 abs delta ch0 0.783223, ch1 0.0559042 동일, P1 기존 신호; 연속파형/아날로그 무소음 보증 아님. cutoff 마지막 P2까지 24.5223ms tail, 관찰기 END_TAIL_REVIEW_REQUIRED. 
## 4. 협상 및 P02~06
44100Hz, signed PCM encoding1, container/valid24, stereo, block_align6, mask3. 48k 68f 매핑 62f(1.405896ms), 실제 모든 P2 2048f(46.439909ms); 관찰 638 records, mismatch. 1ms KS 제약 속성 decode OK이나 topology alias exact match0(UNRESOLVED_DO_NOT_ATTRIBUTE), 실제 앱/OS 협상 원인 미확정. 68f 고정 계약 정합 불충족 관측, 신규 성능 수치 관문 추가 없음. 2048f 기준 수치이며 62f 실측/저지연 성공으로 간주 불가.
| 항목(P2) | epoch1 | epoch2 |
|---|---:|---:|
| P02 rate error ppm | +102.134454 | +9.983936 |
| P02 drift ms | -0.128051 | -0.282362 |
| P02 phase P-P ms | 0.910572 | 0.936858 |
| P03 intervals | 27 | 609 |
| P03 min/mean/max ms | 45.6177/46.435167/47.1431 | 45.6681/46.439446/47.2231 |
| P03 >2T (실제 2048f) | 0 | 0 |
| P04 jitter P99/MAX ms | 0.822209/0.822209 | 0.720609/0.783191 |
| P05 T12 P50/P99/MAX ms | 0.0452/0.1535/0.1535 (28) | 0.051/0.1809/0.4978 (610) |
| P06 observer CPU ms / one-core % | 31.25/1.14454 | 390.625/1.07853 |
| P06 peak WS/private bytes | 13545472/4169728 | 13717504/4317184 |
T01/T02 미측정(P0 없음), P1/P2 별도 시간축 원자료 보존. 기존 68f 시험과 실제 포맷/프레임/측정 경계가 달라 직접 우열 판정하지 않는다. 2T는 epoch 내부로 전환 공백 제외.
## 5. 복구 및 요청
원본 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, CAT 159C9ECE32FBE3F27CF9D92C675F98F134710DCEFA8DB84B9B8F71A48EC6E428 최종 binding과 정확히 일치; topology/default roles 복구 True, 기존 승인 3초 recovery 144072/144072 exact PASS, journal false, loaded-memory attestation OPEN. 앱 설정은 변경 시 설계자 원복.
R2A 실행기 정상 완주, T03 유효 epoch 무손실 보고, 2048f mapping 및 440.106ms 전환 미확인 원인, 실제 exclusive OPEN 분리. 독립 검증자는 P01 전체 전환/공급 연속성 및 계약 정합을 판정하고 다음 지시 결정. 본 제출은 제품 최종 PASS나 추가 시험 지시 아님. 추가 재실행·제품 변경·다음 조건 착수 없음.
