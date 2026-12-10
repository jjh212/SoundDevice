# STEP04 — 출력 핀 이름 및 성공 설치 유지
2026-12-10 설계자 지시: 최종 출력 목록 표기 DSDPCM(Sound-Device), 성공 시 신규 시험 제품 유지, 실패 시에만 기존 E02 복구. 직전 Field 09 ZIP E702D1A3784E1B182549EF8B300D4437C787A1521A63160F1AF3A9A4E33F7126의 실제 어댑터 Sound-Device, EndpointIdentity 스피커(Sound-Device), exact name gate FAIL, PCM 시험 미실행, 기존 E02 복구 성공. Field 08 PCM PASS 제품 fd9ecd00092068198b46a0dbe24d867d2d7d2129 보존.

수정 제품 877e50c746d7980fbbedca76720ff0367b7b620b: Field 09 f3dcf2e13f3d9a0688616ae8c039cd8337a3cfa5 대비 42/44 동일, INF와 RenderCircuit.cpp 출력 핀 이름만 변경. [ACX 이름 콜백](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxpin/nc-acxpin-evt_acx_pin_retrieve_name)에서 DSDPCM 반환, 핀 Name GUID 및 장치 로컬 INF 등록 연결. 기존 Speaker category, 토폴로지, 취득 및 전달, 공개 ABI 유지. Field 09 exact name test EXE 및 기존 receiver 해시 검증 후 재사용. 실제 Windows 이름 캐시 및 반영은 미검증.

단일 Field 증분 빌드/서명/설치/시험. exact endpoint 및 기존 P0/P1/P2 gate PASS, 설치 파일 신원 확인 후 신규 시험 제품 유지, Recovery.json에 검증된 이전 패키지와 해시 보존. 실패 시 기존 복구 절차 실행. 이 변경은 설계자가 명시 승인한 시험 제품 유지이며 정식 배포 승인이 아니다. 성공 후 동일 스크립트 재실행 시 기존 E02 신원 preflight가 중단하는 것이 정상이다. 후속 설치/복구는 실제 retained 신원 기준으로 별도 검증. 시험 서명 인증서 유효기간 및 synthetic trace 제한 유지. 독립 검증 전 STEP05 착수 승인 아님.
