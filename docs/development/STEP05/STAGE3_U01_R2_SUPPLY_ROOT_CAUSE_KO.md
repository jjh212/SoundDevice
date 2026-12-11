# STEP05·06·07 — D-U01-R2-S3-01 최초 불일치 경계 및 최소 수정 후보
[English](STAGE3_U01_R2_SUPPLY_ROOT_CAUSE.md)

## 목적 및 상태
[독립 해결 지시](https://github.com/jjh212/SoundDevice/blob/45b9f8dda1063822d2ab299a7ee807994f5e22a8/docs/development/STEP05/STAGE3_U01_R2_HIGH_LOAD_REVIEW_KO.md). 기존 자료 우선 분석. **최초 관측 불일치: 제출 콜백 부재 → 미등록 generation 소비 시도.** 근본적인 앱/OS/notification 지연 원인은 미확정. 아래 수정은 검토 후보이며 구현·빌드·현장 실행은 하지 않았다. 기존 제품/시험기/runner 및 STEP08 지시 보존.

## 원자료 직접 검수
3차 원본 ZIP SHA256 34A5A9B254F6E03D9EFC847DB15F61B934F76B7D13EFDAC1791B4FBE635F507B, 78/78 manifest 길이/SHA 일치, 추가는 manifest 자체뿐. 실제 SYS/INF/CAT/EXE 및 runner 해시 승인 신원과 일치. A52 P2 8,256,040 token 직접 비교 오류0. 2차 분할 저장 ZIP payload 589779284B, SHA256 47154D60F0E35F0FBB0BA4EDF269C3BBD4B871E811AB06C6702ADA9A965FE534 일치, A52 submissions/observations/boundary 직접 조회. 1차 전체 ZIP은 현재 작업 환경에 없어 기존 1차 결과 및 독립 검토 문서 사용. P1 ETL 독립 decode 및 OS thread/ISR/DPC scheduling trace 없음.
3차 Boundary.csv SHA256 86543D0CACCFE737C88065BA73ACD39A6BF985BC02497CCCB2265423A47E96D4, Submissions.csv B352F486164328C76D5FC513E6DEC8BD8B80E835F35723306CAE087EE2EE0097, P2_observations.csv 850F1091BDC2D9FCC6F623E7947FC50F29B012044CCA6EC8E73183DEF2F70F7A, TerminalStatus.bin E99D922F29BFBDEF7132826B230BA878F616CF4D5D2A95224F1DDF2B8E72EF42. Boundary 32396 rows, malformed/lost0 기록. [파생 QPC 표](evidence/S3_158770_timeline.csv) 원본 수정 없음.

## 최초 어긋난 경계 (QPC 10MHz)
3차 B50(158768) QPC419654920418을 0으로 환산.
| ms | 실제 사건 |
|---:|---|
| -.9293 | 158769 P0 pre-ReleaseBuffer QPC, 성공 반환 후 기록 |
| -.9078 / -.9075 | B01 제출 진입 / B02 generation158769 정상 등록 |
| -.0395 | B30 158768 유효 처리 |
| 0 | B50 158768 notify 반환 성공, current158769 |
| .9798 | B30 158769 유효 처리; 다음 generation158770 제출 기록 없음 |
| 1.0318 | B50 158769 notify 반환 성공, current158770 |
| 1.9853 | B31 158770 slot0 invalid, 이전 generation158768, STATUS_DATA_ERROR |

[PcmDelivery.cpp L441–480](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L441-L480): 일반 B01/02/30/50은 최초24 및 실패 직전32행 보존. 실제 실패 flush seq984928–984960 연속33행. 따라서 158770 B01/02 부재는 단순 정상 trace 생략으로 설명되지 않는다. 마지막 Submissions 행도 158769, 총158770행, 8256040 frames. B11/12/13/16 없음. 최종 B31 이전 6.0611ms에 마지막 B54(158763), 마지막 구간 B53–58 없음. B50 기록은 API 반환 이후 trace 시점이며 앱 이벤트 수신/실행 증거가 아니다. B50→B30 간격 .9798ms, 750us 기존 guard보다 큼. B50(158769)→B31 .9535ms. 정상 P1→P2 마지막 두 개 .0467/.0682ms; 수신 credit 고갈이나 P2 복사 오류 근거 없음. terminal StateFault/ReasonSubmissionInvalid, missing Unknown; producer 통합 오류 이후 정확한 wait 반환/abort 관측 시각 없음. producer MMCSS 등록 반환은 기존 시험기에서 확인하지 않음([tester L1005,L1021–1028](https://github.com/jjh212/SoundDevice/blob/f9db0a61f6a49137d9bf96bfddc85d07f9eae78e/product/e02/tools/PcmStep04Test.cpp#L1005-L1028)). 어느 호출에서 대기했는지, ACX가 callback을 실제 호출하려 했는지, 앱의 ReleaseBuffer 호출 여부/반환 상태는 미확인. 따라서 원인은 OS/앱 스케줄링으로 단정하지 않는다.

## 정상 비교 및 동결 경로
2차 동일 generation: P1 158768 QPC396206731923 → P0 pre-release 158770 396206735410 (+.3487ms) → P1 158769 396206740979 (P0가 .5569ms 선행) → P1 158770 396206751915; 모두 유효 PCM. 1차 보고 A52 min/median pre-release→직전 P1 margin .1596/.9497ms, 전체 종료 성공. 3차 관측된 성공 제출들의 동일 margin min/median .2428/.9945ms. 제출 실패 한 건은 margin 통계에 포함되지 않음.
동결 [R5.2](https://github.com/jjh212/SoundDevice/blob/7b933bdb447f37055ef82d9d49b01ed0c0976ecb/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp)와 [U01-R2](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L606-L637)의 기존 48k16/52 경로는 동일 750us notify spacing floor, 동일 ProcessPacket→current increment→notify→ScheduleNextPass 구조. PcmDelivery.cpp의 ahead/delta 검증 및 PcmPublish valid slot 조건 동일. U01-R2 일반화 때문에 생겼다고 단정할 증거 없음. R5.2 floor는 최소 간격만 보장하고 다음 generation 등록을 보장하지 않는다.

## 최소 수정 후보 C-S3-01 (설계 후보, 미구현)
현재 generation k=158769를 소비/증가하기 직전에 k+1=158770 미등록을 관측하는 **기존 저프레임 timer 경로의 조건부 제출 유예**를 우선 검토한다. 이유: [SetRenderPacket L1059–1086](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L1059-L1086)과 PcmSubmit은 RUN에서 ahead=0을 late로 거부한다. 이미 current를 158770으로 증가시킨 뒤에는 합법적인 보완 제출 기회가 사라지므로 B31에서 단순 대기/재시도하는 수정은 부적합.
- 범위 후보: StreamEngine.cpp 기존 low-frame timer/완료 경계 및 PcmDelivery 내부 read-only readiness predicate(필요 시 내부 헤더). gLock에서 source/epoch, running, 2 slots, 정상 current 유효, 정확한 next generation 등록 여부 확인. 정상 등록이면 기존 경로 그대로. 정상 steady-state active render만 대상으로 하고 preroll/EOS/stop/pause/release/protection/fault/제어 계약 변경 금지. ACX notification에 의존하는 초기/종료 동작, 현재/다음 세대 및 lifecycle 경쟁 정적 확인이 구현 전제.
- 다음 generation 미등록일 때만 기존 packet number/slot 유지, 기존 one-shot timer로 제한된 재확인. 소비/notify/증가를 앞당기지 않으며 기존 간격/클럭·debt 정책과 2T 상한을 존중. 고정 신규 지연값을 임의 채택하지 않는다. 한도는 기존 2T 및 성능 계약 이내 잔여 시간에 근거해 검증자와 확정하고, OS timer overshoot로 기준을 초과하면 FAIL. 실제 정상 등록이 확인될 때만 기존 경로 재개. 조건 불충족/기한 소진 시 기존 보호/판정 유지. lock을 잡은 채 wait/notify/rearm 금지. EOS/제어·경쟁 검증에서 부적합하면 후보 기각.
- 이 후보가 실제 실패를 구제한다는 증거는 아직 없음. 제출 자체가 장시간 지연/소실되면 실패할 수 있으며 추가 대기가 T01/T02/지터/phase 기준을 악화시킬 수 있음. 무조건 floor 상향, 72 frames 변경, late 허용, stale 데이터 재사용, 무음 삽입, timeout 확대, gate 완화, 시험기 MMCSS 우선순위 조정은 선정하지 않음. 원인 불명확하므로 기존 소스 수정 대신 후보 설계 제출에 한정.
- 승인 후 별도 후보에서 최소 수정, 1차 회귀 확인 후 2·3차 순차 승인. 동일 고부하 A52 180초 정상 공급/PCM exact100%/late·중단·>2T 0/기존 성능 및 정상 종료·복구를 모두 충족해야 한다. 기존 서명 만료 기록 2026-12-12 03:20:06 KST 및 60분 여유 준수, 정당한 서명 외 우회 금지. 추가 계측기/빌드/현장 시험 없음.

**판정:** 직접 중단 경계 특정 완료, 근본 원인 및 수정 효과 미확정, 기존 전체 HOLD. C-S3-01 설계 및 최소 변경 범위 독립 검토 요청.
