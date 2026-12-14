# ASIO A01 — 독립 설계 검증 및 설계자 결정 요청
[English](A01_INDEPENDENT_REVIEW.md)

2026-12-14 KST. 검증 대상 [A01 제출](https://github.com/jjh212/SoundDevice/blob/01bdbfa11ca27e4053ba9725b62816cab05fcbe5/docs/development/ASIO/A01_DESIGN_REVIEW_KO.md). 판정: 기술 설계 검토 PASS, A01 최종 승인 및 A02 착수 HOLD(설계자 결정 및 SDK 권리 확인). 제품/ABI 변경 없음. 성능 PASS 아님.

## 독립 확인
- 인수 82a076d12947912161bd80d5f3648ccc6755dbe0 대비 제출 커밋의 compare 결과: 한영 A01_DESIGN_REVIEW 문서 두 개 추가뿐. 제품 변경 없음. WASAPI T01/T02 정상 공급 승인 및 OPEN 계승.
- 제출 tree에서 PcmContract.h 4635c4f17110a094595bc2a0a93dab2aa759f5d4, Common/PcmDelivery.h 5a905d6262b23f082433ef73bc3e45f246f1e5fd, .cpp 1212ba84d60d8a82a8c137ba5d6aecb909b4e87d, consumer/PcmClient.h 8e7d63e925fd5ff3182d1eac1ce1dff2a18538ed, 측정기 두 blob이 제출과 일치. PcmContract Record 96B 및 acx_packet, PcmClient::deliver 연속성 확인. PcmStartSource(void)는 running 증가 후 소비 session fault를 내며 실제 소스 개설을 거부하지 않는다. ASIO generation 위조나 기존 gate 재사용만으로 교차 점유 보장 불가. product/e02/LICENSE 6ef3ee38d1ce61958787dda3b8c669627b248080 MS-PL §3(D) 확인.
- 공식 FAQ https://forums.steinberg.net/t/asio-sdk-proprietary-licensing-faq/1044024 및 2.3.5 발표 https://forums.steinberg.net/t/asio-2-3-5-sdk-released/1048398 직접 확인: 2026-12-10 릴리스, 계약/지침 갱신, 무료 독점 계약, 개인 가능, 계약 처리 중 내부 개발/시험 가능, 외부 배포 전 양측 서명. 30일은 재문의 자제 기간이지 처리 보장 아님. 최종 계약/지침 우선. 공식 ZIP/해시/최신 계약 실물과 공개 자체 소스 권리 미확인. 제3자 참고 소스 전체 및 모든 SDK 심볼을 독립 재검토한 것은 아님. foo_out_asio 2.2.4 x86/x64 공식 지원 확인 https://www.foobar2000.org/components/view/foo_out_asio ; 실제 앱 로드 미실행.

## 판단 및 결정 요청
D1: 독점 SDK 권고. 법적 성명 개인 신청 가능, SDK 원본 및 권리 제한 코드는 공개 금지. 공식 원본/계약/지침 확보 및 실제 사용·공개 범위 확인, 설계자 라이선스 선택 필요. 계약 처리 중 허용된 내부 개발은 진행 가능, 외부 배포 금지. 최신 원본 확보 실패 시 원인/대안 보고; 무단 SDK 반입 금지.
D2: native x64 in-proc DLL + 별도 사용자 모드 transport/schema 및 독립 소비 adapter 권고. 기존 ABI v1과 성공 SYS 유지. 별도 공개 계약 도입에 대한 설계자 승인 요청(D1~D3과 함께). 실제 코드/성능 미입증.
D3: ASIO와 WASAPI 간 첫 활성 점유 유지/후발 거부 권고. 기존 WASAPI 내부 독점>공유 및 타 DAC 독립 유지. ASIO 우선 선점도 설계자 선택 가능. 실제 source admission 및 단일 소비자 원자 gate의 최소 제어 확장 필요성 검토; SYS 변경 자체는 아직 승인하지 않는다. A02/A03 독립 ASIO 경로 우선, 통합 전 승인된 점유 정책 집행 및 A06 검증; 단일 경로 PASS를 교차 PASS로 주장 금지. 기존 제품 변경이 필요하면 구체적 최소 변경 근거와 설계자 승인.
D4/D5: 실제 협상 H와 공급 S=round-half-up(rate*68/48000) 분리, H=128은 초기 호환 후보일 뿐 고정 아님. H=128/S=68에서 잔여·burst·체류 실제 측정, P01 100%만 공급 성능 관문. 인위적 pacing, 누락/삽입 금지. x64 stereo PCM32LE 초기 및 추가 타입 후보, 기준 host와 foobar2000 검증 계획 적절. 실제 SDK에 따라 outputReady와 다음 switch의 유효 소유권, prefill/terminal half 포함 전수 검증; callback return 자체를 완료 증거로 간주 금지. 정당한 host 제한은 별도 기록. 32/64f 경쟁 제외.

설계자에게 D1(라이선스), D2(별도 계약), D3(점유 정책/최소 확장 검토 범위) 일괄 결정 요청. D4/D5는 기존 승인 범위 내 검증 계획으로 수용. A02 시작 전 공식 SDK 원본 및 실제 적용 권리 확인; 계약 체결 대기 자체를 내부 개발 추가 관문으로 만들지 않는다. 이번 검토에서는 제품/빌드/현장 실측/서명/계약 체결 없음. A02 신규 지시 미발급, 기존 지시서와 헌법 유지.