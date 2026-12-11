# 1ms 계약 FIX 확인 및 HQ04 고음질 장기·실부하 검증 지시
[English](HQ04_QUALITY_STABILITY_DIRECTIVE.md) | 한국어

2026-12-11 KST. [설계자 결정](https://github.com/jjh212/SoundDevice/blob/abeb4787a14f538e3ed7496cfdccbf7590a52a67/docs/development/STEP05/MINIMUM_PERIOD_CONTRACT_FIX_KO.md) 확인. 해당 커밋 한·영 문서만 추가, 제품 코드 변경 없음. 동결 브랜치 HEAD 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 확인. 공통 선언 10000 HNS FIX, 이전 HQ04 16ms 비교 지시 취소. HQ03 후보/증거 보존. 상향 계약 종합 우위 미입증은 동등성 입증과 구별. 제품/모드 승인 HOLD, 4800 및 확장 용량은 연구 후보. 미디어 보류.

## HQ04 수정 연구 진행 승인
목적: 1ms 선언/4800 frames의 장시간 무손실 공급 및 실제 고음질 부하에서의 안정성 확인. 불필요한 반복 최소화.
1. 기존 HQ02-B/HQ03 1ms 서명 패키지(source 685165646f13aa9c183a16daf8805594ee697f46) 재사용. 신원, 서명 유효성, 30분 여유, 기존 제품 복구 gate 준수. 드라이버 신규 빌드, 16ms 재시험, 프레임 추가 확대, 신규 측정기 금지.
2. HQ03 공통 tester 527cad1efd600765e598b2d3415afbcb01a4c608의 configure()는 explicit frames에서 10/60초만 허용함을 확인. 4800/180초 조합에 필요한 최소 입력 허용 변경만 수행, 측정 및 데이터 경로 유지. 동일 48k PCM16 stereo exclusive/event, 4800 exact, 19200B cap, 7 actual credits, NORMAL/worker0.
3. 별도 물리 DAC(D2R)에서 foobar2000+oxmuseEngine 실제 DSD512 재생을 유지한 상태에서 합성 PCM 180초 1회 시험으로 장기/실부하 확인을 결합한다(검증자 범위 선택). 실제 DSD512 출력 상태/동시 재생 시간/장치 분리/부하 중단 여부를 기존 자료 및 현장 확인으로 기록. 단순 CPU 인위적 부하 대체 금지. 실제 동시 부하를 확보 못하면 부하 검증 HOLD로 구분; 실패/부하 경합 원인 분리가 필요할 때만 무부하 180초 대조 추가. 첫 필수 gate 실패 시 중단 및 복구. 장치 기본 설정, 보안/전원 변경 금지.
4. 전수 PCM/metadata/sequence/terminal/ETW, 공급 결함0, clock/phase/drift/ppm/rate, jitter P50/P95/P99/max, >2T, T01/T12/T02 및 신뢰 가능한 resource 기록. 기존 HQ02-B/HQ03 60초 결과 참고(기간/부하 차이 고려). 지터 P99 .6ms/max1ms는 기존 연구 지향값, 신규 제품 승인 수치 아님. DAC 물리 noise/jitter 판단 금지. 기존 통합 지연 기준 초과, 다포맷/공유모드/수명주기, 원자료 독립 재현 HOLD 및 1536 동일 계약 비교 OPEN 유지. 최종 FIX/제품 승인 별도.
5. 한·영 결과 및 source/runner/package hashes/원자료/실패·복구 기록. 검증자는 제품 소스, 빌드, 현장 실행에 관여하지 않음.
