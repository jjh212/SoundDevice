# STEP04 — 현장 08 PCM 공급 성공 및 독립 검증요청
[English](FIELD_ATTEMPT08_RESULT.md) | 한국어

2026-12-10 KST. 제품 fd9ecd00092068198b46a0dbe24d867d2d7d2129, 실행 스크립트 4678acc19b3c8d27ddbda82ad71b724c0a293dda, blob c317b71cdfbb099d9be2b7aaad5cde9df02fb94f.
실행 ZIP STEP04_20261210-213827_40b72bdf.zip SHA256 3960271762A55AAE1B07AD9CBCAF74E30D8DF6DBCF859558CD72D40132FCFF7A. 구현자 실제 ZIP 확인: 58 entries, manifest 57/57 size/hash match, script blob 일치. 제품 소스 44/44, 변경 1개, 증분 빌드 4.21초, 오류/경고 0/0. 기존 receiver와 기존 진단 시험 EXE 재사용, 신규 user build 없음. 서명, 설치, 실행, 복구 성공.

## 결과
48kHz PCM16 stereo 72 frames. 144,000 신호 frames + 72 명시적 zero-tail frames = 144,072. P1/P2 각 2,001 records, 144,072 frames, 전수 일치. 변형/누락/추가/중복/역순/metadata/sequence/P0 signal-or-tail 오류 및 ETW 손실 0. terminal state 5 / reason 3, accepted/published 동일, missing 0, pending/inflight 0, TestExit=0, ExitCode=0. 구현자 별도 P2.bin 파싱 및 원본 token/zero-tail 비교 144072/144072 일치. P1 ETL 자체는 시험기 결과를 사용하며 구현자 별도 ETL 재해석 미수행. Boundary.csv 24/24 metadata events, malformed/lost 0. Branch 3 초기 raw 1→generation 0, 이후 RUN raw 1→generation 1, 최초 publish 0 valid, 이후 연속 정상. Field07 최초 중복 fault 해소 실증. T12 (P2_observations.csv 2,001 records, QPC 10MHz) min/P50/P95/P99/max = 0.0042/0.0728/0.0935/0.1790/0.4924 ms (P50 median, P95/99 upper index). 합성 진단 빌드 수치이며 STEP05 독립 성능 검증 대체 아님.

## 제품 표시 및 복구
InstalledDisplayNames.json 및 EndpointIdentity.txt: ProductName DSDPCM Sound Device, PnpFriendlyName DSDPCM (Sound-Device), DriverDisplayName Sound-Device, manufacturer/provider/company DSDPCM, endpoint 스피커(DSDPCM (Sound-Device)). 내부 AudioCodec 유지. Restored_Identity.json: 원본 SYS E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C 및 INF 6E3A04231A7F8480B39731791CDB1EEFCEC35516C033D80D249E3C2F6537AB29 일치, Running, PnpFriendlyName AudioCodec Device. 사용자 시험 후 화면은 복구된 기존 표시와 부합. 설치 파일 신원 확인이며 loaded-memory attestation 아님.

## 판정 요청
구현자 실제 정상 공급 PASS. D-STEP04-09 조치 성공 및 D-STEP04-01 정상 전달 실증, 독립 검증자 최종 판정 대기. 기존 실패 이력 유지. EOS/보호/경쟁/전원 및 추가 포맷/부하 등 후속 범위 미검증, 정식 제품 빌드 아님. STEP05 착수 승인은 검증자 담당. 추가 빌드/실행 불필요. ZIP 원본은 개인정보 가능성으로 공개 등록하지 않고 해시·결과 보존.
