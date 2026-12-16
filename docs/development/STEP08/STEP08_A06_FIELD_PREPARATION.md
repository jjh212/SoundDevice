# STEP 08 A06 field preflight and verification request

English | [한국어](STEP08_A06_FIELD_PREPARATION_KO.md)

The designer has fixed the policy for all four modes: ASIO, WASAPI exclusive, app-selected shared and Windows-default shared use a 32-frame reference at 48 kHz, scaled round-half-up by rate, with S equal to the actual negotiated H. The reference sequence at 44.1, 48, 88.2, 96, 176.4, 192, 352.8 and 384 kHz is 29, 32, 59, 64, 118, 128, 235 and 256 frames. The earlier 68-frame results are historical evidence. This submission requests independent review of the field method and of the evidence required for policy conformance on the new package. The policy is decided. Driver signing, installation, ASIO registration and playback under this runner remain pending. [Earlier integration review and field-preparation scope](https://github.com/jjh212/SoundDevice/blob/7035f0a70cc893b17bee3431afd0c9bdefeb29fd/docs/development/STEP08/STEP08_INTEGRATION_PREPARATION_INDEPENDENT_REVIEW.md)

## Ordinary and traced package identities

The approved eight-rate evidence is inherited without a separate repeat. It covers ASIO 8/8, WASAPI exclusive R3 8/8, and SH01 common shared-engine accumulated 8/8. The reviewed Git records did not identify a separate eight-rate Windows-default-output series. That route inherits the shared-engine evidence, while its own route evidence remains scoped to what was observed. [Pinned eight-rate evidence](https://github.com/jjh212/SoundDevice/blob/43097a7ef1656cbc81f023289bd546f6e8f6803d/docs/development/STEP08/H32_EIGHT_RATE_PASS_EVIDENCE_KO.md) · [Corrected directive](https://github.com/jjh212/SoundDevice/blob/de8e00b47a91d9b6473ad1af19272a86e726e44c/docs/development/STEP08/STEP08_INTEGRATION_PREPARATION_INDEPENDENT_REVIEW.md)

| Role | Pinned build | What the field evidence supports |
|---|---|---|
| Ordinary R3 x64 | Source `40c1af2506a141348081195d11a6f4a7741f7967`, unsigned SYS `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542`, INF `BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA` | Actual ordinary runtime, app routes and rollback. The read-only D3 snapshot reports QPC, active/last generation, running count and revocation. It is a state sample. |
| Traced R3 x64 | Same source, signed SYS `43E15980D3559CA3B58624D397910CF75CA093E81E1A5AB1387DDEA4CC113E10`, INF `A406C8AB3076A122B393194BF519F1E29883B135C1F345A319A1AE5143E62190`, CAT `F8847DD561E32B9F9144E7A926BE9395AADB587B030B9E1E63291F2206317616` | Kernel D3 decisions and teardown, matched with the ASIO API receipt, session routing and actual PCM observer. Scope is the traced package. |
| ASIO x64 | Same DLL in both runs, SHA-256 `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD` | Actual host-module identity, user-mode API receipt, negotiated H and byte/sequence evidence over the ASIO consumer transport. |

The existing WDK logs confirm the ordinary compilation excludes `SDPCM_SYNTHETIC_TRACE` and the traced compilation includes it. The ordinary D3Query endpoint is outside the conditional, but a snapshot has no per-request rejection result. Use the traced candidate for A06-04/05/06. The case observer records kernel admission and cleanup, matches the ASIO rejection by PID and QPC, and matches WASAPI rejection to the incumbent generation. A route snapshot, endpoint choice or missing late-side PCM alone cannot establish the actual rejected API call. Preserve API/host ambiguity for independent review. [Pinned artifact identities](STEP08_INTEGRATION_PREPARATION_EVIDENCE.json) · [D3 source](https://github.com/jjh212/SoundDevice/blob/40c1af2506a141348081195d11a6f4a7741f7967/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp)

## Private build inputs

The 23-file ASIO source snapshot and build-input manifest are fixed at private revision `673b95817cc1512c1aec3f3ca0f73aea0223e145`. The source manifest SHA-256 is `7CA522FB57987495D1340E188188446280F6821EF7A18AC1CA01DD41FEF3ECDD`. The private Git link was transferred to the verifier. The SDK is ASIO 2.3.5 according to its included change log. The compiler's dependency log shows the three listed headers. SDK files were excluded from Git.

| SDK input | SHA-256 |
|---|---|
| `common/asio.h` | `5D058EA8AE41B34A2F30FE6E5EFA036CDA213873CF09D58CBC562882669CD8B2` |
| `common/asiosys.h` | `98EF2EAB4917C79ED9144B2BACF36AC5F9541822985DE3C38D7A39163D9EDDA6` |
| `common/iasiodrv.h` | `8E8C9645C4EF1B9ECF85BB5F2740388DE2DE34244FBB7873D38BE3676DD47F05` |
| `changes.txt` | `8DECD4F0207D74E0829A3F4D90FCA48E495C18714604F995D576E5B07E498E4C` |
| `LICENSE.txt` | `74F4688684CA821B3E099A1FA91C55AB6FD832FE897D84A232645E81428C26BE` |

The private manifest pins CMake with Visual Studio 18 2026, x64, `ASIO_SDK_ROOT` set to the approved local SDK, and the `SoundDeviceAsio` Release build target. The attested DLL is the existing built output.

## One condition per field command

| `-Case` | Package and evidence |
|---|---|
| `A06-03` | Ordinary. foobar2000 explicitly uses **ASIO+DSD : DSDPCM (Sound-Device)**. The gate checks the exact DLL, fresh PCM and the D3 generation, then records 30 seconds. Compare ASIO H with actual S and check full sequence and terminal evidence. |
| `A06-04` | Traced. Start actual TIDAL exclusive playback on Sound Device first. Request foobar2000 ASIO once after the prompt. Match the denied kernel acquisition to ASIO start PID/QPC, check unchanged WASAPI session, and observe the incumbent for 30 seconds. |
| `A06-05` | Traced. Start foobar2000 ASIO first. Request TIDAL exclusive once. Capture kernel busy against the incumbent ASIO generation, 30 seconds of its unchanged epoch and no late-side publication. |
| `A06-06-ASIO-first`, `A06-06-WASAPI-first` | Traced. Run only the missing direction from A06-04/05 evidence. Start the first owner, stop it normally, record kernel teardown, then start the other API. For new ASIO require a newer generation. For new WASAPI require admission, fresh PCM after release and a new observed epoch at verification. Measure the successor for 30 seconds and check separation of old and new PCM. |
| `Shared-App`, `Shared-Windows` | App case keeps the Windows default on a separate device and selects Sound Device with foobar2000 shared output. Windows case uses Chrome with the Sound Device default. Default mode uses the traced package for P1 comparison. `-OrdinaryShared` uses the ordinary package for runtime/routing confirmation. Record route and session, pre/post active shared-engine period, mapped 32f reference and P2 packet size. Use them at their respective boundaries. Buffered WASAPI app capacity, shared engine period and P2 packet size do not substitute for the actual H receipt. |
| `RecoveryAudit` | After an ordinary restoration, pass its `RecoveryReceipt.json` with `-RecoveryReceipt`. Validate current binding, roles and format, then record actual route during playback and a late-request outcome. The route snapshots and operator notes are submitted for review. An independently attributable API result remains necessary for exclusive priority. |

Existing approved format and content restrictions apply. The A06 observers retain raw data and the gate receipt. Their output does not replace byte comparison, native negotiated H evidence, or the end-to-end runtime verdict. T01/T02 remain unmeasured without a matched P0.

## Bootstrap, recovery and evidence return

The block is read-only with respect to devices and registration. It checks current file hashes. [Pinned field script](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1)

```powershell
& {
    $revision = '9e3437d6efc12dc36281c6a885e4b274bf01efd9'
    $expectedBlob = 'bb17e0692e7899ac0fba12d80c41d012566b7687'
    $checkout = Join-Path $env:TEMP ('SoundDevice-A06-' + [Guid]::NewGuid().ToString('N'))
    git init $checkout
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $checkout fetch https://github.com/jjh212/SoundDevice.git $revision
    if ($LASTEXITCODE) { throw 'Pinned A06 fetch failed' }
    git -C $checkout checkout --detach $revision
    if ($LASTEXITCODE) { throw 'Pinned A06 checkout failed' }
    $path = 'docs/development/STEP08/Invoke_STEP08_A06_Field.ps1'
    Push-Location $checkout
    try {
        $actual = git hash-object ("--path=" + $path) $path
        if ($LASTEXITCODE -or $actual -cne $expectedBlob) { throw 'A06 script identity mismatch' }
        $scriptPath = Join-Path $checkout $path
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Case Preflight
        if ($LASTEXITCODE) { throw 'A06 read-only preflight failed' }
        Write-Host ('FIELD_SCRIPT=' + $scriptPath)
    } finally {
        Pop-Location
    }
}
```

In the approved Administrator PowerShell, copy the emitted `FIELD_SCRIPT` value into `$scriptPath`. After independent approval, use a single invocation such as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Case A06-03`. Substitute one table case per approved run. Use `-Case Shared-App -OrdinaryShared` or `-Case Shared-Windows -OrdinaryShared` for the corresponding ordinary runtime check. Use `-Case RecoveryAudit -RecoveryReceipt '<actual run>\Evidence\RecoveryReceipt.json'` only after that ordinary run completed recovery.

The runner checks the existing recovery binding, default roles, format and idle state. It reuses the catalog-verified traced package and can sign the pinned ordinary SYS only when an ordinary field case runs under the existing lab signer. It checks that signing preserves the unsigned image outside PE signature fields and retains the verified package for reuse. It records candidate and rollback hashes and creates the recovery journal before the driver update. It adds only its own ASIO registration when needed. At exit, stop the apps normally and close the ASIO owner. The runner waits for D3 idle, drains the observers, removes its registration, restores the exact prior package, and verifies the installed image, roles and format. The known rollback gets the approved PCM recovery check. The alternate known shared rollback gets the existing control check and retains PCM as open. Any still-active owner, uncertain binding or incomplete recovery leaves a journal. Use `-Case Recover` with the same output root after resolving the stated blocker. Do not force-close an audio owner.

Run records are under `D:\SoundDeviceLab\STEP08_A06_Field\Runs`. The runner prints the native split Full/Review volume paths, SHA-256 lists and archive test status. The Full set stays in the approved evidence location. Share hashes and approved Review materials. A Windows PowerShell read-only preflight and offline route, 32f mapping, H/S distinction and refusal-correlation checks passed. Actual field behavior, signing/registration and recovery of this runner remain pending independent review.
