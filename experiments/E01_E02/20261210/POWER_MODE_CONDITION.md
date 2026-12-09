# E01/E02 — Fixed power-mode test condition (2026-12-10 KST)
English | [한국어](POWER_MODE_CONDITION_KO.md)

The designer reports that the current Windows power mode is “optimal” (designer's wording), not high performance, and decided to retain it to test under conditions representative of ordinary users.

- Preserve the current power mode for R14 onward descending stability trials. Do not introduce high-performance mode, power-plan changes, CPU affinity, power-management or DPC-related tuning as means of achieving a pass.
- Preserve the existing E02 ACX driver, PCM integrity and real-time clock gates, and measurement boundary. Establish a safe acquisition size under current conditions.
- Where feasible, record the active power plan and Windows power mode using read-only queries. An active plan GUID alone does not establish the power-mode overlay.
- The designer described the current condition after R13; the complete power-mode history of R01–R13 has not been independently confirmed. Exact Windows UI label/settings, DPC load distribution and difference from high performance have not been measured.
- Any high-performance comparison is a separate reference trial requiring designer approval. No new trial or system change was performed by this decision.

Evidence: [R13 result](R13_RESULT.md), designer power-mode decision. Preserve existing experiment records.
