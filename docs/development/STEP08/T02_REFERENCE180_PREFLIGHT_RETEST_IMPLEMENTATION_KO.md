# STEP08 — T02 독립 참조 실행기 자체 차단 정정 및 180초 재시험 준비

[English](T02_REFERENCE180_PREFLIGHT_RETEST_IMPLEMENTATION.md)

2026-12-14 KST. [개정 지시](T02_REFERENCE180_PREFLIGHT_RETEST_DIRECTIVE_KO.md) c675ce8881be4e90aa3ce7559518e481a27acdbe. 선행 독립 판정 763a4a645cccc1a36b3a306f57ed81063e5e7124 및 개정 지시의 분기 이력을 모두 보존한 병합 기반. 기존 사전 차단 기록 불변.

## 변경
- Run_STEP08_T02_Reference180.ps1의 프로세스 이름 일치 자체 중단만 진단으로 변경. GameProcessNameObservation.json 및 콘솔에 UTC, 이름, PID, 개수를 기록. 이름만으로 실제 외부 거부 또는 보호 기능 활성 여부를 판정하지 않는다.
- 독립 비보호 WASAPI 참조 시험만 수행. 실제 DJMAX 시험/실행 요구, 게임/안티치트 프로세스·서비스·설정 및 OS 서명 정책 변경, 외부 거부 우회 없음.
- 실제 설치 실패 시 기존 devcon 출력/종료코드/단계 및 복구 경로 유지. FailureDetail.json에 UTC, 단계, 오류 원문, ID 및 범주 추가. 관측기 원본 콘솔 보존. 오류 주체는 확인된 명령/증거로만 판단.
- 기존 ExperimentContract를 바꾸지 않아 사전 차단 실험의 빌드 완료된 시험기와 기존 서명 패키지를 재사용할 수 있다. RetestAuthority는 별도 RunStatus 기록. 제품/시험기 소스 변경, 신규 드라이버 빌드/서명 없음.

## 자체검수
기존 실행기 대비 계약, Install-ForTrials, Recover-Active 함수 텍스트 동일. 이름 일치 throw 제거 및 진단 저장 확인. 기존 180초, Enter, P01~06 자동 수집, 패키지 해시/서명, 동시 실행 방지, 복구 및 native7z 경로 유지. 정적 비교만 수행; Windows PowerShell 파싱/실행 및 실제 외부 거부 여부 미검증. 기존 시험기 blob36bd6ca3708aea8e103a2a59d19c7fdc2f5237bc 및 제품 3f0e864c160ef55df78dc6bc2cd0c86dd001ec16 불변.
실행기 고정 SHA 9fa55d07effaa2cd01894471fe8784b1465596f6, blob 6d16cf84c439caf9815ad945180cef6a7fc8fcc9. 동일 파일명, 동일 결과 루트 D:\SoundDeviceLab\STEP08_T02_Reference180. Acer 기본 출력 유지, 독립 참조 자동 준비, 설정 완료 Enter 후180초. DJMAX 실제 호환성 NOT_TESTED_ANTICHEAT 유지. 실측 이후 한영 결과 기록.
