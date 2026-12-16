# STEP 08 첫 WASAPI 독점 현장 실행 — 독립 판정 및 구현지시서

[English](ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_FIELD_INDEPENDENT_REVIEW.md) | 한국어

실행 `Adaptive-Exclusive_20261216-181908_8da31d94`의 판정은 **HOLD — NOT_STARTED**다. 후보 설치 신원 확인 뒤 D3 관문에서 멈췄다. 48 kHz/32f 30초 시험 호출 전이므로 후보 P01, 실제 H/S, 공급 안정성, 종료 부채 및 자원 비용은 모두 `NOT_MEASURED`다. 기존 R3 판정은 해당 실행의 증거로 계승한다. [고정 실행 순서](https://github.com/jjh212/SoundDevice/blob/a7b9cd94797b857e486382e5a3f73cc8005caac9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L771) · [현장 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/16f06941810141c54679bb840bf310c513368326/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-181908_8da31d94/3f6e5a5a778f52a6)

`D3 sole online device unavailable`는 `Devices != 1` 또는 `Online != 1`을 뜻한다. 조회값 자체가 보존되지 않아 어느 조건이 실패했는지는 미확인이다. 드라이버 전원 전이에 따라 Online 상태가 바뀔 수 있으나, 이번 실행의 전원 원인은 입증되지 않았다. [검사 조건](https://github.com/jjh212/SoundDevice/blob/a7b9cd94797b857e486382e5a3f73cc8005caac9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L70) · [드라이버 전원 상태 처리](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L873)

비공개 Git의 게시 영수증에 기록된 4개 파일과 압축에서 추출한 원자료 63개를 길이와 SHA-256으로 독립 대조했다. 초기 바인딩과 최종 바인딩의 SYS·INF·CAT, 기본 출력 역할 및 포맷이 원복 기록에서 일치하며, 활성 복구 저널은 해제됐다. 원복용 합성 시험 결과에는 144,072프레임 전량 일치, 변형·누락·추가·시퀀스 오류 0, 정상 종료가 기록됐다. 실제 앱 라우팅·독점 우선순위 복구 검증은 `PENDING`이다.

## 다음 구현 지시

1. 실행기에서 설치 후 D3 조회 결과를 **검사로 거부하기 전에** 기록한다. 단계와 QPC, 장치 수, 온라인·실행 상태, 활성 소유권·해제 상태를 남긴다. 조회 자체 실패는 오류 코드나 오류 내용과 함께 구분한다. 실패 기록이 복구 후 Full 원격 증거에 포함되는지 확인한다.
2. 장치 수 불일치, 온라인 불일치, 조회 자체 오류가 구분되는지 오프라인에서 확인한다. 정상 조건과 미활성 상태에서의 복구 흐름도 확인한다. 실제 조회값 없이 전원 문제를 단정하거나 D3 점유 검사, 기존 서명·설치 검증, 복구 확인을 완화하지 않는다.
3. 구현·자체검수 완료 뒤 원격 고정 커밋, 실제 diff 및 검증 증거를 검증자 채팅으로 제출한다. 이번 지시는 진단 보강 범위다. 현장 재실행은 수정본 독립 검토 뒤 판정한다.
