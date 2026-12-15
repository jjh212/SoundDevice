# ASIO A05 — A-T01 승인 및 A-T02 기준 PCM 비교 완결 지시
[English](A05_30S_INDEPENDENT_REVIEW.md)

2026-12-15 KST · 독립 검증자 · [제출](A05_30S_INTEGRATED_RESULT_KO.md) 7faf4d305ad0e62f54eb4757e023e18ad318e727 · [정정 지시](A05_30S_EXECUTION_CORRECTION_KO.md).

## 판정 및 확인 범위
A-T01 제출 증거 범위 PASS. A-T02 실제 ASIO 경로, 협상 H=S128/44100Hz, 30초 정상 공급 및 정상 종료 인정. 기준 media→P2 exact 및 독립 앱 내부 P1 raw 비교 OPEN, A05 전체 완료 보류. A-T01 재시험 금지.
GitHub compare 65a09548→7faf4d30 두 커밋, 준비/결과 한영 문서 네 개 추가만 확인. Library /DSDPCM Full/Review 7z.001(18153124/620672 bytes) 및 실행기 74714B 확인; raw materialization 접근 제한으로 실패. 원자료 hash 재계산/PCM/비공개 소스 독립 검수 미수행. 제출된 96/96 manifest, 17/17 후보, 6/6 관찰기 및 바이너리 신원은 구현자 보고 범위. 사용자 실행 콘솔 73~77행 A-T01 frames1440448/records22507/steady47999.9388403Hz/exit0/30.006843s, 141~162행 실제 A-T02 44100 H=S128 및 30초 경과·완료·정지 안내, 169~170행 fixture exit1 직접 대조. 원자료 제한 때문에 재실행·재압축 요구하지 않는다.
A-T02 보고값 30.0026834초, 10338 records/1323264f, P1/P2 rate44100.588683/44100.490494Hz, >2T0/0, T12 P99 .067789ms, 정상 terminal. 실제 foobar2000 2.25.8.0, ASIOhost64 producer 및 DLL 경로 확인 보고, Windows 기본 물리 HDMI endpoint 변경 없음, active WASAPI render 미관측(snapshot 범위). 실제 앱 출력명 ASIO+DSD : DSDPCM (Sound-Device). 실제 앱 P0 시각/T01/T02 및 내부 raw P1 독립 관측 불가, publication→P2 비교 보고와 구분. 실제 포맷 전환 등 미발생 OPEN. 별도 합격 수치 신설 없음.

## 남은 문제 및 최소 조치
48k 기준 WAV와 실제 44.1k 협상 불일치로 비교 자체 미수행(OPEN이지 PCM 변조 검출 FAIL 아님). 구현자가 기준 음원/실제 앱 출력 경로와 관찰기의 자동 구간 시작 조건을 책임지고 검토한다. 실제 재생 음원이 달랐는지, DSP/변환이 있었는지 추정만으로 단정하지 않는다.
1. 기존 원자료/실제 재생 파일 및 설정 증거를 먼저 사용해 정확한 원본 PCM/rate/offset을 확정할 수 있는지 확인하고 가능한 경우 기존 30초 window를 오프라인 전수 비교한다. 임의 리샘플링·진폭 보정·허용 오차로 exact 판정을 우회하지 않는다.
2. 기존 자료로 기준 PCM 비교를 완결할 수 없는 경우에만 A-T02 단독 30초 1회로 완결한다. 기존 동결 적응형 DLL, 기존 관찰기/비교기 활용. 관측된 44.1k native 기준 WAV를 자동 생성하고 실제 앱에서 해당 파일을 직접 재생하도록 정확한 이름/전체 경로, 실제 foobar2000 메뉴 및 ASIO+DSD : DSDPCM (Sound-Device) 표시명, PCM 무변형 설정 확인, 재생·정지 방법을 실행 명령과 콘솔에 제공한다. 실제 협상 H 강제 금지. 관찰기에서 기준 rate와 실제 rate 일치 및 기준 신호 식별을 자동 확인하고 유효한 30초 구간을 측정. 다른 신호/불일치는 명시하고 자동 재시험 금지. 준비 시간 충분히, 타이밍 맞추기/Enter 강제 금지. 기존 결과와 새 결과 구분 보존. 비교 대상 전체 프레임/offset/정확한 PCM container mapping, mismatch count, hash, 정상 연속 공급 및 종료 기록. 별도 독립 raw P1/P0 미확인 경계는 숨기지 말고 기존 reference 호스트·publication→P2·media→P2 증거의 관계를 명시한다. 독립 앱 내부 P1 비교 PASS로 바꿔 표기하지 않는다. 이 접근 제한 때문에 제품 수정·주입·추가 시험을 무한 반복하지 않는다.
3. 필요한 경우 한 실행기/한 명령, 기존 A-T01 및 A04 반복, 추가 부하, 장기 측정, 새 후보, 제품 소스/시스템 설정 변경 금지. 정상 복구·native 7z -v400m·SHA256 및 결과 한영 등록. 실제 30초 A-T02의 원본 비교 판정을 요청한다. A06 진입 보류. 본 문서는 제품 수정 없이 미완료 PCM 비교만 해결하는 지시다.
