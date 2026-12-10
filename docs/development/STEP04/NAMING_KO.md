# STEP04 — 확정 제품 명칭 선행 적용 지시서
[English](NAMING.md) | 한국어

2026-12-10 설계자 추가 승인. 저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development. 인수 HEAD c9c947a68b0ef7d1ceb2272ec5cfcc1a38350c99, 인수 제품 05867ec1651afa35396be3f29621fb06ccf02fd5. 본 지시 등록 HEAD를 인수한다. [전체 구현지시서 FIXED](../../IMPLEMENTATION_DIRECTIVE_KO.md) · [최소 시험 범위](FIELD_SCOPE_KO.md) · [재검증](RECHECK_KO.md).

## 목적
STEP04 최초 시험 빌드 전에 확정 제품 명칭 적용. 별도 단계·빌드 추가 없이 기존 단일 시험 빌드/설치에서 함께 확인한다. STEP04 기능 목적함수 및 STEP09 최종 빌드 유지.

| 구분 | 확정 명칭 |
|---|---|
| 브랜드 | DSDPCM |
| 라인업 | Sound |
| 제품 | Device |
| 풀네임 | DSDPCM Sound Device |
| Windows 장치명 | DSDPCM (Sound-Device) |
| 드라이버 표시명 | Sound-Device |
| 제조사 | DSDPCM |

## 지정 조치
1. 실제 제품 INF의 ProviderName, StdMfg, DeviceDesc, 서비스 DisplayName, 렌더 인터페이스 FriendlyName 등 사용자 표시 및 패키지 메타데이터를 역할별 확정 명칭에 연결한다. 현재 AudioCodec.inf의 VS_Microsoft, AudioCodec Device, AudioCodec Speaker 등 샘플 표시명 제거. 서비스 표시명과 내부 서비스명 구분. Windows가 자체적으로 붙이는 스피커 등의 접두/접미 표시를 별도로 구분하여 실제 표시를 기록한다. OS 자동 표시를 제어하는 데 불필요한 시스템 설정 변경 금지.
2. 기존 PcmStep04Test.cpp의 audiocodec 친숙명 필터 및 FIELD_SCOPE에서 개정 중인 실행 절차의 표시명 의존부를 함께 수정. 연결된 어댑터 InstanceId 및 기존 하드웨어/서비스/패키지 신원 검증 유지; 이름만으로 대상 식별 금지. 기존 복구 패키지의 표시명은 원형 유지하고 복구 신원 확인이 깨지지 않도록 한다.
3. 내부 ROOT\\AudioCodec 하드웨어 ID, AudioCodec 서비스명 및 SYS/INF/CAT 파일명, 인터페이스 GUID, 공개 ABI, PCM 전달 경로, 서명 인증서/게시자, 라이선스 및 upstream 저작자 표시 보존. 동결 연구·기존 원본 수정 금지. 제품명 적용 외 리팩터링·기능 변경 금지.
4. 최소 시험 빌드 지시와 함께 처리. 수정된 소스 및 스크립트의 고정 SHA와 표시명 변경 목록을 등록하고 독립 재검증 요청. 승인 후 단일 현장 실행에서 설치된 Windows 장치명, 드라이버 표시명/제조사 및 실제 렌더 엔드포인트 표시를 원자료로 확인. 별도 명칭 전용 빌드·설치 금지. 현장 실행 전 승인과 복구 조건 유지.
5. STEP09는 확정 명칭을 재사용하여 최종 패키지·문서 일치 검증, STEP10은 최종 배포본 실설치 표시 확인. 기존 예산 및 단계 유지.

현재 명칭 적용은 지시 상태이며 소스 수정·빌드·설치·실제 표시 PASS가 아니다. 검증자 제품 소스 변경 없음.
