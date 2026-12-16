# Ordinary A06-03 playback-only installation command

English | [한국어](STEP08_A06_03_PLAYBACK_INSTALL_ONLY_KO.md)

This stage is **one install command followed by the designer's real foobar2000 playback check**. Run the command from elevated x64 PowerShell on the approved isolated host. It verifies package identity and the existing device, idle and signing guards, installs the kernel and ASIO registration, and exits. `INSTALL=PASS` confirms installation and registration. After install, select `ASIO+DSD : DSDPCM (Sound-Device)` in the designated foobar2000 and play the prepared WAV. If Play does not start, record this implementation check as failed and notify the verifier. [Designer directive](https://github.com/jjh212/SoundDevice/blob/bbb8b7fc89d339c738cf5d1e610c73c172f12aeb/docs/development/STEP08/STEP08_A06_03_INSTALL_AND_CAPTURE_DIRECTIVE_KO.md)

The playback-only ASIO DLL starts host callbacks and completed-frame validation without a receiver handshake. This candidate does not publish the validated frames to an external receiver or a capture file. A dedicated D3 request at Play checks the sole uncontested adapter, requests D0 through WDF and then rechecks the existing online and ownership rules. The reference belongs to that ASIO lease and is released on failure or handle cleanup. A verified lone idle device may finish registration while offline. [Kernel diff](https://github.com/jjh212/SoundDevice/commit/a26e9b6316d9adaa42a2628d2e94cf67ffe2aa43) · [ASIO diff](https://github.com/jjh212/SoundDevice-Evidence/commit/7bde9a8269cb947886d498fc7d7b965b5dfb46b7) · [WDF D0 behavior](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/a-device-returns-to-its-working-state)

The private release pins the R3-based SYS, the ASIO DLL, the INF with its DriverVer-only change and the three existing install/recovery helpers. Success retains the install receipt and existing rollback journal for the same run. Installation or registration failure attempts existing guarded rollback and retains the journal if it cannot establish safety. Live installation and foobar2000 playback were not performed. [Package and build evidence](https://github.com/jjh212/SoundDevice-Evidence/tree/f43c3ad57b6cb976f4ba0fbcac638bae287e77e9/step08/a06-03/playback-install) · [Installer diff](https://github.com/jjh212/SoundDevice/compare/dcc9857eb78746baaf9e801265a1f6b249e1be63...eabe04906733701e5f64220551a35fd6b62e7bf7) · [No-install evidence](STEP08_A06_03_PLAYBACK_INSTALL_ONLY_EVIDENCE.json)

## Install command

Run the block as shown for installation only. Example output:

- Success `INSTALL=PASS RUN_ID=A06-03_… OUTPUT=ASIO+DSD : DSDPCM (Sound-Device)` and `INSTALL_RECEIPT=…`
- Failure `INSTALL=FAIL …` followed by the error

```powershell
& {
    param([switch]$VerifyOnly)
    $ErrorActionPreference = 'Stop'
    try {
        $rev = 'eabe04906733701e5f64220551a35fd6b62e7bf7'
        $base = 'docs/development/STEP08'
        $dir = Join-Path $env:TEMP ('SDA0603Install-'+[guid]::NewGuid().ToString('N').Substring(0,8))
        $pins = [ordered]@{
            'Invoke_STEP08_AdaptiveStage4Preflight.ps1' = '8244bcd6a9ea40764c90ac6774995f9da30c6d4e'
            'Invoke_STEP08_A06_Field.ps1' = 'e9cf0131d85892031ebe66a1639d7c7d78f67d9f'
            'Test_STEP08_A0603PlaybackInstallOnly.ps1' = '21fe9353909453cdde9354e2082730f29d737fed'
            'Test_STEP08_PostInstallD3Evidence.ps1' = '4559b6756050d3b00d17075d06c7e14cd6d75efa'
        }
        git init --quiet $dir
        if ($LASTEXITCODE) { throw 'Git init failed' }
        git -C $dir fetch --quiet --no-tags --depth=1 https://github.com/jjh212/SoundDevice.git $rev
        if ($LASTEXITCODE -or (git -C $dir rev-parse FETCH_HEAD) -cne $rev) { throw 'Pinned installer fetch failed' }
        $zip = Join-Path $dir 'Installer.zip'
        $paths = @($pins.Keys | ForEach-Object { "$base/$_" })
        git -C $dir -c core.autocrlf=false -c core.eol=lf archive --format=zip "--output=$zip" $rev -- @paths
        if ($LASTEXITCODE) { throw 'Installer export failed' }
        Expand-Archive -LiteralPath $zip -DestinationPath $dir
        foreach ($name in $pins.Keys) {
            if ((git hash-object --no-filters -- (Join-Path $dir "$base/$name")) -cne $pins[$name] -or $LASTEXITCODE) { throw "Installer blob mismatch: $name" }
        }
        $script = Join-Path $dir "$base/Invoke_STEP08_AdaptiveStage4Preflight.ps1"
        $argsList = @('-OrdinaryA0603','-FieldCase','A06-03','-A0603PlaybackInstall','-OutputRoot',(Join-Path $dir 'Inputs'))
        if ($VerifyOnly) { $argsList += '-CheckFieldInputs' }
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script @argsList
        if ($LASTEXITCODE) { throw "Installer exited with $LASTEXITCODE" }
        if ($VerifyOnly) {
            foreach ($fixture in 'Test_STEP08_A0603PlaybackInstallOnly.ps1','Test_STEP08_PostInstallD3Evidence.ps1') {
                $output = Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($fixture))
                powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir "$base/$fixture") -OutputRoot $output
                if ($LASTEXITCODE) { throw "No-install fixture failed: $fixture" }
            }
            Write-Host "NO_INSTALL_EVIDENCE=$dir"
        }
    } catch {
        if (-not $VerifyOnly) { Write-Host "INSTALL=FAIL $($_.Exception.Message)" }
        throw
    }
}
```
