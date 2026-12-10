# E03–E07 common tester — P1 and timestamp contract
[한국어](P1_BOUNDARIES_KO.md)

P0: existing sender QPC immediately before ReleaseBuffer. P1: actual original driver acceptance from render DMA/packet, not downstream queue output. Preserve native acquisition units; split ETW payloads reassemble by identical seq/total/qpc. Verify equivalent boundary, timestamp location and within-block uncertainty for each candidate.

| Candidate | P1 and QPC | Status |
|---|---|---|
| E03 | Adapter::tick render DMA decode, PCM16 before DelayLine push; QPC immediately after final decode assigned to actual tick block, conservative bound for earlier frames. | Static connection, Windows unverified |
| E04 | Original SysVAD render DMA read boundary and timestamp not yet confirmed | Not implemented/verified |
| E05 | Original SdcaVad actual render packet acceptance and timestamp not yet confirmed | Not implemented/verified |
| E06 | Original Virtual Audio Driver render DMA read boundary and timestamp not yet confirmed | Not implemented/verified |
| E07 | Original DeckX actual render PCM acceptance and timestamp not yet confirmed | Not implemented/verified |

Preserve E02 original render packet QPC; no retroactive changes. Do not assume E03 timestamp for other candidates. Add candidate configurations only after actual P1 connection reviewed. E03 skip ID 2 observes original elapsed>limit advance without read; E04–07 coverage unconfirmed. Unavailable skip counts are NA.
