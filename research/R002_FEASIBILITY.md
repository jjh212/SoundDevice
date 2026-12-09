# R002 — Second-stage feasibility screening

English | [한국어](R002_FEASIBILITY_KO.md)

Date: 2026-12-10 KST. Input: [R001](R001_SEARCH_SCREENING.md) at a63e326cf94e79512e8c0b1f6877674ee4545de2; AGENTS §8. All 15 candidate IDs reviewed by targeted source, documentation, license and repository structure inspection. See [source register](R002_SOURCES.md) and [prior sources](R001_SOURCES.md).

## Criterion and limits

PASS means a source-supported reusable foundation or existing transport with apparent licensing feasibility, not a finished device or final license approval. HOLD means missing rights, independent-build or reuse evidence. EXCLUDE means the current delivered path conflicts with agreed scope or license requirements, not that every conceivable adaptation is impossible. Driver frameworks and transport mechanisms are distinct layers. No source import, build, installation, runtime measurement, or certificate application was performed. No new performance ranking.

| ID | Candidate | Status | Rationale |
|---|---|---|---|
| C01 | SimpleAudioSample | PASS | MS-PL; WaveRT render DMA access. Capture generates tone and render saves to file; live consumer transport needed. |
| C02 | SysVAD | PASS | MS-PL; render DMA access and endpoint infrastructure. Simulated capture and file sink need replacement. |
| C03 | SdcaVad | PASS | MS-PL ACX/SDCA sample. Render packet processing exists; SaveData/tone sink need replacement. Confirm target OS/WDK compatibility. |
| C04 | ACX AudioCodec / ICL Forge | PASS | Microsoft MS-PL base only: device circuits and common render packet engine. ICL derivative not independently inspected/licensed, excluded from pass. |
| C05 | SpatialAudioLab | HOLD | Actual overlay and user IOCTL client exist. Overlay reuse permission unconfirmed; upstream MS-PL conflicts with driver README's MIT description. No import until clarified. |
| C06 | Cableloom | PASS | MIT; integer decode/encode, queue, QPC clock, paired render/capture path. Fixed 48 kHz stereo and equal width; overflow/underflow and delayed timer can lose/insert frames. Direct consumer interface and wider formats require adaptation. |
| C07 | Virtual Audio Driver | PASS | MIT + MS-PL notices; render data accessible, but capture emits zeros and render saves to file. Reuse endpoint foundation only. |
| C08 | Synchronous Audio Router | EXCLUDE | GPL source; mapped WaveRT and ASIO byte transfers. Delivered route depends on physical ASIO interface/host; standalone route would require adaptation. Not a rejection of GPL or of the underlying technique. |
| C09 | Scream | EXCLUDE | MS-PL; network or external IVSHMEM device. Existing self-contained local consumer path not established; retain reference. |
| C10 | AudioMirror | HOLD | MIT root; SysVAD-derived ring/stream, but upstream license/provenance for imported portions unresolved; incomplete author status and ring overflow/wrap handling need review. |
| C11 | DeckX | PASS | Moved repo resolved; MIT + MS-PL notices. Endpoint foundation only. Current ring truncates PCM24/32 to 16 bits; zero-fills underflow. Existing transport excluded as-is. |
| C12 | Virtual Audio Wire | EXCLUDE | Legacy WaveCyclic; bundled Microsoft Limited Public License 1.1 §3F imposes platform limitation, inconsistent with required OSI-approved licensing. No general project-wide grant established. |
| C13 | SweetlyAudioDrivers | HOLD | MIT-0-style root grant; real WaveCyclic byte ring. Older Microsoft copyrighted source's original grant/provenance unresolved; overflow drop and zero-fill. |
| C14 | MicDeck | HOLD | MIT driver license; current cable converts to float stereo and re-encodes. WDK/runtime gate unresolved per KNOWN_GAPS; verify independent build and reusable raw path before promotion. |
| C15 | Virtual Cables | EXCLUDE | BSD-2-Clause; byte ring, separate USB/IP driver and local USB/IP server. Current network transport protocol conflicts with no-network scope even on loopback. Keep alternative signing architecture as reference. |

## Key source observations

- C06 core.hpp: integer sign extension and same-width encode support sample-value preservation in the ordinary path, not an entire-stream proof. DelayLine inserts initial zeros, overwrites on overflow and returns zero on empty; adapter.cpp resets queues on RUN transitions and discontinuities, uses QPC and a 1 ms nominal timer. Nominal period is not measured latency.
- C11 converts 24/32-bit samples to 16 bits in its loopback writer and widens them on read. Lower bits are lost for general input; no test is needed to establish this specific code limitation. Only the driver base advances, not that transport.
- C05 offers a particularly relevant direct transport design reference: actual patch and client implement capture ring, bounded IOCTL read/stats/reset, format tracking. Its authors report prior MAT testing, not our PCM validation. The README's MIT description of the pinned Microsoft upstream conflicts with that upstream's MS-PL LICENSE. Do not copy the overlay unless its license/provenance is established.
- C14 decodes to float stereo and encodes again. It cannot be assumed general bit-perfect, especially for arbitrary PCM32. The known-gaps document reports no completed WDK compilation/load in its stated environment. This does not prove a subsequent build impossible.

## Outcome and handoff

7 PASS: C01,C02,C03,C04,C06,C07,C11 (six foundations, one existing paired-endpoint transfer). 4 HOLD: C05,C10,C13,C14. 4 EXCLUDE as delivered: C08,C09,C12,C15. Holds may re-enter once gaps are resolved. Excluded paths remain references; scope changes require approval. The current seven are eligible for stage 3 only. Determine required modifications, acquisition boundary, complete independent consumer path, supported formats and objective-function plausibility. No claim of bit-perfect achievement or lowest latency; actual sequence and latency testing remains stage 4. All signing eligibility and final source-license clearance remain pending.
