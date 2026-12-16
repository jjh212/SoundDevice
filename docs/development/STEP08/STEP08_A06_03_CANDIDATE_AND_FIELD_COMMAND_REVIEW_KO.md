# STEP 08.1 최종 후보와 A06-03 현장 명령 독립 검증

2026-12-16 KST. **후보의 문서상 신원 고정 PASS. 원격 산출물 확인 HOLD. 08.1 최종 종료 및 A06-03 현장 실행 승인 HOLD.** 아래 조합으로 고정하고 승인 비공개 Git에서 같은 바이트를 읽을 수 있게 하는 작업만 남긴다. 이 판정은 기존 모드별 합격을 계승한다.

| 항목 | 고정 신원 |
| --- | --- |
| 일반 x64 R3 소스 | `40c1af2506a141348081195d11a6f4a7741f7967` |
| 일반 x64 무서명 SYS SHA-256 | `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542` |
| 일반 INF SHA-256 | `BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA` |
| ASIO v1.1.0/D3 소스·빌드 입력 | 비공개 Git `673b95817cc1512c1aec3f3ca0f73aea0223e145`, 소스 목록 23개, SDK 입력 해시 고정 |
| ASIO x64 DLL SHA-256 | `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD` |
| 제출 실행기 | `9e3437d6efc12dc36281c6a885e4b274bf01efd9`, blob `bb17e0692e7899ac0fba12d80c41d012566b7687` |

R3 커밋과 제출 실행기 blob을 원격에서 확인했다. SYS·INF는 통합 증거 및 실행기의 핀이 일치한다. DLL은 통합 증거, 비공개 BuildInputs와 실행기의 핀이 일치한다. 보조 실행 파일 5개의 해시는 기존 비공개 원격 manifest와 일치한다. 검토한 비공개 원격에서 일반 SYS·INF·DLL 조합의 실제 바이트 및 승인 명령에 필요한 전량의 원격 복원 경로는 확인되지 않았다. 적응형 비교 입력 manifest의 SYS·DLL은 이 조합과 해시가 다르다. 기존 파일이 남아 있는 시험 PC에 의존하는 방식으로는 원격 Git 기준을 충족하지 못한다. [통합 증거](https://github.com/jjh212/SoundDevice/blob/0d0e7aff65a1985f9281af9372a9c9dcab66445b/docs/development/STEP08/STEP08_INTEGRATION_PREPARATION_EVIDENCE.json) · [비공개 ASIO 빌드 입력](https://github.com/jjh212/SoundDevice-Evidence/blob/673b95817cc1512c1aec3f3ca0f73aea0223e145/step08/asio-v110-d3/BuildInputs.json) · [보조 도구 manifest](https://github.com/jjh212/SoundDevice-Evidence/blob/dcf3300d6d791474522d2e4afff045d2a89553af/step08/adaptive-stage4/helpers/Manifest.json)

## 기존 명령 검토

문서의 준비 블록은 고정 실행기를 가져와 blob을 확인하고 `-Case Preflight`를 호출한다. 그 모드는 해시 검사 뒤 반환하지만 입력을 과거 `D:\SoundDeviceLab` 및 사용자 `Downloads` 경로에서 읽고 A06-03에 쓰지 않는 계측 패키지까지 요구한다. 기존 `-Case A06-03` 경로는 일반 빌드를 선택하고 시험 서명·카탈로그 및 원복 패키지를 확인한다. 갱신 직전에 바인딩·유휴·기본 출력·포맷·ASIO 상태를 다시 확인하고 복구 저널을 작성한다. 종료 또는 오류 시 원복을 시도하고 보류 조건에서는 저널을 보존한다. Full은 로컬 아카이브로 끝나며 Git 게시와 읽기 검증이 연결돼 있지 않다. 이 검토에서는 소스만 읽었다. Windows 무설치 사전검사, 드라이버 설치, ASIO 재생 및 원복은 실행하지 않았다. [입력과 디스패치](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L533) · [설치 직전 검사](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L627) · [원복](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L462)

## 구현자 후속 지시

1. 위 SYS·INF·DLL의 실제 바이트를 승인된 비공개 Git 리비전에 고정한다. 실행에 쓰는 계측 패키지 검증 입력은 원격에 같이 고정하거나 A06-03 사전검사가 해당 분기가 실제로 사용하는 입력만 요구하도록 조정한다. 기존 보조 도구는 해시가 맞는 비공개 원격 원본을 재사용한다. 승인된 실험실 서명자와 현재 호스트의 원복 기준은 기존 호스트 관문으로 확인한다.
2. 하나의 고정 명령을 제출한다. 기본은 설치·등록 없이 새 스테이징 경로에서 원격 입력을 가져와 전체 해시와 A06-03 사전검사를 확인한다. 승인된 현장 분기는 같은 핀을 다시 검사하고 일반 빌드에서 A06-03만 호출한다. 승인 호스트의 서명·카탈로그·설치 신원, D3 및 원복 관문을 유지한다. D3가 재생 전에 실패하면 그대로 판정하고 실제 조회값을 증거로 남긴다.
3. 독립 검증용으로 고정 명령·리비전·입력 manifest와 새 경로에서 실행한 무설치 사전검사 결과를 Git에 제출한다. 실제 실행 이후에는 일반 빌드·실제 로드된 DLL과 세션 신원, foobar2000의 30초 ASIO 공급, 실제 H·S와 PCM 시퀀스·종료, 원복 결과를 비공개 Full에 게시해 원격에서 크기와 해시를 확인한다. 게시만 실패하면 같은 실행의 아카이브로 재개할 수 있게 한다.

이번 HOLD는 후보의 문서상 성능이나 기존 합격 판정을 변경하지 않는다. WPR 연구와 별도로 이 원격 준비를 진행하며, 무설치 증거가 확인되면 A06-03 한 건만 우선 판정한다.

## English summary

The ordinary x64 R3 SYS/INF and ASIO v1.1.0/D3 DLL identity pins agree across the submitted evidence and runner. STEP 08.1 closure and A06-03 field approval remain on hold. The current command reads prior host-specific staging paths and produces local evidence archives; the exact integration binaries and a complete Git-backed path were not found in the remote evidence reviewed. Publish the pinned inputs to the approved private remote, submit one hash-verified command with a read-only default and a newly staged offline transcript, and retain the current installation and rollback gates. The field case was not run.
