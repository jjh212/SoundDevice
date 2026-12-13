# STEP08 — T01 공유 68f 읽기 전용 협상 실측 결과 및 저지연 요청 검증 제안
[English](T01_SHARED_68F_PROBE_RESULT.md)

2026-12-13 KST. Run 20261213-190045_8c8c29eb. [검증 승인](T01_SHARED_68F_SOURCE_AUDIT_APPROVAL_KO.md) 4c5727c395bf60208f3e2eb635fb961ea9785ba7. [구현](T01_SHARED_68F_PROBE_IMPLEMENTATION_KO.md).
## 1. 판정
**공유 엔진 8개 목표 주기 모두 LEGAL, 실제 current 및 P1/P2는 모두 10ms.** 48kHz default/current/max 480f, fundamental 1f, min 48f, 목표 68f. 68f를 지원 범위에서 배제하는 제약은 발견되지 않았다. 앱/엔진 주기 선택 경로(B) 유력, 실제 Chrome 요청 또는 lock 여부 및 68f 요청 후 ACX 적용은 미검증. 제품 변경 근거 없음. T01 68f 정합 미달, T02 보류. 기존 1ms 선언·68f FIX·독점 성공·무손실 계약 유지.
## 2. 실제 측정
| Hz | minimum | fundamental | target | default/current/max | P1/P2 | current snapshot |
|---:|---:|---:|---:|---:|---:|---:|
|44100|45|1|62|441|441|21|
|48000|48|1|68|480|480|28|
|88200|89|1|125|882|882|20|
|96000|96|1|136|960|960|24|
|176400|177|1|250|1764|1764|21|
|192000|192|1|272|1920|1920|24|
|352800|353|1|500|3528|3528|17|
|384000|384|1|544|3840|3840|16|
171/171 current 및 current-format capability 조회 성공, 모든 목표 legal; Chrome-only active session evidence 171/171. GetMixFormat에 대한 capability 170/171 성공, epoch22 SharedEngine_6: mix 176400, mix capability HRESULT 0x88890008, current 192000 및 current-format capability 성공. 전환 중 서로 다른 rate에 대한 스냅샷이므로 같은 시점/같은 포맷으로 합치지 않는다. 151건은 같은 rate이고 current query 시작/종료가 해당 epoch P2 first/last 범위 안에 있다(23 epoch, 24번은 짧아 해당 없음). 153건 query 전 P2 누적>0, 98건 query 전후 P2 증가. 실제 format/rate와 time correlation에 근거. Current engine은 float32 stereo, actual P1/P2는 integer stereo; 표현 차이는 정상적인 경계 구분이며 bit-perfect는 P1/P2 사이만 의미. 조회용 client default unmodified, Chrome 내부 API 인자 및 lock 직접 확인 아님.
## 3. KS property
24/24 epoch에서 동일 adapter ROOT MEDIA 인스턴스에 present KSCATEGORY_AUDIO 인터페이스 하나, property read CR_SUCCESS/type4099/64B. Raw bytes 1027000000000000000000000200000020ea909e93b4d14fa1a87e1361a956cf00000000102700007e2f8ec13d936549b7d11eef228d2af30000000010270000. min 10000hns, alignment0, max bytes0, RAW/DEFAULT samples0 duration10000hns. 다만 MMDevice connected filter는 {2}. 접두사와 Win32 KS 경로를 포함하며 실제 CM 열거는 접두사 없는 경로; 대소문자 무시 비교만 하므로 exact_matches=0, alias CR0x1f/Win32 31, UNRESOLVED_DO_NOT_ATTRIBUTE 24/24. 접두사 제거 시 경로와 reference string 일치, 강한 대응 정황이지만 자동 신원 판정 성공으로 바꾸지 않는다. 실제 property의 engine 적용 시점/cache 및 mode-specific Chrome 요청 미입증. property 쓰기/드라이버 변경 없음.
## 4. 보존된 성능 결과
180.000s DEADLINE, 24 epoch 24/24 P01 PASS, 23 실제 포맷 전환 모두 복귀. 총 26,828,868f(관측 내 26,825,340 + drain 3528), 17,085 records, P1/P2 modified/missing/extra/metadata/sequence/ETW loss/malformed/B11/B13/B31 합계 0. 8개 rate 모두 관측, 16/16·24/24·24/32 실제 유효/컨테이너 비트(32bit 유효 및 24/32 384k 이번 미관측). 원본 P01 판정을 사용, ETL PCM 독립 재디코딩은 이번 미수행. 23 통지 모두 대응 후보 하나, P2 gap 평균405.806ms(310.041~491.694), P1 gap 평균405.828ms, 통지→새 P2 평균390.700ms(289.332~471.814), ARM→P2 평균4.980ms(0.4817~9.5934). 마지막 P2 cutoff 전0.1391ms, 미복귀 통지0. 공급 공백은 장치 자체 지연과 동일 아님. P1/P2 >2T 모두 0, 위상 p-p 최대1.2504/1.4412ms, jitter P99 최대1.113/1.1214ms, jitter max1.1144/1.3773ms, |ppm| 최대538.6254/560.2883(짧은 epoch 포함), T12 P99 최대0.4717ms/max0.9198ms; P0/T01/T02 미측정. worker single-core0.621561~3.04421%, peak WS13606912/private4296704B, queue peak28328B. 192 edge summary 후보/impulse0, cross-boundary 46개 채널 P1=P2, max delta0.138749; 디지털 추가 결함 증거 없음, 아날로그 무소음 보증 아님. NO_PCM 표시 기존 오류 경로 미수정, 실제 공급 >2T 없음. Windows build 성공 C4101 1경고, mock 및 map_and_legality PASS. 실제 ESC/실패 지속은 이번 성공 실행으로 입증되지 않음.
복구 144072/144072 PCM PASS, 기본 역할 match true, format match false(사용자 변경), actual app route/exclusive priority/loaded memory 미검증. journal 해제, 복구 상태 FUNCTIONAL_CORE_EVIDENCE_COLLECTED_ROUTE_PRIORITY_UNVERIFIED_REVIEW_PENDING. 재부팅 없음.
## 5. 원자료 및 압축
7-Zip 26.04, 400MiB 분할 정책; 이번 원본은 단일 .7z.001 179264210B SHA256 07AB489CD4DE1CA3C9173BE78827F0F68F1D51DEFE891D30B7EBE410D144230C. Review 2151375B SHA256 6322DA9BED8DDB0E34D1C5AAFBE563490EBBDB244FD0D5935EC51DF225F6B32E, CaptureReview 2041630B SHA256 7B2F58DED84C1786AF519AFF637B8578EC9BD924A1413B65DB8F320057824E68. 세 아카이브 7z t 성공, 전송 해시 일치. 원본 읽기 검증 1171 files(50 folders), FileHashes.csv 1170/1170 size/SHA256 일치. Review 공통1120/1120 일치, 별도 CaptureSnapshotStatus/RawArchiveIdentity 두 파일, 제외 원본 P1/P2 50개 및 mock spool1. 관측 manifest 1073 중 Review에서 1025/1025 일치, 나머지48 raw에 존재. 전체 원본 공개 금지(YouTube PCM/환경 정보); 원본은 로컬 보존. 공개 가능한 핵심 원본 4개(Results/Epochs/Unrecovered/SelfTest), 파생 rate/epoch CSV 및 이 보고서 등록. 전체 바이너리/로그 전송은 미완료, 소스는 기존 pinned Git에 보존. 압축 도구는 7-Zip 전용 확정 유지, 여기서는 업로드 파일 읽기/해시 대조만 수행.
제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0 SYS 5E1EEF88CBF9CF3EFEB6C913E0CAC6CC96E4ED37701CE1F2B4EA3ADB3EDDF380 그대로, build/sign false. 관측기 27443bb549d7d33fbbfafe1aec94fe20d9c33ff5 blob 8bed76b51ca5919a96c0eb0aed9b61b8d3602a13 EXE B3D7F467CA461F5478003A1EE1E442C9DA7763FD4B42DEA046BE42F874AF6F92. 실행기 1f6904fad88c78823555e8f43c7285b4a0c6d9ce blob 4bae94dee9da11d6e6d22e742d5f9d6ce1159009.
## 6. 후속 제안 — 합법적 저지연 요청 분리 검증
기존 서명 제품 그대로, 먼저 48kHz에서 합법적 IAudioClient3 shared 요청 68f(현재 mix 포맷, 지원 범위), 실제 InitializeSharedAudioStream HRESULT, current period와 ACX P1/P2 실제 frame/time, PCM100%, 공급 안정성 기록. 별도 통제 client 조건은 원래 Chrome T01 성공과 분리. Chrome 활성 여부/순서/engine lock, 다른 앱의 영향 및 정상 해제 후 period 복귀를 기록할 방법 검토. 기존 다중 소스/보호/독점 정책 유지. 무단 dummy/무음 stream 또는 상시 requester 제품 적용 금지. 성공 시 8rate 매핑/실제 T01 운용 방안 검토, 실패 시 status/범위/실측으로 제한 보고. 68f 완화, 사후 분할, OS 강제 설정 금지. 검증자 승인 범위에 맞춰 제안만 제출; 새 시험/제품 수정 없음.
