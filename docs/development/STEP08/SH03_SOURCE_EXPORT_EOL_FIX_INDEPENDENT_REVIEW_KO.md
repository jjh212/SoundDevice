# SH03 — 소스 반출 수정 독립 검수 및 현장 재실행 승인

[English](SH03_SOURCE_EXPORT_EOL_FIX_INDEPENDENT_REVIEW.md) · 2026-12-16 KST

**판정 — 소스 반출 수정 PASS. 구현 보고서의 `--depth=3` 현장 명령은 FAIL. 아래 `--depth=5` 고정 명령으로 48 kHz float32 stereo, H=S=32f, 30초 단일 진단 재실행을 승인한다.** 승인된 격리 Windows 시험 호스트에서 설계자가 실행한다. [이전 실패 판정](https://github.com/jjh212/SoundDevice/blob/9b3bd1ed2e6297bbdd4dbfd3d84c357ffbd2cfe1/docs/development/STEP08/SH03_SOURCE_EXPORT_EOL_FIX_DIRECTIVE_KO.md) · [제출 보고서](https://github.com/jjh212/SoundDevice/blob/ea14be001967f6360786c9abf0d06c55f83c1ecc/docs/development/STEP08/SH03_P2_DELIVERY_BOUNDARY_RESULT_KO.md)

- 수정 커밋 `a7ee55829019240ed38a9b166e3d98b7da9d3e90`의 제품 관련 변경은 빌더와 시험기 소스 반출의 Git 호출 2개다. 각 호출에만 `core.autocrlf=false`와 `core.eol=lf`를 지정한다. `hash-object --no-filters` 원본 검사와 진단 제품 `738b5569`, 시험 조건, 서명·설치·롤백 코드는 보존됐다. [실행기 수정 커밋](https://github.com/jjh212/SoundDevice/commit/a7ee55829019240ed38a9b166e3d98b7da9d3e90)
- 공개 GitHub에서 제출된 고정 리비전을 새 임시 저장소에 가져와 독립 재현했다. `--depth=3`에서 제품 `738b5569`와 기준 `27757377` 객체가 모두 빠졌다. 동일 리비전을 `--depth=5`로 가져오면 두 객체가 존재한다. CRLF가 설정된 임시 체크아웃에서 수정 반출로 제품 **62/62**, 시험기 지원 **3/3** 파일의 원본 Git blob이 일치했다. 실행기·빌더·분석기의 체크아웃 blob 및 구문과 실행기 핀 `5dcf241190c20ac961ff2620ab5ad653b1d2283e`도 확인했다.
- 구현자는 한영 결과서의 현장 명령에서 fetch 깊이를 5로 정정하고, 이전 제출 커밋과 검수 근거를 연결한다. 실행기나 제품 소스의 추가 수정은 필요 없다. 아래 명령의 재실행 승인에는 문서 동기화 완료를 추가 조건으로 두지 않는다.
- 이번 독립 확인은 Git 반출·구문·실행 명령 범위다. 실제 드라이버 빌드·서명·설치·계측·복구, P01 및 전달 경계 판정은 현장 결과를 기다린다.

## 설계자 현장 재실행 명령

```powershell
& {
    $revision = 'a7ee55829019240ed38a9b166e3d98b7da9d3e90'
    $runnerBlob = '5dcf241190c20ac961ff2620ab5ad653b1d2283e'
    $checkout = Join-Path $env:TEMP ('SoundDevice-SH03-' + [Guid]::NewGuid().ToString('N'))
    git init $checkout
    if ($LASTEXITCODE) { throw 'Git init failed' }
    git -C $checkout fetch --depth=5 https://github.com/jjh212/SoundDevice.git $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 fetch failed' }
    git -C $checkout checkout --detach $revision
    if ($LASTEXITCODE) { throw 'Pinned SH03 checkout failed' }
    $runner = Join-Path $checkout 'docs/development/STEP08/Run_SH03_Diagnostic.ps1'
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -Revision $revision -ExpectedRunnerBlob $runnerBlob
    if ($LASTEXITCODE) { throw "SH03 exit code $LASTEXITCODE. See the run directory." }
}
```
