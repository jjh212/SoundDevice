# ASIO A02 — SDK 2.3.5 인수·사용권 검토 및 취득 어댑터 자체검수
[English](A02_SDK_INTAKE.md)

2026-12-14 KST · 구현자 · A02 진행 중. [A02 지시서](A02_KO.md), [기존 코어 결과](A02_CORE_PROGRESS_KO.md), 기준 36c6d56fae0fc683dcb9ecb11efdf79f380e1838.

## SDK 및 권리 확인
설계자 제공 ASIO-SDK_2.3.5_2026-12-10.zip, SHA256 ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6. ZIP 55개 항목, unzip -t 오류 0. changes.txt 2.3.5, 2026-12-10 압축 항목과 공식 발표 일치. 공식 서버 해시와의 비교는 미실행. SDK 원본은 비공개 보존, GitHub 업로드 금지.
- LICENSE.txt SHA256 74f4688684ca821b3e099a1fa91c55ab6fd832fe897d84a232645e81428c26be
- Steinberg ASIO Licensing Agreement.pdf SHA256 b46eac07115b060d12afc649e7415402a53cb2bddd5a3e6ce99ef36b2885b968
- Steinberg ASIO Usage Guidelines.pdf SHA256 cbda783ef0a591dad47c4503bf75618eec0debe0611715310c3e748e1203ad6f
- common/asio.h SHA256 5d058ea8ae41b34a2f30fe6e5efa036cda213873cf09d58cbc562882669cd8b2
- common/iasiodrv.h SHA256 8e8c9645c4ef1b9ecf85bb5f2740388de2de34244fbb7873d38be3676dd47f05

첨부 계약서 표제 2.3.5(2026-11-01), §2 SDK 기반 드라이버 개발/제품 배포 권리 및 SDK 원본·변형 배포 제한, §4 무료, §9 양측 서명 효력, 8쪽 제출처 sdklicenseagreements@steinberg.de. 동봉 README FAQ 02.1 처리 중 내부 개발·시험 허용, 외부 배포 전에 계약 완료. 실제 신청·서명 여부는 미확인. 내부 개발 허용과 외부 공개 권리 구분. Guidelines 2.3.5 §1–4 및 계약 §3 웹/문서/배포에서 상표·공식 호환 로고 요구, 형식 제약 시 상표 고지. 기존 DSDPCM 명칭 보존, 릴리스/웹사이트 및 문서 적용 별도 추적. ASIO is a registered trademark of Steinberg Media Technologies GmbH. 현재 공개 자료는 SDK 원문·코드·바이너리 없이 개발 상태/해시만 기록. 자체 SDK 연동 소스와 실행 파일은 계약/공개 범위 확인 전 내부 보존. 공개 GitHub 전체 빌드 가능성 및 독점 SDK 배포 제한의 양립은 별도 OPEN.

## EXP-ASIO-A02-C02
실제 2.3.5 헤더에서 ASIOInt32, ASIOBufferInfo, ASIOSamples, ASIOTimeStamp 및 ASIOOutputReady 계약 확인. 이전 long 가정 금지. ASIOStart/Stop, bufferSwitch, OutputReady 명세의 prefill B와 다음 half 소유권, 종료 미확정 tail, outputReady probing/overload 분리.
기존 CaptureCore.h blob 43a5e63d7e2c9619431805c021013725d385f159 그대로 사용. 자체 작성 내부 어댑터 AsioBufferAdapter.h SHA256 52b7d94994030eb1f09c9dd35ae49af2b24364354a91b82224b45feda2752517; AdapterTest.cpp SHA256 7f9aee61409f2ddfebbe2ccbad85c5aace8e75a8c5c403656ec992b6db1e32e1. 내부 작업 경로 /tmp/sd-asio-a02/sdk-check, 사용자 채팅 내부 전달용 원본 별도 보존. 공개 SDK/내부 연동 소스 업로드 없음.
가설: 실제 헤더 ABI를 사용한 stereo PCM32LE 버퍼 매핑 및 소유권 입력 계약을 합성 fixture로 검증 가능. 환경 Linux x86_64, GCC 14.2/Clang 17, C++20, SDK common include. 48kHz 68f, 합성 QPC, 역순 채널 descriptor, 3개 완결 블록 전수 바이트 비교(204f/1632B), prefill/prior-half/terminal release, 미확정 tail 및 잘못된 switch 순서 거부, restart. 사전 할당 버퍼 및 직렬화 scheduler lane 가정. 기존 코어와 달리 SDK type을 실제 사용. outputReady는 현재 ASE_NotPresent를 명시 반환(비동기 generation association 미구현). 실제 호스트 소유권은 아직 증명되지 않음.
재현(기존 코어와 내부 파일 및 적법한 SDK common 경로 사용):
`g++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -I. -I"$SDK" sdk-check/AdapterTest.cpp -o sdk-check/adapter-test`; 실행.
`clang++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined -g -I. -I"$SDK" sdk-check/AdapterTest.cpp -o sdk-check/adapter-test-san`; 실행.
두 명령 및 시험 exit 0, ASan/UBSan 오류 0. 실제 stdout 동일: PASS actual SDK 2.3.5 header integration: ASIOInt32 width, reversed channel indices, prefill, prior-half completion, exact 3 blocks, terminal release, unresolved tail and invalid switch rejection, restart.
기대 오류는 합성 시험의 거부 케이스. Windows COM/DLL/등록/실제 QPC 스케줄러/실제 host P1/외부 P2 및 실시간 성능 미실행. Native ASIO 드라이버 완료 또는 P01 PASS 아님. Windows 컴파일러 현 환경 미확보. 기존 WASAPI 소스/SYS/ABI 불변. A02 계속 진행, 독립 완료 검증 요청 아님.
