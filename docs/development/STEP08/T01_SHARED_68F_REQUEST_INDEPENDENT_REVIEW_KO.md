# STEP08 — T01 공유 68f 직접 요청 독립 검증 및 다중 소스 경계 정합화 지시
[English](T01_SHARED_68F_REQUEST_INDEPENDENT_REVIEW.md)

2026-12-13 KST. 인수 HEAD 5dc2f9b5bc1bb45827d79b2f9a543e1bf5d4c0bb. [실측 보고](T01_SHARED_68F_REQUEST_RESULT_KO.md), [승인](T01_SHARED_68F_REQUEST_APPROVAL_KO.md).

## 판정
48kHz 공유 68f 실제 취득/공급 가능성 실증. 전체 T01 FAIL_OR_UNPROVEN, T02 보류. 기존 68f 규격과 1ms 선언 유지. 단일 소스 제한과 공유 운용 충돌 원인 분리 및 최소 해결 경로 검토 승인. 상시 저지연 requester 제품 채택은 미승인.

## 독립 확인
Run 20261213-192934_895d4482의 original/Results.txt, original/epoch_8/Results.txt, derived/ActiveEpochSummary.csv 직접 확인: DEADLINE 180000ms, 104 epoch, 1 PASS, 103 실패. epoch8 68f/159664 matched frames/2348 records, 수정·누락·추가·metadata·sequence·ETW loss·B11/13/31=0, terminal_ok=0 reason10. P2 span3325.27ms. 활성 4 epoch 일치 frames 합4074544, 나머지 480f. 보고된 P1/P2 평균 1.416806689/1.416819131ms 및 >2T 0은 68f 짧은 관측 구간에 한정. 지속 동시 68f 및 전체 P01은 미입증. 181 snapshot 중105개68f, 요청 해제 후480f 복귀, 두 요청 S_OK는 구현자 보고에 근거. 100회 ARM Win32=22의 개별 실패 분기는 미확정.
제품 1b54d5327a48c39e5bd0917b99e281bb69a4e7d0의 PcmDelivery.cpp blob 2615912b574862d2082bb6528c4222766fe7137d 직접 확인: L317–323 entry->running>1 ARM 거부; L614–634 running!=1 또는 c->source 존재 시 ReasonMultipleSources; L771–795 live attach running!=1 종료. 다중 소스 충돌 기전 확인. 개별 ACX 스트림 역할 및 final mixed PCM 경계는 미식별. 앱 active session count는 ACX source count/믹스 소유권과 동일하지 않다.

## 목적함수 및 책임 경계 명확화
**공유모드에서 Windows Audio Engine이 믹싱을 완료한 최종 PCM만 취득하여 68f 기준으로 무손실 공급한다.** 개별 앱 수, 앱별 소스 관리, 믹싱, 공유 포맷 변환은 Windows 책임이다. Sound Device에 앱별 소스 관리·자체 믹서·앱별 PCM 취득 기능을 구현하지 않는다. 앱 수를 이유로 정상적인 공유 최종 PCM 취득을 중단하지 않는다. 아래 ACX source 식별은 최종 PCM 취득 경계와 기존 ReasonMultipleSources 오판 원인을 확인하는 데 필요한 최소 원인 조사이며 다중 소스 관리 기능 개발 지시가 아니다. 독점 점유 및 보호 콘텐츠 규범, 단일 소비자 계약은 유지한다.

## 계속 작업
1. 기존 코드/실측 증거 우선 활용: ACX render source별 신원, processing mode, format/packet size, RUN/STOP, 동시 overlap, 실제 P1 payload 및 protection 상태와 Windows engine period의 관계를 식별한다. RAW/DEFAULT를 shared/exclusive로 단정하지 않는다. 부족한 증거만 최소 진단 추가. 여러 앱이 공유하는 정상 최종 믹서 PCM과 별개 raw/processing path 또는 lifecycle 중첩을 구분한다.
2. 정상 공유 최종 PCM을 단일 소비 계약으로 정확히 공급하는 해결안을 도출한다. 단일 소비자 보호, 독점 점유, 보호 콘텐츠, 소스 세대/수명주기 및 기존 P01 성공 경로 유지. 단순 running count 제한 삭제, 임의 첫/마지막 소스 선택, 중복 PCM 연결, 임의 mixing/splitting, OS 강제 설정 금지. 최종 믹서 경계를 증명할 수 없다면 제약 및 지원 가능한 구조를 보고한다.
3. 실제 원인이 확인되어 필요한 최소 제품 수정만 후보로 제안/수행한다. 기존 독점 성공 경로와 실제 공유 PCM 정확성, 동시 공유/전환 정상 복귀, 실제 68f P1/P2를 확인한다. 기존 180초 관측 구조 및 P01~P06/전환/팝틱 계측 재사용. 불필요한 반복이나 신규 수치 기준 금지. 48kHz에서 안정화 후 8rate 시간 매핑 적용 검토. 별도 상시 requester의 설계 채택은 설계자 결정 필요. 실제 실험에 사용한 PCM과 제품 최종 출력 구분, 무단 dummy stream 금지.
4. 이전 현장 안내 누락은 구현자 책임으로 기록 유지. 사용자 조작 잘못으로 재분류 금지. 실행 전 절차 명확히 제공, 필요한 안내는 실제 사용자 인지 가능한 방식으로 구현. 7-Zip 네이티브 -t7z 확정 규정 준수. 기존 결과 재압축/재실험 요구 없음.

## 한계 및 제출
등록된 핵심 원본 텍스트/파생 CSV와 위 제품 소스를 직접 대조했다. 전체 원본 7z, ETL/PCM 및 raw API/시각 증거를 이번 독립 검토에서 재검증하지 않았다. 제품 소스 변경이나 새 실측 없음. 원인/해결 경로 및 필요 최소 수정·실측 결과를 한영 GitHub 보고서와 고정 링크로 제출한다. T02~T08 범위 보존.
