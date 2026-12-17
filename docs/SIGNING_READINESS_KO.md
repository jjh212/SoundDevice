# 오픈소스 및 인증·서명 지원 준비

[English](SIGNING_READINESS.md) | 한국어

상태: 자격 회신 및 후원 후보 조사 반영. WHCP 제출 주체 확정, 인증서 발급, Microsoft 드라이버 제출 및 정식 서명 릴리스는 대기 상태.

## 2026-12-17 갱신 · 미등록 개인의 WHCP 경로

**사업자등록 없이 갈 수 있는 제출 주체를 먼저 확인합니다.** Sound Device는 격리 환경에서 RC1 검증을 이어갑니다. 일반 Windows 사용자용 패키지는 WHCP 서명본을 확보하고 기본 보안 설정에서 설치·로드·제거를 확인한 뒤 공개합니다. Attestation은 시험 경로이며, Windows Driver Policy가 강제 적용되는 장치까지 로드를 보장할 수 없습니다. [Microsoft 드라이버 서명 옵션](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/driver-signing-offerings) · [Windows Driver Policy](https://support.microsoft.com/en-us/windows/hardware/drivers/the-windows-driver-policy)

| 확인 항목 | 현재 상태 |
| --- | --- |
| SSL.com Sole Proprietor EV | 12월 17일 회신에서 한국 개인사업자 등록증이 필요하다고 확인했습니다. 이 상품은 미등록 개인 경로에서 제외합니다. HLK용 물리 토큰 모델은 Thales SafeNet eToken 5110입니다. |
| Azure Key Vault Premium | RSA-HSM 3072 키 보관이 가능하며 공개 키 증명 요금은 $75입니다. 한국 중부에서 활성 키 1개 월 $5, 고급 작업 1만 건당 $0.15입니다. 공개 인증서 가격 $359 기준, 한 달 사용 시 **$439**, 12개월 사용 시 **$494**에 작업료가 추가됩니다. 한국 세금·외부 비용은 별도입니다. 이 금액은 발급 자격을 충족한 경우의 추정입니다. SSL.com은 Key Vault에 저장한 키로 `SignableFile.bin`과 `.hlkx`를 서명하는 도구를 제공하지 않는다고 회신했습니다. Partner Center 등록과 WHCP 제출은 미검증입니다. [SSL.com 공개 가격](https://www.ssl.com/products/software-integrity/code-signing/ev/) · [Azure Key Vault 요금](https://azure.microsoft.com/ko-kr/pricing/details/key-vault/) |
| eSigner | SSL.com은 무료 30일의 시작이 인증서 발급일이고 eSigner 전용 주문의 구독을 취소하면 EV도 폐기된다고 확인했습니다. 제출 경로가 확정되면 Microsoft 처리 완료 및 서명본 확보까지 유효한 EV와 키 접근을 유지하는 비용을 반영합니다. [취소 안내](https://www.ssl.com/how-to/how-to-cancel-esigner-subscription/) |
| Microsoft 및 Azure 문의 | Microsoft Hardware Program 문의는 접수를 확인했으며 가입 자격에 대한 답변은 미확인입니다. Azure의 별도 회신은 확인되지 않았습니다. Azure Artifact Signing Public Trust의 개인 자격은 미국·캐나다에 한정되며, 이 서비스는 Device의 Partner Center 커널 서명 경로와 별개입니다. [개인 지원 지역](https://learn.microsoft.com/en-us/azure/artifact-signing/quickstart#prerequisites) · [제출 요건](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs) |

### 후원기관과 협력사 조사 · 2026-12-17 KST

한국 미등록 개인이 유지보수하는 독립 오픈소스 가상 오디오 드라이버를 대상으로 **기관이 적법한 제출 주체로 WHCP에 접수하고 Microsoft 서명본을 돌려줄 수 있는지**를 확인한다. 공개 자료만으로 이 조건을 모두 충족한 후보는 아직 없다. 신규 문의·신청·계약은 이번 조사에서 진행하지 않았다.

| 후보 | 공개 확인 범위 | Sound Device에서 확인할 항목 |
| --- | --- | --- |
| **Allion Labs 한국 창구** | 소프트웨어·드라이버 WHQL 시험, 로그 및 컨설팅을 제공하며 한국 연락 창구가 있다. [WHQL 서비스](https://www.allion.com/certification/whql/) · [한국 창구](https://event.allion.com.tw/news/news_pdf/Wi-Fi%28EN%29.pdf#page=2) | 우선 문의 후보. Windows 11 x64의 소프트웨어 전용 가상 오디오 장치 분류, 기관 명의 실제 제출·재제출 또는 적격 게시자 연결, 견적 범위. |
| **Radixweb** | WHQL 시험과 Microsoft 제출 지원을 명시하지만 공개 시험 환경 설명은 이전 Windows 버전 중심이다. [WHQL 서비스](https://radixweb.com/services/whql-testing-certification) | 현재 Windows 11 HLK 지원, 자체 계정 제출 가능 여부와 개인 계약 가능 여부. |
| **SignPath Foundation** | 조건을 충족한 공개 프로젝트에 재단 명의 서명을 제공한다. 이미 배포한 형태와 공개 소스·라이선스 요건이 있다. [지원 조건](https://signpath.org/terms) · [신청 페이지](https://signpath.org/apply) | 일반 코드 서명 외에 Microsoft WHCP 제출 주체도 맡는지 문의 후보. 비공개 ASIO 구성품을 공개 배포 대상으로 가정하지 않는다. |
| **OSSign** | 신규 무료 접수가 중단됐고 공개 빌드와 최소 6개월 활동을 요구한다. 일부 프로젝트의 Attestation 지원 사례가 있다. [신청 상태와 조건](https://ossign.org/) · [서명 사례](https://github.com/OSSign/#signed-projects) | 접수 재개 시 다시 검토. HLK/WHCP 제출 지원 범위는 미확인. |
| **Apriorit** | HLK 시험과 제출 자료 준비를 제공하며, 최종 제출은 드라이버 소유자의 등록 계정에서 한다고 명시한다. [서비스 및 FAQ](https://www.apriorit.com/our-expertise/windows-driver-testing-services) | 별도 제출 주체를 확보한 뒤 시험·보완 지원이 필요할 때 비교한다. |

협력 조건은 **개인사업자 등록 요구 여부, 실제 Partner Center 제출자와 표시 명의, 가상 오디오 장치의 HLK 분류, GitHub에서 Microsoft 서명본을 재배포할 권리, 최초 시험·보완·연간 재제출 비용 및 계약 종료 후 처리**를 서면으로 확인한다. 최초 제출자의 권한은 이후 공유 및 DUA에도 영향을 줄 수 있으므로 제출 계정과 업데이트 권한을 계약에서 확인한다. [Microsoft 파트너 간 드라이버 공유](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/sharing-drivers-with-your-partners)

## 2026-12-16 조사 원본

아래는 회신 전 조사 기록입니다. 변경된 자격과 비용은 위의 12월 17일 갱신을 적용합니다.

## 절대조건
개인 유지보수자의 사업자등록을 요구하지 않아야 한다. 충족 경로만 초기 및 지속 비용 총액 비교 대상이다. 서명 지원은 수단이며 PCM 정확성 또는 지연 품질을 타협할 이유가 아니다.

공개적으로 신뢰받는 소프트웨어 서명 자체가 Microsoft 커널 드라이버 수용을 증명하지 않는다. 게시자·계정 자격, Microsoft 제출 경로, 대상 Windows 버전, 서명 정책 및 적용되는 Attestation/HLK/WHCP 배포 제한을 별도로 확인한다. 신청·구매 전 최신 규정을 직접 확인한다. 테스트 서명은 승인된 개발 용도 전용이다.

## 준비 상태 점검표
- [x] 독립 공개 저장소
- [x] 명시적인 기술 및 배포 목적함수
- [x] 개발 역할 및 보안 신고 정책
- [ ] 정확한 기반 커밋 선정, 호환 OSI 승인 라이선스 확인 및 표시 유지
- [ ] 공개 소스, 의존성, 문서화된 독립 소비 프로그램 인터페이스
- [ ] 의존성·툴체인 고정, 최소 권한, 변경 검토를 적용한 공개 자동화 빌드
- [ ] 실제 빌드 증거와 소스 SHA에서 패키지 해시까지 추적
- [ ] 공개 검증 규약, 재현 가능한 비저작권 또는 재배포 가능 신호, 실제 결과
- [ ] 설치·제거·복구 문서
- [ ] 릴리스 출처 증명과 승인된 서명 절차
- [ ] 실제 지속 유지보수, 이슈 신고 및 공개 릴리스 이력
- [ ] 기관별 최신 자격, 지역, 범위, 비용, 활동기간, 접수 상태 확인
- [ ] 유지보수자 승인하에 적격 지원 신청 및 실제 결과 기록

이력, 활동, 사용자, 결과, 자격을 조작하지 않는다. 비공개 연계 제품과의 관계를 사실대로 설명하며 드라이버 자체는 독립 오픈소스로 유지한다.

## 신청 및 승인 조사 (2026-12-16 KST)

### 경로별 자격과 기간

| 경로 | 확인된 조건과 소요 기간 |
|---|---|
| **OSSign 후원** | 일부 공개 프로젝트의 Microsoft Attestation 제출 지원을 안내하고 usbip-win2 드라이버 사례를 공개했다. 신규 무료 접수는 적체로 중단됐다. 계정·조직·프로젝트 최소 6개월 활동, 실제 이용자 또는 커뮤니티, OSI 승인 라이선스와 배포 코드 공개, 소스에서 릴리스 산출물까지 추적할 수 있는 공개 빌드를 요구한다. 접수 재개일·승인 소요일과 SoundDevice의 WHCP 제출 지원은 미확인이다. [공식 신청 조건](https://ossign.org/) · [커널 드라이버 사례](https://github.com/OSSign/#signed-projects) |
| **SignPath Foundation 후원** | 조건을 충족한 프로젝트를 재단 명의로 서명한다. OSI 승인 라이선스, 공개 소스·자동 빌드, 이미 배포한 형태, 유지보수와 검증 가능한 평판을 심사한다. SoundDevice의 Microsoft 커널 드라이버 제출 대행 및 승인 소요일은 공개 근거로 확인되지 않았다. [지원 조건](https://signpath.org/terms) · [신청 페이지](https://signpath.org/apply) |
| **SSL.com 개인 명의 EV** | Sole Proprietor EV 상품은 사업자등록 없는 실명 개인의 신원 심사와 Hardware Dev Center 사용을 안내한다. 일반 검증 문서는 EV에 등록 사업체를 요구한다고 안내하므로, 구매 전에 한국 미등록 개인에게 이 상품이 실제 발급되는지 SSL.com에 확인하고, 그 신원으로 새 Hardware Program 가입·설문·드라이버 제출이 가능한지 Microsoft에도 서면 확인한다. 상품상 표준 심사 3~5일은 서류·약정·전화 확인 완료 후 기준이다. 별도 키 보관 비용과 한국 배송·활성화 시간은 확인이 필요하며, 게시자 인증서는 개인 실명으로 발급된다. [상품 및 심사 기간](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [일반 검증 안내](https://www.ssl.com/how-to/validation-process-for-document-signing-code-signing-and-ev-code-signing-certificates/) · [Microsoft 가입 절차](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/register-for-the-hardware-program) |

### Microsoft 신청과 드라이버 승인

1. 직접 제출은 Hardware Program 가입, 법적 연락처 및 약관 등록, 유효한 EV 인증서 연결, 추가 사업 정보 설문 응답 순으로 진행한다. Partner Center의 일반 신원 검증은 대개 **3~5영업일**이다. 이 기간은 Hardware Program 최종 승인 전체의 보장 기간이 아니다. 후원 경로는 후원사의 제출 주체와 지원 범위를 먼저 확인한다. [프로그램 등록](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/register-for-the-hardware-program) · [Partner Center 검증 기간](https://learn.microsoft.com/en-us/partner-center/enroll/verification-responses) · [EV 등록 요건](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs)
2. **테스트용 Attestation**과 **공개 배포용 WHCP**를 구분한다. Attestation은 HLK 시험을 요구하지 않는 Microsoft 시험 경로이며 일반 고객 대상 Windows Update 게시가 제한된다. 정식 공개 배포는 대상 Windows별 HLK 시험에서 패키지와 결과를 준비해 WHCP로 제출한다. 2026년 Windows Driver Policy의 강제 적용 환경도 고려한다. [서명 경로](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/driver-signing-offerings) · [Windows Driver Policy](https://support.microsoft.com/en-us/windows/hardware/drivers/the-windows-driver-policy) · [HLK](https://learn.microsoft.com/en-us/windows-hardware/test/hlk/)
3. Microsoft의 하드웨어 대시보드 제출 처리는 공식 안내상 **5영업일 이내**다. 후원 심사, 계정 가입, HLK 시험·재시험과 제출 준비는 이 기간에 포함되지 않는다. 현재는 전체 승인 일정을 확정할 수 없다. [하드웨어 제출 절차](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submission-create)

공개 저장소는 지원 신청 준비의 일부다. SoundDevice 자체의 라이선스 적용 범위, 공개 CI와 산출물 추적, 공개 릴리스를 신청 전에 확인하고 서명 대상과 비공개 연계 제품의 경계를 명시한다. 현재 확인 우선순위는 SSL.com 개인 EV의 한국 발급 및 Microsoft 가입 수용 여부다. OSSign은 접수 재개 및 WHCP 범위 확인 대상으로 유지한다.

### 기관별 문의 상태 (2026-12-16 KST)

| 기관 | 현재 상태 |
|---|---|
| SSL.com | 공식 검증 지원 채팅으로 EV 발급 자격 문의를 접수했다. 자동 안내가 왔으며 검증 담당자의 서면 확인을 요청했다. 담당자 답변 대기. [공식 지원](https://www.ssl.com/submit-a-ticket/) |
| Microsoft | 2026-12-16 KST, Windows Developer Support의 Microsoft 계정(MSA) 경로에서 Hardware → Enrollment → Enroll as a Developer for Hardware로 문의를 접수했다. 개인 명의 EV의 Hardware Program 신규 가입·인증서 등록·자격 심사 및 WHCP 제작 서명 제출 가능 여부를 서면으로 문의했다. 지원 요청 접수 확인, 담당자 답변 대기. [Windows Developer Support](https://developer.microsoft.com/en-us/windows/support) · [Hardware Program 지원](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/technical-support) |

담당자의 답변이 도착하면 수신일, 적용 조건 및 공개 가능한 요지를 기록한다.

### WHCP 제출용 비용 비교 (2026-12-16 KST)

다음 금액은 공개 USD 가격의 단순 합산이다. 실제 국내 청구액에는 적용되는 세금, 환율·결제 수수료, 배송·통관 및 별도 확인이 필요한 검증·공증·서명 도구 비용이 있을 수 있다. 개인 발급 자격과 Microsoft 가입·제출 허용 여부는 기관의 답변을 기다리고 있다. WHCP 제출 시 Partner Center에 연결된 유효한 EV가 필요하다. [Microsoft 제출 요건](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs)

| 경로 | 공개 가격과 확인 상태 |
|---|---|
| SSL.com 개인 EV 1년 + eSigner EV | **$359**는 첫 30일 무료 기간이 이 상품에 적용되고 그 안에 서명할 수 있을 때의 최소 비용 후보다. 무료 기간 이후 유료 1개월은 **$459**, 연간 구독 포함 시 **$1,259**이다. SSL.com은 eSigner CKA와 HLKSignTool을 통한 `.hlkx` 서명을 문서화했다. 무료 기간 개시일, 가입용 서명, 구독 종료 후 키 접근·인증서 상태는 견적 문의에 포함했다. [인증서 가격](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [eSigner 요금](https://www.ssl.com/guide/esigner-pricing/#ev-code-signing) · [HLK 서명 안내](https://www.ssl.com/how-to/how-to-digitally-sign-a-hardware-lab-kit-hlk-file-using-esigner-cka/) |
| SSL.com 개인 EV + 물리 토큰 | 표시된 YubiKey를 더하면 **$738**이지만 SSL.com은 해당 토큰의 Microsoft HLK 호환성을 보장하지 않는다. 호환 토큰의 정확한 모델과 한국 배송 포함 견적을 요청했다. [토큰 옵션](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) |
| SSL.com 개인 EV + Azure Key Vault Premium | Korea Central RSA-HSM 고급 키 공개 요금은 활성 키 1개 **월 $5**, 고급 작업 **1만 회당 $0.15**다. SSL.com 제품 페이지의 키 증명 **$75**와 지원 가이드 **$500**이 달라, 인증서와 사용 월 1개월 합계는 어느 요금이 적용되는지에 따라 **$439 또는 $864**다. 이 주문에서의 적용 요금, Microsoft 가입용 파일 및 `.hlkx` 서명 도구는 서면 확인 대상이다. [Azure 한국 중부 소매 요금 API](https://prices.azure.com/api/retail/prices?api-version=2023-01-01-preview&%24filter=serviceName%20eq%20%27Key%20Vault%27%20and%20armRegionName%20eq%20%27koreacentral%27) · [키 사용 과금](https://azure.microsoft.com/ko-kr/pricing/details/key-vault/) · [SSL.com 상품](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [SSL.com Cloud HSM 가이드](https://www.ssl.com/guide/supported-cloud-hsms-document-signing-ev-code-signing/) |
| SSL.com 개인 EV + Google Cloud HSM | RSA 3072/4096 키 **월 $2.50**. SSL.com 키 증명 안내는 같은 **$75/$500** 차이가 있어 인증서와 키 1개월 합계는 **$436.50 또는 $861.50**다. `.hlkx` 서명 구성과 실제 적용 수수료가 확인되기 전에는 확정 비교 대상에 포함하지 않는다. [Google 요금](https://cloud.google.com/kms/pricing) · [SSL.com 상품](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [SSL.com Cloud HSM 가이드](https://www.ssl.com/guide/supported-cloud-hsms-document-signing-ev-code-signing/) |

**Azure Artifact Signing(구 Trusted Signing)** Basic은 월 **$9.99**인 사용자 모드 서명 서비스다. Microsoft는 커널 모드 서명에 Partner Center를 안내하며, Artifact Signing의 Public Trust 개인 신원 검증은 미국·캐나다만 지원한다. 이 상품은 Sound Device의 EV·WHCP 경로 비용 비교에서 제외한다. [Azure 상품 가격](https://azure.microsoft.com/en-us/products/artifact-signing/) · [커널 서명 범위](https://learn.microsoft.com/en-us/azure/artifact-signing/faq#how-is-artifact-signing-different-from-the-signing-that-partners-do-with-partner-center) · [개인 지원 지역](https://learn.microsoft.com/en-us/azure/artifact-signing/quickstart#prerequisites)

### eSigner 무료 30일과 WHCP 제출 후 유지 여부 (2026-12-16 KST)

**무료 기간 안에 첫 제출까지 진행할 수는 있으나 보장되지 않는다.** 전제는 한국 개인 EV 발급 및 Hardware Program 가입 자격 확인, 가입 서류와 HLK 시험 결과의 사전 준비다. EV 키로 가입용 `SignableFile.bin`을 서명·등록하고, 계정 및 추가 설문 승인을 거쳐, 서명한 `.hlkx`로 WHCP를 제출한다. 일반 Partner Center 신원 확인의 3~5영업일은 Hardware Program의 추가 설문 및 최종 승인을 모두 포함한 보장 기간이 아니다. Microsoft의 하드웨어 제출 처리 안내는 제출 후 5영업일 이내다. HLK 시험·보완·재제출 일정은 따로 잡는다. [가입 절차](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/register-for-the-hardware-program) · [가입용 서명](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/get-a-code-signing-certificate) · [일반 검증 기간](https://learn.microsoft.com/en-us/partner-center/enroll/verification-responses) · [HLK 패키지](https://learn.microsoft.com/en-us/windows-hardware/test/hlk/user/digitally-sign-an-hlkx-package) · [제출 처리](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submission-create)

| 시점 | 공개 문서로 확인한 내용과 적용 판단 |
|---|---|
| 무료 기간 시작과 종료 | SSL.com은 eSigner 최초 30일 무료와 이후 구독 청구를 명시한다. 이 주문의 기산점이 구매, 발급, eSigner 등록, 첫 서명 중 언제인지, 그리고 첫 청구일과 취소 시한은 확인 대기다. [무료 기간](https://www.ssl.com/guide/esigner-pricing/) · [이후 청구 안내](https://www.ssl.com/products/software-integrity/signing-service/) |
| WHCP 최초 제출 | Microsoft는 Partner Center에 연결된 EV가 **제출 시점에 유효**해야 한다고 명시한다. 업로드 후에는 접수, 검증, 필요한 경우 수동 심사, Microsoft 서명, 완료 단계를 거친다. [유효성 요건](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs) · [처리 상태](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submissions-view) |
| 심사 중 구독 종료 | Microsoft 공개 문서에서 eSigner 구독 유지 의무나, 제출 당시 유효한 EV가 심사 중 폐기됐을 때의 처리 결과는 확인되지 않았다. SSL.com은 eSigner에서만 발급한 인증서를 두고 eSigner의 Revoke 동작을 하면 **EV 인증서도 폐기**된다고 경고한다. 신규 서명 기능 일시 중단과 인증서 폐기는 별개다. [SSL.com 취소 안내](https://www.ssl.com/how-to/how-to-cancel-esigner-subscription/) · [정지·폐기 정책](https://www.ssl.com/guide/esigner-subscription-and-credential-termination-policy/) |
| 완료 후 및 재제출 | 비용 계획상 Microsoft의 서면 확인 전에는 `Completed` 확인 및 Microsoft 서명본 다운로드까지 유효한 EV와 서명 권한을 유지한다. 이는 재서명·재제출 대비 권고다. 구독료가 발생하는 경우 최저 EV 플랜 1개월 기준 **$100**을 별도로 반영한다. 새 제출 때는 다시 유효한 등록 EV 및 제출 서명에 필요한 키 접근을 확보한다. [EV 제출 요건](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs) · [제출 상태](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submissions-view) · [EV 구독료](https://www.ssl.com/guide/esigner-pricing/) |

기존 Microsoft 문의에는 접수 뒤 키 접근만 종료되는 경우와 EV가 실제 폐기되는 경우의 검증·서명·완료 및 재제출 영향을 구분해 추가 문의했다. 기존 SSL.com 문의에는 무료 기간 기산점·최초 청구일과 EV를 폐기하지 않고 과금을 끌 수 있는지 추가 문의했다. 두 기관 담당자의 서면 답변은 대기 중이다.

## 지원 후보 관리대장
조사 후보이며 자격이나 지원 약속이 확인된 것은 아니다.

| 후보 | 참조 | 상태 / 다음 확인 사항 |
|---|---|---|
| OSSign | https://ossign.org/ | 무료 신규 접수 중단. 재개일과 WHCP 범위 확인 |
| SignPath Foundation | https://signpath.org/ | Windows 커널 드라이버 서명 범위와 프로젝트 자격 확인 |
| SSL.com | https://www.ssl.com/ | 구매 전 한국 미등록 개인 자격, 총비용, Microsoft 계정 자격 서면 확인 |
| Microsoft | https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/ | 적용 Hardware Program 가입 및 배포 서명 경로 확인 |
| 기타 인증기관 및 오픈소스 후원기관 | 조사 예정 | 사업자등록 없는 적법한 서명 후원 또는 재정 지원 모색 |

민감한 서신, 신원 문서, 비용은 비공개 행정 기록으로 관리하고 적절한 비민감 상태 및 승인된 릴리스 출처만 공개한다. 자격이 확인된 모든 기관에 연락한다. 허위 주장을 담은 추측성 신청을 하지 않는다. 자격이나 선정 시점은 보장하지 않는다.
