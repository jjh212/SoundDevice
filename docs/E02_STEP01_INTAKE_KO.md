# SoundDevice — STEP 01 인수 상태 (HOLD)

[English](E02_STEP01_INTAKE.md) | 한국어

2026-12-10 KST. 인수 main SHA `8283c144175595870567e6b5ca8a51adfeb9f86b`; 제품 브랜치 `codex/e02-product-development`. [일정](E02_DEVELOPMENT_SCHEDULE_KO.md), [헌법](../AGENTS_KO.md), [인수인계](E02_SHARED_PCM_HANDOVER_KO.md), [연구 종료](../research/R003_E02_64_CLOSURE_KO.md), [R20 결과](../experiments/E01_E02/20261210/R20_RESULT_KO.md) 숙지. 목표: 실제 성공 구현 인수, 기존 연구 재개 금지.

## 확인 및 동결
- main 및 신규 제품 브랜치의 시작점은 지정 SHA와 일치. main 변경 없음.
- Microsoft Windows-driver-samples upstream bc620750290b6bd463a8168ade5e54255ab9cac7, LICENSE 및 AudioCodec.sln/vcxproj, 수정 대상 5개 파일, WIL gitlink 3c00e7f1d8cf9930bbb8e5be3ef0df65c84e8928 확인.
- R20 실행 ed31851209b8510d23b9042e39fb852799a97c33의 Run_E02_R20_72.ps1 Blob 4809ecdbabb314e4793602704bde4f83d9df1b49가 인수 HEAD에서도 동일. 48kHz PCM16 stereo exclusive 72 frames, 1.5ms, 4,320,000/4,320,000, 4/4 PASS, T01 P50/P99/max 3.0421/3.4749/4.0785ms, 공급 지터 P99 0.5522ms. 기존 보고값이며 공유 모드 검증 아님.
- 기존 SYS SHA256 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C. 실제 바이트 미수령.
- 인수 Git 트리 246개 파일: 제품 소스/패치/SYS/INF/CAT/ETL 원본 없음; 기존 공통 시험기 및 실험 스크립트/전사/해시 존재. Actions artifacts 0, releases 0. Library 검색에서도 원본 미확보. 기존 자료는 변경하지 않는다.

## 원본 인수 장애 및 단일 요청
[Prepare_1ms.ps1](../experiments/E01_E02/20261210/scripts/Prepare_1ms.ps1)은 실제 수정 후 Acquisition_1ms.patch를 저장하고 E02 패키지 빌드/서명 후 원본 소스를 복원한다. 따라서 현재 Microsoft 원본 소스만으로 성공 구현을 인수했다고 간주하지 않는다. 실제 수정 대상: audio/Acx/Samples/AudioCodec/Driver/{Driver.cpp,Device.cpp}, audio/Acx/Samples/Common/{StreamEngine.cpp,SaveData.h,SaveData.cpp}. E01 부분은 제품에 도입하지 않는다.

기존 폴더 %USERPROFILE%/Downloads/SoundDeviceLab/E01_E02_1ms_20261210-035959/ 에서 Acquisition_1ms.patch, E02/AudioCodec.{sys,inf,cat}, E02_build.log, PCM_R20_72_20261210-062925/ 원본을 한 번에 요청한다. R20 원본은 [23개 해시 대장](../experiments/E01_E02/20261210/R20_file_hashes.csv)과 연결한다. 기존 서명 비밀/개인키는 요청하지 않는다. 원본 패치 및 패키지 수령 후 고정 upstream에 E02 부분만 적용 가능한지 확인하고 출처/라이선스/기존 성공 코드와 산출물 신원을 확정한다. 재실험, 재빌드, 재설치, 신규 계측기 금지. 다른 실험 원본은 기존 위치/해시 보존, 별도 재생성 금지. 공개 적합성 검토 전에 로컬 원본을 공개하지 않는다.

## 판정
브랜치 구성 완료, Git 기존 기록 보존, 원본 인수 및 실제 개발 기반 확정 HOLD. STEP 02 착수 및 완료 독립 검증 요청은 원본 인수 완료 전 금지. 이번 작업 신규 성능 실험/빌드/설치/사용자 현장 실행 0회. 실제 경과시간은 계측하지 않았으며 임의 시간 수치를 기록하지 않는다. 본 문서는 장애 기록이며 완료/승인 보고가 아니다.
