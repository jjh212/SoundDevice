# E02 — Development handover for shared PCM acquisition and lossless low-latency delivery

English | [한국어](E02_SHARED_PCM_HANDOVER_KO.md)

2026-12-10 KST. Designer decision. [R003 research closure](../research/R003_E02_64_CLOSURE.md), [role constitution](../AGENTS.md), [project objective](PROJECT_CHARTER.md). Preparation and freeze baseline only; not implementation commencement or product approval.

## 1. Objective
Direct acquisition of Windows Mixer shared PCM and lossless low-latency delivery to a consumer program. Mandatory: preserve sample values, channel order and format at the agreed post-mixer PCM boundary, with zero alteration, loss, duplication or reordering. Minimize measured acquisition/delivery latency among qualifying paths. No claim of pre-mixer application-source equality. Exclude physical DAC, DSP, resampling, gain, virtual microphones, network and private Processor/Engine dependencies.

## 2. Frozen identity and existing evidence
- E02 basis: Microsoft ACX AudioCodec upstream SHA bc620750290b6bd463a8168ade5e54255ab9cac7. Existing E02 1ms test-package SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C (reported installed-file match, not loaded-image verification).
- R20 execution SHA ed31851209b8510d23b9042e39fb852799a97c33; PCM_R20_72_20261210-062925; 48kHz PCM16 stereo WASAPI exclusive event-driven, actual 72 frames 4/4, reported minimum 10204 hns, default 100000 hns, Balanced/Optimal per prior records.
- 10s×3 + 60s×1, 4,320,000/4,320,000 exact frames, zero missing/wrong-position/outside/sequence gaps/malformed/loss/flagged. 60s T01 P50/P99/max 3.0421/3.4749/4.0785 ms; supply jitter P95/P99/max 0.4648/0.5522/0.9919 ms; effective 47999.992480 Hz. Nominal 1.5 ms is not measured end-to-end latency.
- [R20 report](../experiments/E01_E02/20261210/R20_RESULT.md), [R20 23 file hashes](../experiments/E01_E02/20261210/R20_file_hashes.csv), [R21 20 file hashes](../experiments/E01_E02/20261210/R21_file_hashes.csv), [cumulative record](../experiments/E01_E02/20261210/DAY_CLOSE_R21.md).
- Freeze the successful existing acquisition code, package, settings and test-record identity. Actual intake and rehash of local source/patch/binaries remain incomplete; do not claim all reproducible product source is in Git from preservation records alone. Do not delete, overwrite or replace local originals by rebuilding.

## 3. Status and scope
| Item | Status |
|---|---|
| E02 72 frames exclusive P0→P1 | Frozen / next development basis (PCM and provisional clock 4/4 PASS) |
| E02 64 frames | FAIL / refinement research closed / no further implementation or testing |
| E01 | Preserve existing records / no retesting |
| E03 Cableloom | Research HOLD / preserve interrupted field-entry records, no PCM performance verdict |
| E04 SysVAD, E05 SdcaVad, E06 Virtual Audio Driver, E07 DeckX | Research HOLD / no new research, implementation or experiments |
| Windows Mixer direct shared PCM acquisition | Next development objective / actual behavior unverified |
| P1→P2 consumer delivery | Next development objective / actual behavior unverified |

This decision supersedes prospective execution scope of [E000 prior candidate plan](../experiments/E000_EXPERIMENT_PLAN.md) and [E03 continuation plan](../experiments/E03/20261210/CONTINUED_EXPERIMENT.md). Preserve historical results and plans as written; do not reuse them as current execution instructions.

## 4. Next-stage preparation (before implementation)
1. Identify and take over existing successful E02 source/patch/build artifacts and frozen identity. Do not reproduce existing success evidence through retesting.
2. Preserve the existing actual PCM acquisition boundary P1 and connect direct acquisition of PCM delivered by Windows Audio Engine to the shared-mode render endpoint. Do not retroactively treat exclusive-path success as shared-mode success.
3. Reuse applicable existing delivery implementations, common measurement and comparison contracts. First define the public P1→P2 consumer contract (format, frame ranges/order, buffer lifetime, synchronization, errors and stop/recovery). Delivery technology, ABI, copy count, queue size and negotiated shared-mode period remain unspecified pending designer approval. Do not assume shared mode supports 72 frames; 72 is the frozen exclusive baseline, not a forced shared-mode value.
4. Perform only necessary integration within separately approved implementation scope. Preserve existing bit accuracy and latency. Product verification necessary for actual shared acquisition and consumer boundaries requires separate designer approval and finalized test criteria. No 64-frame refinement, candidate reselection or redundant trials.

## 5. Proposed completion criteria (numeric targets not approved)
P1 is actual post-mixer render-packet acquisition; P2 is the point where the same PCM becomes actually readable by an independent consumer. Full sequence P1→P2 exactness 100%, zero loss, duplication, reordering, alteration or unexplained discontinuity. Compare format and sequence/frame counts directly; record T12 and supply distribution on a common QPC basis. Report P0→P1/T01 and P0→P2/T02 separately according to defined boundaries and actual matching feasibility; do not conflate Mixer output with application source. Verify normal/start/stop/resume/error behavior only to the necessary extent. No arbitrary jitter or total-latency target. Reuse relevant boundary, exactness and QPC rules of the [existing test protocol](../experiments/E000_EXPERIMENT_PLAN.md), not its candidate-retest instructions.

## 6. Preservation and limitations
Preserve all artifacts identified by the [E01/E02 evidence index](../experiments/E01_E02/20261210/EVIDENCE_INDEX.md) and [E03 evidence index](../experiments/E03/20261210/EVIDENCE_INDEX.md) as-is. R20/R21 local run folders: PCM_R20_72_20261210-062925 and PCM_R21_64_20261210-063440 under %USERPROFILE%/Downloads/SoundDeviceLab/E01_E02_1ms_20261210-035959/. Local retention and separate backup of original ETL/CSV/binaries could not be directly verified when registering this document. Preserve existing Git hashes, transcriptions and actual registered files. Retain original bytes/hashes for unregistered evidence; do not disclose personal/protected material or signing secrets. Do not start new trials because raw evidence is unavailable. Independent verification, production signing and release approval are incomplete. No source modification, build, installation or experiment in this handover registration.
