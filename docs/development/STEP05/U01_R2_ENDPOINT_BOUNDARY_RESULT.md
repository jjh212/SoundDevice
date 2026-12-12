# STEP05–07 — Recovery evidence endpoint transition result
[한국어](U01_R2_ENDPOINT_BOUNDARY_RESULT_KO.md)

2026-12-12 KST. [Extraction implementation](U01_R2_ENDPOINT_BOUNDARY_EXTRACTION.md) @ c1d476392a1fa136c85b9466f03d5108bd8a1f23. The owner's PowerShell console output is recorded with its meaning preserved in [JSON](evidence/U01_R2_S2_20261212-030647/EndpointBoundaryConsoleTranscription.json). Original field JSON files were not independently rehashed in this session. Successful JSON output from the command with pinned blob and PowerShell parser checks reports matching manifest and all four file lengths/hashes. DeviceChanged false. Prior Test 2 FAIL and RECOVERY_HOLD remain.

| Observation | GUID | Original file SHA256 |
|---|---|---|
| BeforeEndpoint | `690a1ba6-c779-42bb-9a53-acd1e2563c37` | `158C8462A16BF80D0D386E44A67888F2C4154C4AD659807BCED834EF2C824827` |
| AfterStagingEndpoint | `690a1ba6-c779-42bb-9a53-acd1e2563c37` | `158C8462A16BF80D0D386E44A67888F2C4154C4AD659807BCED834EF2C824827` |
| DiagnosticEndpoint | `8a392678-623c-4a1e-9385-34bd0b427eb8` | `0B3131D3044085A6E3E574E641EE34BE423D97E9B574E333ADE4B7D977E35D20` |
| RestoredEndpoint | `372faa0a-b579-472d-9701-c0b90083d497` | `E5CDAB8A034A57A561F74E524C0FB52FD64F28B126D6B4485F1100F402CB9FF5` |

The staging-only before/after observations have identical IDs and file hashes. The first observed change is AfterStagingEndpoint→DiagnosticEndpoint (after candidate update), and the second is DiagnosticEndpoint→RestoredEndpoint (after rollback update). This agrees with the actual Probe order in the previous runner. An explanation attributing the change solely to rollback or staging does not fit the observations. Exact internal regeneration time and cause, intermediate changes, feasibility of recovering the original GUID and actual app routing remain unproven. Zero manifest entries match SetupAPI by name. Preserve the original evidence. This extraction is not a new experiment.

## Safety blocker and next action
The [latest recovery inspection](U01_R2_MAPPED_ARM_RECOVERY_INSPECTION_RESULT.md) reported the original GUID absent, restored GUID active, and verified existing rollback SYS/INF/CAT and new candidate signed identities. Product candidate e2a0cb67 and signed artifacts remain unchanged. Retain the strict existing preinstallation identity and original GUID restoration gates. Do not redefine the current GUID as the original. No device/registry changes, repeated installations, rebuild or signing. Existing evidence does not establish a safe exact-GUID restoration procedure.

Source work that does not require design changes may continue under existing autonomy. To lift the field execution blocker, establish a safe original GUID restoration path or obtain explicit designer approval of a distinct recovery contract. An alternative for consideration is restoring and verifying actual output routing, endpoint function/topology and original driver identity using supported normal Windows/app settings. Record changed GUIDs and never claim identity with the original ID. No approval, implementation or execution of this alternative or relaxation of any gate has occurred. Test 2 FAIL, recovery HOLD, Test 3 and STEP08 remain prohibited.
