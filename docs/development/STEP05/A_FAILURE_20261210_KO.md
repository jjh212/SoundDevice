# STEP05·06·07 A 기준 시험 — 공급 중단 재현 (2026-12-10)
[English](A_FAILURE_20261210.md) | 한국어

## 신원
실행 스크립트 6e88c6052fbc0160800cbb311612aa892a598cb4, 시험기 소스 d65c0cb52b058b5cc69f016a49481abc200d59cf, 유지 설치 제품 f766e19df9a11219de8543c4594bd9d0513e76e5. 원본 STEP05_07_A_20261210-225739_a9c65f75.zip SHA256 A85F03053B63F462122902A027AB8EF5923AFAFBDC5A36F5010430457BF6D532. 원본 manifest 29/29 크기 및 SHA256 확인. 실행 전후 SYS/INF 동일, 서비스 Running. 시험기 컴파일 성공; 드라이버 재빌드/재설치 없음.

## 실제 결과
48kHz PCM16 stereo, 독점/event, 72 frames, 합성 신호 60초 목표, load_threads=0, 타 오디오 종료 확인 조건. 7966 records, P1/P2 각각 573552 frames 전수 일치 (약 11.949초 분량), 0 변형/metadata/sequence/ETW loss, 독립 P2.bin 토큰 파싱 573552/573552 일치. 실행 미완결 FAIL, terminal state/reason=6/6, fault packet=7967, pending/inflight=0. 전체 7968 submissions(573696 frames); 144 frames의 마지막 제출은 P1/P2 성공 범위 밖. 누락 0 카운터는 취득 prefix 한정. ETL 별도 재디코드 없음.

## 최초 실패
Boundary seq25 branch13: raw=7967,current=next=7966, running=1, slot_index=1, slot_valid=1, slot_packet=7967, NTSTATUS=3221225532 (STATUS_DATA_OVERRUN), accepted_records=7966, qpc=174832406026(10MHz). 이전 STEP04 22:11 실행의 동일 branch13/6/6 재현. 마지막 P1 시각 174832376483,174832404487,174832404805: 간격 2.8004ms,0.0318ms. 마지막 두 P0 제출 174832405347,174832405919: 0.0572ms 간격. 콜백 원시 번호 중복 판정은 확인; 실제 동일 세대 중복인지 별개 세대 통지인지, 그 원인 및 안전한 수정은 미확정. 성공 경로의 임의 재매핑/중복 무시 금지.

설계자 관측: 유튜브가 원인이 아닐 수 있음. 실제 유튜브 없이 독점 단독 시험에서도 공급 중단 재현. 유튜브 취득 실패 및 타 DAC 노이즈가 같은 원인인지는 미확정, STEP08 별도 과제 유지. A FAIL, D-STEP04-09 OPEN, STEP07 안정성 귀속. 첫 필수 gate 정지, 소스 수정/재빌드/재시험 없음. B/C 대기. 원본 ZIP은 제공 원본 보존, 공개 저장소에는 호스트 식별정보 포함 원본 전체 미등록.
