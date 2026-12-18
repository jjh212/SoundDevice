# Changelog

English | [한국어](CHANGELOG_KO.md)

## RC2 — High-rate PCM and ASIO Native DSD

- Extended WASAPI exclusive stereo PCM from 384 kHz to 705.6/768 kHz. Verified 16-bit, packed 24-bit, and 32-bit integer PCM at both rates.
- Added the x64 ASIO component to the RC2 source. It accepts stereo PCM32LE at 705.6/768 kHz and Native DSD16 through DSD512 in both the 44.1 kHz and 48 kHz families.
- Verified all eight DSD64/128/256/512 combinations from foobar2000. See the [RC1 comparison, test results, and build inputs](docs/releases/RC2.md).

## Unreleased — 2026-12-10 (research closure and development handover)
- [R003 E02 64-frame preliminary research closure](research/R003_E02_64_CLOSURE.md): preserve 64-frame FAIL; no further refinement or trials.
- Freeze successful E02 R20 72-frame implementation and adopt as next development basis. E03–E07 research HOLD; preserve E01 records.
- [Shared PCM acquisition/delivery handover](docs/E02_SHARED_PCM_HANDOVER.md): next objective is direct Windows Mixer shared PCM acquisition and lossless low-latency consumer delivery. Actual shared acquisition and P1→P2 unverified.
- Preserve existing experiment evidence and hashes. Local-original backup unverified. Documentation-only change; no production product/release approval.

## Unreleased — 2026-12-10 (historical initialization record)
- Initialize the independent public SoundDevice repository.
- Record bit-perfect acquisition as a mandatory condition and minimize latency among valid candidates.
- Define acquisition-only scope, role separation and signing readiness.
- Register paired Korean approval-reference and English public documentation, and substantive research and experimental record requirements.

At initialization: no driver code, binaries, measurements, signing approval or production release.
