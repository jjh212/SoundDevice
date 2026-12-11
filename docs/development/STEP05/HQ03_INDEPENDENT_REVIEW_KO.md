# HQ03 독립 검토 및 HQ04 최종 계약 후보 비교 지시
[English](HQ03_INDEPENDENT_REVIEW.md) | 한국어

2026-12-11 KST. [HQ03-R1 결과](https://github.com/jjh212/SoundDevice/blob/35779a0a73e2eda9b5103d17760f0d335e020c67/docs/development/STEP05/HQ03_CONTRACT_SWEEP_RESULT_KO.md), [R1 수정 계획](https://github.com/jjh212/SoundDevice/blob/726490e3cd1feae3c16d35d50a65caa1580f9720/docs/development/STEP05/HQ03_CONTRACT_SWEEP_R1_KO.md). 7종 Device.cpp 전체를 HQ02-B 1ms 기준 파일에서 선언 숫자 3개만 치환한 기대 내용과 직접 대조, 7/7 일치. Git diff는 Device.cpp와 공통 측정기만 변경. 공통 tester source 527cad1efd600765e598b2d3415afbcb01a4c608. FIX 브랜치 HEAD 7b933bdb447f37055ef82d9d49b01ed0c0976ecb 불변 확인. 최초 HQ03 C2059 RAW 닫는 중괄호 누락을 이전 검증에서 발견하지 못했음을 기록; R1 소스 대조로 해소, 현장 build/sign7/7 성공 보고.

## 판정
- 문서 및 R1 변경 범위 PASS. 8/8 exact negotiation/PCM gate, 23,078,400 frames exact, 디지털 공급 결함 및 >2T 0, 원제품 복구 보고 확인. 원본 ZIP/P2/ETL 독립 재현 HOLD. 최종 제품 및 모드 승인 HOLD.
- 실제 4800 frames(100ms), 48k PCM16 stereo exclusive/event, 19200B cap, 7 actual credits, 각60초. 16ms P99 .5870/max .6350ms 최저, 8ms phase .8452ms 최저, 2ms abs ppm1.8748 최저. 16ms abs ppm6.0935 대 HQ03 1ms2.3139, HQ02-B 1ms .801335. HQ02-B 1ms jitter .5878/.6595, phase .7828. 계약 상향의 재현 가능한 종합 우위 미입증. 1ms 보존 원칙. 16ms만 비교 후보로 선정(검증자 연구 결정), 2/8ms 등 추가 탐색 종료.
- Windows GetDevicePeriod 보고 min 1.0204/2.0181/3ms(4~100), default10ms(1~8) 이후16.0091/32.0181/64.0136/100ms. 현재 호스트/포맷/API 조건 한정. 직접 endpoint property readback 및 loaded-memory attestation 미확인. 공유모드 호환성 영향 미검증. tester CPU 0은 샘플 카운터 증가 없음이며 실제 0 아님; CPU 순위 사용 금지. 실제 wake/물리 DAC jitter/noise 미측정.
- 이전 HQ02-B 1536 동일 확장 계약 대조 OPEN 유지, 필요 시에만 보완. Ultra/Low Latency FIX 유지, Media 보류, 4800 우선 품질 후보이며 최종 FIX 아님. 200ms T02 및 기존 통합 지연 기준 초과 사실 보존.

## HQ04 연구 진행 승인
1. 목적: 1ms 유지와 16ms 상향 간 종합 품질 차이 재현 여부 확인. 기존 HQ03 서명 패키지 1/16ms만 신원·서명 유효성·복구 게이트 확인 후 재사용. 드라이버 재빌드/새 연구 후보/새 측정기 금지. 기존 측정기 explicit-frame 180초 허용에 필요한 최소 입력 제한 변경만 검토; 측정 방식 불변, 양쪽 동일 바이너리 사용.
2. HQ03 정순에 대한 역순 16ms→1ms 각180초 1회, 동일 4800 frames/48k PCM16 stereo exclusive/event/19200B cap/7 actual/NORMAL/worker0/동일 합성 자극과 외부 조건. 실제 협상/보고 주기/PCM/metadata/sequence/terminal/ETW/clock/resource gate. 첫 필수 gate 실패 시 안전 중단 및 복구. 계약 속성 직접 readback은 기존 읽기 경로로 가능한 경우 보존, 불가 시 한계 명시. 추가 빌드나 신규 측정기 요구 아님.
3. 공급 지터 P50/P95/P99/max, phase 전체 시계열 및 P-P, rate/abs drift/ppm, >2T, T01/T12/T02, 자원 기록. 비교 가능한 신뢰성 있는 CPU만 보조 지표. 실제 wake 미계측 명시. 동일 표본수 및 장기 위상 추세 활용, 16ms가 지터 하나만 좋다는 이유로 채택 금지. 무결성/연속성 절대, 클럭/위상/지터 종합 및 재현성 판단. 차이 미재현/동등하면 1ms 유지 권고. 명백한 개선 시 설계자 계약 확정 검토; 고음질 최종 수치/지연 기준은 임의 변경 금지.
4. 이후 유력 계약/프레임만 실제 foobar2000+oxmuseEngine+DSD512 별도 물리 DAC 부하 검증. 이 단계에서 실제 부하 미검증이면 최종 제품 승인 불가. 불필요한 8조건 재실행 금지. 서명 만료 여유 30분 및 기존 보안/전원 상태 유지. 원자료 해시/source/runner/package/gate/실패/복구 한·영 동시 기록. 검증자 제품 코드 수정/빌드/현장 실행 없음.
