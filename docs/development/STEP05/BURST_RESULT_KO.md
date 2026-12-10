# STEP07 진단 60초 정상 공급 / 미재현 및 복구 확인 (2026-12-10)
[English](BURST_RESULT.md) | 한국어

## 신원
실행 e34b8ed22f69d118a8620d2cb9eab9d2d3224261, 진단 제품 9fd10704f749fee5e14b91232870f0480dc52b11, 기존 설치 제품 f766e19df9a11219de8543c4594bd9d0513e76e5, 시험기 d65c0cb52b058b5cc69f016a49481abc200d59cf. 원본 STEP07_BURST_RESUME_20261210-232303_7a2ee106.zip SHA256 CC5B39F5ED21D58567F2AED73CAF1CB74A1BA07B60502449F9C433208175683A, manifest 54/54 크기/SHA256 일치. 원본 ZIP은 호스트 식별정보 때문에 공개 미등록. 실제 이전 빌드 재사용, INF DriverVer만 차이 확인, 서명·설치 성공, 추가 컴파일 없음. 진단 SYS F615680C1E3A11D7F37EF44840EE4B2C6F296CD8C865EE8081D7C59869B28936, INF E075F24033783A75AB1A76E05D994D4D76634071CA6F3D3E8E8481B6E9DAFE70.

## 결과
48k PCM16 stereo 72 frames 독점/event 60초, load_threads=0. 40001 records, P1/P2 2880072 frames, 변형/누락/추가/중복/역순/metadata/sequence/ETW loss 0, terminal=5/3, accepted=published, pending/inflight=0. P2.bin 독립 파싱 전체 2880072 frames 합성 토큰 및 zero tail 일치. P1 ETL 독립 디코드 미수행. 실제 TEST_EXIT=0, branch13=0, 최초 24 진단 rows 중 slot observations 8개, 각각 72/72 토큰 일치, completion status 0. 기존 실패의 실제 burst 및 fault 미재현. P1/P0 간격 0.1ms 미만 0회. 이번 성공은 진단 빌드에만 해당하며 동결 제품 결함 해소 증거 아님. 추가 계측이 타이밍에 영향을 줄 수 있음.

[지연/지터 CSV](evidence/BURST_232303_distributions.csv): QPC 10MHz, 실제 P0 신호 제출 40000과 P1/P2 first_frame 일대일 대응, T01/T02 tail 제외, T12 모든 record, median P50, sorted floor(n*p) P95/P99, abs(gap-1.5ms) jitter. T01 max 4.1068ms로 4.1ms 목표 0.0068ms 초과, 나머지 48k T01/T12/T02 및 P1 jitter 목표 이내. 자원 62 samples, 관측 60.1110263초, process CPU 3.96875초, 단일 논리 코어 환산 6.60237%, WS 11636736~28184576 bytes, peak WS 28205056 bytes, private 18329600~18407424 bytes. 합성 trace/시험기 자체를 포함, 드라이버 단독 비용/커널 pool 미확인. 별도 동등 제품 기준 필요. P2 jitter max 1.0363ms 별도 기록.

## 복구
Devcon 원래 패키지 update 성공. Restored_Identity.json의 실제 설치 SYS 3D48A394E38B0C8BE21B6C2D16150AEAEE047936B5BA306F8441B4B826BD991E 및 INF 1B791ACFB85D86ABD8B3918E2379F0B8EFDAD522F71FB76FB64BF935123EA3D0, 기존 oem73.inf, Running, 정확히 이전 설치와 일치. 설치 파일 확인이며 loaded-memory attestation 아님. 그러나 진단 설치 시 topology 확인된 endpoint GUID가 기존과 이미 달라졌고, 복원 후 기존 GUID를 강제 조회하는 스크립트가 실패했다. 따라서 driver file restore 확인, endpoint 현재 GUID/표시명/속성 복원은 HOLD. RECOVERY=HOLD, 전체 EXIT=2. 실제 live name은 진단 실행 중 DSDPCM(Sound-Device) 확인, 복원 후 미확인. 기존 GUID를 강제 복구하거나 재설치하지 않고 현재 연결된 endpoint 조회로 확인 필요. 원래 제품 소스/성공 스크립트 변경 없음.

## 다음 판단
진단 PASS와 A 제품 FAIL은 별도 유지. D-STEP04-09 OPEN, 원인 미확정. B/C 대기. 현장 복원 상태 우선 확인, 임의 제품 수정/재빌드/반복 시험 금지. STEP08 선행 금지.
