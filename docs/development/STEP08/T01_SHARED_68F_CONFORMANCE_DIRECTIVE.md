# STEP08 — T01 shared-mode 68f specification conformance directive
[한국어](T01_SHARED_68F_CONFORMANCE_DIRECTIVE_KO.md)

2026-12-13 KST. Designer confirms all-mode 68f FIX and retirement of former 52/72/480/4800 per-mode supply specifications. [Final specification directive](../STEP05/PROBLEM_REFINEMENT/P01_FINAL_68F_180S_DIRECTIVE.md), [T01 independent review](T01_STABLE180_INDEPENDENT_REVIEW_T02_DIRECTIVE.md). Intake HEAD 17337b09586c4678e9bb3a1b8c61cb89e904fead.

## Decision correction
Preserve measured T01 P01 12/12, eleven format restorations, successful 180s observation and pop/tick results. However, actual shared supply at 480f/48kHz (10ms) does not conform to fixed 68f (1.416667ms). Do not carry it forward as a nonblocking OPEN. Prioritize T01 specification conformance; hold T02 start. Supersede only conflicting prior progression instructions and preserve success/failure history.

## Requirements
- Compare actual P1 acquisition and P2 supply sizes/periods, Windows Audio Engine/ACX negotiation, driver declared/supported periods, actual shared-path configuration and source implementation. Identify the origin of 10ms; do not assume legacy 480/4800 configuration or engine negotiation without evidence.
- Retain 68f time-based mapping at 48kHz and 1ms declaration contract. Identify feasible paths for rate mappings 62/68/125/136/250/272/500/544f. Make only necessary compatibility corrections; preserve successful P01 scheduler/PCM/ABI/exclusive path.
- Do not claim 1.416667ms supply by post-splitting or grouping 480f input into 68f pieces. Verify actual acquisition/supply timestamps and periods. No PCM alteration/insertion/deletion, OS policy bypass or arbitrary system changes. If Windows shared engine constraints prevent the fixed specification, report actual evidence and supported alternatives. Do not adopt 10ms or relax the specification without designer approval.
- Preserve P01 exactness/normal supply and actual format-transition compatibility; record P02–P06. 68f is fixed product specification, not a new arbitrary numerical performance gate. Reuse existing 180s observation/free changes/transition and pop-tick verification; conduct only necessary actual checks. Manage observer display and transition overhead separately.
- Reuse existing evidence/source analysis first; register bilingual cause and solution or evidenced constraint in GitHub, request verification with pinned link. Retain T02–T08 scope. Registration is not product source modification or new field test result.
