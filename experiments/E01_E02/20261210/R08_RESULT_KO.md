# R08 결과 — 제출/타이머 이중 관측 (2026-12-10 KST)

[English](R08_RESULT.md) | 한국어 | [계획](R08_DUAL_OBSERVATION_KO.md)

## 절대상수 및 판정
49 frames, 48 kHz PCM16 stereo, WASAPI 독점 event-driven, 10초 1회. 기존 타이머 478530/480000 일치, 1470 위치 불일치(30×49), FAIL. 제출 경로도 중복 및 승인 거부로 FAIL. 진단 실행 자체는 완료(TEST_EXIT=0), 제품 PASS 아님. 60초 미실행. 기존 67 frames 60초 PASS 보존.

## 관측
[Results CSV](R08_results.csv), [콘솔 핵심 관측 원문 발췌](R08_observations.txt). 19595 관측(제출 9798, 타이머 9797); 실제 2패킷 조건 불일치 0, trace lost/malformed/seq gaps/timer unlink 0. 신호 패킷 기대 9796, 승인 관측 9790, 고유 승인 ID 9759, 중복 31, 거부 6, 기대 ID 중 승인 고유 관측 없음 37. 타이머의 불일치 30개 ID 전부 대응 제출 사본 또는 거부 기록 없음. 제출 관측 불일치 1519 frames, 일치 합계 478187. **제출 matched_frames는 중복 관측도 합산하는 분석기 구현이므로 고유 프레임 정확도/누락률로 나누어 해석하지 않는다.** submitExact는 동일 ID의 마지막 관측으로 덮어쓰므로 전체 이력을 보존한 상세 CSV 분석 필요. 거부 상태의 세부 코드와 중복·건너뛴 ID의 시간순 발생 원인은 미확정. 제출 QPC와 사용자 ReleaseBuffer QPC의 ID 기반 연결은 번호 불일치에 의해 교란될 수 있음; 음수 최솟값은 실제 음수 지연이 아님.

## 지터와 후속 조치
제출 관측 P99 절대 명목 주기 편차 0.918333ms, 타이머 0.644367ms, 타이머 최대 공백 2.0149ms. 즉시 취득 경로만 추가하는 것은 문제 해결로 입증되지 않음. 재생 완료 통지에 따라 OS 제출 번호가 건너뛸 수 있고 거부는 glitch 조건이라는 [공식 계약](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet)을 유지한다. 현재 증거로 ACX 프레임워크 자체 결함, OS 자체 결함 또는 타이머 원인을 확정하지 않음. 다음은 기존 dual_packets.csv 및 submissions.csv의 QPC, packet/current_before/status/slot/glitch_adjust_hns 대조. 재생 번호 재정의, 거부 무조건 승인, PCM 보간·무음 삽입, 임의 추가 프라이밍으로 PASS 만들지 않음. 실제 아날로그 팝·DAC 클럭 지터 미측정.

## 실행 및 한계
E02_DualObservation_20261210-044758/PCM_R08_DualObservation. E02 증분 빌드/SYS·CAT 시험 서명/설치·구동/시험기 컴파일 성공, DriverVer 12/10/2026 4.48.4.209. 이전 1ms E02 패키지 재설치 및 구동 확인, 67프레임 재측정 없음. 원본 소스 복원, E01/부트/레지스트리/타이머 정책/보안 변경 없음. 스크립트 SHA-256은 계획과 일치(b23af70983b096ff65fc9f6d92c691aba6f4c68b6501a92d18ab5224c30b6cce). 실제 ETL, 상세 CSV, 패치, 빌드 전문 및 패키지 해시는 로컬에 남아 미입수. 콘솔 보고 기반, 독립 검증 승인 아님.
