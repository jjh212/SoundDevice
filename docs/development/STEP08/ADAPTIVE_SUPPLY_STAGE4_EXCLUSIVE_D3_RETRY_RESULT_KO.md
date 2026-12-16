# STEP 08 Exclusive 재실행 — 설치 직후 D3 조회 결과

[English](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D3_RETRY_RESULT.md) | 한국어

승인된 단일 재실행 `Adaptive-Exclusive_20261216-183811_37d766f9`는 후보 설치 후 D3 온라인 관문에서 다시 중단됐다. 종료 코드는 1, 실행기 상태는 `NOT_STARTED`다. `PostInstallD3.json`에 조회 성공과 `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`이 남았다. 단일 장치 카운트는 충족했고 `Online=1` 조건이 충족되지 않았다. 이 기록만으로 온라인 상태가 바뀐 원인은 판정할 수 없다. [독립 승인과 고정 명령](https://github.com/jjh212/SoundDevice/blob/6d772858e34d533d7518578928e3cd15d3cb3f5d/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POST_INSTALL_D3_INDEPENDENT_APPROVAL.md) · [비공개 Full 증거](https://github.com/jjh212/SoundDevice-Evidence/tree/84cd6346dfbfca578de6bee755a02148a4412595/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-183811_37d766f9/307f71d13ee2c7fc)

| 항목 | 결과 |
|---|---|
| 측정 | 48 kHz/32f 요청을 예정한 30초 시험기는 호출되지 않았다. 실제 H/S, 후보 P01, 공급 간격·지터, 종료 부채와 자원 비용은 `NOT_MEASURED`. |
| 후보 설치 | 서명 SYS SHA-256 `940A831737F115BACD75DE247A794E4B97DA8AF5106D8CEDB3B7BA406D781582`. 후보 SYS·INF·CAT의 설치 신원 확인. |
| 원복 | 원래 바인딩, 기본 출력 역할 및 포맷 일치. 원복 합성 PCM 144,072프레임 전량 일치, 변형·누락·추가·순서 오류 0, 정상 terminal 및 저널 해제. 실제 앱 라우팅과 독점 우선순위 원복 검증은 `PENDING`. |
| 원격 검증 | 새 원격 체크아웃에서 Full 분할과 부속 파일 총 4개를 확인했다. 압축에서 추출한 목록 원본 57개를 길이 및 SHA-256으로 재검증했다. D3 SHA-256 `C61ED1387808726CEEACF3C1A0CBD87208AB50D23CDB888C1F0F92DAE21E4567`. |

[기계 판독 근거](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D3_RETRY_EVIDENCE.json)
