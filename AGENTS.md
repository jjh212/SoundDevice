# SoundDevice development constitution

## 1. Objective and scope
The sole product function is PCM acquisition and unchanged delivery to a consumer. Bit-perfect delivery is mandatory; acquisition and delivery latency is minimized subject to this condition. Shared, exclusive and other supported acquisition methods are interchangeable means, not objectives. No DSP, sample-rate conversion, gain adjustment, physical DAC rendering, virtual microphone, network transport or product UI is in scope.

## 2. Roles
- Designer / maintainer: defines and approves requirements, scope, design changes, development gates, and releases.
- Implementer: reads the approved directive, reuses existing implementation where applicable, implements only the assigned objective, reports actual changes and self-check results at a fixed commit.
- Independent verifier: examines the actual source/diff and evidence, records PASS/FAIL/HOLD and unresolved defects, and does not edit product source or approved design. Source review, compilation, runtime and signing are distinct gates.
A role must not claim another role's approval. Decisions outside approved scope require designer approval. Incomplete work must be reported as incomplete.

## 3. Evidence and quality
- Compare complete PCM sequences at explicitly defined boundaries, preserving sample values, channel order and format; report missing/duplicated frames and discontinuities separately. No tolerance or rounding substitution for exact identity.
- Shared-engine input identity is not proof of pre-mixer application identity. A claim about an application source needs evidence at that source boundary.
- Measure acquisition/delivery latency directly with a defined start/end, common or calibrated clocks, conditions, sample count and distribution. Buffer capacity and nominal period are not observed latency.
- Use equivalent conditions when comparing methods; only lossless candidates are eligible for latency comparison. Record both failures and passes.
- Keep acquisition endpoint, transport, public consumer contract and test fixtures separate. No private Processor or Engine dependency.
- Never fabricate measurements, artifacts, signatures, checks, reviews or user activity. Public test material must be redistributable and contain no personal or protected media.

## 4. Implementation and build
- Preserve working code. Use upstream source at a pinned revision and retain all license and attribution notices. Do not import source until its license and scope are approved.
- Select development steps with the designer. Implement -> confirm -> correct -> build/accept; preserve the fixed source SHA and actual build evidence.
- Use incremental builds for local iteration where applicable. Designer conducts local Windows product/driver builds and installation tests; publicly documented CI builds are separately authorized for auditable signing readiness.
- Changes must be narrowly scoped. No unrelated refactor, hidden fallback, new processing or unapproved system configuration changes.
- Driver installation and kernel-mode testing require an authorized isolated Windows test environment, documented cleanup and recovery. Do not weaken production security settings or distribute test-signed packages as production drivers.

## 5. Open source and release
Maintain a publicly buildable independent project and documented public PCM interface. Keep proprietary code, credentials, personal data and signing secrets outside this repository. Use least-privilege CI, reviewed changes, verifiable artifact provenance and maintainer release approval. Do not represent third-party signing support as approved before written confirmation. No release without a recorded license and actual verification.
