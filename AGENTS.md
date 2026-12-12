# SoundDevice development constitution

English | [한국어](AGENTS_KO.md)

## 1. Objective and scope
The sole product function is PCM acquisition and unchanged delivery to a consumer. Bit-perfect delivery is mandatory; acquisition and delivery latency is minimized subject to this condition. Shared, exclusive and other supported acquisition methods are interchangeable means, not objectives. No DSP, sample-rate conversion, gain adjustment, physical DAC rendering, virtual microphone, network transport or product UI is in scope.

## 2. Roles
- Designer / maintainer: defines and approves requirements, scope, design changes, development gates, and releases. Delegates step progression within the approved development schedule to the independent verifier.
- Implementer: reads the approved directive, reuses existing implementation where applicable, implements only the assigned objective, reports actual changes and self-check results at a fixed commit.
- Independent verifier: examines the actual source/diff and evidence, records PASS/FAIL/HOLD and unresolved defects, and does not edit product source or approved design. Source review, compilation, runtime and signing are distinct gates. Within the approved development schedule, the independent verifier decides step approval and authorization of the next step, and issues the directive without repeated designer approvals. When essential prerequisites for a subsequent step are satisfied, non-blocking residual defects may remain OPEN and be tracked separately. Never convert unverified facts to PASS or waive final completion criteria. Involve the designer only for actual design/scope decisions or essential field actions requiring the designer. Except for the initial directive, issue subsequent correction/implementation directives only after verification of an implementer request. Register the complete directive in GitHub and provide the implementer with a copy-ready title and pinned commit link. Do not include time allocations in implementation directives.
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

## 4-1. Experiment-driven refinement and procedural minimization
- The implementer's objective is product refinement through experiments and analysis of actual results. Authentication, checks, approvals, builds, signing and test preparation are means to that end; procedures must never become objectives in themselves.
- Do not arbitrarily create or expand complex authentication processes, redundant checks, additional approval gates, repeated inputs, separate runners or ceremonial procedures that do not directly contribute to the objective, mandatory safety/security or evidence reliability. Prefer reusing already approved and verified information, valid certificates, artifacts and testers.
- Automate necessary checks within the implementer's responsibility and consolidate them into a single execution procedure wherever possible. Do not require the designer to re-enter or reconfirm the same facts, execute unnecessary commands or resubmit duplicate evidence. Request only essential field actions that the designer must personally perform, and keep those requests concise.
- Do not respond to failure by adding procedures as a substitute for a solution. Analyze actual failure causes and measurements, then select the smallest product changes that directly serve the objective. Define hypotheses and decision criteria before experimentation and judge improvement by results.
- Retain mandatory safety, security, signing and recovery requirements, raw-evidence integrity and independent verification criteria. Use the simplest method that satisfies them. Only when a new mandatory procedure is unavoidable, document its concrete necessity and why no alternative suffices. Do not add or relax mandatory requirements for mere convenience or formal completeness.

- Experiment runners must not block retries based on one-shot execution locks, persistent .used/consumption markers, past execution counts or prior approval usage. Within approved experiment scope, the designer and implementer may rerun as needed after failures or interruptions and for reproducibility, comparison or remeasurement, without per-invocation approval or re-signing. Only prevention of actual concurrent driver-update conflicts is permitted, using a temporary OS resource automatically released when its process terminates. Preserve past run records solely as evidence. Treat actual unmet safety prerequisites, such as an unrecovered device, an active operation or invalid signing, separately. This rule supersedes earlier directives imposing one-shot approval consumption, permanent locks or blanket bans on retries. It does not require pointless automatic repetition and retains prohibitions on reinstalling known unsafe binaries and step-specific performance gates.

## 5. Open source and release
Maintain a publicly buildable independent project and documented public PCM interface. Keep proprietary code, credentials, personal data and signing secrets outside this repository. Use least-privilege CI, reviewed changes, verifiable artifact provenance and maintainer release approval. Do not represent third-party signing support as approved before written confirmation. No release without a recorded license and actual verification.

## 6. Bilingual official documentation
- Korean is the designer's approval reference; English is the official public counterpart. Objectives, requirements, scope, status, numerical values and acceptance criteria must be semantically identical.
- Maintain paired English and Korean README, constitution, charter, signing readiness, security policy, changelog, research reports, experiment plans and reports, implementation directives, independent verification reports and user guides. Append _KO before the extension of the English filename for its Korean counterpart.
- Include reciprocal language links and revise both versions in the same commit. Resolve omissions or distortions before approval.
- Use English identifiers in source code and APIs. Both languages reference the same license originals, source revisions, measurements, raw data and binaries; do not duplicate data solely for translation.

## 7. Substantive research and experimental records
- The repository documents genuine research, experiments, development and maintenance, not artificial activity for signing eligibility. Never fabricate history or use empty activity to imply progress.
- For each actual investigation record its question, sources (URLs, accessed date and exact source revision or symbol where applicable), findings, limitations and resulting decision. Distinguish documented facts, hypotheses and measured results.
- Before each experiment identify its purpose, hypothesis, candidate and fixed comparison boundaries, test environment (OS, toolchain, source SHA, device, format, settings, load and clock), input stimulus, reproducible commands, procedure and acceptance criteria.
- Preserve actual raw evidence (redistributable input, output or exact sequence comparison, timestamps, logs, measurements, artifact hashes, test script revision) and failed runs. Record expected versus observed, exact-match count, altered/missing/duplicate frames, discontinuities, latency distribution and sample count where applicable. Mark missing evidence and limitations explicitly. Never infer measured latency from buffer size.
- Assign stable research and experiment IDs; link reports to source SHA, raw evidence and the implementation or decision that used them. Do not overwrite original observations; append corrections with reason and reference. Do not publish private data, credentials, protected audio or proprietary source.
- Keep meaningful records in research/, experiments/ and docs/; store small redistributable evidence in the repository, and large public evidence through stable versioned artifacts with SHA-256 and retrieval instructions. Reports are bilingual; raw evidence is shared.
- Adopt a method only with evidence that it meets the mandatory bit-perfect constraint and has the best measured latency among tested valid candidates under equivalent conditions. Unmeasured candidates remain open; do not claim a global optimum from a limited experiment.

## 7-1. Implementer and verifier GitHub record obligations
- **Implementer:** Upon completion of correction/implementation, upload the entire verification request to GitHub. Record actual change SHA, experiments/refinement, successful, failed and unexecuted results and evidence; provide the verifier with the title and pinned commit link.
- **Verifier:** After receiving and verifying the implementer's request, upload the full verification result and resulting correction/implementation directive to GitHub. Except for the initial directive, do not issue follow-up directives before receiving the verification request. Provide the implementer with the title and pinned commit link.
- **Complete record:** GitHub must contain the entire experiment and refinement history: objective, hypotheses, conditions, methods, source/artifact identity, every run result (success/failure/interruption), verification, decision, adoption/hold/rejection, follow-up directives and corrections. Apply section 6 bilingual same-commit and section 7 raw-evidence preservation/privacy/security rules. For nonpublic or large raw evidence, record secure preservation location, hash, retrieval method and restrictions in GitHub. Never portray missing or unmeasured work as success. Reuse existing records; do not introduce duplicate documents or ceremonial checks.

## 8. Candidate screening and actual testing
Use the following sequence to narrow research and testing, reusing existing published research, implementation and verification evidence rather than repeating established work.

1. **Search screening:** collect relevant existing technologies, research, open-source implementations and prior verification results. Record all materials actually reviewed, their sources and candidate inclusion or exclusion reasons.
2. **Feasibility screening:** evaluate the first-stage candidates for technical, environment and license feasibility. Advance feasible candidates; exclude demonstrably infeasible candidates with evidence. Keep insufficiently evidenced candidates on hold rather than declaring them impossible.
3. **Objective screening:** evaluate feasible candidates against the mandatory bit-perfect constraint and the prospect of minimizing acquisition/delivery latency. Prioritize existing evidence and implementations. Record the reasons for advancing, excluding or holding each candidate; this screening is not proof of measured performance. Do not assume bit-perfect or rank unmeasured latency as established fact.
4. **Actual verification and testing:** concentrate direct experiments on the third-stage candidates and unresolved questions necessary to decide among them. Record all verification methods, conditions, reproducible tests, raw evidence, successful and failed results and final selection rationale according to section 7. Exclude candidates that fail bit-perfect; compare measured latency only among qualifying candidates under equivalent conditions.

Publish the research trail and candidate decisions at each stage in English and Korean. The methods of acquisition are not objectives. Reuse applicable existing implementations; modify only what is missing or unsuitable and develop new functionality only when needed. No arbitrary candidate count, redundant research or fabricated activity is required.
