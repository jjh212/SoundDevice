# HQ02-A 독립 검토 및 HQ02-B 연구 진행 지시
[English](HQ02A_INDEPENDENT_REVIEW.md) | 한국어

2026-12-11 KST. [HQ02-A 결과](https://github.com/jjh212/SoundDevice/blob/8b14e0fdf5d240312682cc3689c6b9aaf5bb85a3/docs/development/STEP05/HQ02A_FRAME_SCREEN_RESULT_KO.md), [계획](https://github.com/jjh212/SoundDevice/blob/035dfd224871e893a1958906c123de88b3d76726/docs/development/STEP05/HQ02A_FRAME_SCREEN_KO.md). Source e0b9e9ebbd33460e63fedf8132e70c8dba7345f7. HQ01 대비 변경 파일 2개 각 1행 교체 확인(이전 계획 검토). 동결 SHA 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 변경 금지.

## 판정
- 결과 문서 정합성 PASS. 현장 PCM gate 4/4, 총 11,527,296 frames exact 및 결함 0 보고 확인. 본 검증자는 원본 ZIP/P2/ETL에 접근하지 못했으므로 독립 원자료 재현 HOLD. 제품/모드 최종 승인 HOLD.
- 1536: P99 .6381ms, max .8291ms, phase .9711ms 최저. 3072: abs drift .0805ms, abs ppm 1.3438, tester CPU .23356% 최저. 3072에서 1536 대비 P99 12.4% 악화, max 1.7% 악화, phase 9.9% 악화. 전 후보 P99 .6ms 지향값 초과. 384 HQ01 10초 대비 HQ02-A 60초 악화; 시험 길이/외부 부하/순서/표본 차이 혼재. 장기 품질·물리 DAC clock/noise 우위 미입증.
- HQ02-B 연구 진행 승인(제품 통합 또는 최종 합격 아님). HQ03 실행은 HQ02-B 결과 검토 이후. 미디어 보류.

## HQ02-B 목적 및 범위
1. 설계자 승인 상한 4800 frames(100ms@48k)까지 1ms 선언 유지. 별도 연구 소스에서 용량 확장만 최소 변경. 기존 동결 브랜치/원제품, PCM 데이터/clock/slot ownership/종료 정책 보존. 4800 강제 채택 금지.
2. 48k PCM16 stereo exclusive/event, NORMAL, 7 credits, worker0, 동일 자극/조건. 확장 계약에서 1536/3072/4800 각 60초 1회 비교(1536 지터 후보 및 3072 클럭 후보를 동일 바이너리에서 대조). 기존 결과 재사용, 무의미한 반복 금지. 현장 실패 시 첫 필수 gate에서 중단/복구.
3. 현재 PayloadCap=16384, Record=96B, CreditCap=8, retained output=131840B. 4800은 19200B payload와 19296B record 필요. 8 full-size output을 허용하려면 최소 154368B retained output budget 필요. 실제 선택 cap에 따라 산정. Caps/MDL allocation/수신 버퍼/ETW·synthetic 비교/협상/보호 상한 일관성 소스 검토. 8 credits 상한 유지, 구조체 layout 및 정상 경로 보존. 기존 시험 서명/rollback gate 유지. 이 용량은 48k PCM16 stereo 연구 조건이며 다른 포맷/최종 공개 계약의 변경 승인 아님.
4. 전수 PCM/metadata/sequence/terminal/ETW gate, clock/phase/drift/ppm, jitter P50/P99/max, >2T, T01/T12/T02, resource 기록. 실제 기상 횟수 미측정이면 추정으로 대체하지 않는다. 원자료에서 표본수/위상 시계열 및 가능하면 동등 표본수 비교. 추가 측정기 불필요. Bit-perfect 및 연속성 절대, 기존 제품 목표 임의 완화 금지.
5. 4800 실측 후 확대 연구 종료. 품질 동등 시 낮은 지연/비용 후보 우선. HQ03에서 선정 후보 실제 frames 및 확장 payload/credits 동일 조건으로 선언 최소 주기만 비교. 협상 변화는 분리. 유력 후보만 장기/실제 DSD512 부하 검증. 별도 모드 수치 합격조건 미확정.
6. 구현자 결과에 source/runner SHA, 변경 파일, package hashes, 실측 원자료 식별, gate 및 실패/복구 기록, 한·영 동시 등록. 검증자 신규 제품 코드/빌드/현장 실행 없음.
