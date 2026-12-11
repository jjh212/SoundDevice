# STEP05·06·07 — C01 보호 원복·C02 분리 유지 후보 및 2차 필수 관문 검수 요청
[English](U01_R2_SUPPLY_STABILITY_REFINEMENT_CANDIDATE.md)

## 목적함수 및 인수
[신임 검증자 지시](https://github.com/jjh212/SoundDevice/blob/abeec4dc7090a35919f9767461ea6213330101fb/docs/development/STEP05/U01_R2_SUPPLY_STABILITY_STAGE2_GATE_DIRECTIVE_KO.md). 1차 SKIPPED_BY_DESIGNER; 2차 필수 통과 전 3차 금지. 실제 빌드/설치/실측 미승인. 역할별 헌법, 전체지시, 일정, 통합지시, G01~05, 이전 후보검토/실패 보고/정정 및 R6.2 목표 참조. 기존 실패 f4aeed9a055d5c8e96be52bdca382d199235f5ce 보존. 동결 1cc792f2c234e2e0985143571127f1b17b3d6677, 새 단일 제품 후보 **59e20316c12804b7e0e7493292f246f359afcd5c**, 브랜치 codex/e02-u01-r2-integrated-stability. [실제 diff](https://github.com/jjh212/SoundDevice/compare/f4aeed9a055d5c8e96be52bdca382d199235f5ce...59e20316c12804b7e0e7493292f246f359afcd5c); [동결 대비 diff](https://github.com/jjh212/SoundDevice/compare/1cc792f2c234e2e0985143571127f1b17b3d6677...59e20316c12804b7e0e7493292f246f359afcd5c).
실제 변경 StreamEngine.cpp blob6472e7b95dbf3bf0d62eade8242005594b3086bc→e0e8e23783bca6adaf12ff53f3a2a6ffd77fa321. 원본 C01 guard rearm block 정확히 복원, C02 외 전체 StreamEngine.cpp가 동결 원본과 동일함을 문자열 직접 대조. 후보 commit의 제품 변경1파일, PcmDelivery/ABI/format/frames/기존 tester 불변. 실제 tester f9db0a61f6a49137d9bf96bfddc85d07f9eae78e EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041 재사용. Windows build/성능 미검증. **완결 후보가 아니라 관측된 회귀 위험을 제거하는 검토 후보**. 아래 미해결 결함으로 2차 실행 승인을 당연시하지 않는다.

## 실제 자료 재대조와 원인 분리
현재 컨테이너의 복원된 이전 2차 ZIP SHA47154D60F0E35F0FBB0BA4EDF269C3BBD4B871E811AB06C6702ADA9A965FE534, 실패 후보 ZIP SHA0860E30480761ADA91A62B1D22B94128C3CC7527967F01236B7AEECD0C0991BB 직접 재계산 일치. 이번에는 Clock/Trials/Boundary/P2_observations 및 Before/Restored 파일을 직접 열어 대조. 이전 전체 PCM/manifest 검증 수치는 기존 보고이며 이번에 전수 재실행하지 않음. P1 ETL 별도 decode 없음. 원시 Stage1 label/HOLD 불변.
| case | >2T 이전→후보 | jitter P99/max 이전→후보 ms | phase P-P 이전→후보 ms |
|---|---|---|---|
| A52 | 1→1 | .480067/1.109167→.484167/1.277467 | 4.4598→8.956033 |
| B05 | 0→0 | .502265/.832465→.509365/.963465 | 2.44446→3.40007 |
| B12 | 0→2 | .488665/.913365→.520865/1.219965 | 3.26521→4.38957 |
| A72 | 0→0 | .5011/.9531→.5011/.9700 | 1.2802→1.7084 |
| B25 | 0→1 | .526/.6634→.5642/2.3536 | 1.1049→2.8436 |
| A480 | 0→0 | .5929/1.0427→.5621/.9701 | 1.11→1.0657 |
| A4800 | 0→0 | .6299/1.1022→.6403/.9549 | 1.1466→1.0314 |
A52 B54 47115→57113, B55 15754→20687, B56 1172→1551, B58 30391→36763, 총 회수/추가 debt 1034.1431→1356.1688ms (각 run 내부 added=repaid). phase 악화와 debt 순환 증가 관측, C01 직접 인과 미확정. B58는 early observation이며 실제 rearm count 아님. B12 added56 20.4861ms/repaid18.2346ms, A72 B53 1/repay1.5196ms, B25 B53 1/repay2.5662ms. B25는 C01/C02 모두 비해당.
직접 QPC 비교(직전 P1=0ms): A52 seq63624 gap2.3608ms, B54 packet63624 at +.0613ms slot_valid1 generation63624, B56 packet63625 +2.4052ms. B58 packet63623은 직전 P1보다 -.6719ms로 해당 gap 앞 packet의 관측이며, 그 자체로 gap 재예약 입증 아님. B12 1277 gap2.3084ms 후 B54 packet1278 +2.3156ms; B12 1425 gap2.2513ms 후 B56 packet1426 +2.3049ms; B25 1204 gap3.8536ms 후 B53 packet1205 +3.8844ms, overdue detail10662 HNS(1.0662ms). 후행 B53/B56을 선행 gap 원인으로 역추론 금지. B54/56/53의 slot_valid는 해당 시점에 이미 등록된 generation; 미관측 구간의 실제 callback entry/등록 완료/lock wait/arm→wake 미입증. P0 pre-release와 P1/P2는 기존 raw 및 보고대로 구별.
이전 3차 ZIP의 A52 Boundary 직접 읽음: B02 packet158769 QPC419654911343, B30/50 158768 419654920023/419654920418, B30/50 158769 419654930216/419654930736, B31 158770 QPC419654940271 slot_valid0 slot_packet158768. B01은 gLock 및 synthetic ObserveSyntheticSlots 뒤, B31은 PcmPublish gLock 내 validity 검사. 실제 k+1 callback 진입/in-flight 증거 없음. C-S3-01 기각/C-S3-02 미적용 유지.

## 수정 결정 및 대응
C01: 실패 후보의 arm>=floor 직접 dispatch는 기존 WDF rearm을 제거하여 추가 producer 여유를 감소시킬 수 있다. 해당 경로 A52/B05/B12 관측 회귀·기존 성공 동작 보존을 근거로 **선별 원복**; arm<floor 및 floor/lead/EWMA/debt/notify/slot 전부 동결과 동일. B58, timer trace 및 보호 로그 그대로. 원복이 G01/B12를 해결한다는 인과 주장 금지(기존에도 gap 있음), 기존 추가 dispatch 비용이 다시 생길 수 있음.
C02: 48k16 A72/A480/A4800의 이미 선택된 absolute target에서 relative arm 계산 비용을 중복하지 않는 경로. A72/A480 T02 P99 개선(3.3716→3.2324 /20.5490→20.5021), A480/A4800 max jitter 개선 관측. A72 B53 및 A4800 P99 미달은 남음. C02는 B53 이후 delay 선택을 재계산할 뿐 B53 발생 자체를 직접 바꾸지 않음(이전 예약 영향 가능). 기존 저지연/미디어/고음질의 정적 이점과 관측 개선 유지, C02 인과 확정 금지. 추가 보정/범위 확대 없음.
| 결함 | 대응 | 판정 |
|---|---|---|
| G01 A52 / 신규 B12 | C01 원복 | 회귀 위험 감소, 실제 해결 미입증 |
| G02 B05 | 기존 Ultra guard 복원 | 단기 gap0 보존 기대, 성능 미입증 |
| G03 A72 | C02 유지, B53 보호 보존 | 원인 미확정, OPEN |
| G04 A52 B31 | slot/lifecycle/validity 불변 | 직접 수정 불가, OPEN |
| G05 | C01 원복, C02 유지 | A52 phase/jitter, A4800 P99 등 OPEN |
| 신규 B25 | 양 변경 비해당, 기존 로직 보존 | OPEN, 추정 수정 금지 |

관측 한계: PcmDiagTimer와 PcmSubmit/PcmPublish가 gLock을 공유, synthetic trace 및 WDF notify의 처리시간과 스케줄링이 관여하나 원자료에 모든 arm/entry/lock 구간이 없음. 기존 R6.4 WPR CPU+Power/CSwitch/ReadyThread/DPC/ISR 진단만으로 가능한 최소 분리 방법 검토 요청: 별도 새 측정기 없음, 이전 ETL의 clock/event loss 확인, QPC 정렬 후 gap 직전 producer readiness와 CPU/DPC 지연을 구별. 기존 진단은 10초 memory mode이며 희귀 180초 사건의 재현 보장 없음. 필요시 별도 독립 승인으로 기존 변경 영향 측정과 연계할지 결정; WPR 기본 동시 실행 금지, 실제 generation/lock/callback 입증 없으면 결함 원인 HOLD. WPR 자료만으로 정확한 timer arm/callback/lock을 항상 볼 수 있다는 주장 금지. 진단 자체를 성능 PASS로 대체하지 않음.

## 복구와 실행 준비
현재 ZIP의 Before/Restored 실제 JSON 직접 읽어 원본 SYS 3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E/INF 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0, oem73.inf, ROOT/MEDIA/0002 Running 동일 확인. 신규 복구 SYS 기대값 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB와 달라 원시 RECOVERY_HOLD. live endpoint 미실행, 현재 host 상태 및 선택 이유 미확인. [한정 읽기 전용 검사](Inspect_U01_R2_Recovery_Current.ps1) 작성: 기존 tester identify-only, 실제 installed pair/adapter/service, 기존 SetupAPI 해당 section 로컬 보존 및 hash, 신규 lab signer/trust/60min/rollback SYS/INF/CAT 및 catalog 검증, 기존 DriverStore exact hash 후보 조회. 실행기 Windows parser/현장 미실행, 권한·부팅·장치 변경 없음. exact staged 경로 유무만으로 실제 package selection 보장 불가; 기존 SetupAPI 확인과 안전 경로 별도 검토, 만료 signer 새 설치 금지. 검사 결과 없으므로 복구 완료 주장 불가.
2차: 1차 생략 유지. 새 후보의 source44 map/실제 hash, existing EXE, single incremental build 및 새로운 Stage2 approval/marker 연결만 최소 검토, 실제 runner 변경/빌드/설치/시험 미수행. 기존 실패 Stage1와 JSON/marker 불변, 폐기 3차 blob 실행 금지. 기존 low load A4 각180s, B39+C01+controls 기존 보완 최대180s, 45/45 exact & screen, 공통/R6.2/타모드 성능 및 복구 모든 필수 항목 PASS 후 3차 동일 바이너리. 새로운 Stage2 runner 및 승인 JSON은 독립 소스 검토와 복구 경로 확인 후 준비. 현재 실제 source 후보1개 제출, 검수 대상은 선별 원복의 적합성 및 나머지 원인분리/복구 확인 범위. 전체 HOLD, STEP08 대기.
