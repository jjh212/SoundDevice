# 일반 A06-03 재실행 독립 판정

실행 `A06-03_20261216-195417_650f8656`. **재생 미측정, 원복 HOLD.** 대상 엔드포인트 주기 조회는 성공했다. 기본 100,000·최소 5,215 단위(100ns)였고 첫 D3 조회는 Devices=1, Online=1, Running=0, Active=0, LastGeneration=0, Revoked=0이었다. ASIO 임시 등록과 앱 재생 대기 단계에 진입했다. 이후 D3 조회의 단일 온라인 조건이 거부됐고, 활성화 이후 기존 원복 관문도 소유권 확인 불가로 중단했다. 실패한 조회의 개별값은 첫 스냅샷에서 추론하지 않는다. 관찰기의 세션 0, 프레임 0, 정상 관측 미완료와 활성 복구 저널을 확인했다. 호스트 H/S와 후보 P01은 미측정이다. [비공개 Full 및 게시 영수증](https://github.com/jjh212/SoundDevice-Evidence/tree/d6b1f1b7554cb5fd7a7a1e40d3eaee0da3a31095/step08/a06-03/results/A06-03_20261216-195417_650f8656/107b3d7ebc86c1fd)

원격 Full 분할 1개와 부속 3개를 독립 재해시했다. 기존 아카이브가 원격과 같은 해시임을 확인한 뒤 필요한 원자료를 표준 출력으로 조회했다. 현장 호스트에 해당 실행의 활성 복구 저널이 남아 있었고 푸바와 대상 관찰 프로세스는 확인되지 않았다. 별도 읽기 전용 현행 D3 조회는 접근 거부로 상태를 확인하지 못했다. 이후 복구 완료는 아직 확인되지 않았다.

설계자가 보고한 1,536,000 Hz 요청 오류 후 푸바의 DSP를 제거했다. 실행기에서 확인된 후속 D3 거부와의 인과관계는 입증되지 않았다. 복구 전에는 새 시험을 시작하지 않는다. 기존 고정 일반 A06-03 실행기의 `-OrdinaryA0603 -FieldCase Recover` 경로만 사용하고, 계속 소유권을 확인할 수 없으면 활성 저널과 임시 등록을 보존해 원인을 검토한다. [기존 단일 승인](https://github.com/jjh212/SoundDevice/blob/3d382bc09f9878b1819a8c0abfa7d81f510453b1/docs/development/STEP08/STEP08_A06_03_ORDINARY_ENDPOINT_PERIOD_RETRY_APPROVAL_KO.md)

## English summary

The new endpoint period query passed and initial D3 admission was online. ASIO was temporarily registered, but the later wait lost the online admission condition and no ASIO PCM session was observed. Rollback was held because post-activation ownership could not be confirmed. The original journal remains active. Use the pinned recovery path before any further test.
