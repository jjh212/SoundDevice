# Open-source and signing readiness

English | [한국어](SIGNING_READINESS_KO.md)

Status: pre-application inquiries submitted. Provider approval, certificate issuance, driver submission, and signed release remain pending.

## Non-negotiable criteria
The individual maintainer must not be required to register a business. Compare total initial and recurring costs only among routes meeting that criterion. Signing assistance is a means, not a justification to relax PCM fidelity or latency quality.

A publicly trusted software signature is not by itself proof of Microsoft kernel driver acceptance. Confirm separately the publisher/account eligibility, Microsoft submission route, target Windows versions, signing policy and any applicable attestation/HLK/WHCP distribution limitations. Verify the current rules directly before filing or purchasing. Test signing is for authorized development only.

## Readiness checklist
- [x] Independent public repository
- [x] Explicit technical and distribution objectives
- [x] Development roles and security reporting policy
- [ ] Select upstream at exact commit; confirm OSI-approved compatible license and retain notices
- [ ] Public source, dependencies and documented standalone consumer interface
- [ ] Public automated build with pinned dependencies/toolchain, least-privilege permissions and reviewed changes
- [ ] Real build evidence and traceability from source SHA to package hashes
- [ ] Public verification protocol, reproducible non-copyrighted or redistributable signals, actual results
- [ ] Documented installation, removal and recovery
- [ ] Release provenance and authorized signing approval
- [ ] Genuine ongoing maintenance, issue reporting and public release history
- [ ] Verify each provider's current eligibility, geographical coverage, scope, cost, activity period and application status
- [ ] Submit eligible requests with maintainer approval and record actual outcomes

Never manufacture history, activity, users, results or eligibility. Disclose the relationship to any proprietary companion products truthfully; the driver itself must remain an independent open-source project.

## Application and approval research (2026-12-16 KST)

### Eligibility and timing by route

| Route | Confirmed criteria and timing |
|---|---|
| **OSSign sponsorship** | Offers Microsoft attestation submission assistance for select open-source projects and lists usbip-win2 as a driver example. New free applications are suspended due to backlog. It requires at least six months of activity on the account, organization, and project, a demonstrable user base or community, an OSI-approved license with public release code, and a public build linking source to releases. Reopening, approval duration, and WHCP submission support for SoundDevice are unconfirmed. [Application criteria](https://ossign.org/) · [Kernel driver example](https://github.com/OSSign/#signed-projects) |
| **SignPath Foundation sponsorship** | Signs qualifying projects in the foundation's name. It reviews OSI-approved licensing, public source and automated builds, an existing release in the proposed form, maintenance, and verifiable reputation. Microsoft kernel-driver submission assistance for SoundDevice and the approval turnaround are unconfirmed. [Eligibility](https://signpath.org/terms) · [Application page](https://signpath.org/apply) |
| **SSL.com personal EV** | The Sole Proprietor EV product advertises identity validation without a registered business and use with Hardware Dev Center. The general EV validation guide describes a registered-entity requirement. Before purchase, obtain written confirmation from SSL.com that this product can be issued to an unregistered Korean individual, and from Microsoft that the same identity can complete new Hardware Program enrollment, the questionnaire, and driver submissions. The advertised standard validation is 3–5 days after complete paperwork, agreements, and callback. Key storage costs, Korean delivery, and activation need confirmation. The certificate uses the verified personal name. [Product and timing](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [General validation guide](https://www.ssl.com/how-to/validation-process-for-document-signing-code-signing-and-ev-code-signing-certificates/) · [Microsoft enrollment](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/register-for-the-hardware-program) |

### Microsoft enrollment and driver approval

1. For direct submission, enroll in the Hardware Program, provide a legal contact and accept the agreements, attach a valid EV certificate, and respond to the supplemental business questionnaire. General Partner Center verification usually takes **3–5 business days**. This timing does not guarantee final Hardware Program approval. For a sponsored route, establish who submits the driver and which submission types the sponsor supports. [Hardware Program enrollment](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/register-for-the-hardware-program) · [Partner Center verification timing](https://learn.microsoft.com/en-us/partner-center/enroll/verification-responses) · [EV requirements](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs)
2. **Attestation for testing** and **WHCP for public distribution** have distinct requirements. Attestation does not require HLK testing and has retail Windows Update restrictions. For production distribution, run the applicable Windows HLK tests and submit the package and results through WHCP. Account for systems enforcing the 2026 Windows Driver Policy. [Signing options](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/driver-signing-offerings) · [Windows Driver Policy](https://support.microsoft.com/en-us/windows/hardware/drivers/the-windows-driver-policy) · [HLK](https://learn.microsoft.com/en-us/windows-hardware/test/hlk/)
3. Microsoft documents hardware dashboard submission processing **within five business days**. That excludes sponsor review, account enrollment, HLK testing and retesting, and preparation. The end-to-end approval schedule remains open. [Hardware submission procedure](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submission-create)

The public repository is part of sponsorship preparation. Before applying, verify SoundDevice's license coverage, public CI and artifact traceability, and public releases. Identify the signing target and its boundaries with proprietary companion products. The immediate eligibility question is Korean issuance of SSL.com's personal EV and Microsoft's acceptance for Hardware Program enrollment. Track OSSign reopening and WHCP scope.

### Provider inquiry status (2026-12-16 KST)

| Provider | Current status |
|---|---|
| SSL.com | Submitted an EV issuance eligibility question through the official validation chat. An automated reply arrived and written confirmation from a validation specialist was requested. Specialist response pending. [Official support](https://www.ssl.com/submit-a-ticket/) |
| Microsoft | On 2026-12-16 KST, submitted through the Windows Developer Support Microsoft account (MSA) route under Hardware → Enrollment → Enroll as a Developer for Hardware. Requested written confirmation of new Hardware Program enrollment, certificate association and verification, and eligibility to submit for WHCP production signing with a personal EV certificate. Case receipt confirmed. Specialist reply pending. [Windows Developer Support](https://developer.microsoft.com/en-us/windows/support) · [Hardware Program support](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/technical-support) |

Record the date, applicable conditions, and publishable summary once a specialist replies.

### WHCP submission cost comparison (2026-12-16 KST)

Amounts are sums of public USD prices. Actual charges in Korea may include applicable taxes, exchange or payment fees, shipping or import charges, and separate validation, notarization, or signing tool costs. Personal issuance eligibility and Microsoft enrollment and submission acceptance await provider replies. A valid EV certificate must be associated with Partner Center at WHCP submission. [Microsoft requirements](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs)

| Route | Public figures and status |
|---|---|
| SSL.com personal EV, one year, with eSigner EV | **$359** is a potential minimum if the 30-day free period applies to this product and the signing can be completed within it. One paid month brings the total to **$459**. A prepaid annual plan brings it to **$1,259**. SSL.com documents `.hlkx` signing with CKA and HLKSignTool. The quote request includes trial start date, enrollment challenge signing, and key and certificate status after cancellation. [Certificate price](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [eSigner pricing](https://www.ssl.com/guide/esigner-pricing/#ev-code-signing) · [HLK signing guide](https://www.ssl.com/how-to/how-to-digitally-sign-a-hardware-lab-kit-hlk-file-using-esigner-cka/) |
| SSL.com personal EV with physical token | The listed YubiKey brings the sum to **$738**, but SSL.com cautions that it may not meet Microsoft HLK requirements. Requested exact compatible token model and quote including shipping to Korea. [Token options](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) |
| SSL.com personal EV with Azure Key Vault Premium | Korea Central advanced RSA-HSM meter is **$5 per active key per month** and **$0.15 per 10,000** advanced operations. SSL.com lists **$75** for key attestation on its product page and **$500** in its support guide. The certificate plus one month of key use totals **$439 or $864**, depending on the applicable fee. Requested confirmation of the fee and supported signing tools for both the Microsoft enrollment challenge and `.hlkx`. [Azure retail API](https://prices.azure.com/api/retail/prices?api-version=2023-01-01-preview&%24filter=serviceName%20eq%20%27Key%20Vault%27%20and%20armRegionName%20eq%20%27koreacentral%27) · [Key billing](https://azure.microsoft.com/ko-kr/pricing/details/key-vault/) · [SSL.com product](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [SSL.com cloud HSM guide](https://www.ssl.com/guide/supported-cloud-hsms-document-signing-ev-code-signing/) |
| SSL.com personal EV with Google Cloud HSM | An RSA 3072/4096 key is **$2.50 per month**. The same **$75/$500** discrepancy yields **$436.50 or $861.50** for the certificate and one month of key storage. The applicable fee and `.hlkx` signing configuration are unconfirmed. [Google pricing](https://cloud.google.com/kms/pricing) · [SSL.com product](https://www.ssl.com/products/software-integrity/code-signing/ev-sole-proprietor/) · [SSL.com cloud HSM guide](https://www.ssl.com/guide/supported-cloud-hsms-document-signing-ev-code-signing/) |

**Azure Artifact Signing (formerly Trusted Signing)** Basic is **$9.99/month** for user-mode signing. Microsoft directs kernel driver publishers to Partner Center, and Public Trust individual identity validation is available in the US and Canada. This plan is excluded from SoundDevice's EV and WHCP cost comparison. [Azure pricing](https://azure.microsoft.com/en-us/products/artifact-signing/) · [Kernel signing distinction](https://learn.microsoft.com/en-us/azure/artifact-signing/faq#how-is-artifact-signing-different-from-the-signing-that-partners-do-with-partner-center) · [Individual availability](https://learn.microsoft.com/en-us/azure/artifact-signing/quickstart#prerequisites)

### The 30-day eSigner period and retention after WHCP submission (2026-12-16 KST)

**A first WHCP submission could fit within the trial, but timing is unconfirmed.** Dependencies are Korean individual EV issuance and Hardware Program eligibility, with enrollment documents and HLK results prepared in advance. Use the EV key to sign and register the enrollment challenge, `SignableFile.bin`, complete account and questionnaire approval, then submit the signed `.hlkx` for WHCP. The general Partner Center identity verification estimate of 3–5 business days is not a guaranteed end-to-end Hardware Program approval period. Microsoft documents dashboard processing within five business days after submission. Allocate separate time for HLK testing, corrections, and resubmission. [Enrollment](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/register-for-the-hardware-program) · [Challenge signing](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/get-a-code-signing-certificate) · [General verification](https://learn.microsoft.com/en-us/partner-center/enroll/verification-responses) · [HLK packaging](https://learn.microsoft.com/en-us/windows-hardware/test/hlk/user/digitally-sign-an-hlkx-package) · [Submission processing](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submission-create)

| Point | Published requirements and decision |
|---|---|
| Trial and billing | SSL.com documents an initial 30-day no-charge period and subsequent subscription charges. The start event for this order, whether purchase, issuance, eSigner enrollment, or first signing, and the first charge and cancellation deadlines await confirmation. [Free period](https://www.ssl.com/guide/esigner-pricing/) · [Subsequent billing](https://www.ssl.com/products/software-integrity/signing-service/) |
| Initial WHCP submission | Microsoft explicitly requires a registered EV certificate valid **at submission**. After upload, the dashboard proceeds through acceptance, validation, manual review when necessary, Microsoft signing, and completion. [EV requirement](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs) · [Submission status](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submissions-view) |
| Ending service while in review | Public Microsoft documentation does not establish an eSigner subscription requirement through review or how revocation during review affects a package submitted while the EV was valid. SSL.com warns that using its Revoke action for an eSigner-only certificate also **revokes the EV certificate**. Suspending new signing and revoking the certificate are distinct. [SSL.com cancellation](https://www.ssl.com/how-to/how-to-cancel-esigner-subscription/) · [Suspension and termination policy](https://www.ssl.com/guide/esigner-subscription-and-credential-termination-policy/) |
| Completion and resubmission | For estimating costs, retain a valid EV and signing access through `Completed` and download of the Microsoft-signed package while awaiting written confirmation. This is a planning recommendation for signing corrections and resubmissions. Allow **$100** if one paid month on the entry EV tier is needed. A future submission requires a valid registered EV and access to an appropriate signing key. [EV submission requirements](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/code-signing-reqs) · [Submission stages](https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/hardware-submissions-view) · [EV pricing](https://www.ssl.com/guide/esigner-pricing/) |

The existing Microsoft case now asks how loss of key access versus actual EV revocation affects validation, signing, completion, and resubmission. The existing SSL.com case now asks which event starts the trial, when the first charge falls, and whether billing can stop without revoking the EV. Written specialist replies are pending.

## Candidate registry
The following are research leads only, not confirmed eligibility or commitments.

| Candidate | Reference | Status / next confirmation |
|---|---|---|
| OSSign | https://ossign.org/ | Free intake suspended; confirm reopening and WHCP scope |
| SignPath Foundation | https://signpath.org/ | Confirm Windows kernel driver signing scope and project eligibility |
| SSL.com | https://www.ssl.com/ | Confirm unregistered Korean individual eligibility in writing, total cost and Microsoft account eligibility before purchase |
| Microsoft | https://learn.microsoft.com/en-us/windows-hardware/drivers/dashboard/ | Confirm applicable Hardware Program enrollment and distribution signing route |
| Other CAs and open-source funding institutions | To research | Seek lawful signing sponsorship or funding without requiring business registration |

Maintain a private administrative record of correspondence, identity documents and costs where sensitive; publish only appropriate non-sensitive status and approved release provenance. Contact every verified eligible provider; do not send speculative applications containing false claims. No eligibility or selection timing is promised.
