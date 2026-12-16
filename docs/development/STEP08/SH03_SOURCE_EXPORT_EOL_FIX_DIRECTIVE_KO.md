# SH03 — 소스 반출 줄바꿈 오류 독립 판정 및 수정지시서

[English](SH03_SOURCE_EXPORT_EOL_FIX_DIRECTIVE.md) · 2026-12-16 KST · 실행 `20261216-160859_86f01f8f`

**판정 — 실행기 사전검사 FAIL, 드라이버 빌드·서명·설치·현장 계측 미실행.** 현장 `RunStatus.json`은 `Phase=PREFLIGHT`, `ExitCode=2`, `Finalized=0`, `DriverBuildPerformed=false`, `DriverSigningPerformed=false`, `ActiveRecoveryJournal=false`, `Recovery=NOT_NEEDED`다. 제출 콘솔의 7-Zip 검사는 사전검사 실패의 증거 묶음에 대한 결과다.

## 직접 확인한 원인

`git archive`로 만든 `ProductSource.zip` 안에서 이미 `product/e02/Directory.Build.props`의 LF 7개가 CRLF로 바뀌었다. ZIP 항목과 추출 파일 각 1,358바이트의 Git blob 해시는 모두 `d330f394a0f0ed6ddcdfef293b6078b6da0776d3`이다. LF로 대조한 1,351바이트는 고정 제품 `738b55692537c565b2b4f29f31c242e8235dc2e9`의 blob `7687e392c1f72c2c94fc8edf59ebb6470cdfdddb`와 일치한다. 추출 제품 트리 62개를 대조한 결과 1개는 직접 일치했고 61개는 줄바꿈 변환만 확인됐다. Windows Git 격리 fixture에서 `core.autocrlf=true`일 때 archive에 CRLF가 들어가고 `false`일 때 원본 LF가 유지되는 것을 재현했다. 현장 Git 설정의 출처는 별도 확인하지 않았다. [실패한 빌더](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Build_SH03_Diagnostic.ps1#L38-L53) · [시험기 원본 반출 경로](https://github.com/jjh212/SoundDevice/blob/089c1fb8fd9e52c17c2ef9142aea90e49564ea09/docs/development/STEP08/Run_SH03_Diagnostic.ps1#L757-L775)

## 구현자 수정 범위

1. **빌더와 시험기 양쪽에서** 고정 Git blob의 원본 바이트를 사용자 전역 Git 줄바꿈 설정과 무관하게 반출하도록 실행기만 최소 수정한다. 원본 바이트의 `hash-object --no-filters` 검사를 유지한다. 검증에서 줄바꿈 차이를 허용하거나 사용자 전역 설정을 변경하지 않는다.
2. 제품 소스 SHA `738b5569`, 고정 SH02 시험기, 서명·롤백·증거 보존, 48 kHz float32 stereo H=S=32f 30초 단일 조건을 유지한다. 제품 소스 변경은 이번 범위에서 제외한다.
3. 이번 현장 명령처럼 고정 리비전을 가져오는 깨끗한 Windows 임시 체크아웃에서 `core.autocrlf=true` 조건으로 드라이버 전체 소스 62개와 시험기 지원 소스의 원본 blob 일치를 재현해 보고한다. 검증 요청에 새 실행기 커밋과 blob, 실제 변경과 확인 결과, 갱신한 현장 단일 명령을 한영 동일 커밋 고정 링크로 제출한다. 이번 실패 기록을 보존한다. 제품 설치·실측은 갱신 실행기 독립 검수 후 기존 현장 절차로 진행한다.
