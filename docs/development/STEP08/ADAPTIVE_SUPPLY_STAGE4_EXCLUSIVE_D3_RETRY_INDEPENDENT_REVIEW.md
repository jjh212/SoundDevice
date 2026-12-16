# STEP 08 WASAPI 독점 재실행 — 독립 판정과 구현지시서

실행 `Adaptive-Exclusive_20261216-183811_37d766f9`는 **HOLD / NOT_STARTED**다. 설치 후 활성화 전 D3 조회가 성공했고, `Devices=1, Online=0, Running=0, Active=0, LastGeneration=0, Revoked=0`을 반환했다. 단일 장치 조건은 통과했고 온라인 조건에서 차단됐다. 48 kHz/32f 30초 시험기가 호출되기 전이므로 실제 H/S, 후보 P01, 공급 간격·지터·종료 부채·자원 비용은 `NOT_MEASURED`다. [비공개 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/84cd6346dfbfca578de6bee755a02148a4412595/step08/adaptive-stage4/results/Adaptive-Exclusive_20261216-183811_37d766f9/307f71d13ee2c7fc) · [구현자 결과](https://github.com/jjh212/SoundDevice/blob/66e2596dafc984b030f0658e2abce2ac6f3a2d7c/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_EXCLUSIVE_D3_RETRY_RESULT_KO.md)

비공개 Git 게시 파일 4개와 아카이브 원자료 57개의 크기와 SHA-256을 독립 확인했다. 기존 SYS·INF·CAT 바인딩, 기본 출력 역할 및 포맷 일치와 활성 복구 저널 해제를 확인했다. 복구용 합성 시험은 144,072프레임 일치, 변형·누락·추가·시퀀스 오류 0 및 정상 종료를 기록했다. 실제 앱 라우팅과 독점 우선순위 복구 검증은 `PENDING`이다.

`Online=0`의 단일 표본으로는 최초 D0 진입 지연, D0 진입 후 이탈, 또는 상태 기록 경로의 이상을 구분할 수 없다. 제품은 D3 조회에 현재 기록된 온라인 값을 반환한다. 전원 상태가 갱신될 때 온라인 값이 바뀌며, 실제 D0 이탈 시 기존 점유 해제와 종료 처리가 적용된다. [D3 조회](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L618) · [전원 상태 갱신](https://github.com/jjh212/SoundDevice/blob/1882a64cc357c39b05aa04cc6e0fd31883b06577/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp#L873)

## 다음 구현 지시

1. 고정 후보와 기존 R3에서 장치 등록, D0 진입·이탈 콜백, D3 제어 장치 조회 및 엔드포인트 확인 순서를 대조한다. 기존 원격 기록으로 구분할 수 없는 원인을 표시하고, 필요한 경우 상태 전이와 동일 장치 신원·QPC를 빠짐없이 남기는 재생 전 진단 절차를 제시한다.
2. 준비 상태 대기나 일반적인 장치 활성화가 필요하다고 판단되면, 그 근거와 종료 조건, 점유·PCM·라우팅·복구에 미치는 영향을 먼저 검증한다. 기존 `Devices=1`, `Online=1`, 유휴·점유 조건을 보존한다. 동일 실행 명령 반복과 후보 정책 변경은 이번 지시 범위에서 제외한다.
3. 독립 검토에 필요한 소스 근거, 오프라인 확인 결과 및 필요한 최소 현장 진단 절차를 고정 Git 커밋으로 제출한다. 현장 재실행은 이번 판정에서 승인하지 않는다.

## English decision

`HOLD / NOT_STARTED`. The D3 read succeeded and returned one device with `Online=0` and no active or running streams. The 30-second trial was never called. Independently verified four published files, all 57 originals, the restored binding and settings, the synthetic recovery result, and the cleared journal. Real application routing and exclusive priority remain pending. Investigate the installation-to-D0 and D3 observation sequence before proposing another field run. Preserve the existing admission, ownership, and recovery rules.
