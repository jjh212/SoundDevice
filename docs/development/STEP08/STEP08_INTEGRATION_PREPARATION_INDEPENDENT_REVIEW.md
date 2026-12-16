# STEP 08 통합 준비 독립 검증 및 후속 구현지시서

## 판정

**통합 준비 증거 통과. 실제 통합 및 현장 실행 승인은 대기.** R3 일반 x64 SYS와 비공개 ASIO v1.1.0/D3 DLL의 신원·정책·오프라인 검사 범위를 확인했다. 서명, 설치, ASIO 등록, 실제 A06 및 복구 후 라우팅·독점 우선순위 검증은 열린 상태다. [구현 제출 근거](https://github.com/jjh212/SoundDevice/blob/bf9218539ee97df4a4ca987c6d1cf54d9239c397/docs/development/STEP08/STEP08_INTEGRATION_PREPARATION_KO.md)

**공유 H32 승격 보류.** SH03의 P01은 진단 빌드의 48 kHz/32f 단일 조건에 적용된다. 이전 누적 조건에는 서로 다른 빌드의 성공과 SH02의 HOLD 3건이 포함된다. 현재 일반 SYS/DLL 조합의 공유 H32는 실측 증거가 없다. 보호된 **공유 68f를 시험 배포의 목표로 삼는 안을 설계자 판정에 올린다.** 기존 68f 성공 증거는 해당 1ms 패키지에 귀속된다. 선택 시 D3를 갖춘 통합 후보에서도 앱 직접 선택과 Windows 기본 출력에서 실제 68f 협상, PCM 전량 일치 및 정상 종료를 확인해야 한다. [SH03 독립 검증](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md) · [현행 일정표](https://github.com/jjh212/SoundDevice/blob/main/docs/E02_DEVELOPMENT_SCHEDULE_KO.md)

## 독립 확인

- GitHub의 R3 `40c1af2506a141348081195d11a6f4a7741f7967`을 임시 저장소에 가져와 실제 빌드 소스 66/66 원본 blob을 확인했다. 공개·비공개 입력 목록, 빌드 로그와 바이너리 등 제출 해시 11개와 비공개 ASIO 소스 목록 23/23의 바이트가 일치했다. 일반 SYS는 `3F17177E1FE1803FF0F577D1DB29E03B713BB7482580C269A7FE4A1CC8FF4542`, ASIO DLL은 `43E30F61CB283E137FF319AF5121081687BA3BC512042BC423F512CCB83DAADD`다. 둘 다 AMD64이고 무서명이다.
- 동일 시험 바이너리로 D3 소유권 모델 1개와 ASIO 오프라인 검사 7개를 독립 재실행했다. D3는 수명주기와 직렬화 경합 1,000회, ASIO는 직접 공급 허용 60건·최소값 미달 거부 20건 및 주파수/프레임 정책 분기 등을 통과했다. 44.1 kHz/29f의 예방 예약·T/4, 192 kHz/128f와 384 kHz/256f의 부채 시 예약·T/8, 그 밖의 기준 정책을 확인했다. DLL의 start/stop 경로에서 점유 획득·해제 지점을 검토했다. 실제 앱·드라이버 간의 점유 수명주기는 현장 항목이다. [채택 ASIO 정책](https://github.com/jjh212/SoundDevice/blob/d05e74a7e042467c29eec0d27e0b6f4f949ed71b/docs/development/ASIO/A04_V11_REFINEMENT_CLOSURE_KO.md)
- R3 빌드 명령은 `SdpcmSyntheticTrace=false`다. 커널 D3 이벤트 등록과 기록은 `SDPCM_SYNTHETIC_TRACE` 조건 안에 있다. 일반 SYS에서 해당 이벤트를 요구하면 커널 쪽 점유 근거를 수집할 수 없다. 제출한 비공개 소스 목록은 현재 보존본의 바이트를 식별한다. 제출에는 비공개 원격 Git 커밋과 외부 ASIO SDK 입력의 고정 신원이 없다.

## 구현자 작업

1. A06 현장 사전검사와 증거 수집을 준비한다. 일반 SYS에서 동일 QPC 기준의 점유·거부·세대 근거를 얻을 수 있는 지원 경로를 입증하라. 기존 D3 ETW가 필요하면 같은 승인 소스의 계측 후보와 일반 후보의 신원을 각각 고정하고, 관찰 대상과 판정 범위를 명시하라. 일반 패키지에서 확인할 런타임·라우팅·복구 항목은 해당 일반 패키지로 검증한다.
2. A06-03 실제 ASIO 단독 재생, A06-04/05 양방향 선점과 실제 후발 요청의 거부 및 미게시, A06-06 해제 후 새 세대와 연속 PCM, 복구 뒤 실제 앱 라우팅과 독점 우선순위를 명령·판정 근거와 연결한다. 기존 30초 단일 방식과 복구 절차를 재사용한다. 서명·설치·등록 및 재생 전 고정 패키지와 현장 명령을 독립 검토에 제출한다.
3. ASIO 실제 빌드 입력을 승인된 비공개 Git 경로에서 커밋으로 고정하고, SDK 버전·필요 입력 해시와 빌드 명령을 같은 증거에 연결한다. 공개 문서에는 허용된 바이너리 해시와 검증 결과를 기록한다.
4. 공유 정책 확정 전 A06 공통 준비를 진행한다. 설계자가 공유 68f 방향을 승인하면 통합 후보에서 실제 H=S=68 및 공통 D3 경로의 동작을 입증할 시험을 연결한다. 완료된 구현과 증거를 원격 Git에 커밋하고 검증자 채팅에 고정 검증요청서를 발송한다.

## English handoff

The preparation evidence passed independent checks. All 66 public Git blobs, all 23 private listed files, 11 published artifact hashes and eight offline test programs were verified. Installation and integrated runtime remain pending. H32 promotion is on hold. The protected shared 68-frame target is referred to the designer and must be confirmed on the actual D3 integration candidate. The general SYS disables kernel D3 diagnostic ETW. Provide an equivalent evidence path or pin a separate traced candidate and preserve runtime verification on the general package. Pin the private source and SDK inputs, then submit the field preflight, commands and recovery plan for independent review.
