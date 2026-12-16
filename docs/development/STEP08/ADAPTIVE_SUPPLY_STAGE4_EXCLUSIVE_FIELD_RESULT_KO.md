# STEP 08 첫 Exclusive 현장 실행 결과

[English](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_FIELD_RESULT.md) | 한국어

실행 `Adaptive-Exclusive_20261216-181908_8da31d94`는 후보 서명·카탈로그 검사와 설치 신원 대조를 완료했다. 실행기는 재생 전 `D3 sole online device unavailable`에서 중단하고 종료 코드 1, `NOT_STARTED`를 기록했다. 48 kHz/32f 요청을 예정했던 30초 시험기는 호출되지 않았다. [승인 명령](https://github.com/jjh212/SoundDevice/blob/e12f532d5d97d3342225b61c33274e9b2bc2e0b1/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_REMOTE_P01_INDEPENDENT_APPROVAL.md#승인-명령) · [비공개 현장 Full 증거](https://github.com/jjh212/SoundDevice-Evidence/tree/16f06941810141c54679bb840bf310c513368326/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-181908_8da31d94/3f6e5a5a778f52a6)

| 항목 | 확인 결과 |
|---|---|
| 후보 | 제품 소스 `1882a64cc357c39b05aa04cc6e0fd31883b06577`. 설치된 서명 SYS SHA-256 `940A831737F115BACD75DE247A794E4B97DA8AF5106D8CEDB3B7BA406D781582`. SYS·INF·CAT이 서명 후보와 일치. |
| P01 및 공급 안정성 | 실제 H·S, 전체 PCM, 공급률·간격·지터, 종료 부채와 자원 비용은 `NOT_MEASURED`. 기준 R3의 48 kHz/32f P01 PASS와 1,440,128 일치 프레임은 기존 근거다. |
| 복구 | 기존 SYS·INF·CAT, 기본 출력 역할 및 포맷 일치. 복구용 합성 PCM의 P1/P2 144,072프레임 전량 일치, 변형·누락·추가·시퀀스 오류 0, 정상 terminal 확인. 복구 저널 해제. |
| 복구 후 앱 검증 | 실제 앱 라우팅 및 독점 우선순위는 `PENDING`. |
| 원격 | Full 1개 분할의 크기 1,272,065바이트, SHA-256 `89B1300FC2723BB386FB6E137A4D9180836AB12CE85B0F5D65893D6B0149A404`. 새 원격 체크아웃에서 부속 3개와 게시 영수증을 확인했고, 추출 원본 63개를 목록의 크기·SHA-256과 대조했다. |

[R3 고정 대조 자료](https://github.com/jjh212/SoundDevice/blob/a47735d6dfb3f03d37f326a0b0dd13b50e04efe9/docs/development/ASIO/A06_02_R3_H32_FIELD_REVIEW_REQUEST_KO.md)

실행기 오류는 D3 조회가 요구하는 `Devices=1`, `Online=1` 중 적어도 하나가 충족되지 않았음을 뜻한다. 이 실행기는 두 값을 별도로 보존하지 않아 어느 항목이 실패했는지는 확인할 수 없다. 제품 소스에서 `Online`은 장치 전원 상태에 따라 갱신되므로 유휴 전원 상태도 가능한 설명이다. 다음 실행 승인 전에 실패한 D3 조회의 장치 수, 온라인·실행 상태와 소유권 상태를 남겨 차단 원인을 구분할 필요가 있다. 이번 승인 범위 안에서 후속 현장 실행은 하지 않았다. [실행기 관문](https://github.com/jjh212/SoundDevice/blob/a7b9cd94797b857e486382e5a3f73cc8005caac9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L67) · [D3 조회 원본](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L618) · [전원 상태 처리](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L873)
