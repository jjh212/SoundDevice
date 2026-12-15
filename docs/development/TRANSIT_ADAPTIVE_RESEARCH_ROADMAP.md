# DSDPCM Sound Device — Adaptive supply research roadmap
[한국어](TRANSIT_ADAPTIVE_RESEARCH_ROADMAP_KO.md)

2026-12-16 KST · Designer decision · Research objective registration, not an implementation directive.

## 1. Technology structure
- Foundation: H=S. Match actual host supply frames H to Sound Device delivery frames S.
- Adaptive clock recovery (T/x): research calculation of a recovery coefficient responsive to the execution environment instead of a fixed coefficient.
- Adaptive sample-frame configuration: research selection of the smallest stably supported supply period in the execution environment, respecting actual host negotiation.
- Build on existing adaptive timer wake, safety spacing and refill protection. Preserve PCM acquisition/delivery boundaries and lossless supply.

## 2. Sequence
1. [SH01 cumulative H32 8/8 successful policies](STEP08/SH01_H32_BASELINE_REVIEW.md) obtained.
2. Refine supply stability and freeze existing successful algorithms as Golden baselines.
3. Design and research adaptive T/x and adaptive sample-frame configuration; compare against successful fixed baselines and verify adaptation across execution environments.
4. Decide applicability and adoption from actual results, preserving differences in negotiation authority across shared mode, WASAPI exclusive and ASIO.
5. Retain the existing mandatory integration, compatibility and distribution completion criteria.

Prioritize P01 lossless continuous supply; measure and compare P02–P06, supply stability, latency and resource costs. Do not prematurely relax H32. Protect existing Goldens and successful evidence.

Current implementation directives and product sources remain unchanged. Detailed design, measurement and final adoption of new adaptive technology require subsequent authorization and independent verification.


## 3. 2026-12-16 designer decision — expanded follow-up scope
Maintain [refinement element registry](SUPPLY_REFINEMENT_ELEMENT_REGISTRY.md) and research enablement/intensity of individual and combined techniques and connection-scoped adaptive contract management. Distinguish initial assessment cost from normal delivery latency; preserve lossless PCM and safety. Detailed design/measurement after SH02-R2 and Golden freeze. [Current close/resumption record](CAPTURE_HANDOVER_20261216.md). Specific settings/control policies and performance targets not fixed. Existing directive unchanged.
