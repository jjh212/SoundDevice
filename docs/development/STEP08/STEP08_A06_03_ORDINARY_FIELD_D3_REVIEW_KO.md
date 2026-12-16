# STEP 08 일반 A06-03 D3 진입 독립 판정

실행 `A06-03_20261216-194009_04f44119`. **HOLD / NOT_STARTED.** 일반 후보의 서명 패키지가 설치됐고 바인딩 신원이 확인됐다. ASIO 등록 직전 D3 조회는 성공했으나 `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`이었다. 관문은 Online에서 거부했다. ASIO 등록과 후보 재생은 시작되지 않았고 실제 H/S 및 후보 공급·P01은 미측정이다. 이 표본에서 D0 전환 원인은 확정할 수 없다. [비공개 Full 및 상태](https://github.com/jjh212/SoundDevice-Evidence/tree/943938d8139c01df50303b3d6abbf030c0079e9b/step08/a06-03/results/A06-03_20261216-194009_04f44119/fd35e0eb6e5dcf6f)

비공개 원격의 Full 한 분할, SHA-256 목록, 원본 목록 CSV, 상태 JSON 네 파일의 길이와 SHA-256을 영수증과 독립 대조했다. Full 분할은 1,283,496바이트이며 SHA-256은 `C7D7A313DF7C5B294EF5CD698AF54960D8D227DC28CF55EFA676EE1BCEAFA64A`다. 이미 생성된 동일 해시의 아카이브에서 스냅샷·설치 신원·최종 바인딩·복구 결과를 표준 출력으로 확인했다.

기존 SYS·INF·CAT 바인딩과 기본 출력 역할·포맷이 복원됐고 활성 복구 저널은 해제됐다. 복구 검사의 합성 PCM은 P1/P2 144,072프레임 전량 일치, 시퀀스 오류 0, 정상 terminal이었다. 복구 후 실제 앱 라우팅과 독점 우선권은 별도 확인 대기다. 08.1의 후보 고정 PASS를 계승한다. [08.1 판정](https://github.com/jjh212/SoundDevice/blob/9d3da5ce86d257adcd78665d70bd4612cef3c76b/docs/development/STEP08/STEP08_1_ORDINARY_CANDIDATE_CLOSURE_KO.md)

현장 승인 범위는 이미 실행한 1회로 소진됐다. 후속 제출은 일반 R3 성공 이력의 엔드포인트 열기·주기 조회·해제 순서와 현재 일반 A06-03의 설치 직후 조회를 먼저 대조한다. 정확한 대상 엔드포인트에서 기존 관찰 동작을 재사용할 수 있는지 검토하고, 기존 장치 수/Online/유휴/점유 및 원복 조건과 후보 해시는 유지한다. ASIO 등록이나 재생 전의 조회·해제 순서와 결과를 남기고, 관문이 계속 거부되면 현장 재생을 진행하지 않는다. 변경이 필요하면 고정 diff·승인용 명령·무설치 검사 기록을 Git으로 제출한다. 다음 현장 실행에는 새 독립 판정이 필요하다. WAV 복사 경로는 운영 편의 사항이다.

## English summary

The ordinary candidate installed, but A06-03 stopped before ASIO registration and playback because D3 reported one device and zero online devices. The cause is undetermined. The original binding and synthetic recovery PCM check passed, and the active journal cleared. Candidate H/S and playback evidence are unmeasured. The approved one-run scope was used. A revised pinned command requires an independent decision before another field run.
