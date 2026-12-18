# Sound-Device upgrade — ASIO Native DSD scope

English | [한국어](NATIVE_DSD_SCOPE_KO.md)

The target formats are **DSD16, 32, 64, 128, 256, and 512** in the 44.1 kHz family and **DSD16/48, 32/48, 64/48, 128/48, 256/48, and 512/48** in the 48 kHz family. Use one Native DSD transport path parameterized by the multiplier and rate family. Windows paths use PCM.

Define ASIO format negotiation, channel format and bit order, buffer units and packed length, capture position, and receiver interpretation together. Preserve the existing PCM receiver contract and handle PCM-to-DSD and DSD-to-PCM transitions by ending the session and renegotiating.

STEP 03 implements the common path. STEP 04 verifies **30 continuous seconds for each of the 12 combinations** using known reference signals. Allow zero bit mismatches, gaps, and duplicates in each channel. Check for data carried over during PCM/DSD transitions, DSD family changes, and restarts. Record HQPlayer negotiation and uninterrupted reception for the output combinations actually exercised.

December 18, 2026 KST. This records the agreed scope. STEP 03 authorization is tracked in its implementation directive.
