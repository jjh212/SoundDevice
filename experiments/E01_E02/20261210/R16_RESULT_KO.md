# R16 결과 — 기존 3ms 계약 복원 FAIL
[English](R16_RESULT.md) | 한국어 | [계획](R16_R17_CONTRACT_REFERENCE_KO.md)

2026-12-10 KST, PCM_R16_3ms_contract_20261210-061328, 실행 fd847458c6556014df18d5a19b1b11d982bc7959. 시험기 x64 컴파일 성공 보고. Balanced 유지. 원래 3ms AudioCodec.sys SHA A99BCFAD733ECA9FEFA7CD7A1DBC5E1BBCF72FE2EFF0A6E3B7E11E802FC308B9 일치, R04 속성 삭제 및 E02 재시작 후 속성 부재 확인. GetDevicePeriod 최소 10204hns, 기본 100000hns. 실제 독점/event 협상: 48 거부 0x88890020, 67/96/144 각각 정확 할당. 따라서 단순 보고값 불일치만이 아니라 변경된 협상 동작 잔존 확인. 원인(로드 이미지, 엔드포인트/장치 캐시 등)은 미확정. R16 계약 게이트 FAIL, TEST_EXIT=2. R17 PCM/지터/팝 관련 실측 0회, R18 미실행.

finally 기존 1ms 패키지 SHA E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C 및 R04 속성 정확 복구 보고, 포인터 불변. 복구 후 스트리밍 미시험. 원본 17개 로컬 파일 해시 보고, 원본 파일 미수령 및 독립 해시 검증 없음. [협상 전사](R16_contract.csv), [해시 전사](R16_file_hashes.csv). 독립 승인 아님.

후속 구현자 제안(미승인/미실행): 동일 장치의 패키지 교체/속성 삭제 반복 금지. Microsoft Audio Endpoint Builder는 인터페이스 레지스트리에서 endpoint PropertyStore를 채우며 오디오 장치 능력 캐시가 존재한다. E02만 원래 패키지의 깨끗한 장치 인스턴스로 재설치하는 방법을 검토한다. 기존 E02 설정/endpoint ID 변경 가능, 다른 장치/전역 레지스트리/보안 설정 변경 금지. 기존 1ms 패키지 및 증거 보존, 사전 복구 방법 확정 후 설계자 승인 필요. 원인 해결 보장 아님. 참고: https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/audio-endpoint-builder-algorithm ; https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/ksjack-description3 ; https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/default-audio-endpoint-selection .
