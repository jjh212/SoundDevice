# R001 — First-stage search screening: Windows PCM acquisition

[Korean / 한국어](R001_SEARCH_SCREENING_KO.md) | English

Date: 2026-12-10 (KST). Stage 1 only. Relatedness is the admission criterion; no candidate is approved for code import, implementation or production signing. See [common search and source register](R001_SOURCES.md). The two search rounds and pinned README, repository metadata, license/notice and selected tree checks are the evidence of this screening, not a source-code audit or runtime test.

## Search objective and boundaries

Reuse existing Windows virtual audio endpoint and lossless PCM delivery implementations rather than repeat established work. Mandatory: exact PCM identity at agreed boundaries, no sample loss or duplication. Optimize acquisition and delivery latency among qualifying methods. Shared/exclusive are means. Device-only acquisition; no DSP, physical output, network transport or proprietary component dependency. Existing physical endpoint WASAPI loopback and VB-CABLE are comparison references, not a proposal to restore the discarded architecture.

## Established technology (documentation evidence)

- Microsoft documents WaveRT cyclic-buffer interfaces and low-latency audio DDIs, event-driven WASAPI shared/exclusive buffering, and IAudioClient3 small shared engine periods. Actual supported periods depend on device/driver and application configuration; none of these documents proves our measured latency.
- Exclusive mode bypasses the shared engine but needs an accepted device format. Shared engine conversion/mixing can change application-source PCM. Define both application-source and device-input boundaries; do not equate them. WASAPI loopback operates in shared mode, not exclusive mode.
- PortCls/WaveRT and ACX are driver framework candidates, WASAPI/KS are interfaces, shared/exclusive are streaming modes, and ring/IOCTL/shared mapping are transport options. Compare coherent end-to-end candidate paths later.
- The official SysVAD README at the pinned revision explicitly identifies tone-generated simulated capture/loopback and expected HLK failures for absent functionality. This sample is a reusable foundation, not proof of actual PCM delivery.

## First-stage candidates — 15 related implementations or reference bases

| ID | Candidate | License evidence (not approval) | Admission reason | Unresolved / next screening |
|---|---|---|---|---|
| C01 | SimpleAudioSample | MS-PL | WaveRT virtual speaker/mic reference; small base | Actual render-byte extraction and driver trimming |
| C02 | SysVAD | MS-PL | WaveRT multi-endpoint reference; existing derivatives | Sample generates tones for capture/loopback; not a finished acquisition path |
| C03 | SdcaVad | MS-PL (root) | ACX/SDCA virtual-device reference | Target OS/WDK, unnecessary SDCA complexity, real PCM route |
| C04 | ACX AudioCodec / ICL Forge | MS-PL (Microsoft root); ICL terms unknown | Hardware-free ACX render circuit reported in derivative | Inspect actual upstream/derivative, license and transport; null sink discards data |
| C05 | SpatialAudioLab | No repo license detected; reuse unapproved | Test SysVAD sink with kernel-to-user capture ring reported | No project license found in metadata/tree; spatial dependencies, private endpoint state and actual ring implementation |
| C06 | Cableloom | MIT metadata/README | PortCls/WaveRT paired endpoints, integer queue, clock and stats | 48 kHz stereo only, PCM16/24/32, no float; queue delay not total latency; unsigned |
| C07 | Virtual Audio Driver | MIT + MS-PL notices | SysVAD/SimpleAudioSample derivative, broad advertised formats and signing precedent | Direct PCM transport not established; custom integration advertised separately; verify actual package signatures |
| C08 | Synchronous Audio Router | GPL-3.0 metadata | WaveRT to ASIO with synchronous clock | Physical ASIO device/DAW dependency and license compatibility; claimed 1–2 ms buffers are not measurements |
| C09 | Scream | MS-PL | Virtual sound card emits raw PCM; shared-memory route worth checking | Network is out of scope; local-only path, architecture and Windows support need confirmation |
| C10 | AudioMirror | MIT metadata; upstream terms review | SysVAD-derived speaker→mic cable | Author states unfinished, old development activity, actual source/third-party terms |
| C11 | DeckX Virtual Audio Driver | Unknown; repo metadata unavailable | Virtual audio cable, claimed low latency and SignPath workflow | Only search excerpt verified, actual repository access/license/metrics |
| C12 | Virtual Audio Wire | Unknown | MSVAD-based virtual audio devices described | Actual transfer, license, support and maintenance |
| C13 | SweetlyAudioDrivers | Unknown | MSVAD speaker→mic circular-buffer route described | Actual code/license, no conversion, timing and standalone use |
| C14 | MicDeck / Virtual-Soundboard-Audio-Windows-Mixer | Unknown | WaveRT driver and shared ring described | Separate pure acquisition from mixer/processing; actual code/license |
| C15 | Virtual Cables (USB/IP) | Unknown; dependency review | Alternative virtual USB audio path, local ring described | USB/IP dependency, network exclusion, formats, actual driver requirements |

C01–C04 are driver foundations, C05–C10 are directly relevant implementation/architecture references, C11–C15 are additional search leads. C05 and C11–C15 must not be treated as approved open-source imports merely because public pages exist. Keep possible alternative routes in the candidate pool; no latency ranking at this stage.

## Other search results and exclusion from first-stage implementation pool

MicyWMD (reverse user-to-microphone direction), Sound2Mic, Micpassthrough, VST-Applier, MicVST and audio-router (application-level routing or processing), Muxella guide (architecture description), JACK/win-capture-audio/virtual-audio-capture-grabber-device (API-dependent or capture utilities), SOF Windows driver (physical hardware), ICL Forge null sink (reference linked to C04), commercial cable manuals, audio sessions and general format/API docs are reference material, not independent primary implementation candidates. Some results are tangential snippets or duplicate/localized pages; see the source register. No PDF contents analyzed. No exclusion here is a second-stage finding of technical impossibility.

## Findings and handoff

Cableloom's README describes unchanged integer queueing, fixed supported formats and a configurable 48–480-frame queue delay; this is design information, not a verified latency or bit-perfect result. SpatialAudioLab describes a capture ring but its repo metadata and non-truncated tree checks did not establish a project-wide license (a tool-specific LICENSE does not grant rights to the project). Virtual Audio Driver explicitly separates original MIT code and Microsoft MS-PL source, and its public release page credits SignPath. That does not prove kernel catalog trust, the scope of the service, or eligibility for our project. Microsoft MS-PL section 3 requires preservation of notices and source distribution under MS-PL for portions distributed under that license.

Stage 2: inspect only source files and dependencies necessary to determine whether each path can deliver actual unchanged PCM independently, supported environment/format and lawful reuse/distribution. Prefer reuse, reject demonstrated infeasibility, hold missing evidence. Stage 3: screen against objective and design evidence. Stage 4: test only finalists; compare full PCM sequences, missing/duplicate frames and measured latency with equivalent conditions. No measured result, build, implementation, license selection or signing claim in this report.
