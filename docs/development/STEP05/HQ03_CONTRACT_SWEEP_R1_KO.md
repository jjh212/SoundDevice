# HQ03-R1 — C2059 수정 및 동일 실험 재개
[English](HQ03_CONTRACT_SWEEP_R1.md)

2026-12-11 현장 실패: STEP07_HQ03_ContractSweep_20261211-153648_51ff231a.zip, SHA256 E2D6DA329D5B6FD8B43BF9FD03DEE845F49721E478B4D2F562ECA61BBC639732, 554232 bytes, manifest 36/36 일치. 2ms Device.cpp(42,2) C2059. 생성 과정에서 RAW 초기화 닫는 중괄호 1개 누락, 7종 공통. 측정기 build 성공, driver build/sign 0, 시험0/8, UpdateAttempted=false, Recovery=NOT_NEEDED. 기존 제품/1ms signed package 불변. 실패 스크립트 fb57ed9bfd50b2bd204a083b30025693e562d4f5 실행 금지.
수정: 성공한 1ms Device.cpp에서 선언 블록 내 10000 세 곳만 숫자 치환. 7종 전체 파일을 기준과 재대조, 숫자 세 곳 외 차이 없음. 1ms 설명 주석도 기준 그대로 유지(연구 계약값은 이 표 및 실제 선언으로 식별). 기존 HQ03 공통 측정기 및 실행 gate 그대로. 실제 WDK build 미수행. 이전 실패 캐시 수정하지 않고 성공 HQ02-B 캐시에서 복제. 8개 조건 동일 4800 frames, 60초씩, 1/2/4/8/16/32/64/100ms. 기존 서명/복구 조건 유지.

|ms|HNS|Source SHA|Device.cpp blob|
|---:|---:|---|---|
|2|20000|c7a284f4ee8a02df821ac374c7eb40dd65f5144f|df2dd4260dc91424b71f11182d5f709030e3eeed|
|4|40000|0491af7f408bc46648edb600b617e2d0c42ed959|6a927561229cadca360cf7bd74d17e813528505f|
|8|80000|a8752bf841b1ea2a73bf97a5cd1ab82b3627f534|2259a3ca9582caad23108e1989a4f99f3529c9c9|
|16|160000|84a771104301b6a5e18386771dacbf6c69eb4058|d0ee39ea10d643b5b0f35f4faa99d5bd8c399d39|
|32|320000|9b410eda0b2dec4e2600ab8b3f05c4fc481a7d2e|fe0947219e589b911a47350b222d05b570458710|
|64|640000|e1c6db09371da7c4802d57d7b06a0b9c9b1e141b|c4bfb18e4587722b751c6b8db4ecb3fdbc4a4a55|
|100|1000000|bc77c8bc93eca377694f799fbfc784cc09c42254|ef95a564fc1cb4403800f9c603e7c3b702f97b4e|

[기존 계획](HQ03_CONTRACT_SWEEP_KO.md)의 후보 SHA만 대체. FIX/PCM/clock/ABI 변경 없음. 품질 측정 미실행, 제품 승인 아님.