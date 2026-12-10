# STEP04 — Early application of fixed product naming
English | [한국어](NAMING_KO.md)

Additional designer authorization, 2026-12-10. Repository jjh212/SoundDevice, branch codex/e02-product-development. Intake HEAD c9c947a68b0ef7d1ceb2272ec5cfcc1a38350c99, intake product 05867ec1651afa35396be3f29621fb06ccf02fd5. Inherit HEAD containing this directive. [Overall FIXED specification](../../IMPLEMENTATION_DIRECTIVE.md) · [Minimum test scope](FIELD_SCOPE.md) · [Recheck](RECHECK.md).

## Objective
Apply fixed product names before the first STEP04 test build. Confirm in the existing single test build/install without another step or build. Preserve STEP04 functional objective and STEP09 final build.

| Field | Fixed name |
|---|---|
| Brand | DSDPCM |
| Lineup | Sound |
| Product | Device |
| Full name | DSDPCM Sound Device |
| Windows device name | DSDPCM (Sound-Device) |
| Driver display name | Sound-Device |
| Manufacturer | DSDPCM |

## Assigned actions
1. Map actual product INF ProviderName, StdMfg, DeviceDesc, service DisplayName, render interface FriendlyName and other user-facing/package metadata to their fixed roles. Remove sample display names such as VS_Microsoft, AudioCodec Device and AudioCodec Speaker in current AudioCodec.inf. Distinguish service display and internal service names. Distinguish OS-generated speaker prefixes/suffixes and record actual display. No unnecessary system changes to control automatic OS display.
2. Update audiocodec friendly-name filter in PcmStep04Test.cpp and display-name dependencies in the field procedure being revised under FIELD_SCOPE. Preserve connected adapter InstanceId and existing hardware/service/package identity checks; no name-only target selection. Preserve prior rollback package display names and working identity checks.
3. Preserve internal ROOT\\AudioCodec hardware ID, AudioCodec service and SYS/INF/CAT filenames, interface GUID, public ABI, PCM delivery path, signing certificate/publisher, license and upstream attribution. No frozen research/original changes, unrelated refactoring or functionality changes.
4. Combine with minimum test-build directive. Register pinned corrected source/script SHA and display-name change list; request independent recheck. After authorization, capture actual installed Windows device name, driver display/manufacturer and render endpoint display within one field run. No naming-only build/install. Preserve pre-execution authorization and recovery conditions.
5. STEP09 reuses fixed naming for final package/document consistency; STEP10 verifies final installed distribution display. Existing budget and steps unchanged.

Naming application is directed, not source modification/build/install/display PASS. Reviewer has not changed product source.
