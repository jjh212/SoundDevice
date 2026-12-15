# DSDPCM Transit Technology — Adaptive supply research roadmap
[한국어](TRANSIT_ADAPTIVE_RESEARCH_ROADMAP_KO.md)

2026-12-16 KST · Designer decision · Research objective registration, not an implementation directive.

## 1. Technology structure
- Foundation: H=S. Match actual host supply frames H to Sound Device delivery frames S.
- Adaptive clock recovery (T/x): research calculation of a recovery coefficient responsive to the execution environment instead of a fixed coefficient.
- Adaptive sample-frame configuration: research selection of the smallest stably supported supply period in the execution environment, respecting actual host negotiation.
- Build on existing adaptive timer wake, safety spacing and refill protection. Preserve PCM acquisition/delivery boundaries and lossless supply.

## 2. Sequence
1. Complete the current [SH01-rc.3](STEP08/SH01_RC3_H32_REMAINING_DIRECTIVE.md) and subsequent eight-rate H32 P01 work.
2. Refine supply stability and freeze existing successful algorithms as Golden baselines.
3. Design and research adaptive T/x and adaptive sample-frame configuration; compare against successful fixed baselines and verify adaptation across execution environments.
4. Decide applicability and adoption from actual results, preserving differences in negotiation authority across shared mode, WASAPI exclusive and ASIO.
5. Retain the existing mandatory integration, compatibility and distribution completion criteria.

Prioritize P01 lossless continuous supply; measure and compare P02–P06, supply stability, latency and resource costs. Do not prematurely relax H32. Protect existing Goldens and successful evidence.

## 3. Intellectual property and publication scope
Register Sound Device as a candidate for independent patent filing review. This public document records only technology names, research objectives and scheduling. Unfiled new calculation formulas, detailed control policies, implementations and draft claims are to be managed separately in private, not published here. Prior-art research, existing disclosure history and filing strategy require review. Registration here does not establish patentability, patent filing/grant or research success.

Current implementation directives and product sources remain unchanged. Detailed design, measurement and final adoption of new adaptive technology require subsequent authorization and independent verification.
