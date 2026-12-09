# DSDPCM Sound Device — Project charter

English | [한국어](PROJECT_CHARTER_KO.md)

Established 2026-12-10 (KST). Development scope agreed; implementation not started.

## Technical objective
Mandatory constraint: bit-perfect PCM, zero sample alteration, loss or duplication, at the explicitly agreed comparison boundary.
Optimization variable: acquisition and delivery latency, lower is better.
Means: shared mode, exclusive mode, and other supported PCM acquisition mechanisms. No method is preferred a priori. Choose the fastest measured candidate that meets the mandatory constraint under equivalent conditions.

PCM identity includes sample sequence, channel order, sample rate and valid precision. Define exact representations and input/output boundaries before each test. Do not confuse Windows mixer output with the original application samples. If pre-mixer identity cannot be verified, label it separately; do not make a source-bit-perfect claim. No sample conversion, dithering or gain processing inside the device.

## Distribution objective
Mandatory: a viable lawful route that does not require the individual maintainer to register a business.
Optimization: minimize initial and recurring signing/certification costs.
Means: open-source sponsorship, institutional signing arrangements, eligible individual signing services and other compliant methods. Do not misrepresent identity, eligibility or publisher ownership. No purchase or binding application without maintainer approval.

## Product boundary
Windows apps -> acquisition endpoint -> lossless PCM transport -> documented external consumer interface.
The Device is acquisition-only; external processors and physical audio output are out of scope. The Device must remain independently usable and buildable without any proprietary DSDPCM component. No telemetry or network transport. Support for particular applications and formats is to be established by tests, not assumed.

## Development gates
0. Establish public repository, charter, constitution, security policy and signing readiness plan.
1. Review upstream candidates (including Microsoft SimpleAudioSample and SysVAD); pin source revision, review licenses and dependencies, select base and register license/attributions.
2. Define PCM acquisition and consumer contract, format scope, boundaries, failure semantics and latency test protocol. Decide supported Windows/WDK versions and isolated test environment.
3. Establish auditable public build and a minimal acquisition path. Verify exact sequence delivery and stream continuity with redistributable deterministic signals.
4. Compare viable acquisition/transport methods and buffer configurations; select lowest observed latency among bit-perfect candidates. Verify real application compatibility, sustained stability and cleanup.
5. Publish documented source and accurately labeled test release where permitted. Seek eligible signing assistance; confirm production driver signing and applicable distribution requirements before any production release.

Do not invent calendar deadlines or achieved latency values. No driver source, supported format range, interface ABI, numeric latency target, base selection or signing approval is claimed at initialization.
