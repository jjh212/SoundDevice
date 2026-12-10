# Sound Device — STEP 09 implementation directive
English | [한국어](DIRECTIVE_KO.md)

## Objective
**Complete an actual independently installable Release x64 test-signed distribution package.**

## Governing rules and identity
Repository jjh212/SoundDevice, branch `codex/e02-product-development`. [Overall directive](../../IMPLEMENTATION_DIRECTIVE.md) · [Schedule](../../E02_DEVELOPMENT_SCHEDULE.md) · [Constitution](../../../AGENTS.md).
Before starting, record the preceding independent approval SHA and actual product SHA. Registration of this document is not authorization to start.

## Mandatory reuse
Final product source approved through STEP 08, public contract, independent receiver and existing build/signing rules.

## Implementation and confirmation scope
Perform final-source Release x64 build under existing approval boundaries. Package actual SYS/INF/CAT, receiver, public contract, dependencies and install/removal instructions. Verify actual test signing and catalog; preserve SHA-256, source and build identity.

### Apply final product naming specification
Apply the FIXED product identity in the overall directive to actual package metadata and installation/removal documents: brand DSDPCM, lineup Sound, product Device, full name DSDPCM Sound Device, Windows device name DSDPCM (Sound-Device), driver name Sound-Device, manufacturer DSDPCM. Internal filenames, service names and hardware IDs are not separately fixed.

Reuse names applied early in STEP 04. Do not build separately or change internal identifiers for naming alone. Final package/document consistency verification remains in this step.

## Prohibitions
No unnecessary full rebuild, private-key disclosure, labeling test signing as production signing or substituting build for STEP 10 distribution verification. Retain the common prohibitions and preservation rules of the overall directive.

## Completion criteria
Final-source build, SYS/INF/CAT, independent receiver, public contract, necessary dependencies and install/removal instructions; verify signature/catalog

Register pinned product SHA, actual changes or evidence that no change is required, self-check/actual confirmation results and remaining defects on GitHub; request independent verification. Verifier decides progression. Reuse valid existing evidence and never mark unverified facts PASS. Work budgets are managed separately in the schedule.
