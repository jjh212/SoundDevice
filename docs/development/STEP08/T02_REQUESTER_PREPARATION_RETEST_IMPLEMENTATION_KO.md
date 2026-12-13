# STEP08 — T02 Acer 장치 식별 오류 정정 및 68f 180초 재시험 준비
[English](T02_REQUESTER_PREPARATION_RETEST_IMPLEMENTATION.md)

2026-12-14 KST. [개정 지시](T02_REQUESTER_PREPARATION_RETEST_DIRECTIVE_KO.md) b713b164290a599543ef314e0da693469529006c 및 설계자 6단계/설정 시간 보장 지시. 이전 실측 827a9b46197b067fd715c3c233873ff127351d8b 및 독립 검증 이력 보존.

## 원인 확정
이전 제출 원자료 Runs/20261214-002851_56819d7d/Install_001_BeforeEndpoint/EndpointIdentity.txt(SHA256 eaa1c71700e70fe1a994b42660d20cbe244f7eada65cb53556dd2dae3c5f2394) 및 Install_001_BeforeSettings.json(SHA256 964fe83ec067416cce818c175ec7c13629866facdc85d5770d16981f467c9d63) 대조. Console/Multimedia/Communications 모두 동일 Acer endpoint ID로 확인. 실제 friendly name은 "5 - Acer X34 P(AMD High Definition Audio Device)", 기존 비교 문자열은 "Acer X34 P (AMD High Definition Audio Device)". 장치가 잘못 선택된 것이 아닌 문자열 비교 오류로 requester 초기화 전 종료됐음. 기존 480f 정상 공급 결과 유지. 장치 원문은 이번 자료에서 추가 확인했으며 원음/전체 원자료 공개 없음.

## 변경
기존 제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16, SYS SHA256 5DC6A71D9835FF886391C4A820DF06D9E656107305D06E9E3CB887E29F03CFEC, INF/CAT 및 기존 서명 패키지, 1ms, MaxStreams=1, 공급 알고리즘 불변. 제품 빌드/재서명 없음.
- 기존 PcmAppShared180Test.cpp 수정. active render endpoint에서 Acer X34 P 모델의 고유 후보를 friendly/description/interface name으로 식별하고 ID 고정 후 역할별 실제 ID 비교. 접두 번호·공백 차이 수용. 후보 중복/불명확은 추측 선택 금지. 실제 이름, ID 및 속성 조회 HRESULT, 기본 역할 조회 결과 보존. Windows 라우팅 설정 변경 없음. 설정 대기 중 물리 기본장치 확인이 안 되면 원인 표시하고 정상 설정을 기다림.
- 기존 IAudioClient3의 합법 period 조회 및 InitializeSharedAudioStream 경로 유지. 최초 ARM/0 RUN에서 선행 준비하거나 이미 단일 정상 공급 중이면 공개 공유 API로 일반 요청. 실제 협상 실패 HRESULT/current snapshot 기록, 이미 고정된 주기 강제 변경 없음. 접근 거부 시 중단 신호. 게임·안티치트 보안/프로세스/서비스/메모리 조작 없음. 요청기는 WASAPI silent buffer만 제출하도록 변경하여 진단음 혼입 방지. 무음 requester 단독은 실제 앱 증거가 아님.
- 공개 세션 API 및 정상 프로세스명 조회로 DJMAX/요청기/Chrome/기타 구분, 실제 관측 구간의 세션·기본 출력 샘플과 nonzero PCM 프레임 집계. 앱 자체 share-mode 인수 및 최종 믹서/개별 원음 신원은 여전히 직접 증명하지 못함. 앱 세션+비영 PCM 결과는 독립 검토 대상이며 자동 DJMAX 최종 합격 아님. 기존 P1/P2 전수 비교, actual period/mapping 및 P02~06 유지. ESC 조기 종료는 전체180초 합격 제외.
- 6단계: 기존 앱 상태 → 단일 명령 → 제품 설치/자동 준비 → 설정 안내/시간제한 없는 대기 → 설계자 Sound Device 출력 선택 및 포맷 설정 → Enter 후180초. 기존 8초 상태 안내는 설정 시간제한이 아니다. 요청 준비·포맷 변경은 자동; 재생 시작/재시작 타이밍이나 추가 Enter 요구 없음. 68f가 불가능하면 결과에 실제 mismatch/협상 오류 기록. 실제 외부 거부 우회 없음.

## 자체검수 및 실행 신원
Linux g++17 분리 모델의 장치명 식별 13/13 PASS(실제 관측 이름 포함); Windows COM/장치 시험은 아님. Git 정적 비교에서 제품 소스 변경 없음, 기존 Install-ForTrials/Recover-Active/Export-Review7Zip 함수 동일, 제품 및 관측기 pin 확인. 실제 Windows 빌드/180초 시험/앱 기여/68f 달성 미수행. Windows에서는 변경된 기존 user-mode 관측기만 컴파일, mock 기존 자체검사 포함.
관측기 8259da43cdb12f37be11cc4382de7462fdfc381b/blob11af13e0a45137457f6f348093e4be0fda0d0bf1. 실행기 18852318f3a8ac0c7d0fc2e3e7b2bcb057fe5a9a/blob9f3884f68c98a4438f72f43022ac943a9a73bf04. 기존 파일명 Run_STEP08_T02_Reference180.ps1, 신규 결과 루트 D:\SoundDeviceLab\STEP08_T02_RequesterPreparation180(이전 완료 기록과 계약 혼동 방지). 기존 복구 및 native7z, 원음 로컬 보존. 새 실측 결과는 한영 기록. 추가 승인 요청 없음.
