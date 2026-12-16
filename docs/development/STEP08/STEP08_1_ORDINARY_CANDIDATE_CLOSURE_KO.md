# STEP 08.1 일반 통합 후보 고정 독립 판정

2026-12-16 KST. **STEP 08.1 후보 신원 및 원격 입력 고정 PASS.** 일반 x64 R3 소스는 `40c1af2506a141348081195d11a6f4a7741f7967`, ASIO v1.1.0/D3 비공개 소스는 `673b95817cc1512c1aec3f3ca0f73aea0223e145`다. 승인 비공개 Git의 입력 리비전 `ff70b7f54fbea642a0aa137177ff65d5227bc1b9`에서 아래 파일의 실제 바이트를 읽어 길이와 SHA-256을 독립 재계산했다. 8개 모두 manifest와 일치했고 SYS·INF·DLL은 앞서 확인한 후보와 일치한다.

| 파일 | 바이트 | SHA-256 |
| --- | ---: | --- |
| `AudioCodec.sys` | 62464 | `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542` |
| `AudioCodec.inf` | 4273 | `BA4AFE7A344234001CCE210E7447C4B398213E3178D4F84CF83869C98F9C1AFA` |
| `SoundDeviceAsio.dll` | 62976 | `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD` |
| `PcmA06Natural30Test.exe` | 682496 | `9DB25A530EB3001F6022A70BAC0C2342A482BE1F830BB445A1FC1BC9C18ACD99` |
| `AppObserver.exe` | 116224 | `79B078DB3CBCAF0A64CAD9884FDB812844305018173F9F8378386BE6DAC6A85A` |
| `RecoveryStep04Test.exe` | 353280 | `0E39F701AEC16EF161861D4BC9F2A27BF4C0D2E00FA5AEA5B99BA31CD98A30D1` |
| `D3Watch.exe` | 299008 | `D5BE2F44CC42E562C2C8DEF0D46850E8F9A51B02930BCBFE56F28C9B310137D8` |
| `PcmSH02H32Test.exe` | 633856 | `6ED92A4C9817A4B49ABC2D67A8942634421C88E399C343F89B8DDBA82363D8E1` |

이 판정으로 일반 후보의 원격 재취득 조건을 닫는다. 기존 모드별 성능 근거는 각 시험 범위에서 계승한다. 서명된 SYS·CAT 신원, 실제 ASIO DLL 로드, H/S, 30초 공급과 정상 종료, 원복은 A06-03 현장 실측 범위다. 이 기록의 입력 재해시는 설치나 재생을 수행하지 않았다. A06-03 실행 명령의 독립 판정은 별도로 기록한다.

[비공개 고정 입력](https://github.com/jjh212/SoundDevice-Evidence/tree/ff70b7f54fbea642a0aa137177ff65d5227bc1b9/step08/a06-03/inputs) · [이전 독립 판정](https://github.com/jjh212/SoundDevice/blob/92fff1745d22e7da59a90e8d4b6db0fa4eceec3d/docs/development/STEP08/STEP08_A06_03_CANDIDATE_AND_FIELD_COMMAND_REVIEW_KO.md)

## English summary

STEP 08.1 ordinary integration candidate identity is confirmed. All eight inputs were read from the pinned private Git commit and independently matched the manifest byte counts and SHA-256 values. The ordinary R3 SYS/INF and ASIO DLL also match the previously identified candidate. The A06-03 field-command decision and runtime evidence are tracked separately.
