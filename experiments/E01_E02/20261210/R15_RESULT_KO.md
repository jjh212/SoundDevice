# R15 결과 — 원래 3ms 계약 확인 실패 (HOLD)
[English](R15_RESULT.md) | 한국어 | [계획](R15_3MS_REFERENCE_KO.md)

2026-12-10, run PCM_R15_3ms_reference_20261210-055149. E02만 기존 패키지 교체, 균형 조정 전원 계획 유지. 시험기 컴파일 성공. 원래 3ms 패키지 설치/실행 상태 보고 및 파일 SHA-256 일치: A99BCFAD733ECA9FEFA7CD7A1DBC5E1BBCF72FE2EFF0A6E3B7E11E802FC308B9. 하지만 GetDevicePeriod 최소값 10204 (100ns) = 1.0204ms, 예상 30000 불일치. 안전 게이트에서 중단. PCM/사인파/지터/팝 관련 실측 0회; 성능 실패 아님. 기존 1ms 패키지 복구/실행 상태 및 파일 SHA-256 일치: E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C. 복구 이후 실제 스트림 재시험 없음. 실행 중 메모리 이미지 미확인.

R04 Prepare_1ms.ps1의 IoSetDeviceInterfacePropertyData는 E02 render KSCATEGORY_AUDIO alias에 KSAUDIO_PACKETSIZE_CONSTRAINTS2 속성({9404f781-7191-409b-8b0b-80bf0c22629a}, PID 2)을 등록했다. 원래 바이너리 재설치가 속성 삭제를 보장하지 않음. 잔존 인터페이스 속성 또는 캐시 가설, 실제 위치/인과 미확인. 다음에는 대상 속성 읽기 전용 조회/원래 계약 복원 방법 검토가 필요하며 임의 레지스트리 삭제 금지. 144 frames를 현 1ms 계약에서 요청하는 시험은 원래 계약과 구분한다. R15 스크립트의 native stderr가 PowerShell 오류로 표시됐으나 finally 복구 성공이 보고됐다.

설명용 C++ 호출 예제를 사용자가 PowerShell에 입력해 구문 분석 오류 발생; 실행되지 않았으며 추가 시스템 변경 없음으로 판단. 예제는 실행 지시가 아니었다. 추가 시험/수정 미수행.

[콘솔 전사](R15_console.txt), [14개 파일 해시 전사](R15_file_hashes.csv). 개인 경로 익명화. 실제 원자료 미수령, 독립 해시 검증 미완료. 3ms 품질 기준 미확정.
