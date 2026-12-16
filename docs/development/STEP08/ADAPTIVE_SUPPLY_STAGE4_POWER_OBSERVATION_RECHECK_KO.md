# STEP 08 WPR Power 수정본 독립 판정

2026-12-16 KST. **두 수정 사항 통과. 격리 호스트의 재생 전 단일 WPR 관찰 승인.** 승인 범위는 실행기 `e70b293af2d6c1bb205dc82795d9e9c2e521ffa5`와 한글·영문 보고서의 고정 명령이 호출하는 `D0-Diagnostic` 한 번이다. 실제 WPR·설치·원복·적응형 공급은 이번 검토에서 실행하지 않았다.

- 원격 Git에서 수정 diff와 실행기·보조 스크립트 네 blob이 문서의 핀과 같은지 확인했다. WPR 시작과 첫 표식 이후 기존 바인딩·활성 세션·기본 출력·포맷·ASIO 점유 및 등록을 재확인한다. 검사가 실패하면 저널 생성과 후보 설치 전에 예외 경로로 들어가며 자기 추적만 종료한다. 제출한 모의 결과의 대응 사례 7건 모두 설치와 원복 호출이 없고 설치 재확인 실패가 기록됐다. [설치 순서](https://github.com/jjh212/SoundDevice/blob/e70b293af2d6c1bb205dc82795d9e9c2e521ffa5/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L810)
- 시작·종료 표식, 수집기 유실 상태, ETL 파일 보존, 헤더 유실 확인을 별도 필드로 기록한다. 종료 표식 실패 및 수집기 조회 실패·유실 수 누락은 헤더 유실 0이어도 `CAPTURED_UNVERIFIED`다. 제출한 세 모의 표본은 ETL을 보존했고 원복을 호출했으며 원인 `INCONCLUSIVE`를 유지했다. 이 검토는 고정 소스와 제출한 모의 결과를 대조했다. 모의 26건, D3 회귀 12건, 무설치 입력 점검과 모의 Full 재해시를 별도 재실행하지 않았다. [추적 종료·분류](https://github.com/jjh212/SoundDevice/blob/e70b293af2d6c1bb205dc82795d9e9c2e521ffa5/docs/development/STEP08/Stage4PowerObservation.ps1#L76) · [제출 모의 근거](https://github.com/jjh212/SoundDevice/blob/72f5c8c6a9d230182572d4f0a98ad35fe030cff2/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_EVIDENCE.json)
- 기존 D3 관문은 적용된다. 진단 분기는 후보 재생과 ASIO 등록을 시작하지 않고, 설치 시도 뒤 기존 원복 흐름에 진입한다. 회수물은 Power ETL, 타임라인, D3 스냅샷, 복구 결과를 승인된 비공개 Git Full로 제출한다. 표식·유실 또는 대상 장치의 상태 전이 대응이 불충분하면 원인을 `INCONCLUSIVE`로 유지한다. 원복 보류라면 저널과 증거를 보존한다. 게시 실패는 해당 실행 ID의 게시 전용 흐름으로 처리한다. [D3와 분기](https://github.com/jjh212/SoundDevice/blob/e70b293af2d6c1bb205dc82795d9e9c2e521ffa5/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L841) · [고정 1회 명령](https://github.com/jjh212/SoundDevice/blob/72f5c8c6a9d230182572d4f0a98ad35fe030cff2/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_POWER_OBSERVATION_KO.md#고정-명령)

이 승인은 STEP 08 병행 연구의 관찰 범위에 적용한다. 동일 호스트에서 일반 빌드 A06-03과 겹치지 않게 하고, 본 일정의 A06-03 준비·독립 검토를 계속 진행한다. 후보 P01과 공급 안정성은 미측정이다.

## English summary

The two requested corrections pass independent source and submitted-evidence review. One pinned pre-playback D0 diagnostic is approved on the isolated test host, with existing D3 checks and rollback. Candidate playback and ASIO registration stay outside the diagnostic. Publish the trace, timeline, D3 snapshot and restoration evidence to the approved private Git remote. A trace with unverified anchors or loss, or without correlated target power-state transitions, leaves the cause inconclusive. This review did not rerun the fixtures or run the live diagnostic. Do not overlap the observation with the main A06-03 case on the same host.
