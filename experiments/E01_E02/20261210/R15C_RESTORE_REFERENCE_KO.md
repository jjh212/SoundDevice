# R15-C — 정확한 R04 속성 역전 및 3ms 기준 측정
[English](R15C_RESTORE_REFERENCE.md) | 한국어

R15-B 결과: WDK 공식 GUID와 실제 Speaker0 속성은 {9404f781-7191-409b-8b0b-80bf6ec229ae},2. R15-A/B 조회 GUID 마지막 12자리 오기(80bf0c22629a)로 CR_NO_SUCH_VALUE가 반환됐다. 기존 R04 C++ byte initializer는 정확하다. R15-B 전체 열거로 실제 위치 확정. 값 자체 및 기존 패키지 상태에서의 잔존은 미확인. 해시 대장 자기 자신을 읽는 오류로 해시 미완성; 본 진단 결과는 유효. 원자료 미수령.

R15-C: R15 원래 패키지·측정기 재사용. 정확한 E02 Speaker0 KSCATEGORY_AUDIO 속성만 읽고 binary 원본 백업/출력, R04 구조(64 bytes, 10000hns, alignment=0, max=0, RAW/DEFAULT 10000hns 두 모드) 검증, 불일치 시 무변경 중단. 기존 3ms 패키지 임시 설치 후 동일한 속성이 잔존할 때만 CM_Set_Device_Interface_PropertyW(DEVPROP_TYPE_EMPTY)로 삭제하고 E02 한 장치 재시작. 속성 부재 및 GetDevicePeriod 3ms 확인 후 기존 R15 144 frames token 10s×3+60s, tone 60s 실행. 최대 명목 150초, 교체/복구/빌드/ETL 분석 별도. 최초 비통과 중단. finally에서 현재 1ms 패키지 재설치, 원본 속성 바이트 복구 및 동일 확인, 필요 시 E02 재시작. 원본 포인터 유지. E01, D2R, 전원, 보안, 부팅 설정 미변경. 전체 재부팅/서비스 강제 중단/레지스트리 광역 삭제 없음. 복구 실패/시스템 장애 시 자동 복구 보장 불가. Windows 실제 컴파일/실행 미검증. 디지털 불연속 측정이며 아날로그 팝 측정 아님.

참고: https://learn.microsoft.com/en-us/windows/win32/api/cfgmgr32/nf-cfgmgr32-cm_set_device_interface_propertyw ; https://learn.microsoft.com/en-us/windows-hardware/drivers/install/devprop-type-empty .
[실행](scripts/Run_E02_R15C_3ms_Reference.ps1)
