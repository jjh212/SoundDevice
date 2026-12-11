# STEP05·06·07 — U01-R2 장기 실측 증거 보완 제출 및 독립 검증 요청
[English](STAGE1_ULTRA_R52_R2_LONG_EVIDENCE.md)

[지시](https://github.com/jjh212/SoundDevice/blob/fa84161637b5ca68612f29c97ea7e985d38b719b/docs/development/STEP05/STAGE1_ULTRA_R52_R2_LONG_REVIEW_KO.md). 기존 실측·제품·시험기·runner 원본 동결. 신규 시험/빌드/서명/설치 없음. 전체 HOLD.
[Format map](STAGE1_ULTRA_R52_R2_LONG_FORMAT_MAP.csv) · [P1 gap projections](STAGE1_ULTRA_R52_R2_LONG_QPC.csv) · [A72 B53/B55 projections](STAGE1_ULTRA_R52_R2_LONG_B53.csv)
[StreamEngine.cpp fixed source](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp#L674-L797) · [PcmDiagTimer detail encoding](https://github.com/jjh212/SoundDevice/blob/1cc792f2c234e2e0985143571127f1b17b3d6677/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L520-L529)

## 1. 검증자 접근 경로
| Private Library package (exact name) | Bytes | SHA256 |
|---|---:|---|
| U01_R2_Long_Verifier_Metadata.zip | 368099 | E953A4426B0C98A807D79EF4EA76C056DBBA0114C3E8894CA4B60EE2B84715D5 |
| U01_R2_Long_Verifier_Trace.zip | 57818631 | 11035EDBC9D31FED2C2C506E20D1803DD8E0E0B9040E07BB818A5952CA9337CF |

180s canonical ZIP 592027283B / AA9F1A04A42E9355236A25C10C50A81E06BD1B11D0E175CB68DF2B1BD0CC6D7A; 60s canonical ZIP 380663693B / 8EE6A35FBDD3285EE9B6AD93EEB6BBF2719D91845B360849B9E8C49D5D9DFABB.
180s FileHashes.csv SHA256 9BA9B5DC8365F792B8991F86822EF86BAD9B7228AC881E2EB0CA591407A61AF1; Trials.csv FC383F9C9F437050263BF9822C9DDCB5D69D00350304E386D6ECA250A2CEB7E5; 60s Trials.csv 0293E7BD66965EEF402DB91FF8D1B80E7927D35776A2EBD390F2200474162CE0.

공개 저장소이므로 원본 개인 경로/endpoint GUID/프로세스 정보 등은 게시하지 않음. 사용자 개인 Library에 두 개의 소형 패키지 신규 업로드 성공, 동일 구현자 컨텍스트에서 다시 materialize 성공 및 실제 SHA256 일치, ZIP CRC 검사 통과. 검증자는 파일명으로 개인 Library 검색 후 해당 파일 raw materialize (별도 검증자 컨텍스트의 권한은 아직 확인되지 않음). 사용자 추가 현장 작업 없음. 공개 Git의 대응표 및 QPC/B53 투영은 개인정보 없는 보조 열 발췌이며 원본 전체 대체 아님.
Metadata 569개 원본 entry(60s 13개 포함) + derived mapping, 45건 PCM provenance ledger, README =572 entries. 두 span manifest, Trials, affected Context, 180s 45개 Context/Clock/DelayMetrics/Results/Terminal/Negotiation/Resources 등과 제어, identity/reuse/marker/restore/signature evidence 포함. Trace14개 원본 entry + README =15 entries: A52/B05/A72 Boundary, P2_observations, Submissions, DelayObservations 전체, A52 P2.bin 및 manifest. 경로 구분자만 정규화, 각 원본 바이트 보존. 독립 확인 방법: 각 파일 SHA256/length를 해당 span 원본 manifest와 대조; derived 파일은 별도. 원본 전체 ZIP 직접 재해시 일치 및 180s 994/994 manifest 재검사 오류0. 이번 세션에서 기존 restored ZIP 사용; 현재 mount .002 길이는 263045120B로 이전 보고 277454709B와 다름. 새로 분할본 복원했다고 주장하지 않으며 원본 SHA 일치 ZIP 기준으로 분석. 
실제 identity/reuse/marker/restore 원본 기록이 제공되며 loaded-memory attestation 아님. 원본 SYS/INF/CAT/EXE 및 P1 ETL은 소형 패키지에서 제외. 이전 실제 바이너리 해시 검수 보고를 유지하되 독립 검증자가 바이너리 전체 재해시한 것으로 간주 금지. A52 P2 전수 검증 재현에 필요한 원본 payload/seed/observations 포함. 나머지44 P2 payload 재생성 비교는 미수행; 45개 Results/terminal/manifest 및 P1/P2 hash ledger 제공. 독립 P1 ETL decode 없음. 개인 Library 접근 실패 시 공개 보고/발췌만 독립 산술 검토 가능, raw HOLD 유지.

## 2. D-U01-R2-META-01
직접 60s 및 180s 각 Trials45행과 실제 Context45개 비교: 각 11개 동일 ID 오류, 총22행, 나머지34행씩 ValidBits 일치. 별도 format map 참조. 11개 CSV=1, 실제 Context16/24/32. 실제 시험기 호출/Context gate 이전 값 유지, Ultra 평가 변수 충돌만 확인. 기존 raw CSV/runner 수정 없음. 향후 별도 승인 후 distinct variable + baseline provenance mapping만 검토 가능. 이번 보고로 수정 승인 또는 종결 아님.

## 3. 연속성 3건 및 A72 B53
QPC10MHz. 별도 QPC 표는 원본 observations/submit 기록에서 선택한 열. A52 22359→22360 2.1762ms(+9.533us),33735→33736 2.2863ms(+119.633us), B05 896→897 2.2211ms(+44.229us). 해당 generation pre-ReleaseBuffer 기록은 직전 P1보다 .9295/.9822/.9560ms 앞섬. 이전 P1→현재 P1 사이의 모든 callback/ACX 등록을 관측한 것은 아님. 첫 A52 P1→P2 .4639ms, 두 번째 .0334ms, B05 .0510ms. 관련 이후 B54 extension 5453/6745/5191HNS, A52 이후 B58 2237/2152HNS. 이벤트 순서는 기존 trace에서 확인, B54/58이 이미 발생한 gap의 원인이라는 주장 금지. B58 callback floor 잔여, B54 reservation extension; B50 희소, 실제 timer wake/notification-return/lock 지연 전수 자료 부족. 공급 손실/late0, 근본 원인 미확정.
A72 P1 42005→42006 2.4857ms <2T=3ms. B53 seq252182 packet42007 QPC338954504699, 직전 P1 후46.8us, detail2567HNS(.2567ms). source L683–715에서 non-low-frame overdue branch는 m_GlitchAdjust += delay + positivePeriod, 72/48k period15000HNS; 이 branch 추가량17567HNS=1.7567ms. 이후 B55 9×1875 +692 =17567HNS (별도 B53/B55 표). 기존 보고 B56−B55 차이만으로 debt 음수 해석은 잘못: B53 추가도 반영 필요. 단 이 한 건이 내부 debt 전 구간 attestation 또는 외부 스케줄링 원인 확정은 아님. A72 정상 screen PASS, max jitter1.0039ms 기준 초과 유지.
## 4. 상태
45/45 PCM 보고,43/45 정상 screen,3/3 제어, 장기 R2 1/4, A52 R6.2 수치4/13 이내·9 초과 및 continuity 별도 미달. 임계값 변경 없음. EOS C02/03/04,C06 in-flight,C08/C09,과거 raw,driver-only/pool/MDL/leak OPEN/HOLD. Stage2/3 잠금. 현행 증거 보완만 제출, 검증자 독립 접근/판정 및 설계자 최종 판단 대기. 추가 실험/최적화 권고 없음.
