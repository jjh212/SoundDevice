# STEP08 — T01 공유 68f 직접 요청 실측 결과 및 다중 소스 종료 원인 보고
[English](T01_SHARED_68F_REQUEST_RESULT.md)

2026-12-13 KST. Run 20261213-192934_895d4482. [승인](T01_SHARED_68F_REQUEST_APPROVAL_KO.md) 2dd6ca4196515927718da6fed7653bf086771d89. 실행기 614c0f2613566788c03a5703a5740f72e807e759/blob 2f5ab49fe17c3d22d4c5d598b36506688483d741. 제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0, SYS 5E1EEF88CBF9CF3EFEB6C913E0CAC6CC96E4ED37701CE1F2B4EA3ADB3EDDF380 그대로. 관측기 EXE SHA256 0F3D2D726CF1A0454EC0F66329D8CDF8AA0566CFFBBCAA16A00E310D81D3D188. 제품 재빌드/재서명 없음.

## 1. 현장 절차 오류 — 설계자 정정 및 구현자 책임
설계자는 초기 약 10초간 YouTube 음성이 나오지 않았던 이유를 다음과 같이 정정했다. 구현자가 절차 설명을 누락했고, 안내는 YouTube 일시정지 상태로 대기하다가 재생 개시 메시지가 나오면 재생하라는 것이었으나 현장에서는 그 메시지가 없었다. 따라서 재생 개시 시점을 맞출 수 없었다. 이는 사용자 조작 오류나 사용자 지시 불이행으로 분류하지 않는다. 구현자의 절차 안내 및 메시지 전달/가시성 문제로 기록한다.
원본 SupervisorEvents.csv에는 관측 시작 QPC 212828530509 대비 30.0108889초에 OPERATOR_PHASE 2, PLAY YOUTUBE NOW 기록이 존재한다. 콘솔 로그에도 약 30.4초 상태 출력 전 해당 문자열이 있다. 그러나 로그 생성은 사용자가 필요한 시점에 화면에서 메시지를 실제로 확인했다는 증거가 아니다. 현장 증언을 삭제하거나 부정하지 않는다. 실제 재생 버튼 조작 시각과 메시지 미수신 원인은 직접 계측하지 않았으므로 미확정이다. 첫 요청 전 Chrome active=1은 가청 재생의 증거가 아니며 requester-first 조건은 미입증이다. 초기 무음 자체를 드라이버 결함 또는 사용자 잘못으로 판정하지 않는다. 향후 절차는 사용자 추가 부담 없이 실행 전 명확히 제시하고, 필요한 재생 개시 신호를 실제 인지 가능하게 전달해야 한다.

## 2. 실측 판정
48kHz 실제 공유 P1/P2 68f 가능성 확인. 두 요청 InitializeSharedAudioStream 및 Start/Stop S_OK, buffer148f. 전체 P01 FAIL_OR_UNPROVEN: 180초 완료, 104 epoch, 1 PASS, 103 실패 시도. 3회 ReasonMultipleSources 종료(1,8,66), 100회 ARM Win32=22. 4,074,544f 일치(480f drain 포함), 68f 구간 159,664f 일치. 전체 180초 무손실 판정 아님. T01 68f 규격 미달, T02 보류.
| 실제 P2 시간(초) | epoch | packet frames | 일치 frames | 결과 |
|---|---:|---:|---:|---|
|0.066–2.066|1|480|96480|reason10|
|7.586–10.911|8|68|159664|reason10|
|65.012–95.062|66|480|1442880|reason10|
|130.522–179.992|104|480|2375520|PASS|
첫 요청 Start 2.076638초/release65.002836초, 둘째 Start95.064857초/release130.001980초. 두 요청 전 Chrome active1. 181 current snapshots 중 105개68f, 76개480f. 68f 중 100개 Chrome/requester 모두 active, 5개 requester-only. epoch8의 4개 current 조회 모두 68f/Chrome0/requester1, P2 증가. 지속적 동시 68f 취득 입증 실패. 렌더 제출 3,020,176/1,677,028f, events44,412/24,661, timeout0. 두 release 직후/1초 후 current480f 및 실제 480f 재취득. P2 공백 5519.64/54100.4/35459.8ms, 가청 무음과 동일한 의미 아님.
epoch8: 2348 records, 159664f P1/P2 exact, 수정/누락/추가/metadata/sequence/ETW loss/B11/B13/B31=0. 평균 주기 P1 1.416806689ms/P2 1.416819131ms. >2T 각각0, jitter P99 .773633/.870633ms, max1.304533/1.374233ms, T12 P99 .4431/max .7865ms. 약 3.325초로 장기 안정성 입증 아님. terminal_ok=0, reason10이므로 P01 FAIL_OR_UNPROVEN 보존. 현장 측정기 판정 사용, 원본 ETL PCM 독립 재디코딩 미수행.

## 3. 원인 근거 및 후속 검토
PcmContract.h ReasonMultipleSources=10. PcmDelivery.cpp L317–323 ARM invalid-state 조건에 running>1 포함, L614–634 PcmStartSource running!=1 또는 기존 c->source 시 reason10, L771–779 live attach running!=1 거부. 명시적 reason10 3회, 반복 Win32=22, 요청 해제 후 회복은 기존 단일 소스 계약과의 충돌을 강하게 뒷받침한다. 100회 ARM의 개별 분기 및 각 ACX source 신원은 직접 계측하지 않아 단정하지 않는다. 공유 엔진 실제 68f 적용과 동시 취득 실패를 분리한다. 다음 검토는 실제 ACX source/mode/lifecycle/format/최종 믹서 PCM 경계 식별, 기존 독점/보호 규칙 보존. 보호 조건 단순 삭제, 임의 mixing/splitting, 상시 dummy requester 적용 금지. 제품 변경 없이 독립 검증 요청.

## 4. 자료·복구·압축
원본 .7z.001 39,770,705B SHA256 EDA7AF76AB3E8B5D9197B74C1FAB6D76C8E143A4B54E813DD3B90093A1545908; Review.zip 2,872,494B SHA256 5063E877A2C6719951582325293A41D38A4B2FD8EC04D0A5D22EF0BFF1D5DB5F; CaptureReview.zip 2,731,322B SHA256 82568E2D67663E987E27BC5D47548C4EA60B918CC18E5944BCD9675CFBE0A69D. 제출 세 파일 SHA256 일치, 현장 7-Zip26.04 test 성공, Review CRC 정상. 원본 내부 manifest 전수 독립 대조 및 전체 원본/바이너리 Git 전송은 미완료. 핵심 원본 4개는 제출 파일의 Git blob SHA 일치 확인 후 등록. 원음 및 환경정보 포함 압축은 공개 저장소에 올리지 않고 로컬 보존한다.
복구 144072/144072 PASS, FUNCTIONAL_CORE_PASS_ROUTING_DIFFERENCE_RECORDED, 저널 해제, default role/format 차이 기록, 재부팅 없음.
압축 지시 재확정: 모든 압축은 7-Zip 네이티브 -t7z. 구현자가 압축 프로그램만 맞추고 Review/CaptureReview를 ZIP으로 생성한 것은 요구 불일치. 커밋 0912719c893fea0b290b6b76ef37a93fc1d29b73에서 한영 헌법과 현행 실행기 세 개 수정. 이미 제출된 원본 보존, 재압축·재실험·재제출 불필요. 수정 압축 경로 실제 Windows 동작 미검증.
