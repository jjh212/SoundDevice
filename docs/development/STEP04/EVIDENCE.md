# STEP04 — Actual evidence and unverified items
English | [한국어](EVIDENCE_KO.md)

2026-12-10 KST. Candidate: [`8be6e8fa9f1d207958ee165fccac5e8acff19c70`](https://github.com/jjh212/SoundDevice/tree/8be6e8fa9f1d207958ee165fccac5e8acff19c70/product/e02). [Result](RESULT.md).

## Actual checks
- Untruncated Git tree: versus intake `be596949562260d6947472737d87f31089c17123`, 9 modified/6 added/0 deleted/334 unchanged files, zero changes outside product. [Diff](https://github.com/jjh212/SoundDevice/compare/be596949562260d6947472737d87f31089c17123...8be6e8fa9f1d207958ee165fccac5e8acff19c70).
- Public ABI blob `4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5`: independent natural alignment arithmetic, 4 sizes + 50 field offsets + 5 IOCTLs = 59/59. Offsets and IOCTL values match approved v1.
- Reproduced exact blob bytes locally, confirmed the Git blob using git hash-object, then compiled/executed a program including the header using g++ -std=c++17 -Wall -Wextra -Werror. Actual output:
  ```
  ABI_BLOB_SHA=4bd3625ba10fb945c4f66df3bf9be9fe4bafd3e5
  x86_64
  g++ (Debian 14.2.0-19) 14.2.0
  HOST_ABI_SIZES=16,48,96,104
  ```
  Linux x64 fixed-width structure check only, not WDK or real IOCTL exchange verification.

## Artifact state
| Item | State |
|---|---|
| Fixed product source, public header, consumer and synthetic test source | Registered in Git |
| Actual Windows WDK/MSVC build, SYS/INF/CAT and EXE hashes | HOLD — environment unavailable |
| Actual device load/access/IOCTL/MDL/lifetime and P1→P2 raw data | HOLD — not executed |
| Normal termination, partial/zero EOS, wrap, protection changes, cancellation/power/removal races | HOLD — source paths only, no actual test |
| Full PCM match 100%, zero altered/missing/duplicate/reordered frames | HOLD — unmeasured |

## Bounded runtime reproduction (not yet executed)
Retain existing designer/reviewer build, isolated testing and recovery authorization boundaries. Do not change installation/security settings/signing without appropriate approval. Separate normal product builds from synthetic-only test builds. Use synthetic builds only in an isolated environment excluding other apps/protected content; do not distribute them.

- In a separate checkout of fixed source `8be6e8fa9f1d207958ee165fccac5e8acff19c70`, use the previously approved WDK/VS x64 environment and existing AudioCodec.sln build method, Release x64. Only for synthetic instrumentation set MSBuild property `SdpcmSyntheticTrace=true`. Do not set this for the normal product. Preserve actual package identity, hashes, build logs and existing isolated installation/removal procedure.
- Build independent consumer and bounded test tool from product/e02 in the x64 Native Tools environment:
  ```powershell
  cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE consumer\PcmReceiver.cpp /Fe:PcmReceiver.exe
  cl.exe /nologo /std:c++17 /EHsc /O2 /W3 /DUNICODE /D_UNICODE tools\PcmStep04Test.cpp /Fe:PcmStep04Test.exe /link ole32.lib uuid.lib propsys.lib advapi32.lib avrt.lib
  ```
- Run only on an approved isolated host after confirming synthetic-only driver identity, no other audio sources and exactly one active AudioCodec render endpoint. Use previously approved installation/recovery steps; the test program itself does not install or change system settings:
  ```powershell
  .\PcmStep04Test.exe C:\SoundDeviceLab\STEP04_NewResult --confirm-isolated-synthetic
  ```
  Use a new output folder. Confirm the R20 48k PCM16 stereo exclusive/event negotiation of 72 frames, submit 3 seconds of deterministic synthetic input and two explicit zero tail packets. Pre-ARM→actual RUN→STOP→completion drain. No other frame-candidate rerun.
- Raw data: P1.etl, P2.bin (each record u64 P2 QPC + v1 96-byte header + actual payload), TerminalStatus.bin, Submissions.csv, P2_observations.csv, Context.txt, Results.txt or Failure.txt. Preserve actual generated files, logs and SHA-256. Compare full P1/P2 without trimming. Separately verify deterministic submitted signal and at most two source zero tails.
- P1/P2 gate requires 100% match, all records/frames accounted for, zero alteration/missing/extra/duplicate/reordering, zero metadata/ETW loss/errors, normal terminal state and successful actual execution. Preserve initial failure/abort. This single normal connection test does not substitute for actual partial/zero EOS, wrap, protection/cancellation/removal race verification.

Only source checks were performed; no Windows execution result is claimed for these reproduction commands.
