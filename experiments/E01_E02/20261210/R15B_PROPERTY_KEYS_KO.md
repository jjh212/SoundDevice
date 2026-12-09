# R15-B — E02 인터페이스 속성 키 및 WDK 대조
[English](R15B_PROPERTY_KEYS.md) | 한국어 | [R15-A 결과](R15A_RESULT_KO.md)

설계자 진행 요청. R04 원본 스크립트 132~184행 재대조. 현재 1ms 파일 SHA-256 및 ROOT MEDIA 0002 확인 후 E02에 한정하여 KSCATEGORY_AUDIO/RENDER/CAPTURE의 현재 및 비활성 인터페이스 열거, 전체 DEVPROPKEY 목록, legacy/extended 패킷 제약 키의 원시 바이트 및 반환 코드 확인. 설치 WDK 10.0.28000.0 ksmedia.h의 실제 정의와 구조 확인. 제약 키 이외 값 미수집. 현재 상태만 확인하므로 기존 3ms 상태의 인과 입증 아님. 장치 변경/재시작/재설치/레지스트리 수정/PCM 송신 없음. 스크립트 현장 미검증. 결과 및 해시 보존. [실행](scripts/Run_E02_R15B_PropertyKeys.ps1).

참고: https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_property_keysw ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2 ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints .
