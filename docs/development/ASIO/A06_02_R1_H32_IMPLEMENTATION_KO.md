# A06-02-R1 — 0.5ms 최소 주기 후보 및 H32 8rate 단일 실측 실행 준비
[English](A06_02_R1_H32_IMPLEMENTATION.md) · [독립 검증 및 착수 지시](A06_02_MATRIX_INDEPENDENT_REVIEW_H32_CONTRACT_DIRECTIVE_KO.md)

2026-12-15 KST · 구현자 · 지시 6f279df9cbddde91e74fbb4286117d5b4e142f41. **시험 후보 소스/증분 빌드기/통합 실행기 등록. Windows 실제 빌드·서명·설치·실측 미실시.** 0.5ms 최종 채택 아님.

## 목표 및 변경
1ms 32조건 기존 성공 24개 동결: H64/128/256 각8/8. H32 8개는 10204hns 실효 최소 주기 미만 6576~6689hns 요청으로 Initialize 거부. 본 실험은 0.5ms 선언 후보로 H32 비례 8rate 협상 및 P01 실제 H=S, 무손실·정상 연속 공급을 30초 관측. P02 clock/phase, P03 공급 간격/2T, P04 jitter, P05 T01/T12/T02, P06 CPU/memory 기록; 추가 수치 관문 없음. 목표 H와 실제 H가 다르면 목표 PASS 아님. 실시간 공급/정상 terminal은 협상과 분리. 29/32/59/64/118/128/235/256f at 44100/48000/88200/96000/176400/192000/352800/384000Hz. PCM32 stereo exclusive/event, 8×30초 순수 240초, 추가 부하 없음.

단일 제품 소스 `product/e02/audio/Acx/Samples/AudioCodec/Driver/Device.cpp`, blob 3bb580dbe5bd34df10be5646dadb0342dda017b7→91a163c4d37f371c59577fb5e1cc4146e258f5e6. base/RAW/DEFAULT 10000→5000 및 주석만. 속성 등록 경로, 정렬/최대 packet, H=S, 공유 S68, 스케줄러, D3/ABI, R5.2/R3 및 ASIO 변경 없음. 공통 render 최소 속성이므로 공유 협상 영향 가능, 공유 알고리즘은 변경하지 않는다. 기존 D3 source 05fd22f02a3ed4922431f785ab950bbd4ac005dc, 1ms signed SYS 95483C66298BEDA06B45C2FA3AD903390149F11E0A4E3B2E5E46D05599D9D6F8, 실제 원복 SYS 423B0D835D128C24CB6F4B5A08F9CF18A5C3127B4D7AE00322534CF0E1EFC0CB 및 이전 측정 결과 보존.

## 실행기
- Build_A06_02_R1_Contract.ps1 blob 5127680cd6aa649a0d9c138c41b75a99fa082acd: 기존 D3 증분 빌드기 재사용, 45개 소스 map을 D3 기준으로 고정. 기존 서명본 및 BuildIdentity/SigningIdentity와 unsigned cache 대조. 별도 복제 cache에서 Device.cpp 하나만 덮어쓰고 해당 compile 및 link 증거 확인. 기존 WDK/VS 및 signer로 SYS/CAT 서명, 기존 서명본·cache 보존 확인, 서명 이미지 동등성·catalog 검증 및 SHA256 receipt 생성. 설치 없음.
- Run_A06_02_R1_H32_Contract30.ps1 blob 9548963ad282027b71145d75abc9954a424b2128: 기존 A06-02 성공 실행기 기반. 기존 시험기 blob 8f5afa16e2630cd2cc05d9620ec4ae36b19a9c74 그대로, 직전 측정 EXE 해시 일치 시 복사 재사용(기존 receipt 자체가 없으면 동일 소스 빌드). CandidateSigned05ms 및 계약/완료 manifest 보존, 동일 명령 재실행 시 이미 완료된 조건 건너뜀. 1회 증분 빌드/서명·설치(정상 경로), 8개만 순차 측정, 거부/실패 별도 기록 후 안전하게 계속. 복구 실패/실제 활성 소유자 강제 변경 금지. 필요하면 확인된 정상 원복 후 잔여 수행. 기존 서명 및 driver binding 확인.
- 읽기 전용 실제 active AUDIO/RENDER interface의 DEVPKEY_KsAudio_PacketSize_Constraints2 (9404f781... pid2) raw bytes, base 및 2개 mode GUID/duration, 실제 GetDevicePeriod, 오류/미확인 구분. 원복 전 기준/후 비교, 실제 차이면 HOLD, 읽기 불가 OPEN 기록. 후보 속성 불일치 자체로 실제 API 시험을 생략하지 않는다. 이전 1ms 선언 및 실제 10204hns는 기존 기록 재사용(1ms 재설치 없음). 각 조건의 기존 시험기 실제 exclusive Initialize/GetBufferSize/ReleaseBuffer/PCM/시간축/자원/정상 terminal 및 P0 유효 신호 vs 전체 제출 vs P1/P2 구분. 공유 설정/기본 출력 및 3초 기존 PCM 원복 검사. 기존 성공 24조건 재시험 없음. 공유 실제 사용 영향은 이 시험에서 직접 보장하지 않음. 정상 원복 및 native7z -t7z -v400m Full/Review test/SHA256. 새 실험 루트 D:\SoundDeviceLab\A06_02_R1_H32_Contract30, 압축은 상위 D:\SoundDeviceLab. Matrix8.csv.

## 실제 정적 자체검수
GitHub에서 D3 기준과 지시 head의 45개 map 원본 blob 전수 일치, 1개만 후보 변경, Device.cpp 전체 텍스트 비교로 승인된 3수치 및 주석 외 변경 없음, 기존 시험기 blob 동일. 실행기 8조건 mapping 및 30초, 기존 회복·분할압축 경로 확인. Windows PowerShell/C# parser 및 WDK 빌드, signer/실효 속성/설치/실측은 아직 미수행. 기존 로컬 cache와 signer가 현장에 유효해야 함. 4GiB 증거 저장 여유 설정(8조건 원자료 및 압축), 원자료 삭제/시스템 변경 요구 없음. 별도 중간 승인 없음. A06-03은 R1 독립 검증 후.
