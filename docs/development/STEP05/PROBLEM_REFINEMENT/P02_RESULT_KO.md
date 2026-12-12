# P02 — 클럭·위상 안정화 테스트 결과서 및 검증요청서
[English](P02_RESULT.md) | 한국어

**상태: NOT RUN / 미실측 양식.** 실제 시험 후 작성. [지시서](P02_DIRECTIVE_KO.md). 30초 전체 1턴, 누적 P01 + P02.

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
- P02: abs ppm/phase P-P: U ≤9.25/4.02ms, L ≤20/6ms, M/HQ ≤5/2ms — 미판정
PCM/종료/복구, 32/32, 실제 기간, 후속 P 측정값, 실패/중단/미실행, 기존 성공 보존, 원자료 링크, 구현자 결론·검증 요청: 미기입. 동일 파일에 턴별 기록 추가 또는 원본 링크 보존; 최초 관측 덮어쓰기 금지.

## 검증자 판정 및 후속 지시
미접수/미판정. 검증 요청 후 실제 증거에 근거해 기록하고 후속 지시서 링크 연결.

### P02-C01 가설·소스·정규 1턴 준비 (2026-12-12)

- 인수 승인 677d758e23261fa9932337f871a1db0ff1bec729, 기준 1cc792f2, P01 전용 측정기 SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. P01 원본 ZIP 8B81DEDE37FD0823A1E8AC397F0A552F135A21C4B55197DA8F5C82EA10818DAD 내 32개 P2_observations/Boundary/Clock 직접 재분석. [기준 시간축·부채 파생표](P02_BASELINE_CLOCK_DEBT.csv). 완전한 signal records만 기존 측정 구간과 동일하게 선택. QPC 10MHz; phase=(P1_i-P1_0)/freq-frame_delta/rate, 원본 ppm/phase 일치. 선형 회귀 기울기는 elapsed 부호의 분석용 ppm이며 합격식 대체 아님. B53 debt=logged overdue+floor(T HNS), B56 추가, B55 회수, B54 일회 deadline extension은 부채 합산 제외. B58 current→acx_packet QPC 조인, P1-B58 QPC-logged remaining은 실제 floor 이후 지연의 근사(로그·복사 오버헤드 포함, OS timer 자체 지연 직접측정 아님).
- 기준 P02 19/32, U 3/8, L 8/8, M 5/8, HQ 3/8. U44.1 peak debt4.149ms/phase4.8439ms; U88.2/176.4 마지막 완전 P1 직전 debt .8957/.8638ms, 최종 trace .8032/.7732ms, drift 1.0482/1.0334ms. U88.2 B56 이후 current27513~27554 B54 우세, 회수 지연. U 8개 B58 잔여 중앙값 .2368~.2413ms, floor 근사 이후 P1 중앙값 .2729~.28695ms. B54를 누적 부채로 보지 않는다. M/HQ 전체 B53~56 0; 8개 ppm 미달에서 대부분 endpoint drift와 회귀 기울기 차이. B20→첫 P1-T는 .0961~.6659ms(시작/처리 포함 proxy); 실제 타이머 지연 및 부하 인과 확정 아님.
- 단일 기술 가설: 기존 WDF high-res timer에서 wake 지연 보정을 안전 deadline guard까지 확장하면 반복적인 floor re-arm 지연 및 장기 T의 끝점 phase 편차를 줄일 수 있다. [후보](https://github.com/jjh212/SoundDevice/commit/0a4ff09c3cf83ff344c5674b9e3d600e86fad37a)는 P01 승인 제품 대비 드라이버 StreamEngine.cpp/.h만 변경(+49/-2); 이전 P01-D01 PcmDelivery.cpp/.h 진단 코드는 기준 blob으로 복원. 기존 tester clone 유지. U mapped PCM16만 기존 750us floor에 막힌 짧은 re-arm(잔여≤400us)에 기존 EWMA lead를 최대 한 번 사용, 양수 wait 최소1 HNS. 재호출이 아직 early면 기존 정확 잔여 re-arm, 동일 floor 재검사; guard re-arm은 EWMA를 학습시키지 않음. U 초기/정규 R5.2 lead cap400us, 1/8 EWMA, T/8 repayment, B53/54/56 및 750us 보호 그대로. L 및 기존 비대상 표현/프레임 보존. M/HQ mapped PCM16은 기존 clock/debt 계산이 만든 전체 target을 실제 처리 floor로 삼고 동일 EWMA lead로 fresh arm; 시작 seed 250us는 기존 자료의 wake 근사에 근거한 후보 상수이며 실제 장기 모드 wake 값 확정 아님. deadline 전 처리 금지. WDF 수명주기/ACX notify/slot/ABI, priority, clock resolution, 측정식 변경 없음. D01 worker/spin 및 B01 추가 선행/실패 clamp 없음. 추가 callback/CPU 또는 phase 회귀 가능성 인정, 실측 전 개선 주장 없음.
- [실행기](Run_P02_Turn01.ps1)에서 [증분 빌드 helper](Build_P02_Clock.ps1)로 정확한 44개 기준 map 중 두 파일만 교체, 기존 캐시/WDK x64 Release, 컴파일·링크 로그 및 실제 unsigned/signed hash. 기존 signer 재사용, 동일 SYS 서명 전후 normalized core 및 INF DriverVer만 변경 확인, CAT membership/설치 DriverStore 신원 유지. P01 동결 PcmPSeriesTest.exe 및 영수증 해시 고정, 재빌드 없음. 기존 복구 패키지/기능 시험 그대로. 32×30초 고부하 1턴: P01 안전 및 P02 abs ppm/phase만 누적, U9.25/4.02, L20/6, M/HQ5/2. P01 regression 즉시 중단·복구, P02 미달은 동일 턴 계속 기록, 후속 P는 수치 기록만. 원본 exit/Clock 유지, 별도 180초 금지. 원본 ZIP/manifest와 review ZIP(시간축 P2_observations 포함) 보존. 실제 Windows 빌드·서명·시험 전, 후보 SHA/runner 준비만 완료.

### P02-C01 최초 호출 — 여유 공간 부족 (미실측)
- 사용자 콘솔 보고: STEP07_P02_Turn01_20261212-230324_74875ebe. PREFLIGHT: At least 12 GiB free required for raw trace evidence (conservative proposal, not measured bound). EXIT2, HOLD, P01=0/32, P01_P02=0/32, RECOVERY=NOT_NEEDED. 빌드·서명·설치·실측 이전 중단. P02 기술 성능 실패가 아님.
- 콘솔 보고 전체 ZIP SHA256 B810CF80F24310BCC2F9401566A7D7866200C6897D61CBF38B7E3084BBC8637F, review SHA256 3738311AEBDE4D14EF00E1AB723CC5973E3643A526E39F72D1A99704B94FCBE3. 원본 파일 미수령, 실제 해시/여유 용량 미확인. 기존 12GiB 여유 조건 유지; 유효 원자료와 캐시·복구 파일 보존, 다른 저장소로 중복 압축본 이동 등 공간 확보 후 동일 실행기 재호출. 제품/측정기/판정 변경 없음. 정규 시험 NOT RUN.

### P Series 부하 조건 정정
최신 설계자 확정 지시 b353d3373b3192858274674f92d8624488736a31에 따라 별도 무부하·저부하·고부하 요구 및 외부 앱 실행·재생·웹서핑 요구를 폐지한다. 이전 구현 기록의 고부하 문구는 당시 지시 이력이며 현재 적용하지 않는다. 실행기에서 지시 SHA, 환경 설명, 기본 사용기록 및 상태 표시만 변경. 실제 환경 스냅샷·자원 측정은 유지하고 P01/P02 누적 판정, 드라이버 후보·측정기·32×30초·빌드·서명·복구는 그대로 보존. 이전 호출은 PREFLIGHT 중단이므로 성능 시험 결과 없음.

### P02-C01 정규 1턴 결과 — 미채택
- 실행 20261212-231825_83d8fc47, runner 05120aa627fee05f447d2f8fb868b5f616a49b51, source 0a4ff09c3cf83ff344c5674b9e3d600e86fad37a, 수정 지시 b353d3373b3192858274674f92d8624488736a31. 외부 부하 지정 없음. 32×30초 완료, EXIT0은 수집 완료이며 성능 합격 아님. P01/PCM 32/32, P02 13/32(U2 L6 M2 HQ3), B11/13/31=0, 2T 초과 4건(U44.1k 2,48k 1,96k 1) 후속 P 기록. 기존 P01의 P02 19/32 대비 감소하였으나 외부 환경 동일 통제 아님. 후보 채택하지 않음. [32조합 수치](P02_TURN01_METRICS.csv)는 Trials.csv 발췌(소수 9 유효자리), 원본 판정 보존. U 일부 ppm 개선에도 위상 미달, M/HQ 위상 모두 2ms 이내이나 ppm 미달 11개. L 변경하지 않았으나 2개 ppm 미달. 원인 확정 전 추가 구현 금지 아닌 원인 근거 기반 재설계 필요.
- 실제 빌드·서명 완료, unsigned SYS CA0833306FFF2F8D67C097BE3275A5CA4F48D56F0429F13B5161220C6C1B1E17, signed SYS 4D9088108CA985D3B9194865D849907091EE4FAC4AB8327580489D2A40CA3E95, INF 202E1CC9BF4AEFB28052AE80346755EDF165AAEFFDC19B49ED52C37D5EBCF1A1, CAT 7AE7EC2DA45EF6EECE956A20A3EA2170EE5A81CAF83FEC2694389CA39B195AC0. 기존 시험기 SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1 재사용. 복구 PCM 144072/144072 PASS(콘솔), route priority 독립 검증 미완.
- 원본 ZIP 1387420042 bytes, SHA256 8848E1A9D712CBA50A9265D2B6F554D932C04F9E2BAF0F2B2B729AC7F8ABC2CA. 7z 4분할(419430400×3 +129129044 bytes)에서 복원, 콘솔 SHA 일치, FileHashes.csv 734/734 파일 실제 크기·SHA256 검증 일치, ZIP 735 entries. 원본 바이너리의 전 PCM 재해석 및 ETL 독립 디코딩 미수행; 기록된 측정기 결과 사용. 대용량 원본 ZIP은 현장 보존, Git에는 결과·해시·수치 등록. 후속 P 미착수.
- 설계자 2026-12-12 지시: 앞으로 시험 실행 명령에 원본 ZIP 자동 분할까지 포함. 400MiB 초과 시 7-Zip -t7z -mx=0 -v400m, 원본 유지, 400MiB 이하 생략. 새 실행 결과 경로에서 분할, 기존 파일 덮어쓰지 않음. 분할은 시험 판정과 별개. 현재 결과는 이미 분할 완료.

### 독립 검증 판정
P01 32/32 유지, P02 13/32 FAIL, C01 미채택. Review ZIP 603개 공통 manifest 검증 일치; 전체 원본 분할 미완전 접근으로 독립 전체 해시 확인 불가. [독립 검증 및 C02 지시서](P02_C01_INDEPENDENT_REVIEW_C02_DIRECTIVE_KO.md).

### P02-C02 후보 설계 전 실패 학습 및 범위 축소
- 전체 지시서 §0.1 개정 4be9a9de337c3e66368464648119e204ec158506 적용. P01 원본 1cc792f2 및 C01 실패본 0a4ff09c를 동결 보존한다. C01 13/32 vs P01 19/32, PCM/P01 32/32. 외부 환경 동일 통제 아님.
- 과거 clamp(53215489) drift1162.3496ms, >2T 5: 부채 회복을 억제하는 방법 배제. MappedArm(e2a0cb67) 비울트라 fresh-arm 개선/회귀 혼재: 재적용 근거 부족. B01(6453b2a1) 추가 선행 보정 phase5.1173→5.4094ms, >2T 3 유지: 보정량 추가 접근 배제. D01 worker BugCheck0x20: 재설치 금지. R5.2 성공 경로 보존. 출처는 전체 지시서 §2 및 기존 독립 검증.
- C01 복원 ZIP P2_observations/Boundary 32개 재분석. B20 기준 P1 phase proxy=(P1_QPC−B20_QPC)/freq−(first_frame+frame_count)/rate, 완전 신호 records만. B20은 m_StartTime 그 자체가 아니며 절대 offset 근사. 기존 판정식 변경 없음. U B58 8개 조합에서 같은 current에 중복 B58 0건, remaining 중앙값 .2343–.2393ms, 해당 P1까지 floor 초과 근사 .2814–.2998ms(P01 .2729–.28695ms). M/HQ에서도 같은 current 중복 B58 0건. C01의 추가 guard 호출이 반복 B58로 이어진 증거는 없으며, guard 재호출이 위상 악화의 직접 원인이라는 인과 확정 금지. U7개 회귀 기울기 22.44–26.35ppm, U44.1 -0.33ppm/phase5.3034ms. M48k 시작/끝 .8639/.0369ms, lag1 phase autocorrelation .0768; HQ48k .1925/.4632ms, lag1 .0128. M/HQ phase 회귀 기울기 모두 abs 5ppm 이내, endpoint 미달은 여전히 별도 문제. 직전 phase만으로 다음 wake 예측할 근거 약함. L96k 시작/끝 .0725/.8250ms; C01 L 변경 없음, 인과 미확정.
- 잠정 검토한 전 모드 safety-floor-bounded EWMA arm은 C01과 다른 arm 제한이지만 M/HQ endpoint 편차 감소를 뒷받침할 신규 증거가 부족하고, 과거 MappedArm/B01과 같은 방향의 반복 위험이 있다. 따라서 해당 초안은 채택·배포·현장 실행하지 않는다. 새로운 보정값을 정하지 않는다. 남은 탐색은 U 명목 deadline/부채/실제 wake 및 M/HQ endpoint wake 편차를 분리하는 구체적인 원인으로 제한한다. 새 제품 후보/시험 결과 없음. 다음 유효 후보는 기존 32×30s 및 자동 400MiB 분할 계약 유지. 추가 승인·시험 관문 없음.

### P02-C02 탐색 범위 추가 축소 — 실제 guard 시간축의 이상적 대체 분석
- 복원 C01 ZIP 1387420042 bytes SHA256 8848E1A9D712CBA50A9265D2B6F554D932C04F9E2BAF0F2B2B729AC7F8ABC2CA 재해시 일치. P2_observations/Boundary 32쌍, 완전 신호 record(first_frame+frame_count<=rate*30)만. B58 current→acx_packet 1:1 조인, 동일 current 중복 0. QPC freq 10MHz, floor proxy = B58 qpc_lo+qpc_hi*2^32 + (flags+eos_bytes*2^32) HNS. 동일 record의 P1 QPC를 min(실제 P1, floor proxy)로 대체하는 독립적인 오프라인 가정: A) B58 잔여<=50us만 B) 모든 B58. 나머지 timestamp 유지. 기존 Clock의 nominal/elapsed-1 ppm 및 phase p-p 식으로 재산출. 실제 동역학(후속 notify, 부채, wake, refill) 변경을 재현하지 않는 반사실적 screening이며 제품 성능·상한·합격 증거 아님. 원자료 변경 없음. [32조합 파생표](P02_C01_GUARD_SCREEN.csv).
- 실측→A→B 통과 U 2→2→2, L 6→6→6, M 2→2→6, HQ 3→3→5, 전체 13→13→19. 50us 대상 U 1220/221304, M1996/24000, HQ195/2400, L0/160066; 전체 B58 match U31317, M11431, HQ1147. U의 실패는 B58 시각만 바꾸어도 해결되지 않음. M/HQ unguarded phase P95-P05 .309935–.524570ms, 30초 5ppm의 허용 endpoint 차이 약 .15ms보다 넓다(분포폭과 endpoint gate는 동일 지표 아님). Guard 제거·조기 re-arm·짧은 stall만으로 전체 해결을 기대할 신규 근거 부족. 기존 WDF high-res 자체의 해상도 및 callback dispatch 변동 가능성 검토: https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers 및 https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-exsettimer (2026-12-13 확인). 주기형 timer도 실제 callback delay가 변할 수 있음. 단순 API 전환, 과거 D01 재시도, 보정 상수 변경, 시스템 timer resolution 변경 미채택. R6.4 증거는 timer resolution 요청과 일부 gap 상관이며 개별 arm→callback 측정 아님: [기존 자료](../U01_R2_R64_TIMER_DISPATCH_EVIDENCE_KO.md).
- 남은 경계: 정상 WDF one-shot의 실제 만료/dispatch→P1 편차와 U 보호·부채의 결합. 실제 arm/expiry/entry 전수 시각 없이 해당 원인 확정 및 새 최소 제품 변경 선정 불가. C02 성능 후보 미확정. 실패본 C01 고정 SHA 및 실행 결과 보존하고 작업 브랜치 드라이버 두 파일을 P01 원본 blob으로 되돌린다. 측정기/기준/환경/복구 계약 유지. 현장 원복 빌드나 재시험 요구하지 않음. 이 상태는 P02 NOT COMPLETE이며 새로운 승인 또는 합격 관문을 추가하지 않는다.

### P02-C02D — 직접 시간축 진단 준비 (미실측)
기존 P01/C01 및 R6.4 자료에는 동일 패킷의 실제 timer arm/entry 전수 시각이 없다. 기존 보정·guard-only 실패 가설을 반복하지 않고 WDF 예약 기한 전달 편차, 첫 callback 지연, guard 재예약, 최종 callback→P1 처리 지연을 구분한다. C02D는 P01 원본 기반 합격용 개선 후보가 아닌 진단 전용 빌드다. 소스 a944dae812b524eca099824dfffb34f2dd90978b에서 StreamEngine.cpp/.h 및 PcmDelivery.cpp의 합성 trace만 수정. R5.2 EWMA, 750us, T/8, WDF 타이머 인자·수명주기, PCM/ABI 및 측정기는 그대로. B59 명목 기한, B60 부채·보호 반영 선택 기한, B61 최초 arm 직전 계산 due, B62 최초 callback entry, B63 마지막 arm due, B64 마지막 entry; detail=flags+eos_bytes*2^32, QPC 변환 HNS. B61/63은 WdfTimerStart 실제 내부 예약/만료 시각이 아니라 호출 직전 계산 근사; B62/64는 callback context 획득 직후. 기록 packet=current=완료 packet. 10ms 이상 전체, 짧은 주기 128번째마다 샘플; 결과/종료시각 독립. P1 및 notify 반환 뒤 이벤트 기록, 추가 ETW/락 비용이 다음 packet에 영향을 줄 수 있어 성능 채택 근거가 아님. 32×30s 정규 매핑을 그대로 사용하여 별도 180초/부하/승인 관문 없이 수집하고 P01 안전 실패 시 중단·복구. 기존 목표 수치는 변경하지 않고 관측만 한다. P02 합격 또는 P03 승인 없음. 새 실행기 [Run_P02_C02D.ps1](Run_P02_C02D.ps1), [빌드 helper](Build_P02_C02D_Clock.ps1), 기존 signer·tester·복구 사용. 원본 ZIP >400MiB 자동 7-Zip 저장 분할, 원본 보존, 덮어쓰기 금지, 전송 실패는 판정과 별개. Windows 빌드·실측 미수행, 진단 교란 및 실제 컴파일 미확정.

### C02D 실측 결과 및 독립 검증 요청 — RECOVERY_HOLD
- 실행 STEP07_P02_C02D_20261213-002537_a1c843f8, source a944dae812b524eca099824dfffb34f2dd90978b, runner c501bd4dfe118517d601126710103442c3028314, runner SHA256 8642AEA06561855B25690F053D7390D0F541AC4F7E8312DDCFC5ECADB4881F3E. 실제 빌드/서명/설치 완료, unsigned SYS FE75C18464B9BEEDCF482EF6483953736E7E2A7093DB8EE485F55BA6BD456C1A, signed SYS 5826E6EF9F4F675ED8FAD13DB3454DAA720C61D5E9D97360E9EB8EA3B9A1A1A1, INF F1BD02B94E553F2B57D32B24AA6494FB6763802B1F4CCD63EAE6FCD2F4A4708F, CAT 4E2B761B96DBA2616D995C2F198AF50901EBBC650462E805FD4C11E3E591D29E(상태 보고). 동결 tester SHA256 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1 보고. 32×30초, 별도 외부 부하 요구 없음. Trials/RunStatus P01/PCM 32/32, P02 관측 U2 L7 M5 HQ3=17/32. >2T U6 L1 M/HQ0. 진단 전용이며 제품 합격/채택 아님.
- 원본 ZIP 1391615952 bytes, SHA256 7DFDC49C1ED66DF94492E62EF43C5A67802D58A8D89A2FB1A5525CF0FA0B5A92. 7z 저장 분할 419430400×3 +133324946 bytes 실제 수신, 복원 SHA 일치, ZIP 727 entries, manifest 726/726 길이/SHA256 일치. Review ZIP SHA256 D3DDB65E69847FAB38A0F9D82FBDDC892E3247E21075AAE31A1D195155F6B40F, 597 entries, manifest 공통 595/595 일치. 자동 분할 COMPLETE. 원본 대용량 자료는 현장/제출본 보존, Git에는 파생 수치 및 신원만 등록. 정상 32개 PCM은 tester 결과 사용, P1 ETL 독립 디코딩 미수행.
- B59~64를 packet 기준 pivot 후 P2_observations acx_packet에 결합, 완전 신호 record만 선택, QPC 10MHz, 값=(flags+eos_bytes*2^32) HNS; 차이/10000=ms. 29390개 완전 결합, U에서 최초/최종 due 상이 237개. [32조합 진단 파생표](P02_C02D_TIMING.csv): select_span=(B60−B59) 범위, arm_p50=(B61−B60) 중앙값, wake_p50/p95=(B62−B61) 분위수, entryP1_p99=(P1−B64) P99, phase_span=(P1−B59) 범위. 모든 시간값 ms. U의 select_span 1.4986~4.1325ms로 부채/보호 영향 남음, wake P95 .529240~.751575ms. L/M/HQ arm 중앙값 .0001~.0006ms, M/HQ 선택 기한=명목 기한, wake P95 .515475~.619145ms. 전 조합 callback→P1 P99 .002444~.007736ms. M384k endpoint drift -.3941ms 중 arm +.0005/wake -.3956/entryP1 +.0010ms; HQ96k +.2653ms 중 arm 0/wake +.3120/entryP1 -.0467ms. 따라서 M/HQ ppm 미달에 기한 전달 계산보다 예약→callback 진입 변동이 지배적. U는 여전히 보호·회수 결합 영향. OS 내부 만료/dispatch 분리 미측정, 실제 timer resolution 또는 WDF lock 인과 미확정. 진단 ETW/lock 교란 및 단일 실행 한계. 추가 타이머 선행 보정, 산술 재계산만으로 해결한다는 가설을 다시 채택할 근거 없음.
- 복구: FinalPreparedRollback SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, oem104.inf, ROOT/MEDIA/0002, Running 일치. RecoveryPCM/Context 48k/16bit/72f session1, trace_lost0, aborted_requests5. 원본 P2.bin 784392 bytes 직접 디코딩: 2001 records, 144072 frames(144000 신호+72 zero tail), synthetic token 비교 오류0. 기존 tester f3dcf2e13f3d9a0688616ae8c039cd8337a3cfa5 PcmStep04Test.cpp는 stopAndDrain 예외 시 statusValid=false, TerminalStatus.bin 저장하지 않고 terminal state unavailable로 종료. 실제 원인 예외 메시지 미보존. 이번 RecoveryPCM에 TerminalStatus/Results/Boundary 없음. 따라서 PCM 수신 사실은 확인하나 P1 equality/정상 종료/기능 복구 전체 합격 미입증. EXIT2 RECOVERY_HOLD/DRIVER_FILE_RESTORED_ENDPOINT_HOLD. 새 드라이버 설치 중단; 기존 복구 상태에서 3초 기능 재검사만 필요하며 진단 32조합 반복 불필요. 별도 강제 설치/재부팅/설정 변경 없음.
- 검증 요청: 진단 29390개 파생 분석, P02 해결 범위 축소 및 복구 HOLD 판정 검토. 원인 후보 추가 실측은 정상 복구 후. P02 NOT COMPLETE, P03 미착수.

### C02D 복구 HOLD 해소 준비 (미실행)
독립 지시 4c90eb6fb4c6871650cf898291e58990d4d77f85에 따라 원본 32조합 재실행 없이 복구 전용 실행기 [Run_P02_C02D_Recovery.ps1](Run_P02_C02D_Recovery.ps1) 준비. 제출 Review ZIP의 BeforeFunctionalSettings SHA256 7C338E4C4EBCC6E17C4A26A9ABF6BE640E34A023FA8AF561CFE33CB1ECFDD117 및 기존 rollback 신원·동결 EXE를 고정. 기존 함수와 동일한 3초 PCM 인자·정상 terminal 검사, 현재 장치/DriverStore/설정 확인 및 전후 기본 역할/DeviceFormat 비교. 신규 결과 경로, 원본 보존, ZIP 및 필요시 자동 분할. 설치/서명/재부팅/설정 쓰기/제품 수정 없음. 앱 실제 라우팅·독점 우선순위는 미측정 유지. 현장 재검사 전 HOLD, 신규 후보 설치 금지.

### C02D 복구 HOLD 해소 실측 결과 및 독립 검증 요청
- 실행 STEP07_P02_C02D_Recovery_20261213-010308_ff763a17, 지시 4c90eb6fb4c6871650cf898291e58990d4d77f85, runner 7d6327329bc5fb164490768d928bc304834ca2fc, 실제 포함 runner Git blob 83227420c7726f90ab822efb4d36171d9e17cd7b 및 SHA256 2D15D03C9778E77037AE819938F5980108548B909D514BFC60A2BEC19E144C17 일치. 제출 ZIP 1358482 bytes, SHA256 9504B34363C0BDF7F9764383AF8A815650A76FA4CABA8BA6894C496DBEE0DA56 콘솔 일치, 27 entries, FileHashes.csv의 26/26 실제 크기·SHA256 직접 검증. 원본 현장 및 제출 ZIP 보존, Git에는 결과·신원 등록. 400MiB 이하 분할 생략 정상.
- RunStatus EXIT0, PCMExactAndClean=true, FunctionalSettingsMatch=true, Build/Signing/UpdateAttempted=false. 기존 복구 tester 0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1 및 endpoint tester 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1 실행기 검증 기록(재검사 ZIP에 EXE 자체는 없음). 48k/16bit stereo exclusive, 72f, 3초, session2. Results: P1/P2 2001 records/144072 frames exact PASS, 모든 변형/누락/추가/metadata/sequence/ETW loss/malformed 0. P2.bin 784392 bytes 직접 파싱하여 2001 records, 144000 synthetic signal+72 zero tail, 순차 record/frame 및 synthetic token 오류0. P1 ETL 독립 decode 미수행. TerminalStatus.bin 104 bytes 직접 해석: session2, state5/reason3, accepted=published=2001 records/144072 frames, missing0, pending/inflight0, terminal QPC nonzero, fault/unknown gap0. Boundary 24개, B11/13/31 없음, malformed/lost0. 이전 terminal state unavailable 재발 없음. 이전 예외의 직접 원인 확정 아님.
- AfterFunctionalPCM 신원 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB, INF F712D708FC787F1A700E6387062CA0969D9D04A2502ACC6526469F4824B53DED, ROOT/MEDIA/0002, oem104.inf, Running. 원래 BeforeFunctionalSettings와 복구 전후 DeviceFormat 및 기본 출력 3역할 동일 기록; endpoint GUID는 기존 원본과 다르지만 재검사 전후 동일. 실제 앱 라우팅/독점 우선순위 및 loaded-memory attestation 미검증 유지. 이번 시험에서 드라이버 재설치·빌드·서명·설정 변경 없음.
- 구현자 판정: 복구 핵심 기능 재검사 PASS, FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING. 독립 검증자에게 기존 HOLD 해소 판정 요청. P02 성능 미완료, 새 후보 설치 및 P03 미착수. C02D 32조합 반복 불필요.

### P02-C02 — 패킷 주기형 WDF 타이머 성능 후보 준비 (미실측)
설계자 자체 복구 원칙 45e1232ef9e3a23b6268c402331f3244c056b6b7 적용. C02D 복구 재검사 EXIT0/PCM/기능 설정 일치 원자료 사용; 별도 복구 승인 대기 종료, 독립 원자료 검증 접근 제한 이력은 보존. P01 1cc792f2 기반, C01/C02D 보존. C02D M/HQ에서 선택=명목, arm 계산 중앙값 .2~.6us, wake P95 515~619us. 과거 선행 보정/guard 제거/clamp/D01 worker 배제 유지. 단일 가설: 매 패킷마다 one-shot 재예약 대신 실제 10/100ms 패킷 주기의 native WDF periodic cadence를 유지하면 OS 예약 위상·dispatch 편차가 감소할 수 있다. OS 내부 인과/개선 보장은 없음. Microsoft WDF_TIMER_CONFIG/WdfTimerStart/WdfTimerStop/ACX streaming 및 high-resolution timer 문서 2026-12-13 검토: https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/ns-wdftimer-_wdf_timer_config ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/nf-wdftimer-wdftimerstart ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdftimer/nf-wdftimer-wdftimerstop ; https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming ; https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers . 주기형도 OS 해상도 한계 및 callback 지연 존재, 10ms 활성 구간 전력/자원 비용 증가 가능. 시스템 설정·해상도 API·보조 tick·stall·worker 없음.
후보 23341b1e978dc5558303b66e8240a9788d3dad17: StreamEngine.cpp/.h만 P01 대비 변경, PcmDelivery 원본 복원. 실제 검증된 지원 8 rate PCM16 stereo 2 packets에서 정확히 10/100ms만 선택. U/L 및 비대상은 기존 one-shot/R5.2 경로, 기존 R3/부채/기한 계산 동일. 주기형에서도 선택 기한 이전 callback은 소비 없이 재예약; 정상 선택 기한이 직전+T이면 기존 주기 유지, 재기한 시 음수 상대시간 재설정. CAS callback owner로 중복 처리 방지, arm spinlock으로 재예약과 disable 직렬화, lock 밖 WdfTimerStop(TRUE) rundown, 생성/교체는 STOP/PAUSE만. ACX allocation 순서 변화 시 PAUSE에서 재구성. 실제 callback overlap, periodic jitter, lifecycle 실측 전 미확정. 기존 동결 tester/목표/32×30s 모두 그대로, C02D trace 제외. [실행기](Run_P02_C02.ps1), [빌드](Build_P02_C02_Clock.ps1). 기존 정상 복구 재검사 신원 고정 및 기존 rollback package 사용. 이전 terminal unavailable 문자열에 한해서 현재 파일/장치/설정 확인 후 동일 3초 복구 시험 1회 새 경로로 재시도, 원 실패 보존; 다른 오류 또는 재실패 HOLD. 자동 400MiB 분할 유지. 실제 Windows 빌드·설치·실측 미실행. P02 합격/P03 진입 미확정.

### C02 빌드 오류 C2664 및 최소 수정 (2026-12-13 KST)
실행 STEP07_P02_C02_20261213-012727_4d65f131, runner 167864baed15947e017cce3ebbb37b8bf091697d, SHA256 EB635D307581E91F5AD47228024454253209409253ED8D245AE1FB97DC99278E. 제출 raw ZIP 445974 bytes SHA256 C968D0E6C466A2FB7BFD4D1B5D8CEC9678D151D94E896F946C1CF1EF187484C4 직접 일치, 23 entries 및 manifest 22/22 size/SHA256 일치. Review ZIP 446298 bytes SHA256 22F225FE2EF24607208FFB8A1FFD8C1CE16CDB1D629EE51A7E35DB4C99464F95 일치. 콘솔 C2664 StreamEngine.cpp:231, WdfTimerCreate 인수 순서 역전. 구현 실수. RunStatus EXIT2 P02_DRIVER_BUILD, BuildAttempted=true/Performed=false, SigningAttempted=false, UpdateAttempted=false, AttemptedNormal=0, Recovery=NOT_NEEDED. 성능 실험 결과 없음. 원자료 보존, 재제출 불필요. 수정 소스 3a91f23d34fb1972526fc948d46a88e4c0dee631에서 호출을 WdfTimerCreate(&timerConfig, &timerAttributes, &newTimer)로 바로잡음. 후보 기술/측정기/복구/32조합 및 목표 변경 없음. 빌드 helper 및 runner 신원 갱신. Windows 재빌드 미실행.

### P02-C02 주기형 후보 실측 결과 — 미채택 및 학습
- 실행 STEP07_P02_C02_20261213-013103_1c2745dd, source 3a91f23d34fb1972526fc948d46a88e4c0dee631, runner befdde3e684e1f7c4bc9eae10ccfbd10666ce12b, runner SHA256 F4E97E1A7E6F2BCB221ACC509C5A969FBB98E79C5C9549E2905F23393DA0FB35. 실제 빌드/서명/설치 성공, unsigned SYS 1684D105F8F2C45D0FF6309D06CB2E67E4C9E9968FE6A8102E9EA95E194DCA6E, signed SYS F51E2F27F22C020F8D19834C9A233BF9837458305F33D4EC9786F0CA9FBB23F9, INF 3959585A92F269687056451E2DE57C58104E57C7B4644CC97E6FD8F8A2FE37FA, CAT 6AC4CFB7CC3E1D2DA1901992769C8AC97A6D7FAEC0D70827E521DCC50771B8F9 (RunStatus). 32×30초, tester 동결, 외부 부하 미지정. PCM/P01 32/32, tester matched frames 165936647, P02 U0/L8/M0/HQ0=8/32. >2T U2(48/176.4k 각1), L/M/HQ0. 성능 후보 FAIL, P03 미착수. 환경 비동등, U 경로 자체는 변경하지 않았으므로 U 악화를 periodic 적용의 직접 인과로 단정하지 않음.
- 원본 저장 7z 4분할 419430400×3+127906058 bytes. 실제 분할 바이트를 virtual seekable ZIP stream으로 결합(offset32, raw length1386197064), SHA256 C03AA54CC71A89644B2FDF1EEE835D24A21AF63FA843C001514FBFC4A18BA643 일치; 735 entries, manifest 734/734 길이/SHA256 직접 일치. Review ZIP 10233432 bytes SHA256 22916ACF818870EBAC16A044F4CA58BC4B244EB7A2F83FAFEA094FDA5571BBAB, 605 entries, 공통 603/603 일치. 원자료는 현장/제출본 보존; Git에는 신원·파생 분석 등록. 정상 PCM 판정은 tester 기록 사용, P1 ETL 및 전체 payload 독립 decode 미수행.
- M의 ppm -125.4161~-13.6777, phase PP 5.5527~5.8220ms; HQ ppm -1031.9908~-876.5988, phase PP 49.7088~50.0223ms. P2_observations 완전 signal record만, QPC10MHz, 인접 P1 간격을 ms로 계산. 기존 합격 기준과 별개로 0.75T 미만의 간격을 분석용으로 분류하고 해당 후속 acx_packet과 B54 current 조인. [파생표](P02_C02_PERIODIC_SCREEN.csv): M 1146개 짧은 간격 및 B54 고유 current 1146개 전부 1:1 대응(각 조합130~152), HQ 8개(각1) 전부 대응. M 간격 중앙값 10.1722~10.2193ms, HQ 100.2302~100.2579ms; 짧은 간격 M 약5ms, HQ 약50ms. 관측 시간축은 지연 누적→기존 R3 half-period 보호가 선택 기한을 바꿈→C02 주기 재예약→위상 재설정의 톱니형 패턴과 일치. B54 extension은 누적 phase 자체가 아님. OS 내부 주기 만료 원인 및 인과는 직접 계측하지 않음. C02의 주기 유지/재예약 조합을 배제하고 P01 one-shot 원본 복원. 보호 간격 완화 또는 R5.2 부채 회수 변경으로 이 실패를 숨기지 않는다. 단순 periodic API/보정 상수 반복 근거 없음. 남은 문제는 실제 due→callback entry 편차. 과거 D01 worker 보류/재설치 금지 유지. 다음 후보는 이 경계에 대한 신규 근거가 있을 때만 선정; 현 시점 새 후보 미확정.
- 자체 복구 EXIT0, RecoveryPCM Results 144072/144072 exact, state5/reason3, terminal 직접 해석 session1 accepted=published2001 records/144072 frames, missing0 pending/inflight0 fault/gap0. Before/Restored DeviceFormat 및 기본 3역할 직접 비교 일치; SYS/INF oem104.inf, Running 및 ROOT/MEDIA/0002 동일 기록. 실제 앱 라우팅/독점 우선순위/loaded memory 미검증. 별도 복구 승인·보고·재시험 없음(45e1232e §0.2). P02 최종 종합 검증에 포함. 기존 성공 복구 증거: AfterFunctionalPCM_Identity SHA256 485657A5F316BE2605C567EB870ED822EDC8E919E736B285A200F715BC10144E, FunctionalRecoveryEvidence SHA256 98E460F625D76F238EF68204DD3BC8DBCFEA6B8B69C884DF604386788E3005C2. 현장 추가 조치 없음.

### P02-C03 설계 전 성공 사례 역분석 — 설계자 제안 반영
- 분석 대상: P01 및 C02의 저지연 16/16 P02 충족. 실제 Trials.csv/Boundary.csv 재확인(P01 Review ZIP, C02 복원 ZIP); C01/C02D 복원 ZIP도 대조. P01 전체 P2_observations는 현재 접근 가능한 Review ZIP에 없어 패킷별 독립 재분석은 C01/C02D/C02에 한정. 추가 실측 없음.
- P01/C02 L 공통: 실제 T=1.496599~1.502268ms, R3 보호=ceil(T/2) 약 .7483~.7512ms, one-shot, 절대 명목 기한 기준, T/8 부채 회수. R5.2 lead 및 guard 미진입(B56/57/58=0). C02의 주기형 분기는 L에 적용되지 않음. P01 B53=4/B54=5231/B55=41, C02 5/5337/48; 재구성 부채 종료 잔량 16/16=0(B53 overdue+정수 HNS T, B56 가산, B55 차감; B54는 기한 연장일 뿐 부채 아님). B54 연장 중앙값 P01 74.6~90.9us, C02 70.1~82.8us. 기존 R3 보호와 명목 기한 복귀를 성공 기술로 보존한다.
- C02 완전 신호 P2_observations의 B54 current→acx_packet 결합: 각 조합 399~770건, 인접 P1 간격−T 중앙값 -310~-278us, 음수 비율 97.98~98.84%. 즉 보호가 작동하는 패킷에서도 대부분 간격이 T보다 짧아 직전 지연 일부를 회수한다. 인과 분리 실험은 아니며 B54가 회수를 단독으로 일으킨다고 주장하지 않는다. C01/C02D에도 유사 패턴 존재. C02D L due→entry P95 .545620~.695160ms로 M/HQ와 중첩; L 자체가 OS wake 문제를 없앤 것은 아니다.
- 합격 기준 차이를 분리: L ±20ppm/6ms, U ±9.25ppm/4.02ms, M/HQ ±5ppm/2ms. 30초 endpoint drift 허용 근사 각각 .6/.2775/.15ms. P01/C02 L 16개 중 abs ppm<=5는 5개, <=9.25는 8개, phase<=2ms는 15개. 48k 및 192k는 두 시험에서 ±5ppm/2ms 동시 충족. 그러나 C01에서는 각각 -17.44/-9.12ppm, C02D에서는 -.437/-8.837ppm. 성공 대조군이지만 동일 기술의 보편적 ±5ppm 달성 근거는 아니다. 4회 L 합격 P01 8/8, C01 6/8, C02D 7/8, C02 8/8(29/32); C01 L 2개 및 C02D L 1개 미달은 ppm만. 기존 판정식 변경 없음.
- C03 방향: 저지연의 '명목 시간축 유지 + 실제 notify 이후 안전 간격 + 지연 발생 때 국소 회수 + 불필요한 조기 re-arm 없음'을 참조한다. U는 750us 보호가 약 1.083ms T의 69%로 L의 50%와 달라 그대로 이식 불가, 보호·기존 R5.2 성공 경로 완화/삭제 금지. M/HQ는 P01/C02D에서 B54/B55 거의 없고 선택=명목, 따라서 L의 회수 기법을 이식하는 것만으로는 endpoint wake 편차 해결 근거가 부족하다. 48/192k 성공·실패 사례의 endpoint 및 phase trajectory를 대조해 실제 후보 선택에 활용한다. 새로운 후보 미확정, 제품/측정기/시험 기준 변경 없음. 기존 복구 성공, 별도 승인 관문 없음.

### P02-C03 검증자 의견 반영 — 성공 원리와 모드별 미해결 원인의 분리
설계자가 전달한 검증자 의견(2026-12-13 KST)을 C03 설계 참고 근거로 채택한다. 기존 구현자 집계에 대한 소스·보고서 대조이며, 검증자가 전체 패킷 원자료를 독립 재산출한 결과나 신규 구현지시는 아니다.
- 공통 보존: P01 절대 명목 시간축, one-shot, PCM 무손실 및 실제 notify 이후 안전 보호, 기존 T/8 부채 회수. 저지연은 현재 성공 경로를 변경하지 않고 대조군으로 유지한다. 16/16 합격에는 ±20ppm 기준의 영향이 있으나 15/16이 2ms 위상 기준도 충족한 사실은 별도로 인정한다. B54는 안전 기한 연장이며 B55 부채 회수와 혼동하지 않는다.
- 울트라: 48kHz에서 T=1083.333us, 보호 750us, 이론적 잔여 333.333us; 저지연은 T=1500us, 보호 750us, 잔여 750us(2.25배). 실제 처리·dispatch 비용 전의 기하학적 여유이며 직접 가용 시간 또는 인과 확정값이 아니다. C02D 관측 wake P95와 함께 보면 울트라에서 보호와 명목 기한 회복이 충돌할 가능성이 유력하다. 보호 간격이나 기존 R5.2 성공 경로를 훼손하지 않는 회복 능력 개선에 집중한다.
- 미디어/고음질: 10/100ms 주기에서 정상 P01 시간축의 누적 부채는 없었고 C02D의 선택 기한=명목 기한이다. 시작과 마지막 유효 P1 위상 차이가 300us이면 30초 근사 약 10ppm(±5ppm 허용은 약 150us). 장기 기울기와 끝점 변동을 구분하고 실제 콜백 진입 편차를 낮추는 기술을 탐색한다. 측정기나 판정 시점, 목표는 변경하지 않는다.
- 구현자 결정: C03의 기술 탐색은 울트라 회복과 미디어/고음질 시간 정밀도의 두 경계로 분리한다. 저지연에 신규 기술을 일괄 적용하지 않는다. 후보 선정은 관련 원자료와 이전 실패 기술 대비 차이에 근거하며, 기존 정규 32×30s 누적 검증은 그대로 유지한다. 이번 반영은 설계 방향 기록만이며 구체적인 신규 후보 선정·소스 변경·실측 또는 신규 승인 관문은 없다.

### 2026-12-13 설계자 기준 개정 및 통합 최적 공급 주기 탐색 착수
공통 abs ppm ≤20 확정. 과거 판정 보존. P01 파생표 P02_BASELINE_CLOCK_DEBT.csv 재판정: 클럭 30/32, 기존 위상 30/32, 동시 29/32(U5 L8 M8 HQ8); 탐색 공통 P-P ≤2ms와 20ppm 동시 23/32(U0 L7 M8 HQ8). 기존 C03 탐색을 잠시 중단하고 [통합 탐색 지시](P02_DIRECTIVE_KO.md)에 따라 60~96f/4f, 8주파수×60초 동일 원자료로 P01~P06 비교. 신규 실측 없음, 정규 합격 및 규격 변경 아님.

### 설계자 재결정 — 15초 가능성 탐색
이전 60초 탐색 계획을 15초×80조합(순수 측정 20분)으로 대체한다. 설계자 재결정: 이번 탐색은 가능성 선별용 15초 실측이다. 20ppm/2ms 및 P01~P06 측정·비교 기준은 유지한다. 15초의 20ppm은 약 0.3ms 순 시간 오차에 해당하며 시작·종료 편차에 민감하다. 단일 15초 결과를 장기 안정성 또는 정규 합격으로 간주하지 않고 미달도 영구 탈락으로 단정하지 않는다. 취득 지연 T01 최소화가 VB-CABLE을 포기한 핵심 목적이며 10ms 초과 취득 후보는 추천하지 않는다. 이미 완료된 유효 60초 자료가 있다면 별도 기간 표시 후 보존·활용하고 불필요하게 재측정하지 않는다. 서로 다른 기간의 결과를 동등한 합격 증거로 혼합하지 않는다. 조합별 즉시 저장·재개 유지. 15초 탐색 완료 후 결과에 따라 필요한 후보만 검증하며 별도 전수 60초 반복을 이번 지시에서 요구하지 않는다.

### 최적 공급 주기 탐색 실행기 준비 — 15초 변경 반영 (미실측)
설계자 변경지시 eba200f5900223d4b9bf29cf7e0eb69a3b10d231: 60~96f/4f, 8주파수 round-half-up 매핑 80×15초(순신호 20분), PCM16 stereo exclusive/event, NORMAL/Pro Audio/7, 별도 외부 부하 지정 없음. C03 기술 탐색 일시 중단. P01 원본 1cc792f2 및 이미 32/32 통과한 기존 유효 서명 SYS/INF/CAT 재사용, 제품 빌드/서명/코드 변경 없음. 60초 사전 준비는 소스 초안만 있었으며 현장 실측 없음. [탐색용 측정기](../../../../product/e02/tools/PcmPeriodExploreTest.cpp) 5039909e6c825c74fbffade5cf269afc9003c974, blob 3e5723b8c8b109d50965b55290264251808614c7: 동결 PcmPSeriesTest.cpp의 15초 explicit mapping admission만 확장(3개 교체 역치환 완전 동일 확인). 정규 EXE/source 불변. Windows 측정기 별도 빌드 및 SHA 고정, 이후 동일 EXE만 재사용.
[Run_P02_PeriodExplore15.ps1](Run_P02_PeriodExplore15.ps1): 지속 루트 Downloads/SoundDeviceLab/P02_PeriodExplore15, Fxxx/rate/attempt_NNN/Raw. Start.json 선기록, tester 자체 raw 기록, 종료 즉시 Result.json+FileHashes.csv+원자적 Complete.json, 진행표/후보 요약표 갱신. 동일 명령 재실행 시 동일 계약·제품/측정기·완료 marker/manifest/result hash 전수 검증, 정상 측정 성능 미달 및 확인된 협상 거절/실제 P01 실패 증거 보존·자동 재측정 없음. 증거 불완전 시 새 attempt. 실제 P01 실패는 복구 후 안전한 남은 조합 계속; 불명확한 미완료는 복구 후 같은 명령 재개. 설치 전 복구 journal 원자 저장, 비정상 중단·재부팅 후 해당 journal과 실제 신원 확인하여 원래 장치/설정/3초 PCM 복구 후 이어서 실행. 기존 동시 실행 방지·유효 서명·안전·복구 유지. 80 완료 후 별도 ZIP/Review 및 400MiB 자동 분할, 압축/전송 실패 시 동일 명령으로 자료 재검증·압축만, 실측 반복 없음. 기존 12GiB 현장 여유 조건 유지.
P01~P03 공통(20ppm/2ms/>2T0), U/L P04/P05 절대 기준 각각 평가, T01/T02−2T 및 P06 실제 counter 파생값, 예상 R3/legacy/R52 경로와 B53~58 실측 기록. T01 최대값 10ms 초과는 추천 제외 표시(보수적 해석, 설계자 최종 선정). 정규 규격/목표 변경 및 정규 P 합격 아님. 실제 Windows 컴파일·설치·재개/중단/측정 미검증. 전체 실측 후 통합 결과 기록 및 검증 요청.

### 탐색 실행기 구문 오류 수정 (2026-12-13 KST)
실행기 01086453e88351406d979997cfa0245b6e4fc0c9, blob d643247b5f1b934ddc19d8d4bf97cc95ab6bbba5. 사용자 콘솔 ParserError 402행 MissingEndParenthesisInSubexpression, 406행 후속 오류. Save-Progress의 후보 요약 배열 foreach 닫기 중 여분 중괄호 1개 제거(}}) → }). 구현자 구문 작성 실수이며 스크립트 실행 이전 파싱 실패로 제품/측정기 빌드·설치·실측 없음. 시험 계약 및 저장/재개/복구 로직 변경 없음. 전체 실행기 괄호·중괄호·대괄호 정적 균형 검사 통과(문자열 내 하위식 제외). 실제 Windows PowerShell parser는 현장 재실행 명령에서 실행 전 확인하며 이 환경에서 수행하지 못함.

### 15초 탐색 — 첫 조합 저장 오류 수정 (2026-12-13 KST)
실행기 5e64e30a37b729abce02fe5a895a453246846a47, 현장 Run 20261213-030559_ea695dd1. 사용자 화면에서 F060_44100, 55f, 15초, P1/P2/exact matched 각 661595 frames, gate PASS, clock MEASURED, effective_rate_hz 44100.4, drift_ms -0.120498, gaps_over_2T 0 확인. 이후 File.Replace(3 args) 경로 형식 오류, rollback devcon update 성공 출력. 정상 복구 PCM 및 완료 marker는 화면만으로 확정하지 않음. 코드상 Result.json/manifest/Complete.json 기록 이후 Save-Progress가 기존 Progress.csv를 교체하는 순서이므로 첫 조합 marker가 유효하면 재개 시 건너뜀. 원인 가설은 Windows PowerShell의 null string backup 경로 전달. Atomic-Text에서 동일 볼륨의 고유 실제 backup 경로로 File.Replace 수행, 성공 후 backup만 삭제(삭제 실패는 경고); 새 파일 Move 및 flush 유지. 기존 계약/제품/측정기/결과·marker 불변, 기존 파일 삭제/덮어쓰기로 실측을 강제하지 않음. 수정본 실제 Windows 동작 미확인. 동일 루트 재사용, 활성 복구 journal 있으면 기존 자동 복구 후 재개.

### 15초 탐색 재개 및 디스크 공간 중단 (2026-12-13 KST)
사용자 콘솔: 이전 실행 20261213-030559_ea695dd1 SELF_RECOVERY=PASS, 수정 실행기 ec8c00ad495fe5faaa6bc59e0694366553cecc21 재개 20261213-031356_a6ab3842 PROGRESS=1/80. 기존 완료 표식 검증 및 진행표 교체 성공, 측정기 재빌드 없음. SYS/CAT/INF 서명·카탈로그 검증 정상. DRIVER_PREFLIGHT에서 기존 12GiB 여유 공간 조건 미충족, EXIT2 FINALIZED=1/80 RECOVERY=NOT_NEEDED ARCHIVE=NOT_STARTED. 신규 설치/실측 없음. 실제 남은 바이트 및 향후 필요 용량은 미확인. 원자료/복구 패키지/측정기 보존, 임의 삭제 또는 여유 공간 조건 변경 없음. 공간 확보 후 동일 명령 재개. 원자료 직접 검증은 최종 제출 시.

### 15초 탐색 — D드라이브 저장 경로 이전 준비
설계자 콘솔 Get-PSDrive 결과 C 11.95GiB, D 385.38GiB. 구현자 결정: 원래 C lab 자산·복구 패키지·공통 동시 실행 잠금은 그대로 유지하고 탐색 결과 루트만 D:/SoundDeviceLab/P02_PeriodExplore15로 이전한다. 실행기 동일 잠금 아래 C 원본의 모든 파일을 D 임시 폴더로 복사, 길이/SHA256 전수 비교 및 파일수 확인 후 같은 D 볼륨에서 디렉터리 rename으로 게시. C 원본 삭제하지 않음. 원본 active recovery journal이 있는 경우 이전 금지. 이미 D 루트가 있으면 기존 계약/측정기 영수증 동일성 확인 후 기존 D 결과를 재사용하고 C 스냅샷을 병합하지 않는다. 기존 상대 경로·계약 해시·완료 표식 유지 및 기존 Load-Completed 재검증. 압축/Review/400MiB 분할 탐색 경로도 D 부모로 수정. 실제 12GiB 여유 검사도 D 루트 기준, 조건 완화 없음. 1/80 재사용 예정; 실제 이전/재개는 현장 실행 전 미확인. 이후 동일 D 실행기 사용, 이전 C 전용 실행기 사용 금지(분기 방지). 제품/측정기/시험 조건 변경 없음.

### 15초 탐색 — F076_48000 반복 미완료 수정
D 이전 20261213-031856_dade8e47: 129개 파일 검증 복사, 1/80 재개 후 33/80 완료. F076_48000 attempt1 PCM 720100/720100 exact PASS, drift +0.139667ms, >2T0, INCOMPLETE, 자체 복구 PASS. 재개 20261213-033703_f921b4c6: 33/80 재사용, attempt2 동일 PCM PASS, drift +0.524167ms, >2T0, INCOMPLETE, 자체 복구 PASS. 콘솔 근거이며 두 attempt raw/Result.json 미수령. 원본 1cc792f2 PcmDelivery.cpp ObserveSyntheticSlots 직접 확인: B40/41은 48k PCM16 stereo 2 packets 및 frames whitelist 72,68,64,60,56,52,49,48,144,384,768,1536,3072,4800,480,1200,2400,3600만 emit. 실행기가 모든 48k PCM16에서 B40/41을 요구해 76~96f에 충족 불가능한 조건을 부과한 구현 오류. slotRequired를 원본 whitelist와 일치. B50/스케줄링/자원/PCM/협상/terminal/ETW/정상 exit 등 나머지 필수 관문 불변. 추가 INCOMPLETE 시 미충족 predicate 및 slot 적용/관측 출력. 33개 marker/계약 유지, 이전 두 attempt 보존, 미완료 조합만 재개. 제품/측정기/측정식/목표 변경 없음. 다른 미충족 조건 여부는 원자료 미수령으로 미확정, 현장 동작 미확인. 전체 종료 후 자료 제출.

## 2026-12-13 — P01 원본 60~96f / 15초 통합 탐색 실측 기록 (검증자 직접 정리)

**판정: 탐색 자료 수집 완료, 최적 프레임 미선정, 정규 P Series 합격 아님.** 설계자 지시로 구현자 별도 보고 없이 제출 자료를 기록한다. 목적은 VB-CABLE 대체를 위한 안정적 무손실 초저지연 취득이다. 기존 대화의 후보 추천은 철회되어 효력이 없으며 새로운 후보·구현지시를 발급하지 않는다.

### 시험 신원 및 조건
- Authority: eba200f5900223d4b9bf29cf7e0eb69a3b10d231; final runner revision 3a637b51fa703c08e4f0fda9f8b30be986c50b35, blob a64f4309dd74b1e4694dcc12b53e1921c3e55ef4.
- Product: 1cc792f2c234e2e0985143571127f1b17b3d6677. SYS SHA256 8BD56EB227B6A0B1998866656BE531EE368C1D849E957E4626DF26EFDBF19450; INF 0BCDBFDBD9B3B2A7F5769BCEAE2BEC054A0D4D9960AC5055A16782D9A28C8B0B; CAT 30BE1BE7F2DD68F0EB50EECB9F845A82C08284296CC79B6D8CF1E3C0405A258E (ExperimentContract/RunStatus). Five included candidate SYS files directly hashed and matched.
- Tester source 5039909e6c825c74fbffade5cf269afc9003c974; blob 3e5723b8c8b109d50965b55290264251808614c7; EXE SHA256 C4E7E0B8BC20A2CB319F7575122460C79BBB0CFF165D1DE669416A89CF59C722 (included EXE directly hashed). Frozen source 637af9e72fbe23c1374cc9c8f3d969055d920351 / frozen EXE 43D8EC3D10696472615BA6570844339DBF1AC09E6D61B130CD4704EAAD4E1EB1. Contract SHA256 878FD866BAFFE0D9741E80BFB91F0DACF8349F673FAD2B250F83E1AB25C3EF90.
- Review: P02_PeriodExplore15_20261213-034434_bd891965_Review.zip, SHA256 789D288FD7101530F8E2658A0371C92DED521D4811E1C4E6800066DE2DA2176E. Original raw ZIP: P02_PeriodExplore15_20261213-034434_bd891965.zip, 1780126251 bytes, reported SHA256 8F54770E7DF28936E9996A5E0DDCBA59647F8670C3E18F9DE217323A3AE71F48.
- Uploaded volume set: P02_PeriodExplore15_20261213-040514.7z.001–005, first four 419430400 bytes each; last 76954166 bytes. Transfer.json describes differently named .zip.7z parts, first four same sizes, last 102404853 bytes.
- 48kHz 기준 60~96f / 4f, 8주파수×15초, PCM16 stereo integer exclusive/event, 1ms 선언, NORMAL/Pro Audio/7 credits, 내부 부하 0, 외부 부하 미지정. **P01 성공 원본만 적용. C01, C02, C03 미적용. P01~P06은 평가 항목이지 적용한 고도화 알고리즘이 아니다.** RunStatus에 드라이버 재빌드·재서명 false, 80개 최종 결과 모두 R3_ONE_SHOT 예상 경로 및 R52Observed=false. 소스 비교로 P01/C02의 72f R3 기한·부채 회수 블록 동일, C02 periodic 변경은 10/100ms 조건에 한정됨. 탐색용 측정기의 변경은 15초 및 매핑 admission 확장. 이 사실을 C02 전체 바이너리 동일성 또는 고도화 효과 입증으로 해석 금지.

### 실측 결과
[80개 조합 파생 성능표](P02_PERIOD_EXPLORE15_METRICS.csv) — Review의 Trials.csv를 참조해 소수 최대 6자리로 정리한 파생표(원본 대체 아님). ID는 기준 프레임과 실제 Hz, Frames는 실제 협상 프레임. 지터·위상·T01/T12/T02는 ms, CPU는 단일코어 환산 %, 메모리는 bytes. 마지막 7자리 flag 순서는 P01,P02,P03,P04U,P04L,P05U,P05L; 1 충족, 0 미달. P02는 공통 abs ppm≤20 및 P-P≤2ms. P04/P05는 기존 U/L 기준별 비교이며 P05 신규 프레임 기준 미확정. P06은 자원 관측이며 합격 수치 없음. 다음 표는 각 기준 프레임에서 8개 주파수별 최악값과 통과수(개별 U/L 및 누적 P01~P05 U/L).

| 48k ref | ppm | phase | P01 | P02 | P03 | P04 U/L | P05 U/L | P01–05 U/L | worst abs ppm | worst phase ms | jitter P99/max ms | T01 P50/P99/max ms | T02 P50/P99/max ms | CPU max % |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 60 | 5/8 | 0/8 | 8/8 | 0/8 | 7/8 | 0/0 | 0/2 | 0/0 | 29.491 | 3.606 | 0.720/1.468 | 2.499/3.175/4.288 | 2.527/3.272/4.342 | 6.510 |
| 64 | 8/8 | 4/8 | 8/8 | 4/8 | 8/8 | 0/0 | 0/7 | 0/0 | 19.323 | 2.410 | 0.673/1.105 | 2.564/3.239/4.304 | 2.623/3.380/4.372 | 6.820 |
| 68 | 4/8 | 7/8 | 8/8 | 3/8 | 8/8 | 0/3 | 0/8 | 0/0 | 50.251 | 2.020 | 0.615/1.098 | 2.721/3.373/4.083 | 2.813/3.563/4.100 | 8.163 |
| 72 | 4/8 | 7/8 | 8/8 | 3/8 | 8/8 | 0/7 | 0/6 | 0/3 | 27.877 | 2.078 | 0.598/1.405 | 3.020/3.492/4.559 | 3.048/3.633/4.815 | 7.755 |
| 76 | 7/8 | 8/8 | 8/8 | 7/8 | 8/8 | 0/6 | 0/0 | 0/0 | 20.600 | 1.513 | 0.609/1.422 | 3.101/3.810/4.552 | 3.175/3.904/4.563 | 6.099 |
| 80 | 6/8 | 8/8 | 8/8 | 6/8 | 8/8 | 0/0 | 0/0 | 0/0 | 31.233 | 1.390 | 0.678/1.297 | 3.247/3.913/4.511 | 3.322/4.003/4.607 | 5.377 |
| 84 | 7/8 | 8/8 | 8/8 | 7/8 | 8/8 | 0/0 | 0/0 | 0/0 | 26.274 | 1.547 | 0.715/1.316 | 3.490/4.045/4.740 | 3.523/4.173/4.801 | 6.302 |
| 88 | 6/8 | 8/8 | 8/8 | 6/8 | 8/8 | 1/4 | 0/0 | 0/0 | 40.228 | 1.467 | 0.629/1.181 | 3.597/4.215/4.851 | 3.670/4.318/4.990 | 6.508 |
| 92 | 7/8 | 8/8 | 8/8 | 7/8 | 8/8 | 2/7 | 0/0 | 0/0 | 20.026 | 1.413 | 0.522/1.010 | 3.959/4.351/5.097 | 3.981/4.451/5.184 | 4.341 |
| 96 | 7/8 | 8/8 | 8/8 | 7/8 | 8/8 | 2/8 | 0/0 | 0/0 | 20.854 | 1.255 | 0.534/0.974 | 3.998/4.461/4.953 | 4.019/4.542/5.233 | 4.341 |

- 최종 확정 80/80, PCM proof/P01 80/80(기존 측정기 일치 프레임 합계 207253812, 재비교 PCM 원본 없음), abs ppm 61/80, phase 66/80, P02 50/80, P03 79/80(F060/48kHz >2T 2건), P01~P03 50/80. P04 U5/L35, P05 U0/L23, P01~P05 U0/L3, P06 80/80 측정. 어느 프레임도 공통 P01~P03 8/8 및 역할별 전체 기준을 동시에 달성하지 못함. T01 MAX 최악 5.0967ms, 10ms 초과 0건(최종 80개 결과에 한함).
- 76f 이상 최종 표본의 phase는 전수 ≤2ms이지만 아래 미완료 이력에 76f/48kHz phase 2.0951ms 존재. 반복 안정성의 증거로 사용할 수 없다. 72f 기존 P01/C02 정규 P02 각 8/8(30초, 기존 L 위상 6ms); 이번 72f 공통 목표 3/8(15초), ppm 4/8, phase 7/8, P03 8/8. 88.2kHz 위상 미달 및 96/192/352.8/384kHz ppm 미달. 기간과 위상 기준 차이는 비교 한계이지 실패 면제 사유가 아니다. 기존 P01/C02 기술과 실패 이력은 보존하고 성능 편차 원인은 미확정.

### 중단·재개 및 실패 이력
| Run | Exit | Finalized | 실제 상태 |
|---|---:|---:|---|
| 20261213-030559_ea695dd1 | 2 | 1 | Replace 경로 형식 오류; 자체 복구 |
| 20261213-031356_a6ab3842 | 2 | 1 | 기존 12GiB 여유공간 미충족; 복구 불필요 |
| 20261213-031856_dade8e47 | 2 | 33 | F076_48000 attempt_001 미완료, 자체 복구 |
| 20261213-033703_f921b4c6 | 2 | 33 | F076_48000 attempt_002 미완료, 자체 복구 |
| 20261213-034434_bd891965 | 0 | 80 | 수집 완료, 복구 기능 핵심 증거 확보; 라우팅/우선순위 미검증 |

최종 80개는 첫 실행 1개, 세 번째 32개, 다섯 번째 47개의 동일 계약/바이너리 결과로 재구성. F076_48000 attempt_001/002는 PCM proof true, TestExit=0, NORMAL_EXIT이나 NormalScreen=false/P01=false/INCOMPLETE, 복구 필요. Raw Clock.csv의 값은 각각 ppm -9.312680/-34.949436, phase 2.0951/1.2214ms, >2T 0/0, jitter P99 .594433/.585433, max 1.081567/.832267ms. 세 번째 attempt만 최종 표에 사용(−8.612568ppm/1.3459ms). NormalScreen 미충족의 원인 미확정, 이전 두 결과 폐기 또는 성공 간주 금지. 최종 3초 복구 PCM 144072 frames 일치 기록, route/priority 미검증 상태 유지. 수집 완료 exit0은 성능 합격을 의미하지 않는다.

### 증거 범위 및 한계
Review ZIP 1993 entries 중 FileHashes.csv/RawArchiveIdentity.txt 제외 1991개는 전체 manifest의 size/SHA256과 직접 일치. 전체 manifest 2417개 중 426개(P1.etl/P2.bin/P2_observations.csv/Submissions.csv 각 86, DelayObservations.csv 82)는 Review ZIP 미포함. 원본 전체 압축은 이번 기록에서 복원·검증하지 않았다. 업로드 분할 파일명 및 마지막 크기가 Transfer.json 기재 세트와 다르므로 동일 원본이라고 확인하지 않았다(다른 재압축 여부 미확정). 파생표는 원본을 대체하지 않는다. 이번 판정은 자료 기록이며 장기·반복 안정성, 최적 프레임 및 실패 원인 입증 아님. **제품 코드·시험기·판정 목표·모드 규격 변경 없음.**
