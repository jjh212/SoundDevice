# A06-03 ASIO 48 kHz 권장 32f 독립 검토

## 32f 현장 판정

실행 `20261216-223318_b150f507`에서 후보 DLL을 로드한 푸바 자식 ASIO 호스트 PID 1436과 ETW 세 이벤트를 대조했다. 48 kHz 최소·권장 32f를 보고했고 `createBuffers(32)`와 시작이 성공했다. ETW 판독의 유실·형식 오류는 0이다. 32-bit PCM stereo WAV 1,440,000프레임, 단일 epoch의 연속 P2 45,000개와 모든 `H=S=32f`를 독립 재계산했다.

**32f 연결 PASS, 30초 캡처 PASS, 공급 안정성 REVIEW_REQUIRED.** 2T(1.3333 ms) 초과는 P1 203건, P2 237건이다. 두 경계 동시 198건, P1만 5건, P2만 39건이다. 최대 간격은 각각 2.0310, 2.0635 ms이며 창 끝의 명목 대비 경과 시간 차이는 +0.9453, +0.9646 ms다. 연속성 위반은 0건이었다. 이 결과로 공급 불안정이 확정되지 않았고 더 큰 H 재협상은 요청하지 않았다. A04에서 승인한 회복 근거와 이번 초과 구간을 비교해 안정성 판정을 마무리한다. 원자료 여덟 개를 승인된 비공개 Git에 게시하고 새 Git 가져오기로 원본 blob을 모두 대조했다. [비공개 원자료](https://github.com/jjh212/SoundDevice-Evidence/tree/5e7738b433bf1f888b21dea36592eabea839c347/step08/a06-03/preferred32/results/20261216-223318_b150f507)

## 수정본 현장 관측 승인

실행기 `7580feda8fd70be7cd72b21c87e63838822fcc30`과 고정 문서의 준비·캡처 명령을 검토했다. 정본 네 blob과 후보·수신기·판독기 원격 입력 확인을 무설치 분기로 재실행했다. 실행 전후 기존 DLL 및 복구 저널 SHA-256 일치를 확인했다. Windows PowerShell에서 정본 합성 시험 8건을 통과했다. 5초 공백은 `CONNECTED_32F / COMPLETE_WINDOW / UNSTABLE`로 판정됐고, 2T 직후 회복은 `REVIEW_REQUIRED`로 판정됐다.

**기존 SYS·INF·CAT에서 ASIO DLL 교체와 48 kHz 현장 캡처 한 번을 승인한다.** 실제 32f 선택 및 안정성은 현장 검증 대상이다. 큰 H 재협상은 32f 불안정 확인 후의 별도 판단이며 이 명령은 재협상을 요청하지 않는다. [승인 명령](https://github.com/jjh212/SoundDevice/blob/c1fd66b2202b71cccac4ba5c37be09a191913e36/docs/development/STEP08/STEP08_A06_03_ASIO_48K_PREFERRED_32_VERIFICATION_REQUEST_KO.md)

## 최초 검토 이력

**현장 승인 HOLD.** 검토 대상은 공개 실행기 `52209571c24f4a0f825fb621c63f233bba86f8ab`이다. 정본 실행기 네 blob을 대조했다. 준비 명령은 기존 설치·바인딩과 등록 경로를 검증한 뒤 사용자 모드 DLL을 교체하도록 분기한다. 현장 적용과 재생은 실행하지 않았다.

`Get-A0603Preferred32Result`를 정본에서 평가했다. 합성 입력은 48 kHz, 최소·권장 32f, 성공한 32f 요청, 동일 epoch, 연속 레코드 45,000개와 1,440,000프레임이고 중간 P1·P2 타임스탬프에 5초 공백을 추가했다. 결과는 `PASS_32F_WINDOW`, `MaxP1GapMs=5000.6667`, `MaxP2GapMs=5000.6667`였다. 이 모의는 판정기 입력을 직접 구성한 것이며 실제 수신기에서 5초 공백이 허용된다는 판정은 아니다. 판정기는 최대 간격을 보고하고 시퀀스·프레임 정합을 검증하지만 공급 안정성의 기존 승인 기준으로 상태를 결정하지 않는다. [고정 판정 코드](https://github.com/jjh212/SoundDevice/blob/52209571c24f4a0f825fb621c63f233bba86f8ab/docs/development/STEP08/A0603Preferred32.ps1#L27-L90)

기존 Git 기준을 근거로 32f 연결 성공, 연속 캡처 완료, 공급 안정성의 현장 판정을 검증한다. 기준 충족과 초과 입력 및 128f 호스트 선택으로 확인한다. 초과 시 원자료와 기준 초과 근거를 남겨 조건부 재협상 판단에 사용할 수 있어야 한다. 설계자가 요청한 기존 WAV 재생과 2번 캡처 흐름을 유지한다. 기존 128f PASS를 계승한다.
