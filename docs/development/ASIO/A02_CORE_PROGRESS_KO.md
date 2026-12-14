# ASIO A02 — SDK 비의존 취득 코어 구현 및 공식 SDK 확보 필요 현황
[English](A02_CORE_PROGRESS.md)

2026-12-14 KST · 구현자 · A02 진행 중 / 완료 아님.
[승인 지시서](A02_KO.md), 기준 8727e3446ca24fce7954ce1f9e2c877643cfd104, codex/asio-development.
D1 Proprietary, D2 별도 ASIO 구조, D3 첫 활성 소스 점유 유지. 기존 WASAPI 성공 소스/SYS/ABI v1 불변.

## SDK 확보 및 사용권
공식 발표 https://forums.steinberg.net/t/asio-2-3-5-sdk-released/1048398 (2026-12-10)에서 2.3.5 및 계약/usage guidelines 개정 확인. 2026-12-14 공식 https://www.steinberg.net/en/company/developers.html 및 https://www.steinberg.net/developers/ 는 JS 필요 화면만 반환, https://www.steinberg.net/asiosdk 와 https://sdk.steinberg.net 접근 불가, 구 o.steinberg.net 경로는 제품 다운로드로 리디렉션. 실행 컨테이너에서도 공식 도메인 DNS 해석 실패. 공식 ZIP/최신 계약/지침/파일 SHA256 미확보. 미러 SDK로 대체하지 않음. [공식 FAQ](https://forums.steinberg.net/t/asio-sdk-proprietary-licensing-faq/1044024) 01.2–01.7, 02.1, 03.3, 04: 개인 법적 성명/Individual Developer, 무료, 서명된 계약 PDF를 sdklicenseagreements@steinberg.de 제출, 회신 대기 중 내부 개발/시험 가능, 외부 배포 전 양측 서명 필요, 최신 계약/지침 우선. 실제 최신 계약 및 원본 권리 확인 전 SDK 소스 반입·사용 없음. 계약 체결, 신청, 결제, 외부 배포 없음. ASIO is a registered trademark of Steinberg Media Technologies GmbH.

설계자 필수 조치 1회: 공식 개발자 페이지에서 2.3.5 SDK 원본 및 라이선스/usage guidelines를 확보. 원본은 로컬에 보존하고 ZIP 파일명/해시 및 계약·지침의 공유 허용 범위 내 필요한 내용을 전달. 계약서 개인 정보와 제한된 SDK 원본을 공개 GitHub에 올리지 않는다. 개인 신청 시 공식 계약 양식에 법적 성명, Individual Developer, 주소·기술 연락처 기입·서명 후 PDF 제출(구 양식 임의 생성하지 않음). 이미 제출한 경우 재신청 요구하지 않음. Windows PowerShell에서 SHA256: Get-FileHash -Algorithm SHA256 -LiteralPath <다운로드한 ZIP 경로>. 사용권 확인 후 계약 회신만 기다리며 내부 개발을 중단하지 않는다.

## 실제 구현
product/asio/CaptureCore.h: 외부 SDK와 Windows API가 없는 독자적 PCM32LE P1 코어. 2 half ticket(epoch/generation/index) 발급 및 명시적 완료 소유권 전달 계약. 실제 완료 확인은 향후 SDK adapter 책임이며 callback 호출/반환을 완료로 간주하지 않는다. stereo planar 원본 바이트를 interleaved로 재배열, QPC/firstFrame/generation/proof 기록, 선할당 16-slot SPSC ring, 최대 4096f 내부 용량(호스트 지원 주장 아님). producer lane 직렬화, control은 quiescent 상태 전제; concurrent callback adapter 및 실제 멀티스레드 시험 미구현. 순서/세대/크기/시각/포화/미완료 fault latch, 덮어쓰기/가짜 PCM 없음, drain 및 신규 epoch. 68f rate mapping과 누적 반올림 없는 rational tick 계산. 실제 QPC 호출/스케줄러, COM/DLL 등록, SDK query/host negotiation/outputReady, 교차 점유 집행, P2 IPC/reblocking 미구현. Core::pop은 내부 소비 경계이며 P2 아님. Core는 증명된 host 소유권을 adapter에서 전달받는 구조, Proof enum 자체가 실제 증거는 아님.

## EXP-ASIO-A02-C01 실제 자체검수
가설: SDK 없이 취득 core의 바이트 재배열 및 세대/순서/포화/종료 계약을 합성 데이터로 검증 가능. 환경 Linux x86_64 container, GCC 14.2.0, Clang 17.0.0, C++20. 입력: 고정 stereo byte pattern, synthetic QPC, 48kHz 128f, 후보 32/64/68/72/128f 및 8 rate 매핑. 부하/실시간 ASIO 환경 없음. 소스 blob: CaptureCore.h 43a5e63d7e2c9619431805c021013725d385f159; CaptureCoreTest.cpp 2b1c07e8fef1b87e37b2809e774980cabb83a6bd; CMakeLists.txt bd52904f897be86d0bc0f6265a7da095ce568e69.
재현: product/asio에서
```sh
g++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -O2 CaptureCoreTest.cpp -o core-test
./core-test
clang++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -O1 -g -fsanitize=address,undefined CaptureCoreTest.cpp -o core-test-san
./core-test-san
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
ctest --test-dir build --output-on-failure
```
실제 결과: GCC/Clang ASan+UBSan 모두 exit 0, CTest 1/1. [실행 기록](../../../experiments/ASIO/A02/C01/core-test.txt). 최초 128f block의 양 채널 1024B 전수 memcmp, prefill/terminal synthetic token, stale/duplicate/overwrite/reorder/size/clock/unfinished reject, 포화 기존 16 records 보존(메타데이터), restart 및 10,000-block ring reuse sequence/firstFrame/QPC, 후보 frame 수 및 매핑/overflow 확인. 10,000-block 전수 PCM 비교는 수행하지 않았음. 실제 ASIO P0/P1/P2·latency·P01~P06 없음. 테스트의 기대 오류는 정상 reject 검증이며 실제 host 오류가 아님. Windows 빌드/등록/로드 및 실제 소유권 검증은 미실행. 공개 제한된 코드/SDK/음원/바이너리 없음. A02 완료/독립 승인 요청 아님. SDK 확인 후 adapter 및 실제 호스트 시험을 계속한다.
