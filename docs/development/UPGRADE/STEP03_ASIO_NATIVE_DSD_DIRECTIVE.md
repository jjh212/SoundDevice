# Sound-Device upgrade STEP 03 — Common ASIO Native DSD transport

English | [한국어](STEP03_ASIO_NATIVE_DSD_DIRECTIVE_KO.md)

**Authorized to start.** Carry forward the route verdicts from [combined Windows PCM verification](STEP05_06_WINDOWS_PCM_HIGH_RATES_INDEPENDENT_REVIEW.md) and the accepted ASIO PCM baseline. STEP 03 implements the common transport for [the 12 Native DSD combinations](NATIVE_DSD_SCOPE.md).

1. Pin the ASIO PCM source accepted in STEP 02. A Native DSD-capable player writes to Sound-Device's **ASIO output channels**. Sound-Device delivers the negotiated bitstream to a separate **DSD-aware consumer interface**. Use the independent receiver as the first test consumer. Sound-Scope will use this contract. This STEP does not add an ASIO input or WASAPI capture endpoint for arbitrary third-party consumers.
2. Implement ASIO I/O mode selection and channel format reporting for 16, 32, 64, 128, 256, and 512 times both 44.1 and 48 kHz. Record the negotiated sample type, per-channel bit order, host buffer unit, valid bits and byte length, sequence, and position unit in the contract and source. Apply the existing timing basis after determining the negotiated unit. Preserve Native DSD without dithering, resampling, or DSD-to-PCM conversion.
3. Preserve the existing PCM consumer ABI and behavior. Require a DSD-aware consumer to interpret DSD records and have other consumers reject the session explicitly. Drain and end the existing session and renegotiate when switching between PCM and DSD or between DSD families.
4. Use synthetic submission and independent reception to verify format identification, per-channel bit preservation, normal stop, restart, and zero carryover between sessions. Pin the candidate and tools for STEP 04's 30-second measurements by rate. Submit the source SHA, DLL and receiver hashes, implementer results, unrun cases, and pinned GitHub link.
