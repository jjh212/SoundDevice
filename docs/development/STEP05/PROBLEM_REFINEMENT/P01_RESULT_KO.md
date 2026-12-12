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
