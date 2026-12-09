# R15-A — E02 패킷 제약 읽기 전용 진단
[English](R15A_PROPERTY_READ.md) | 한국어 | [R15](R15_RESULT_KO.md)

목적: 현재 복구된 1ms E02에서 R04가 기록한 인터페이스 속성의 정확한 대상과 값을 확보한다. R15는 기존 3ms 파일 일치에도 GetDevicePeriod 10204로 중단했다. 현재 1ms에서 속성이 확인되더라도 원래 패키지에서 잔존했음을 입증하지 않는다. 후속 비교는 별도 단계.

ROOT MEDIA 0002, ROOT AudioCodec, 현재 패키지 파일 SHA 확인. CM_Get_Device_Interface_ListW로 E02의 활성 KSCATEGORY_AUDIO 인터페이스만 열거, CM_Get_Device_Interface_PropertyW로 {9404f781-7191-409b-8b0b-80bf0c22629a},2 읽기. 반환 코드·타입·원시 바이트·최소 주기·기본 헤더 기록. 링크가 여러 개면 모두 기록하되 render/capture를 추정으로 확정하지 않는다. 장치/레지스트리/전원 변경, 재설치/재시작, PCM 송신 없음. 원래 계약 복원 및 지터 기준 시험은 미실행. Windows 현장 실행 미검증.

[스크립트](scripts/Run_E02_R15A_PropertyRead.ps1). Microsoft API: https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_listw ; https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_get_device_interface_propertyw ; https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/ksmedia/ns-ksmedia-_ksaudio_packetsize_constraints2 .
