# SH03 48 kHz/32f 현장 독립 검증

## 판정

- 실행 `20261216-163802_4952f34d`는 종료 코드 0, 완료 1/1이다. 공유 이벤트, 실제 48 kHz float32 stereo, H=S=32f의 단일 30초 구간을 확인했다. 이 조건의 P01은 **PASS**다. ASIO, WASAPI 독점, 앱 공유, Windows 공유 모두 48 kHz 최소 32f, 주파수별 비례 증감, S=H를 적용한다. 완료된 시험과 승인 결과를 계승한다.
- 전달 경계 진단은 완료했다. P2에서만 2T를 초과한 348건 중 334건은 WDF 완료 호출 직전부터 사용자 IOCP 반환까지 구간의 시간 변화만으로 문턱 초과를 설명할 수 있다. 이 구간은 WDF 내부 처리와 사용자 스레드 반환을 함께 포함한다. 관측은 특정 구성 요소의 결함이나 개선 효과를 확정하기에 부족하다. 이번 진단에서 공급 정책 변경이나 동일 조건 재시험을 요구할 근거는 없다.
- 자동 복구는 **기본 기능 범위 PASS**다. 기존 설치 파일, 기본 장치 역할, 장치 포맷 및 복구 PCM을 확인했다. 복구 후 실제 앱 라우팅과 독점 우선순위는 미검증이며 STEP 08 잔여 검증 범위에 남는다.

## 독립 확인

- 승인 실행기 리비전 `3f4e302211f601fc32043eaa5bcfa4d8b8ad4ef0`, 스크립트 blob `5dcf241190c20ac961ff2620ab5ad653b1d2283e`, 제품 소스 `738b55692537c565b2b4f29f31c242e8235dc2e9`. 실제 빌드 소스 원본 62/62, 케이스 목록 137/137의 바이트 수 및 SHA-256을 확인했다. 케이스 완료 기록의 계약, 결과 및 파일 목록 해시가 각각 일치했다. 시험기 SHA-256은 `6ED92A4C9817A4B49ABC2D67A8942634421C88E399C343F89B8DDBA82363D8E1`이다.
- 진단 및 복구 패키지의 INF·SYS 카탈로그 멤버십을 SignTool로 다시 검증했다. 진단 설치 SYS/INF 해시 및 복구 후 SYS/INF 해시는 각각 쓰기 전 고정 패키지의 원본 파일에 일치했다. 활성 복구 저널은 종료 후 없었다.
- P1 ETL 이벤트의 PCM 헤더 및 payload를 P2 바이너리와 전수 대조했다. 수신 45,009레코드, 1,440,288프레임이 바이트 단위로 일치했다. 시퀀스, 프레임 및 ACX 패킷 연속성을 확인했다. B11/B13/B31이 없었고 정상 terminal state 5/reason 3, 수락과 게시 일치, 누락·보류·in-flight 0을 확인했다. 렌더의 QPC 관측창은 정확히 30초였으며 P2 관측 45,001레코드(1,440,032프레임)와 후속 drain 8레코드(256프레임)가 분리된다. 하위 수신기 보고의 `window_complete=0`은 정상 source transition으로 종료된 수신기 플래그이며, 상위 렌더의 30초 QPC 창과 별도로 기록한다.
- ETL 원본 마커와 P2 레코드로 관측창 45,001개를 전부 대응했다. 인접 쌍 45,000개에서 2T 초과는 P1 549, WDF 호출 직전 548, P2 850이었다. P2-only 348건은 호출 전에 이미 문턱을 넘은 2건, 호출 직전 이후 구간 변화만으로 설명되는 334건, 양 구간 변화가 결합한 12건이다. T/2 미만 간격은 P1 0, 호출 직전 0, P2 479였다. ETW 손실과 비정상 마커는 0으로 기록됐다.
- P1→WDF 호출 직전의 p50/p95/p99/max는 0.0034/0.0056/0.0077/0.0790 ms, 호출 직전→IOCP 반환은 0.0370/0.1026/0.2659/0.6705 ms, T12는 0.0411/0.1077/0.2700/0.6757 ms다. 마커 쓰기 비용 표본 44개의 p50과 max는 0.0008 및 0.0011 ms다. B67/B68의 내부 종료 debt는 0, peak는 26,174 hns(2.6174 ms)다. 일치하는 P0 경계가 없어 T01/T02는 미측정이다.
- 복구 PCM은 P1 ETL과 P2 바이너리에서 2,001레코드 및 144,072프레임을 독립 재대조했다. 세 기본 장치 역할 및 포맷 바이트가 시험 전과 일치했다.
- 콘솔에는 Full/Review 압축 검사 성공이 기록됐다. 제출 경로의 압축 볼륨과 해시 목록은 검증 환경에서 열 수 없어 전송본의 SHA-256과 압축 검사를 독립 재실행하지 못했다. 위 검증은 같은 실행 ID의 현장 원자료를 직접 사용했다. 전송본 무결성은 별도 미확인으로 기록한다.

| 원자료 | SHA-256 |
|---|---|
| 진단 P1.etl | `C526A87804A51ECE65F8E3669801DFC6EB437DCE6F9981844CACDF577333D7CE` |
| 진단 P2.bin | `4788F21722F9ABC4B6CD8D64F40610B417230A2AA5075CF35E46B8B76ACB2099` |
| 복구 P1.etl | `8879F54DA89421025912B47CBC5193ECD22D0D419E25C3BE52A3F28EA13AFD14` |
| 복구 P2.bin | `53749D6C76C25135BDFE8E6F9ED78D6E20BE316D24A641462854725BB2EA4A21` |
| RunStatus.json | `A4A9BBDA602D2E48CA59F3934C2106B273B702389BE4303D8335D35681412CC3` |

## English disposition

The single 48 kHz float32 stereo, H=S=32, 30-second field run passed P01. Direct comparison of the P1 ETL and P2 spool found 45,009 exact records and 1,440,288 exact frames with a clean terminal. Of 348 gaps longer than 2T only at P2, changes between the pre-WDF-call and post-IOCP-return timestamps alone account for 334 threshold crossings. The interval covers several components, so the run supports concluding diagnosis without a supply policy change. Core rollback passed, including byte-exact 144,072 frames, restored driver identity, default roles and format. Actual app routing after rollback, exclusive priority and T01/T02 were outside the verified results of this run. The original run tree was verified directly. The two transfer volumes were unavailable for an independent archive test.
