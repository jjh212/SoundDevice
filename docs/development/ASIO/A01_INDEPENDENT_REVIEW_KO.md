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

## 설계자 추가 결정 — 2026-12-14: ASIO 4개 프레임 비교 시험
설계자 지시: "32, 64, 68, 72, 4개에 대해서 테스트는 하자." A04에서 48kHz 기준 ASIO host buffer 후보 32/64/68/72f 각각 동일 조건으로 180초 비교한다(명목 0.666667/1.333333/1.416667/1.500000ms). 기존 WASAPI 68f FIX 및 현재 ASIO P2 공급 기준 S=68f는 유지하며, host H와 P1/P2 실제 프레임을 분리 기록한다. 공급 기준 자체 변경 승인으로 해석하지 않는다. 독립 기준 호스트에서 실제 getBufferSize/createBuffers 및 콜백 협상을 검증한다. 구현자가 해당 후보를 검증할 수 있도록 설계하되, 지원하지 않는 실제 앱의 설정을 강제하거나 다른 협상값을 해당 후보 PASS로 표시하지 않는다. 각 후보의 P01 exact 100%, 누락/중복/역순/비정상 중단 0 및 P02~P06 전수 측정, H/S별 2T, reblock 잔여/체류/버스트 비교. 동일 PCM/포맷/부하/호스트/제품 소스 조건, 필요한 지원·미지원 근거와 실제 관측을 기록. P01만 공급 성능 관문이며 무손실 후보 중 안정성 우선으로 지연·자원을 종합 비교한다. 128f는 필요한 경우 호환성 확인용으로만 사용하고 별도 필수 성능 후보로 추가하지 않는다. 네 후보 시험은 이전 32/64f 시험 제외 규정보다 우선하되, 추가 최저 프레임 탐색이나 기존 WASAPI 재시험은 요구하지 않는다. 유효한 48kHz/A05 증거 재사용. D1~D3 미결 및 A02 HOLD는 변경 없음.

## 설계자 결정 확인 — 2026-12-14 (최신)
설계자가 D2 ASIO 독립 취득·공급 구조 및 D3 ASIO↔WASAPI 첫 활성 점유 유지 정책을 이미 확정했다고 명시하였다. 재승인 요청을 철회하고 두 결정의 상태를 확정으로 정정한다. 이전 문서의 미확정 표기보다 본 정정이 우선한다. D2: native x64 ASIO DLL과 별도 transport/schema 및 독립 소비 adapter, 기존 WASAPI ABI v1 보존. D3: 동일 제품의 첫 정상 활성 API 유지, 후발 API 정상 거부, 해제 후 재개 및 새 epoch; 기존 WASAPI 내부 독점/공유 정책과 타 DAC 독립성 보존. 실제 집행에 필요한 최소 제어 변경은 근거를 확인하며 기존 SYS 변경 자체가 승인된 것은 아니다. A02/A03 독립 경로 및 A06 통합 검증 순서 유지.
D1은 미결(설계자 설명 요청). 공식 Steinberg FAQ https://forums.steinberg.net/t/asio-sdk-proprietary-licensing-faq/1044024 를 2026-12-14 재확인: 개인 계약 가능, 표준 신청/계약/다운로드/갱신/개발자/제품/판매단위/매출 수수료 없음; 계약 처리 중 내부 개발 가능, 외부 배포 전 양측 서명 필요, 계약 주체 단위 다제품 적용, 법인 변경 시 사전 연락. SDK 자체 재배포 제한, 실제 계약/상표 지침 우선. 2.3.5 최신 계약 원문/SDK 해시 및 자체 코드 공개 범위는 미확인. D1 결정과 적용 권리 확인만 A02 착수 전 잔여 사항. 32/64/68/72f 비교 시험 및 기존 68f 공급 기준 유지. 제품 코드 변경 및 실측 없음.

## A01 최종 설계 승인 및 A02 착수 — 2026-12-14 KST
설계자 확정: "DSDPCM은 Proprietary 라이선스를 채택". D1 Proprietary, D2 독립 ASIO 취득·공급 구조, D3 ASIO/WASAPI 선점유 유지 정책 모두 확정. A01 설계 PASS, A02 착수 승인. 이전 HOLD 및 미결 표기보다 본 결정 우선. 라이선스 선택 승인과 계약 체결/실제 사용권 검증은 구분한다.
- A02 첫 작업으로 공식 Steinberg SDK 2.3.5 원본, SHA256, 최신 계약/사용 지침과 적용 권리 확보·확인. 적법한 내부 개발 허용 범위에서 진행하며 양측 계약 서명 대기만으로 내부 개발을 중단하지 않는다. 실제 권리 확인 전 SDK 소스 반입·사용 금지. SDK 원본/권리 제한 코드 및 미허용 산출물 공개 금지; 외부 배포는 계약 체결 및 배포 권리 확인 후. 개인 계약 신청/서명은 설계자 본인 수행 사항; 구현자가 신청 양식 및 공식 경로를 준비하고 필수 조치만 요청. 계약 체결 완료로 표시하지 않는다. 공식 원본 접근 불가 또는 권리 불명확 시 원인과 적법한 대안을 보고하며 SDK 비의존 작업은 계속한다.
- Native x64 in-proc DLL/COM, DSDPCM (Sound-Device), 초기 stereo PCM32LE, 실제 호스트와 SDK에 따른 버퍼 완료 소유권(P1), prefill/terminal tail, callback/position/QPC, 정상 생성·시작·정지·재시작·해제 검증. 실제 32/64/68/72f 후보를 A04에서 시험할 수 있게 설계; 강제 협상/미지원값 PASS 금지. 기존 WASAPI 및 ASIO P2 68f 기준 유지. P1 원본 보존과 독립 transport 연결 인터페이스 준비; A03에서 P1→P2 전수 검증.
- 기존 WASAPI 성공 소스·SYS·ABI v1 불변. A02/A03 독립 경로 우선, A06 전 승인된 점유 정책 실제 집행. 기존 SYS 변경의 포괄 승인 없음. 기존 헌법, 복구·서명·증거 규범 유지. 단일 실행/설정 시간 제한 없음, 불필요한 승인 관문 추가 금지.
- 결과는 한영 문서와 고정 SHA로 제출. A02 실제 Windows 빌드/호스트 로드/P1 소유권 및 PCM 증거, 실패·OPEN 포함. 이번 승인 자체는 제품 변경, 라이선스 체결, 실측 또는 성능 PASS가 아니다.
