# STEP 08 4단계 적응형 공급 현장 사전검토

## 판정

**원격 입력과 고정 명령의 정적 검토 통과. 현장 실행 승인 보류.** 후보와 도구의 원격 신원을 검증했다. 설치·복구 흐름을 검토했다. 현재 원격 결과 경로는 P01 전수 검증에 필요한 원자료를 제외하므로, 원격에서 그 바이트를 읽을 수 있는 경로를 고정한 뒤 실행 명령을 다시 검토한다. [구현자 사전검토 요청](https://github.com/jjh212/SoundDevice/blob/0f9046f541424e3528f99c6ccb8addd756dba387/docs/development/STEP08/ADAPTIVE_SUPPLY_STAGE4_FIELD_PREPARATION_KO.md)

## 확인 범위

- 실행기 리비전 `1fd4ad678ffa2a356c8efac8310d44d7bb3e5927`의 두 원격 blob을 확인했다. 상위 실행기는 `ba6c87290cef8201e0bb1280f2ea264b2dbfb2b9`, A06 실행기는 `5a5fb9ae3998c1897b57c3b854186085f5a268c0`이다. 한영 PowerShell 블록이 일치한다.
- 비공개 리비전 `dcf3300d6d791474522d2e4afff045d2a89553af`의 후보 SYS·INF·DLL·로그 13개와 도구 8개를 GitHub에서 원본 바이트로 읽었다. 크기와 SHA-256이 각 고정 목록에 21/21 일치했다. 후보 SYS/DLL 해시는 3단계 기록과 일치한다. 구현자가 기록한 MSVC 전환 시나리오 3건, 7개 디스패치 사전검사, 훼손 거부와 모의 게시 검증을 확인했다. 이 환경에서 실행기를 호출하거나 설치하지 않았다. [고정 비공개 입력](https://github.com/jjh212/SoundDevice-Evidence/tree/dcf3300d6d791474522d2e4afff045d2a89553af/step08/adaptive-stage4)
- 스크립트는 원본 서명 패키지 신원 확인, 관리자·테스트 서명·기존 유휴 상태 검사, 서명 후보의 원본 이미지 대조와 카탈로그 검증, 설치 전 복구 저널, 정상 관찰 종료 및 원복 SYS/INF·포맷·기본 출력 확인을 사용한다. 복구에 실패할 경우 저널을 보존하는 흐름을 확인했다. 실제 호스트의 서명·설치·앱 재생·복구는 미실행이다.
- 기존 `S=H` 후보의 적응형 부채 회수·선행 예약과 실제 앱 경로를 검증하는 범위다. 최근 확정한 **독점 재협상 우선·재협상 불가 시 가변 `S=kH`**, 그리고 **공유 연결 시 적응형 시험에 따른 유도값 선택**의 구현·검증에는 각각 별도 증거가 필요하다. 현재 공유 경로의 `--sh-capability`는 실제 주기 조회이고 호스트가 목표값 외의 `H`를 공급하는 관측은 해당 값의 결과로 기록한다. 한 호스트의 결과는 그 환경에 적용된다. [현행 연결 정책](https://github.com/jjh212/SoundDevice/blob/a754bef4252746ac9c02ccc4050938c90a976612/README_KO.md#목적함수-및-우선순위) · [공유 주기 조회](https://github.com/jjh212/SoundDevice/blob/1fd4ad678ffa2a356c8efac8310d44d7bb3e5927/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L374)

## 완료한 검증에서 이어지는 구현지시

1. **P01 전수 검증 원자료를 비공개 원격에 고정한다.** 현행 `Archive-Field`에서 Review는 ETL·BIN·WAV·RAW를 제외하며, 결과 영수증은 Full의 해시 목록만 전달한다. `Publish-FieldReceipt`는 Review가 제한보다 크면 그 바이트도 올리지 않는다. 실제 모드별 전수 비교에 필요한 원자료 또는 그 원본을 재구성할 수 있는 손실 없는 증거 묶음과 해시를 승인된 비공개 원격에서 읽을 수 있도록 한다. 대용량일 경우 승인된 비공개 저장 경로를 기록하고 원격에서 검증자가 읽을 수 있는 고정 주소를 출력한다. 사용자 수동 파일 전송을 요구하지 않는다. [Review 제외 및 영수증](https://github.com/jjh212/SoundDevice/blob/1fd4ad678ffa2a356c8efac8310d44d7bb3e5927/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L566) · [원격 게시 함수](https://github.com/jjh212/SoundDevice/blob/1fd4ad678ffa2a356c8efac8310d44d7bb3e5927/docs/development/STEP08/Invoke_STEP08_AdaptiveStage4Preflight.ps1#L113)
2. **실행 승인 전 안전한 게시 경로를 입증한다.** 설치나 재생을 하지 않는 고정 샘플로 비공개 원격 게시와 원격 바이트 재해시를 검증한다. 현장 게시 실패 시 실행 ID, 이미 생성한 로컬 증거와 복구 상태를 식별하고, 같은 결과를 시험 반복 없이 게시하는 재개 경로를 제출한다. 시험 명령은 한영에 동일하게 고정한다.
3. 고정 전환 시나리오에서 통과한 항목과 현장에서 대응 가능한 샘플 지표를 기록한다. 후기 전환이 표본에서 식별되지 않으면 `NOT_MEASURED`를 유지한다. 기존 합격의 별도 반복 시험은 추가하지 않는다. 새 연결 정책과 현재 적응 후보의 결과 범위를 문서에 반영한 뒤 검증 요청을 전달한다.

## English disposition

All 21 pinned candidate inputs and helper files matched the independently computed sizes and SHA-256 digests. The pinned bootstrap and source-level installation and recovery flow were reviewed. Live execution is on hold because the remote publisher transfers only Review bytes, and Review excludes the raw inputs required for independent byte-level P01 verification. Provide a verifiable private remote evidence path and a publish retry that reuses the completed run. This candidate evaluates the S=H supply path. The newer exclusive renegotiation and variable aggregation policy and the adaptive shared selection policy require their own implementation evidence.
