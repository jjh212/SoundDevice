# Mapped render arm candidate lab signing verification
[한국어](U01_R2_MAPPED_RENDER_ARM_LAB_SIGN_RESULT_KO.md) | English

2026-12-12 KST. The designer signed the e2a0cb67 x64 diagnostic package with the existing lab certificate. The supplied archive SoundDevice_MappedArm_20261212-053044_ffc2d863_LabSigned.zip is 40,363 bytes with SHA-256 8E685DAB84170867C9CA22A3F85CBF8888B06DD490898F099F12262179B9EF31. All 13 members passed CRC, without duplicate normalized paths.

| File | SHA-256 |
|---|---|
| Signed SYS | 24D7E6F3EB76F22E18C58D4B2B7D7E5AA021DD2951B5C6BFA5D4D968BE7246F8 |
| INF | 0137774A3C125A60D865FC6812AF79186B69991BBFF26DF55D4FA7AC42CA1018 |
| Signed CAT | 64BECC0724720D5EF0458E6DE2E30065FD6C122C590AA9A1A506B169C9032A1E |

Cryptographically checked the embedded SYS and CAT PKCS#7 signatures. The signer thumbprint is 0E68E3B06A37FF62454387597B7BB463242015CB for both. The four supplied SignTool logs report successful Authenticode and catalog membership verification, with zero warnings and errors. The normalized 57,856-byte SYS image exactly matches the unsigned build. The INF, build identity and complete 44-file source map match the unsigned evidence. The signer expires at 2026-12-19 01:43:22 KST, without timestamping.

The final ZIP checker failed because Inf2Cat emitted audiocodec.cat and the expected entry was compared case-sensitively as AudioCodec.cat. The fix makes the path comparison case-insensitive while retaining unique entry and hash checks. The submitted archive needs no new signature or repackaging. Verification here is for the lab-signed package. The active boot policy, installation/load and original endpoint restoration have not been checked for this trial. Stage 2 still requires a verified current device and recovery path. Stage 3 follows Stage 2 acceptance.
