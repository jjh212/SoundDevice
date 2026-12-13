# P01 — 공급 중단 해결 테스트 결과서 및 검증요청서
[English](P01_RESULT.md) | 한국어

**상태: NOT RUN / 미실측 양식.** 실제 시험 후 작성. [지시서](P01_DIRECTIVE_KO.md). 30초 전체 1턴, 누적 P01.

## 실제 변경·시험 신원
턴 번호 / 일시 / 인수 SHA / 후보 SHA / 변경·가설 / runner·tester·SYS/INF/CAT SHA / 부하·포맷·환경 / 원자료 위치·해시: 미기입.

## 32개 조합 결과
| 모드 | kHz | frames | 실제 초 | PCM | 누적 P 판정 | 증거/비고 |
|---|---:|---:|---:|---|---|---|
| U | 44.1 | 48 | — | — | — | — |
| U | 48 | 52 | — | — | — | — |
| U | 88.2 | 96 | — | — | — | — |
| U | 96 | 104 | — | — | — | — |
| U | 176.4 | 191 | — | — | — | — |
| U | 192 | 208 | — | — | — | — |
| U | 352.8 | 382 | — | — | — | — |
| U | 384 | 416 | — | — | — | — |
| L | 44.1 | 66 | — | — | — | — |
| L | 48 | 72 | — | — | — | — |
| L | 88.2 | 132 | — | — | — | — |
| L | 96 | 144 | — | — | — | — |
| L | 176.4 | 265 | — | — | — | — |
| L | 192 | 288 | — | — | — | — |
| L | 352.8 | 529 | — | — | — | — |
| L | 384 | 576 | — | — | — | — |
| M | 44.1 | 441 | — | — | — | — |
| M | 48 | 480 | — | — | — | — |
| M | 88.2 | 882 | — | — | — | — |
| M | 96 | 960 | — | — | — | — |
| M | 176.4 | 1764 | — | — | — | — |
| M | 192 | 1920 | — | — | — | — |
| M | 352.8 | 3528 | — | — | — | — |
| M | 384 | 3840 | — | — | — | — |
| HQ | 44.1 | 4410 | — | — | — | — |
| HQ | 48 | 4800 | — | — | — | — |
| HQ | 88.2 | 8820 | — | — | — | — |
| HQ | 96 | 9600 | — | — | — | — |
| HQ | 176.4 | 17640 | — | — | — | — |
| HQ | 192 | 19200 | — | — | — | — |
| HQ | 352.8 | 35280 | — | — | — | — |
| HQ | 384 | 38400 | — | — | — | — |

## 누적 판정 및 제출
- P01: 공급중단·B31·정상 FAULT·timeout·late 0, 정상 종료 — 미판정
PCM/종료/복구, 32/32, 실제 기간, 후속 P 측정값, 실패/중단/미실행, 기존 성공 보존, 원자료 링크, 구현자 결론·검증 요청: 미기입. 동일 파일에 턴별 기록 추가 또는 원본 링크 보존; 최초 관측 덮어쓰기 금지.

## 검증자 판정 및 후속 지시
미접수/미판정. 검증 요청 후 실제 증거에 근거해 기록하고 후속 지시서 링크 연결.

## P01-D01 원인 경계 관측 준비 (2026-12-12)

- 기준 1cc792f2; [3차 원인 증거](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_SUPPLY_ROOT_CAUSE_KO.md), [C-S3-01 반례](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/STAGE3_U01_R2_C_S3_01_FEASIBILITY_KO.md) 재사용. 원본 ZIP 직접 접근 불가; 기존 파생 결과를 신규 원자료 검수로 주장하지 않음.
- B31 generation 158770에서 slot invalid, B01/02 및 성공 후 기록하는 producer submission 부재. B01은 gLock 및 synthetic 관측 후, producer CSV는 성공 반환 후 기록되므로 실제 callback 미진입과 지연된 등록을 구분하지 못함. C-S3-02 실증 전 적용 금지.
- P01-D01은 **진단 빌드 전용**, 제품 해결 후보가 아님. PcmSource에 8-byte aligned atomic stamp 두 개, SetRenderPacket 진입 및 PcmSubmit gLock 직후에 raw generation 기록, 슬롯 reset 시 초기화, B31 직전 기존 26-word boundary event B59/B60으로 마지막 entry/lock generation(flags), 관측 여부(eos_bytes 0/1) 기록. B31 flush 재사용. 정상 P1/P2, ABI, 프레임, 타이머, EOS, fault 판정, 시험기 EXE 변경 없음. 비진단 빌드에서 추가 코드 제외.
- 동일 source/epoch의 fault snapshot에서 B59=실패 generation, B60=이전 generation이면 callback 진입 후 gLock 이전 경계의 경쟁 가능성을 지지; B59/60 모두 실패 generation이면 등록/관측 경계 분석; 둘 다 이전이면 callback 미진입 가능성이나 producer wake/ReleaseBuffer/ACX 전달은 기존 기록만으로 확정 불가. 마지막 관측만 저장하므로 동시 callback, reset, wrap 모호성 및 계측 오버헤드 인정. B59/60은 진단 자료로만 사용. 실패 미재현이면 미판정.
- [증분 빌드 실행기](Build_P01_Diagnostic.ps1): 기존 B01 빌드 흐름 및 44개 source map 재사용, 3개 변경 blob만 교체, 기존 시험기 보존. 별도 서명/설치 없음. 실제 Windows 빌드·서명·현장 시험 미수행. 진단은 해당 문제 원인 분리에 필요한 범위만; P01 합격 시험 32×30초를 대체하지 않는다. 별도 180초 관문 없음. 진단 후보를 동결 합격 제품으로 사용하지 않는다.

### P01-D01 증분 빌드 결과
- 실제 제출 ZIP `SoundDevice_P01Diag_20261212-211707_398f627f_UnsignedBuild.zip`, 32334 bytes, SHA256 4D037B3BEC4876D0DBC52FEE2CA61CE6248173555AF5FDE3DDF9926CF0299321. 직접 CRC 4/4, BuildIdentity와 SYS/INF 해시 일치, 44개 고유 source map 중 변경 3개 blob 지시와 일치. AMD64 PE32+ security directory (0,0), 미서명 확인.
- 후보 c5da72b452fe0cfa792645ae4c311753dcb1cdac, SYS 57856 bytes 7B344AB0F0C2632B30C58D988D23A76A5B04914B74DDDC402FFE8195C58FA761, INF 4273 bytes 6D8043BE69D84576CF0FB1C5D6085B3A093563454C59A22547C72F378803DBB3. BuildIdentity SHA256 76E184C871AAD3AF123D5501F56455ECC874506651046324C866B3B83A6483E6, SourceBlobs SHA256 E64AFB5DB8F95D566A7AE8938933D79A65BD5C3D42C91D86DB2F35E07029FF54.
- 제출 콘솔에서 MSBuild x64 컴파일/링크 성공, 오류·경고 미표시. 원본 상세 log/binlog는 ZIP 미포함(현장 보존, identity에 해시 기록), 독립 직접 검수하지 않음. 최초 실행기 중복 생성 오류는 c5da72b452fe0cfa792645ae4c311753dcb1cdac에서 정정한 뒤 실제 빌드 성공.
- [서명 실행기](Sign_P01_Diagnostic.ps1)는 기존 B01 서명 절차 및 유효 인증서 0E68E3B06A37FF62454387597B7BB463242015CB 재사용. 입력 4파일 고정, SYS 정규화 동등성, CAT membership 및 trust 검증 유지. 서명/설치/실측 미수행; P01 32개 합격 미판정.

### P01-D01 서명 결과 및 원인분리 실측 준비
- 제출 `SoundDevice_P01Diag_20261212-212108_f6de49d4_LabSigned.zip`, 40463 bytes, SHA256 EB5158CEAFA9488D83F47DF094A97F3361135530422E7418BA4ECF77F0CCEF93, CRC 13/13 정상. SYS 59704B 190F84D225CC4435040FF1A44686D07308F0C197CD9C68B5DA821EEBD011731D, INF 4273B 6D8043BE69D84576CF0FB1C5D6085B3A093563454C59A22547C72F378803DBB3, CAT 2841B 8877A3B5F2D9E2913EC0AFFBE83FC2B3356ADEEEB0B1718243BA5FEF40C0ED31. 서명 전 원본과 PE checksum/security directory 제외 prefix 직접 비교 일치, certificate table offset 57856/length 1848, normalized SHA256 7842AD79A0FC6F6AC8D1B1A5C61F80B963615739228F953C742EC11A91E83D76. SigningIdentity SHA256 04366F9E4DCF8DE436B454386962530F39DDBDBE41CC01CB0C2A99E5EC350976. 콘솔 SYS/CAT 및 CAT membership 검증 오류·경고 0, 서명자 기존 인증서 2026-12-19 01:43:22 KST 만료. 독립 Windows trust 재검증은 아님.
- [실행기](Run_P01_Diagnostic.ps1)는 기존 B01 실측/복구 흐름, 동일 EXE 및 rollback을 재사용. 해당 B31 사건이 약 172초에 발생했으므로 A52 48k/16bit stereo exclusive/event **180초 1회**만 기존 고부하(별도 물리 DAC DSD512, 웹서핑)에서 재현한다. 이는 원인분리 실행으로 P01 합격 관문이나 정규 Stage3 진입이 아니다. 단계별 승인 상태를 새로 주장하지 않는다. 불필요한 별도 확인/재서명/일회성 잠금 없음. 진단용 B59/60/31 기존 Boundary.csv 및 추가 파생 P01FaultBoundary.csv 보존, 기존 성능값 기록만. 고부하 실제 상태는 사용자 선언 및 프로세스 기록으로 제한. 기존 복구 확인, 동시 실행 방지, 유효 서명/설치 안전 조건 유지. 재현 실패는 원인 미확정, P01 PASS 금지. 실제 Windows 실행 전.

### P01-D01 현장 결과 및 독립 검증 요청 (2026-12-12)

**P01 단일 진단 실측: 공급 중단 미재현. P01 해결/동결 미판정.**

- 실제 제출 ZIP `STEP07_P01Diag_A52_20261212-212514_3dbbae46.zip`, 90,078,585 bytes, SHA256 E333A187B4ED5E14B2C28C7D2FD0A6585A5EA57BF33F1E1832E8A4127D800533, CRC 106/106, manifest 105/105 길이 및 SHA256 직접 일치. [핵심 원자료 해시](P01_D01_FIELD_HASHES.csv), [P01 관측 요약](P01_D01_FIELD_OBSERVATION.csv). 대용량 ZIP 자체는 제출 파일 및 현장에 보존, Git에는 파생표와 원자료 식별 해시 등록.
- 제품 진단 소스 c5da72b452fe0cfa792645ae4c311753dcb1cdac, 실행기 a26599962db27a97b6d080d4d0f0e875c3d701df SHA256 C5A9838B4DCE279CA030E3BF023DC2D04CEA364048FC71A860830809C931C5B2. 기존 EXE f9db0a61 / SHA256 FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041. 실제 48k16 stereo exclusive/event 52f, 180초, NORMAL/Pro Audio/7 credits, 내부 부하0, 고부하는 사용자 선언(실제 앱 라우팅 독립 확인 없음). 재빌드/재서명 없음.
- 공급 중단 0, B31=0, B11=0, B13=0. ExecutionErrors producer/receiver/stop_and_drain 모두 NONE; 정상 timeout 및 FAULT 관측 0. P1/P2 각 166155 records/8640060 frames (signal 8640000 + tail 60), tester exact PASS, 변조/누락/중복/역순/trace loss0. P2.bin 모든 record sequence/first frame/format 및 8640060 payload frames 직접 검증, synthetic token 및 tail 오류0. P1 ETL 독립 재디코딩은 하지 않음; P1 비교는 기존 시험기 판정. TerminalStatus state5/reason3, accepted=published, pending/inflight0, missing0.
- Boundary.csv 51305 rows, malformed/trace lost0, B59/B60=0: 두 신규 관측은 B31 fault 직전만 출력하므로 중단이 발생하지 않은 이번 시험에서 원인 경계는 분리되지 않음. C-S3-02 적용 근거 미확보. 진단 전용 atomic stamp가 성능/경쟁에 미친 영향 미확정. 진단본을 해결 제품으로 채택하지 않음.
- 기존 시험기 exit1, Trials NormalScreenPass=False는 실제 중단 실패가 아니다. 고정 시험기 [L1166 및 L1179](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L1166-L1179)의 clockGate와 합성 exit 때문이다. Clock.csv gaps_over_2T=5, bad=0, MEASURED. **P01에서는 2T/클럭/지터/지연은 기록만** 한다. 이번 실행기에서 rc=0을 P01 진단 screen에 그대로 결합한 구현상 오류를 인정한다. 원자료를 수정하지 않고 P01 관측을 별도로 판정한다. 향후 누적 실행기에서는 고정 EXE 변경 없이 PCM/terminal/execution/branch/clock 근거로 exit1의 원인을 구분하고, 불명확한 exit를 통과시키지 않는다. P03 원인 분석 및 수정 없음.
- 자동 복구 완료. 3초 recovery P2 2001 records/144072 frames 직접 token/metadata 오류0, tester exact PASS; terminal5/3. 기존 SYS/INF file identity 및 live endpoint/기능 확인, default roles 일치. 앱 라우팅·독점 우선순위·loaded-memory 미검증. EXIT0은 수집 및 복구 완료일 뿐 제품 PASS 아님.

**독립 검증 요청:** P01-D01 미재현 결과와 P01 판정 분리 오류의 정정 검토, 원인 미확정 상태에서 임의 타이머 수정/late 허용/무조건 대기 금지 유지. 추가 180초 자동 반복 없이 P01의 다음 최소 해결 조치를 판정 요청. 제품 후보 수정 및 정규 32×30초 시험은 미수행이며 32/32 표는 기존 NOT RUN 보존. P02 이후 작업 착수 금지.

### P01-D01 독립 검증 판정 (2026-12-12)
진단 관측 인정, P01 미판정. [독립 검증 및 정규 1턴 진행 지시](P01_D01_INDEPENDENT_REVIEW_DIRECTIVE_KO.md). 기존 비진단 기준으로 정규 32×30초 수행, 추가 180초 자동 반복 및 P02 착수 금지. 원자료 직접 검증 제한은 지시서에 명시.

### P01 정규 1턴 실행 준비
- 독립 지시 f5ca69eee731117dd95cc32afd2b0b34cda0b34f. 비진단 기준 1cc792f2 및 기존 R2 SYS/INF/CAT, source map 44개와 frozen tester f9db0a61 재사용. D01/B01 후보 사용 금지. 기존 서명이 유효하면 그대로 사용; 불충족 시 기존 인증서로 동일 PE core만 재서명하고 CAT 재생성. 원본/실제 해시·core 동등성 및 signer 기록. 제품 소스·빌드·시험기 변경 없음.
- [정규 실행기](Run_P01_Turn01.ps1): U/L/M/HQ × 8 주파수, PCM16 stereo exclusive/event 각 30초 총 32개/960초, 별도 DAC DSD512+웹서핑. 원본 composite NormalScreenPass, exit, Clock 및 후속 P 수치 보존. PCM/terminal/execution/branch 11/13/31/필수 측정 근거로 P01 독립 판정; exit1은 clock gap-only 입증 시만 인정. 안전 미확인 시 자동 중단 및 기존 복구. 실제 Windows 실행 전.
- 원본 full ZIP 및 manifest 현장 보존, 별도 review ZIP은 모든 조합 요약/경계/영수증 및 원본 SHA 포함. 큰 P1/P2/관측 파일은 전체 ZIP에 보존(별도 제출 가능). 실제 32개 결과 NOT RUN.

### P01 정규 1턴 최초 실행 — 설치 신원 불일치 (미실측)
- 실제 제출 전체 ZIP `STEP07_P01_Turn01_20261212-214539_ff43b1aa.zip`, 1812251B, SHA256 990C97812A6AA4BBA067B5D92902646E8C2021608308E092659DE5128F70A745; review ZIP 501335B SHA256 1E51303650E57D488008721523ED50E96568E824DA434B630B9711CC221C56BD. CRC 78/78 및 75/75 정상, full manifest77/77 직접 확인. Manifest SHA256 F546D0D6EFBE2AFD0FBFDB3CBE96EEDE78759BE51E1305AB4CEB0DCAA235FB7E.
- 실제 기존 기준 SYS 재서명 후 normalized core 일치 30D6EDE86DFA683E1144401B55ABC96C71AC90C496E43A8728B68F22839B7D6A (57856B). 기대 SYS 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450; 설치 파일 실제 SYS 7C116A23161C5EF70F959B02FE731B4693B018EE916B3ECC40FCF968B3FA167E, 기존 oem102.inf, INF 동일 9BC51519BAAA2A8065E6435786DBD103BAFCDB1990BB5EC34479B59EC6385304. 동일 INF 때문에 과거 store 패키지 재사용으로 판단(SetupAPI 상세 원인 미수집). 설치 신원 검사에 의해 0/32 실행, 모든 조합 NOT_RUN_HOLD. 공급 중단 실패로 기록하지 않음. 실행기 d897c2c4c34101030e9b7db50cb643b118c5b38b, 원자료 RunStatus SHA256 A0B57E44C7D36153A6FD1571AEF69DC8A77CDDD6A0357A8769474DF6138115D9. [설치 신원](P01_TURN01_INSTALL_IDENTITY.json), [재서명 신원](P01_TURN01_BASELINE_REUSE.json), [복구 신원](P01_TURN01_RECOVERY_IDENTITY.json), [전체 미실행 목록](P01_TURN01_NOT_RUN.csv).
- 기존 oem104.inf 복구, PCM 144072/144072 exact tester PASS, functional recovery roles match. 앱 라우팅/loaded-memory 미확인.
- 수정: [동일 실행기](Run_P01_Turn01.ps1)는 이미 재서명된 동일 SYS 재사용, **시험 패키지 INF DriverVer만** 현재 시각으로 변경(CAT 재생성·기존 인증서 서명), 역치환으로 INF 다른 바이트 변경 없음 확인. SYS core 및 전체 해시 고정. 기존 driver store 삭제/강제 제거 없음. 설치 SYS/INF 및 실제 DriverStore SYS/INF/CAT 신원 확인 유지. 제품/시험기/정규 32×30초/P01 판정 변경 없음. 수정 실행기 실제 Windows 실행 전. 최초 실행기 INF 동일성 처리 미흡을 인정하고 등록; 정규 실측 재개이며 별도 실험/추가 승인 아님.

### P01 정규 1턴 재실행 — 고정 시험기 허용조건 충돌, 미실측 (2026-12-12)

**설치 신원 해결, P01 미판정. 32개 중 첫 호출 1건이 ARM 이전 거절, 실제 PCM 시험 0건.**

- 실제 제출 전체 ZIP `STEP07_P01_Turn01_20261212-215209_a0ea0d36.zip` 1847470B, SHA256 4ADF178990F7F9431B93D96BE72CC196C6CBB51DC839C9E16AF16D614B425135; review ZIP 511331B SHA256 ADDC03718DD7AD6F208E948DDBA1939BEF43217C326BBE7D7E1A5C30442F8BC0. CRC 88/88 및 85/85 정상. 전체 manifest 87/87 길이와 SHA256 직접 검증, review 포함 83/83 동일; 제외 4개 recovery 대용량 파일은 전체 ZIP 보존. [원자료 해시](P01_TURN01_CONFIG_REJECT_HASHES.csv), [32개 파생 결과](P01_TURN01_CONFIG_REJECT_CASES.csv). 전체 ZIP 원본은 사용자 제출/현장 보존.
- 실행기 bb5424cf5f730986d0dc2b2574ed0c1b30d3a679, SHA256 0421319C81432045E7B2C12C8372777F1B8866D13545C0312512F766DBBDBC3E; 제품 1cc792f2, 기존 EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 직접 해시 일치. 재서명 SYS 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450 그대로, INF 0BCDBFDBD9B3B2A7F5769BCEAE2BEC054A0D4D9960AC5055A16782D9A28C8B0B, CAT 30BE1BE7F2DD68F0EB50EECB9F845A82C08284296CC79B6D8CF1E3C0405A258E. 설치 및 DriverStore oem110.inf 세 파일 신원 일치. 원제품 core 동등성은 실행기 영수증 근거. 제품/시험기 재빌드 없음. 설치된 파일 신원이며 loaded-memory attestation 아님.
- 첫 U 44100/16bit/48f/30s 호출, exit2, Failure.txt "HOLD_OR_FAIL: unsupported synthetic test configuration". 해당 시험 디렉터리에는 Failure.txt만 존재; Negotiation/EndpointIdentity/Caps/P1/P2/Terminal 없음. Trials.csv session0, negotiated0, PCM 미측정. [시험기 configure L64–96](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L64-L96) 및 [호출 순서 L880–933](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L880-L933) 직접 확인. L72는 Seconds=3/10/60/180만 허용, L91–94는 3초 mapped 전체 또는 48k16 historical 연구 조건만 허용. 30초 모든 조합 불가, 단순 30초 추가만으로도 durationOk 충돌. configure가 endpoint 선택, trace, consumer ARM 이전 실행. 실제 PCM 시험 실패/공급 중단으로 해석 금지. 원본 FAIL_OR_HOLD_P01 및 31 NOT_RUN_HOLD 보존. 구현자 사전 admission 검토 누락 인정.
- 자동 복구 성공. oem104.inf 기존 SYS/INF 신원, recovery tester PCM 144072/144072 exact, terminal5/3, default roles match 영수증 확인. P1/P2 원자료 독립 전수 재해석은 미수행. 앱별 라우팅 및 loaded-memory 미검증.
- **검증 요청:** 기존 EXE 불변 지시와 32×30초 계약이 실제 코드에서 양립하지 않는다. 동일 시험기 소스 f9db0a61의 configure 시간 허용 조건만 최소 확장(30초, PCM16 stereo, 8개 주파수, 고정 매핑 4모드, 내부 부하0)하고 기존 시험기 검증/측정/PCM/terminal/exit/계약 및 과거 허용조건 보존하는 예외 지시 요청. 제품 소스, 판정 목표 및 시험 시간은 변경하지 않음. 향후 60/180초 다주파수 또한 동일 제한에 걸리므로 최종 계약에 필요한 허용조건은 검증자가 결정. 현재 임의 시험기 변경, 3초 대체, 제품 재설치 반복, P02 착수 금지. 정규 32개 미실행 상태 유지.

### 정규 실행조건 충돌 독립 판정
0/32 미실측, 기존 측정기 불변. 설계자 결정에 따라 [P Series 전용 측정기 복제 및 P01 계속 구현지시](P_SERIES_TESTER_DIRECTIVE_KO.md) 발급.

### P Series 전용 측정기 복제 및 P01 재개 준비
- 독립 지시 09f0d68f60f7b5c481aa3aef4692c805db44e097. 동결 원본 f9db0a61 / PcmStep04Test.cpp blob 39020080957d44d3c49fd900e399be376ce4ba6b 및 EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 불변. [P Series 복제 소스](https://github.com/jjh212/SoundDevice/blob/637af9e72fbe23c1374cc9c8f3d969055d920351/product/e02/tools/PcmPSeriesTest.cpp) blob a8923a17a68449ced2aad3f538230d22200de9da. configure에서 30초 허용, 30초 명시 frames 강제, mapped PCM16 integer/load0의 30/60/180초 추가 허용만 변경. 3개 변경 구간 역적용 시 원본 전체와 문자 단위 동일; configure 이후 전체 측정/검증/exit 로직 동일. 기존 허용조건 및 caps 유지. 기존 48k 연구 허용조건 포함. 96개 [정적 admission 표](P_SERIES_ADMISSION_STATIC.csv)는 실제 소스 수식·payload 범위 및 확정 matrix 대조; Windows 실행/협상은 미검증이며 60/180초 실측 추가하지 않음.
- [실행기](Run_P01_Turn01.ps1)는 기존 검증된 MSVC x64 C++17/O2 빌드 방식 그대로 별도 BuildPSeries.cmd/Source 및 PcmPSeriesTest.exe 출력. 원본 EXE 해시 재확인, clone+동결 의존 헤더 3개 blob 확인, PE AMD64, 컴파일러/링커/EXE/log SHA256을 PSeriesTesterBuildIdentity.json에 남긴 뒤 같은 호출에서 32×30초 시험. 별도 중간 승인 없음. Windows 빌드/실측 전으로 새 EXE SHA 미확정.
- 직전 실제 설치/DriverStore 검증된 215209_a0ea0d36 패키지 3파일 해시 고정 재사용; 제품 드라이버 재빌드/재서명/INF 변경 없음. 기존 복구 계약과 누적 P01 판정 유지. 이후 P 작업 금지, 실측 전 NOT RUN.

### P01 정규 1턴 실측 완료 및 독립 검증 요청 (2026-12-12)

**구현자 자체검수 P01 32/32 PASS. 독립 검증 및 P01 동결·P02 진행 판정 요청.**

- 실제 전체 ZIP `STEP07_P01_Turn01_20261212-220440_5b0671f5.zip`, 1,386,562,201 bytes, SHA256 8B81DEDE37FD0823A1E8AC397F0A552F135A21C4B55197DA8F5C82EA10818DAD. 분할 001~004 중 002/003 최초 전송 불완전, 재전송 각 419430400B 정상. 저장형 7z 내부 ZIP 스트림 복원, 원본 SHA256 정확히 일치. 실제 733개 entry, manifest 732/732의 길이/SHA256 및 ZIP CRC를 전수 직접 확인, 누락/추가/오류 0. [원자료 해시](P01_TURN01_FINAL_HASHES.csv), [32개 실측 결과](P01_TURN01_FINAL_CASES.csv), [후속 P 측정값 기록](P01_TURN01_FINAL_METRICS.csv). 대용량 원본 ZIP 및 분할본은 사용자 제출과 현장에 보존; Git에는 파생표 및 원본 식별 해시 등록. 대용량 원본 자체는 Git에 올리지 않음.
- 실행기 db1485071b602995fa521fdb2f96a47b0d7f7a8a SHA256 FC12CCA31B147192899C21D9DA3F46C1176A8A895D71647691BD8C7BFF5CE1C4. 제품 1cc792f2c234e2e0985143571127f1b17b3d6677, 기존 유효 SYS/INF/CAT 3파일 실제 SHA256 일치. 제품 재빌드·재서명 모두 false. P Series 전용 측정기 637af9e72fbe23c1374cc9c8f3d969055d920351, source blob a8923a17a68449ced2aad3f538230d22200de9da, 실제 EXE 412160B SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. ZIP 안 실제 소스 및 두 dependency git blob 3/3 일치. VC14.51.36231, 신규 전용 EXE만 빌드, 기존 EXE 불변은 현장 영수증 근거. 60/180초 admission 정적 검수이며 실측 아님. 이후 P Series 동일 EXE 재사용 권고, 제품/측정기 동결은 검증자 결정.
- 4모드×8주파수 각 30초, PCM16 stereo exclusive/event, 960초, 내부부하0, 외부 고부하 사용자 선언(별도 DAC DSD512+웹서핑, 실제 재생/라우팅 독립 확인 아님). 실제 Context 32/32 rate/format/negotiated frames/duration 일치, session 32개 고유. P1/P2 각 407814 records, 165936647 frames matched(정상 tail 포함). P1/P2 비교 및 P1 ETL decode는 전용 시험기 판정. 구현자는 **P2.bin 32개 전체** raw record sequence/first frame/session/format 및 전체 165936647 uint32 stereo PCM token/zero tail 직접 검증, 오류 0. Results/ExecutionErrors 및 raw Boundary.csv, TerminalStatus.bin 32개 직접 확인: PCM 오류, B11/B13/B31, producer/receiver/stop_drain 오류, trace loss/말형식 오류, 미수집, pending/inflight 모두 0, terminal state5/reason3 32/32. 정상 종료 및 P01 pass 32/32. 과거 B31 근본 원인 확정 또는 장기 취약성 해소의 증거로 확대 해석 금지.
- 원본 exit0/NormalScreenPass true 29건, exit1/false 3건(U96k 1회, U192k 2회, L352.8k 1회 2T 초과), Clock.csv 32/32 MEASURED/PCM PASS/bad0 및 원본 exit 사유 일치. P01 단독 판정에서 후속 P03 gap-only 실패 4건은 기록만. P02~P06 성능 판정/분석/수정 없음. 원본 clock/phase/jitter/delay/resources는 전체 ZIP 보존. 정규 32/32 PASS 및 전용 측정기 실제 사용 성공. 과거 장기 B31은 FINAL 180초 집중 검증에 유지, 별도 추가 시험 관문 없음.
- Recovery: 기존 oem104.inf 복구, PCM 144072/144072 exact tester PASS, terminal5/3; default roles match 및 exclusive operation 확인 영수증. 앱별 라우팅, 독점 우선순위, loaded-memory attestation 미검증. 복구 P1 ETL 독립 재디코딩 없음.

**검증 요청:** P01 정규 32/32 결과에 대한 독립 판정 및 기준 제품 1cc792f2/전용 측정기 43D8EC3D… 동결 여부, P02 착수 지시 요청. 승인 전 P02 작업 금지.

### P01 정규 1턴 독립 검증 — PASS (2026-12-12)
**32/32 PASS, P01 개별 관문 통과, P02 착수 승인.** 기준 제품 1cc792f2c234e2e0985143571127f1b17b3d6677 및 전용 시험기 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1 동결. 분할 4개에서 저장형 내부 ZIP 스트림 직접 읽어 SHA256 8B81DEDE37FD0823A1E8AC397F0A552F135A21C4B55197DA8F5C82EA10818DAD 일치, 733 entries 및 manifest 732/732 길이·SHA256/읽기 CRC 일치. 원자료 Results/Context/ExecutionErrors/BoundaryStatus/Boundary.csv/Clock/TerminalStatus 32개 전수 대조: 32 unique sessions, fixed 32 mappings PCM16 stereo 각30초, 407814 records/165936647 matched frames, B11/B13/B31 및 오류/누락/중복/trace loss/pending/inflight 0, terminal5/3. P1 ETL 및 P2 전체 payload 독립 재디코딩은 하지 않았고 exactness는 시험기 판정에 근거한다. exit0 29, exit1 3(2T: U96k 1, U192k 2, L352.8k 1), P01 합격과 양립. P Series EXE 직접 해시 일치, 원본과 복제본 Git 소스 configure 이후 동일 확인. 원본 EXE 불변/설치/복구는 현장 영수증, recovery Results PCM PASS 확인; 실제 앱 라우팅·부하 및 loaded-memory 독립 확인 아님. 과거 B31 장기 취약성 FINAL 집중 대상으로 유지; 추가 P01 시험 불필요. [P02 발급 지시서](P02_DIRECTIVE_KO.md).

## 2026-12-13 — 52/56/60/64/68f 30초 선정 실험 준비 (미실측)

설계자 승인 `c6c07014ac363cbf5925f08646a5df40542e2cf2`. P01 제품 `1cc792f2c234e2e0985143571127f1b17b3d6677` 및 기존 서명 패키지 재사용; C01/C02/C03 미적용, 제품 코드/빌드/재서명 변경 없음. [실행기](Run_P01_PeriodSelect30.ps1) revision `c7ecdfd0c15938800dccd9df5d35381448801293`, blob `4c231766c3eb1466aeffcf3eec10402eb3d7660e`. 시험기 복제본 `product/e02/tools/PcmPeriodSelect30Test.cpp` revision `66cda367e8d3f67fa57ce90ba0306ece7a6c4c12`, blob `b4be65cde3f8f0e602864361b7b3a35709c37298`. 원본 PcmPSeriesTest.cpp의 configure에 PCM16 stereo/load0/30초 5개 매핑 허용만 추가; configure 이후 원문 일치 자체검수 완료. 40개 round-half-up 매핑 지시서 대조 완료. P01 8/8만 후보 자격; 기존 clock-only exit 구분 및 필수 증거 유지, P02~P06 참고 비교, R52 경로 관측 자체는 실패 아님. GapDetail.json 및 해당 GapEvents.csv는 원본 DelayObservations.csv의 exact-matched P1 QPC에서 >2T 초과량, 총 초과량 및 pre-gap phase 복귀 여부를 후처리 산출(Clock.csv 원본 및 판정 불변; 산출 불가 시 미검증 명시). 별도 D:/SoundDeviceLab/P01_PeriodSelect30, 저장·재개·자체 복구·자동 분할 유지. Windows parser/측정기 빌드, EXE 해시, 실제 설치·실측·복구 결과는 현장 실행 전 미확인. 본 등록은 준비 기록이며 합격·채택·검증 요청 아님.

### 2026-12-13 — 첫 현장 실행 중단 (콘솔 증거, 10/40)

Run `20261213-153612_e9a431a8`. 측정기 빌드 및 기존 P01/rollback 서명 검증·설치 성공. 52f 8/8 P01 통과, 56f/44100 P01 통과(>2T 2건). 52f의 >2T는 44100/48000 각 1건, 나머지 6개 0건. 56f/48000은 400344 frames exact matched이지만 전체 PCM gate HOLD_OR_FAIL, render event timeout or abort, P01_FAILURE_RECORDED. 종료 10/40, P01 9/10; 미완료 30. 원인 세부 미확정. Rollback 드라이버 설치 성공 후 기본 통신 출력 역할(eCommunications, index 2) 불일치로 복구 확인 중단; PCM 복구 검증 미완료, ActiveRecovery.json 보존, exit2/RECOVERY=HOLD/ARCHIVE=NOT_STARTED. 기존 지시의 필수 복구 조건 유지: journal의 BeforeSettingsPath 및 해시로 원래 통신 출력 확인, Windows 재생 장치의 기본 통신 장치 원복 후 동일 명령 재개. 자동 정책 변경/저널 제거/완료 조합 반복 금지. 콘솔만 수신, 전체 원자료·EXE 해시·실측 최종 성능 및 복구 완료 미검증. 최종 검증요청 아님.

### 2026-12-13 — 설계자 승인 실행기 계속 진행 수정 (미실측)
공급 실패 조합은 기존 P01_FAILURE_RECORDED 및 완료 표식 보존. 정상 STOP/drain 및 후보 설치 신원·endpoint 확인 시 재설치 없이 계속; 종료 정리가 불확실한 경우 동일 설치 후보의 기존 3초 PCM 복구 측정기로 기능 확인, 실패 시에만 기존 rollback/재설치. 마지막 조합 후 기존 복원 유지. 기본 통신 출력(eCommunications) 차이/조회 불가만 참고 기록으로 전환(자동 설정 변경 없음); console/multimedia 및 장치 포맷, 서명·신원·PCM 복구 조건 유지. 복구 결과에 실제 CommunicationsRoleMatch/DefaultRolesMatch 기록. 기존 contract/판정/측정기/제품 불변을 정적 대조; 10개 완료 표식과 활성 저널 재사용, 저널은 실제 복구 확인 후 기존 절차로 보존 사본 작성 및 해제. 수정 실행기 blob `1cd3f239cdf1e431ccf7120d3575bfa8ac905445`. Windows 실행 미검증. 이전 통신 장치 수동 원복 요구는 본 승인으로 대체.
