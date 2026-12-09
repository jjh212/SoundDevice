# DSDPCM Sound Device

English | [한국어](README_KO.md)

An open-source Windows PCM acquisition driver project. Its goal is bit-perfect PCM acquisition and delivery with the lowest achievable latency.

## Objectives

- **Mandatory:** bit-perfect PCM at the defined acquisition and delivery boundaries, with no missing or duplicated samples.
- **Optimize:** minimize acquisition and delivery latency among candidates that satisfy the mandatory requirements.
- **Methods:** shared mode, exclusive mode and other lawful, supported approaches are technical means, not objectives.

Sound Device is intended to be an independent virtual audio endpoint and PCM source for third-party processing applications. It does not implement DSP, resampling, volume processing, physical DAC output, recording-device control, or network transmission. Applications such as browsers, games and music players are intended use cases; actual compatibility remains to be tested.

## Status

Project initialization — no driver implementation or signed release yet. Bit-perfect and latency are development goals, not measured product claims. Upstream source and its compatible OSI-approved license must be selected and recorded before importing or releasing driver source.

## Project documents

- [Development constitution](AGENTS.md)
- [Development objectives and plan](docs/PROJECT_CHARTER.md)
- [Open-source and signing readiness](docs/SIGNING_READINESS.md)
- [Security policy](SECURITY.md)
- [Change history](CHANGELOG.md)

DSDPCM Sound Device will be independently usable without proprietary DSDPCM products. The published acquisition interface and build instructions will enable other developers to integrate it.

## License

Pending upstream selection and license review. No third-party source has been imported. No signed binaries are available.
