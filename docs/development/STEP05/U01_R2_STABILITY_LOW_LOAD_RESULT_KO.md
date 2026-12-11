# STEP05·06·07 — 공급 안정성 저부하 통합 실측 결과 및 3차 진행 조건 검토 요청
[English](U01_R2_STABILITY_LOW_LOAD_RESULT.md)

## 설계자 결정 및 실측 신원
**1차 재시험 생략, 이번 실측을 실제 저부하 2차로 분석, 남은 실측은 3차 고부하만.** 설계자 직접 보고: 저부하 프로그램 실행 상태로 이번 시험을 수행했으며 1차는 생략하고 2·3차만 진행한다. 외부 부하는 PCM 캡처와 무관. 실행기는 실제 승인된 Stage1 (334765e12bb06cfb13c22510826fe2e426209337, JSON1812ed3317a31e95b3b46c2e2564feed8d19fb11)로 실행되었으므로 모든 원시 Stage=1, marker, ordinary-use 기록은 불변. 이것은 독립 Stage2 승인 이력이 아니다. 설계자 진술과 브라우저 화면·기존 프로세스 snapshot은 저부하 사용 근거이며 독립 playback/routing/부하량 입증 아님. 새 1차 또는 별도 2차 반복 요청 없음.
원본 STEP07_U01_R2_Stability_S1_20261212-014759_0c2b44a9.zip, 591208047B, SHA256 0860E30480761ADA91A62B1D22B94128C3CC7527967F01236B7AEECD0C0991BB. 제출 분할2개를 연결 후 7z 원본 ZIP 추출, 콘솔 SHA 일치. ZIP1011항목, FileHashes 제외1010, manifest 대상1010/1010 SHA256 및 Bytes 직접 일치, 중복/미등록0. Manifest SHA C44B345D5F9D65D30BA88BCD67C986D631CCFDBF6EC5BB6DA041104D08F84208. Raw 보존, Git에는 요약만 등록.

## 단일 빌드·신원
후보 f4aeed9a055d5c8e96be52bdca382d199235f5ce, 원본 source-map44행, 차이 StreamEngine.cpp 72687caad42fb6980bbd19eb1e9237b4088641b8→6472e7b95dbf3bf0d62eade8242005594b3086bc 한 행. 실제 map SHA E8AA901FC9D0E4A38FC750373831B9BEF57FE8C1A3688B3F436D4871FE01DC58. map은 host 검증 기록, host 실제 source 파일 44개를 원격 직접 취득한 것은 아님. /t:Build 1회 성공, 콘솔 SamplesCommon 11개 TU 및 driver2개 TU 컴파일 확인(변경 TU 하나만 재컴파일된 것은 아님), 로그/binary log 보존. BuildIdentity SHA 209A079777A9DF667F898B39C86A564B8373159F47EB9A9FB9B3FDA7B39E1C5D, RunStatus SHA 15D6138388029B7ED82B4A1B5E7AE6814CCAD8B248D32F02E9B67C6C5761112F. Raw actual candidate SYS 0EAB05CC5544E884120704E7FC6FC79975B0445FA3406A4BA06ED6D2CFF1A3E6, INF 5733FBD95451A7983E470F935A0F989C9FD662910F9B5361ED2AB8E2D61D028C, CAT 483FD1DB8D9368C6C8E082CBF49C9BDADADC9A9A5A3E0D640949DDCEA4FB2311, tester EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 직접 재해시 일치. Unsigned SYS 00E00D3744D0AC8E518823A844866C683A7413B02371C1A08138994A466A97BE는 build 기록, raw unsigned 미수령. Runner/approval/rollback evidence raw SHA도 각각 승인값 일치. 원본과 신규 rollback 3파일 각 실제 고정 hash 일치, evidence SHA D49C31DE1D37B22B8BDEAA7BE30E16D20886060AB0A83B01CF87F41DC2AB8A37 직접 일치. 기존 signer0E68E3B06A37FF62454387597B7BB463242015CB, candidate 설치 및 시험 성공. 추가 빌드/서명0.

## 성능 및 무결성
정상45 모두 실행·PCM exact gate PASS, 제어3/3, 보완148.6541028s≤180s, 전체 signal 계획843s. 정상 screen42/45 (A52/B12/B25 continuity fail); 별도 장기 성능 proposal A52/A4800 exceeded, A72/A480 within, 41 short screens 장기 승인 아님. A4800 normal screen true를 장기 performance PASS로 오인 금지. 실제 RunStatus exit2, RECOVERY_HOLD, Recovery HOLD. 
Raw Results.txt45개 합계 P1/P2/matched 55,641,739 frames, modified/missing/extra/metadata/sequence/duplicate/out-of-order/gap records/P0 errors/ETW lost/malformed 모두0. Tester source f9db0a61 L130–142 sampleFrame에 근거해 각 P2.bin의 고정 record stride(104B header+payload), Context 실제 bits/valid/encoding, Submissions seed, signal frames 및 zero tail로 전체45개 P2 payload 55,641,739 frames 직접 대조, mismatch0(PCM16 token, packed24, PCM32, 24-in-32, finite float). P1 ETL 독립 decode는 미수행, P1→P2 exact는 tester raw 판정. B31 branch0; 해당 trace 수집 범위 및 terminal 결과상 공급 중단 미관측. ValidBits Trials 표시 충돌은 Context로 해석.
비교 대상 기존 U01-R2 저부하 실제 raw ZIP SHA47154D60F0E35F0FBB0BA4EDF269C3BBD4B871E811AB06C6702ADA9A965FE534 재복원 일치. 아래는 단일 run끼리 비교이며 외부 부하량 통제되지 않아 C01/C02 인과 확정 불가.

| case | T02 P99 이전→후보 ms | jitter P99 이전→후보 ms | jitter max 이전→후보 ms | >2T 이전→후보 |
|---|---|---|---|---|
| A52 | 2.7982→2.8253 | .480067→.484167 | 1.109167→1.277467 | 1→1 |
| A72 | 3.3716→3.2324 | .5011→.5011 | .9531→.9700 | 0→0 |
| A480 | 20.5490→20.5021 | .5929→.5621 | 1.0427→.9701 | 0→0 |
| A4800 | 200.5658→200.5602 | .6299→.6403 | 1.1022→.9549 | 0→0 |
| B05 | 2.8571→2.8893 | .502265→.509365 | .832465→.963465 | 0→0 |
| B12 | 2.8703→2.8340 | .488665→.520865 | .913365→1.219965 | 0→2 |
| B25 | 3.6078→3.6120 | .5260→.5642 | .6634→2.3536 | 0→1 |

A52 phase p-p 4.4598→8.956033ms, R2 exceeded Jitter_MAX|PhasePP|CONTINUITY. A72 B53 0→1; A4800 P99 jitter .6403>.6ms. B53 총3(A72,B25,C01_RESTART_1), 보호 분기 자체 오류 아님. G01 미해결, G02 B05 0 gap 유지/단기 한정, G03 A72 B53 재관측(보호 유지), G04 low load 중단 미관측, high load 검증 미수행, G05 부분 개선·부분 미달. B12/B25 새 continuity 미달. C01 적용 경로 B12; B25(192k16,768000B/s) C02 192000B/s 대상 아님. 변경 인과 단정 금지.

## 4개 gap 직접 재계산
P2_observations의 연속 P1 QPC와 Submissions P0의 pre-ReleaseBuffer 시각 기준, QPC10MHz.
| case / 후행 record | 2T ms | gap ms | P0[n]이 P1[n-1]보다 앞선 ms | P1→P2[n] ms |
|---|---:|---:|---:|---:|
| A52 /63624 | 2.1666667 | 2.3608 | 1.1342 | .0569 |
| B12 /1277 | 2.1768707 | 2.3084 | .9973 | .0317 |
| B12 /1425 | 2.1768707 | 2.2513 | .8186 | .0594 |
| B25 /1204 | 3.0000 | 3.8536 | 1.4907 | .0333 |

P0 pre-release 선행만으로 성공 registration 정확 시각 단정 금지. P1 간격에서 발생하고 T12 정상 범위. A52 retained B58 packet63623 및 B54 packet63624, 후속 B56 packet63625 관측. B12 후속 B54/56 및 B25 후속 B53 packet1205 관측. 해당 순간 callback/arm/dispatch 원인 분리 미확정. 신규 추정 소스 변경 없음.

## 복구 HOLD의 직접 원인
Before_Identity.json: 실제 SYS 3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E, INF 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0, oem73.inf, Running, ROOT/MEDIA/0002. 시험 중 candidate SYS/INF 일치, oem103.inf. Restore.log: devcon update 성공. 최종 Restored_Identity.json (SHA0110127DA56B72F217F1305507565119B66C5C9A577A8E437A42DF8A1DF5B673) **설치 SYS/INF 모두 시험 전 원본과 byte exact**, oem73.inf, 동일 adapter, Running. 그러나 실행기는 신규 서명 복구 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB를 기대했으므로 불일치 HOLD. 즉 candidate 파일이 남았다는 증거 없음; 원본 설치 파일은 복귀. 왜 원본 package가 선택되었는지는 SetupAPI 선택 근거 미취득으로 미확정(동일 INF와 기존 driver store 후보 가능성). 실제 live endpoint probe는 해당 gate throw로 미수행, loaded-memory attestation 및 GUID/라우팅 미확인. 원본 signer 유효기간과 신규 signer를 혼동하거나 신규 signed rollback 성공으로 바꾸지 않음. Recovery HOLD 기록 그대로 유지.

## 다음 조치 요청
설계자 결정: 이번 실측을 저부하 시험 종료 자료로 채택하되 성능/복구 HOLD를 PASS로 대체하지 않고, **추가 1차/2차 실험 없이 3차 고부하만 남김**. 기존 runner는 Stage=1, exit2, 42/45, Recovery HOLD이며 Stage3 입력의 직전 Stage2/45/45/복구 조건을 충족하지 않으므로 그대로 재호출 불가. 검증자는 이 결과에 대한 독립 판정, 최소 복구 신원 확인(현재 installed exact SYS/INF/service 및 live endpoint, 필요 시 기존 SetupAPI 로그에서 package 선택 근거; 새 시험/재빌드 아님)과 안전한 복구 경로를 결정. 기존 원본을 실제 복구 상태로 인정할 수 있는지와 새 유효 rollback 경로·기존60분 gate를 분리하여 확인; 만료 signer 사용/복구 gate 우회 금지. 실제 복구 완료 전 고부하 실행 금지. 3차에는 이번 실제 build artifact 그대로 재사용, 새로운 서명/빌드0, 승인된 stage별 별도 실행 연결만 최소 조정 검토(원본 Stage1/HOLD/결과/marker 불변, 승인 JSON은 검증자가 명시, 완료된 low-load evidence를 45/45 성능 PASS로 조작 금지). 별도 결함별 반복 금지. 전체 HOLD, STEP08 대기.
