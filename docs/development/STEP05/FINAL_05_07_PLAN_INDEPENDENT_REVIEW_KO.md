# STEP05·06·07 최종 실험계획 독립 검증 — 보완 지시
[English](FINAL_05_07_PLAN_INDEPENDENT_REVIEW.md)

2026-12-11 KST. 대상 [제출 계획](https://github.com/jjh212/SoundDevice/blob/198aa6f681a892894514c4130f2fd44b71a8d581/docs/development/STEP05/FINAL_05_07_EXPERIMENT_PLAN_KO.md). [기존 통합 지시](INTEGRATED_05_07_KO.md), [05](DIRECTIVE_KO.md), [06](../STEP06/DIRECTIVE_KO.md), [07](../STEP07/DIRECTIVE_KO.md), [공개 계약](../STEP03/CONTRACT_KO.md), [04 잔여](../STEP04/FINAL_INDEPENDENT_REVIEW_KO.md), [헌법](../../../AGENTS_KO.md) 직접 대조. 한영 계획 의미 일치 확인. HQ04 8d6f91a1→준비 HEAD 4fade9e3 compare는 tester 1행 변경만 확인; 통합 제품 소스/빌드/실행 증거 아님.

## 판정
3단계 4모드 통합·실부하 설계 적합, 기존 A 및 C의 지속/부하 대응. 전체 완료 계획 HOLD: B 다포맷, C 수명주기/오류/해제, D 전수 판정 및 독립 원자료, 단계 진입 수치 확정 부족. 계획 보완 및 기술 선별/소스 준비 진행 승인; 현장 실행/최종 제품 승인 아님. 52/72/480/4800, 1ms FIX, 기존 정상 구현, 3단계 각180초 동일 빌드 구조 유지. 추가 프레임 탐색 및 STEP08 선행 금지.

## 필수 보완
F-01 STEP06/B: 실제 제품 요구와 포맷 목록 대조. 기존 우선 18조합: 44.1/48/88.2/96/176.4/192kHz × PCM16/PCM24-in-32 stereo(12), 48/96kHz × packed24/PCM32 integer/float32 stereo(6). 48k PCM16 baseline 재사용, 나머지 17조합 각3초(실제 동일 최종 빌드 유효 증거 대체 허용). 추가 필요 포맷만 포함, 미지원/미검증 분리, 필요 지원 미충족 HOLD. 실제 rate/container/valid bits/channels/block align/encoding/metadata 및 P1/P2 전수 byte/seq/연속성, 지연/자원 기록. 목표 시간 기반 모드 매핑, 정수/실제 협상/오차 정책, 모드 변경 새 epoch, 선택된 실제 포맷·패킷 증거. 모드×포맷 모든 조합을 무조건 반복하지 말고 공통 경로 동등성 및 경계 조건을 매핑; 보장 범위에 필요한 대표/최대용량/저지연 경계 실제 시험, 미확인 조합 PASS 금지.

F-02 용량/공개 계약: 19200B는 48k PCM16 stereo 4800 한정 연구 cap. 192k 32bit stereo 100ms 예시 153600B payload, 96B header, 8 credits 1229568B retained. 실제 협상 packet*blockAlign, overflow/MDL/pool/credit 상한/사전 할당, 정확한 GET_CAPS/RECEIVE 크기 및 소비자 호환성을 동일 산출물에서 검증. 기존 ABI v1 레이아웃 유지, cap 초과 명시 거부/FAULT, 임의 분할/절단/RT allocation 금지. 용량 계약 변경 근거 및 비용, 승인 필요한 설계 변경 별도. 포맷 구현/용량 변경은 동결 전 포함; 뒤늦은 변경으로 3단계 재실행 유발 금지.

F-03 STEP07/C: 정상 시작/중지/재개 3회 및 새 핸들/epoch/seq0, full/partial/zero EOS 각 정확한 유효 bytes·단일 EOS·terminal, STOP/drain, cancel/credit 고갈·잘못된 요청·해제/close·복구·안전한 장치 전원/제거 경계. 정확 prefix 및 명시 state/reason, 단일 완료/잔여0/재연결 검증; 의도적 fault는 정상 fault0 gate와 구분. 기존 수명주기 경합/경계 시험 증거 유효성 우선, 동일 최종 소스/경로 근거 없으면 필요한 짧은 시험만. wrap 기존 코드/증거 우선, 장시간 wrap 시험 금지. D-STEP04-09 branch13 간헐 fault(원인/재현·수정 근거, 성공만으로 종결 금지), D-STEP04-02/03 전원/종료 경쟁, D-STEP02-01 EOS/전환 개별 판정. 안전상 불가 시 HOLD, 보안 우회 금지.

F-04 STEP05/A/C: 성능 gate 사전 확정. Ultra/Low Latency 기존 T01/T02 목표 유지, 공통 T12 .10/.50/1.0ms 및 jitter P99/max .6/1.0ms 기존 기준 유지·판정. Media/HQ T01 및 T02 모두 기존 절대 지연 목표와 구조적 충돌; 명목 2T는 예상값일 뿐 실측 아님. 검증자 제안 비교 기준: 기존 72f 3ms 명목 2T 대비 여유를 재사용하여 Media/HQ T01 2T+(.1/.5/1.1)ms, T02 2T+(.2/1.0/2.1)ms (P50/P99/max). 이는 제안이며 기존 목표 대체 승인 아님. 실제 모드별 허용 지연/클럭 오차·drift/phase 안정 기준 및 부하 성능 악화 판정 기준을 기존 실측 근거로 사전에 명시. 목표 미달 시 원인·영향·개선 실익 평가, 지향값 미달을 자동 PASS 금지. 변경 승인 필요 시 명시. CPU time(0 delta는 미관측), WS/private, 가능한 kernel pool/MDL, RT copy1/동적할당·파일I/O·소비자대기0 소스 및 측정 증거, 수명주기 자원 회수/누수 검증. 1단계 반복은 구체적 실패/개선 가설과 종료판정만; 목적함수 충족 시 추가 반복 금지. 단계별 자체 gate는 자동화, 독립 통합 승인 1회, 필수 실패 stop. 실제 DSD512 출력/동시구간/별도 장치 증거 보존. 기존 36분은 신호시간만, 일정 상한 변경하지 않음.

F-05 STEP05/06/07 D: 최종 동일 source/binary/runner identity, A/B/C 세부 요구↔시험 ID↔raw evidence↔결과/잔여 전수 대응표, 실제 P0/P1/P2 전수 비교 및 독립 P1 ETL/P2 재현 접근 경로, 원자료 SHA/manifest 보존. 이전 원자료 접근 HOLD는 근거 없이 해소 금지, 기존 유효 증거 재사용. 제품 사용 경로의 일반 앱 공유/독점 호환성(YouTube 공유, YouTube+게임, 타 DAC 독점 노이즈 포함)은 STEP08, 실제 엔진 DSP 및 DAC 물리 성능은 범위 밖. 기본 스트림 수명주기는 STEP07이며 STEP08로 이관 금지. STEP08 착수는 독립 검증자 최종 판단.

## 구현자 제출
위 5건을 현 계획과 한 개 통합 실행 체계에 반영하고 한영 수정 계획·기술 선별표·소스 변경 범위·기존 증거 재사용 목록·사전 합격 기준을 제출. 3단계 장기 부하 실험 유지, B/C 짧은 시험을 동결 산출물에 묶어 추가 빌드/설치 및 사용자 개입 최소화. 보완 없는 현장 실행 보류. 검증자는 제품 코드/빌드/현장 시험 변경하지 않음.
