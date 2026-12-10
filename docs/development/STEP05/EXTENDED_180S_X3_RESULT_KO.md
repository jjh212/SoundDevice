# STEP05·06·07 — 180초×3 실험 평가
[English](EXTENDED_180S_X3_RESULT.md) | 한국어

실행 d318888af86c310d47290ca25ccac1864da75fa8, 진단 드라이버 9fd10704f749fee5e14b91232870f0480dc52b11, 시험기 241fe91821a18ed6faa343e1fef3d0c042f81751. ZIP STEP07_180s_x3_20261210-233515_af57a17a.zip SHA256 90F47B57E165E4F8FF31E31DBA51DB89E67A52A644EB91D6FF615CB9B6A4D243; 82/82 manifest 전수 검증. 원본 공개 미등록(호스트 식별정보). 48k PCM16 stereo exclusive/event, 72 frames, 무부하, 타 오디오 종료 확인, 균형 전원, i9-10900K 20 logical processors. 드라이버 재빌드·재서명 없음, 기존 패키지 복구 및 현재 live endpoint 확인 성공, EXIT=0.

## STEP05
3/3 정상, 각 120001 records 8640072 frames, 총 360003 records 25920216 frames(216 zero-tail 포함), P1/P2 비교 100%, P2.bin 별도 원본 토큰 전수 비교 0 오류. P1 ETL 독립 디코드 미수행. 각 terminal 5/3, pending/inflight=0, ETW loss/metadata/sequence/변형/누락/추가/중복/역순=0. P1/P0 gap<0.1ms 0회, branch13 0. 초기 24 rows 각 8 slot observations 모두 72/72, steady-state 진단 history는 오류 없으면 미출력. [실측 분포](evidence/EXTENDED_180S_X3_distributions.csv), [자원/초과횟수](evidence/EXTENDED_180S_X3_resources.csv). 동일 QPC 10MHz, 120000 실제 신호 P0 제출을 first_frame으로 대응, tail 제외 T01/T02, T12 모든 records. P50 median, P95/P99 sorted floor(n*p) index, 지터 abs(gap-1.5ms).
T01 P50/P99/MAX 및 P1 jitter P99/MAX 3/3 목표 충족. T12 P50/P99, T02 P50/P99 3/3 목표 충족; T12 MAX 2.8202/7.3127ms 및 T02 MAX 5.8686/10.3385ms로 2·3차 목표 초과. T12>1ms 0/3/5 records, T02>5.1ms 0/1/4. P2 지터 MAX 1.2304/2.8021/7.2968ms, R20 공식 목표 경계 P1과 구분. 최대 T12 각 30.213/31.448/30.447초에 발생; 3차 records 20298~20302에서 P1 정상 간격, P2 관측 지연 후 밀착 관측. 스케줄링/완료 경로 지연 구분 원인 미확정. 시험기 CPU core-normalized 7.44/5.09/5.38%, peak WS 57.34/57.35/57.36MiB, private max 48.70/48.71/48.72MiB. 테스트 버퍼 포함; 드라이버 단독 및 커널 자원 비용, 누수 판정 HOLD. 동등 제품 baseline 부족. 진단 패키지 결과만 해당, 원래 제품 A 실패 유지. STEP05 성능 초과/자원 검증 잔여 HOLD.

## STEP06
48k PCM16 stereo 실제 정확성/연속성 진단 PASS. 원래 RenderCircuit에 등록된 44.1k PCM16은 실제 시험 미실시. 우선 목표의 나머지 88.2/96/176.4/192k PCM16, 6개 rate PCM24-in-32 및 48/96k packed24/PCM32/float32는 현재 등록되지 않아 구현 및 실제 시험 미완. 전체 18 우선 조합 중 1개 실제 실증, 1개 등록 미실증, 16개 미등록(독점 원본 native 협상 기준). STEP06 HOLD.

## STEP07
540초 정상 단독 지속 재생 3/3, 서로 분리된 시작/종료 및 새 세션 3/3, 기존 드라이버/현재 표시명 복구 확인. RUN 중 pause/resume, 실제 부하, EOS partial/zero, credit/cancel, power/release/recovery는 미검증. branch13 재현 없음은 해결 증거 아님; A 원래 제품 FAIL, D-STEP04-09 OPEN. 디지털 취득/전달 무결성은 시험 PCM으로 확인, 아날로그 팝노이즈 판정 없음. STEP07 HOLD.
설계자 요청의 YouTube 타 DAC 동시 재생 시험은 위 3/3 정확성·연속성 gate 통과에 따라 다음 비교 조건으로 진행 가능; 성능 초과는 별도 유지. 이번 실행 YouTube 미실시, 원인 인과 미확정. 일반 STEP08 착수 또는 통합 승인 아님. 기존 제품/성공 스크립트 변경 없음.
