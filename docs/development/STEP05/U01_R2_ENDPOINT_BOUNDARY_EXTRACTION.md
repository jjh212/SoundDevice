# STEP05–07 — Extract the endpoint transition boundary from existing recovery evidence
[한국어](U01_R2_ENDPOINT_BOUNDARY_EXTRACTION_KO.md)

2026-12-12 KST. Work under the existing [implementation autonomy directive](https://github.com/jjh212/SoundDevice/blob/c2e5962867d50041afd9e66cdfeb541cd6888e55/docs/development/STEP05/U01_R2_STAGE2_IMPLEMENTATION_AUTONOMY_DIRECTIVE.md) and [latest recovery inspection](U01_R2_MAPPED_ARM_RECOVERY_INSPECTION_RESULT.md). Product control 1cc792f2, candidate e2a0cb67; field installation remains HOLD.

Reviewed Probe calls in the failed runner 8027679058725e0f7f40a2f04109562b6a4726e2 directly: BeforeEndpoint → AfterStagingEndpoint → DiagnosticEndpoint → RestoredEndpoint. Each JSON records the endpoint ID identified by the existing tester. These observations distinguish staging-only, candidate devcon update and rollback update boundaries. The complete original JSON files are not present in Git and the original archive is not accessible in the current conversation.

[Export_R2_ArchivedEndpointBoundary.ps1](Export_R2_ArchivedEndpointBoundary.ps1) verifies the pinned manifest SHA256 and the four files' lengths and SHA256, then outputs ID changes, the first observed transition, and SetupAPI entries in the manifest. This is offline evidence extraction, not a new measuring tool or field retest. It does not access or change live endpoints, registry, devices, drivers, settings or trust. No administrator privileges needed. Windows execution and results are pending. An observation boundary does not establish direct causation or routing recovery. Missing evidence stops the extraction. Exact GUID gate, product and signed package unchanged. Test 2 FAIL, recovery HOLD, Test 3 and STEP08 remain prohibited.

This records preparation for existing evidence review; it is not a request for independent approval.
