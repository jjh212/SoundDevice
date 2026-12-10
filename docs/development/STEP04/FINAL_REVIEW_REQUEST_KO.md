# DSDPCM Sound Device — STEP04 빌드 및 PCM 취득·공급 성공 독립 검수요청서
[English](FINAL_REVIEW_REQUEST.md) | 한국어

2026-12-10. 구현자 결과 제출. 설계자가 마지막 성공 명령 기준으로 동결 지시함. **단일 합성 시험 빌드 성공 및 실제 정상 PCM 취득·전달 시험 성공, 최종 제품 표시명 일치, 설치 유지 확인. 전체 STEP04 독립 승인 및 일반 앱 호환성 승인은 미획득.**

## 1. 고정 신원과 재현
- 저장소 jjh212/SoundDevice, 브랜치 codex/e02-product-development.
- 실제 성공 제품 [f766e19df9a11219de8543c4594bd9d0513e76e5](https://github.com/jjh212/SoundDevice/commit/f766e19df9a11219de8543c4594bd9d0513e76e5), 최초 PCM 단독 성공 fd9ecd00092068198b46a0dbe24d867d2d7d2129.
- 실제 성공 스크립트 [7c12773492f1134dc1513c4cf8bb24ee42c50520](https://github.com/jjh212/SoundDevice/blob/7c12773492f1134dc1513c4cf8bb24ee42c50520/docs/development/STEP04/Run_STEP04_Field.ps1), blob 9a1e39d88fbc47ccf162c5b73fe39cede3b38edb. 동결 f186b56035482a4f21d61a9e12d37565defb2794: 제품 44/44 및 스크립트 동일.
- 22:11 실행에서 실제 증분 컴파일 4.64초, 오류/경고 0/0, 서명 및 설치 성공. 동일 바이트의 서명 패키지와 EXE를 22:17 성공 실행에서 검증 후 재사용(새 컴파일 없음).
- 재현 명령은 아래 원래 성공 명령. 이미 성공 설치를 유지 중인 현재 PC에서 재실행하지 않는다. 기존 E02 사전조건·시험 서명·관리자·WDK/VS 환경을 충족한 시험 호스트에만 적용. FreshBuild 신규 캐시 경로는 미실증.
```powershell
$rev = '7c12773492f1134dc1513c4cf8bb24ee42c50520'
$p = "$env:USERPROFILE\Downloads\Run_STEP04_Field.ps1"
Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/jjh212/SoundDevice/$rev/docs/development/STEP04/Run_STEP04_Field.ps1" -OutFile $p
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p -Mode Field -ConfirmIsolatedTestHostAndRecovery -ConfirmExistingLabSignerAndDriverUpdate -ConfirmOtherAudioStopped
```

## 2. 구현 구조 및 근거
- 기존 E02 ACX 렌더 취득 경로, 1ms 제한, 72 frames 시험 조건, 링 인덱스/offset/타이머/완료 통지 보존. 72 frames/48kHz 명목 1.5ms; 실측 지연과 구분한다.
- [StreamEngine.cpp](https://github.com/jjh212/SoundDevice/blob/f766e19df9a11219de8543c4594bd9d0513e76e5/product/e02/audio/Acx/Samples/Common/StreamEngine.cpp): SetRenderPacket의 ACX 반환과 PcmSubmit의 공급 검증을 분리. ProcessPacket에서 기존 실제 링 포인터/offset을 PcmPublish에 전달.
- [PcmDelivery.cpp](https://github.com/jjh212/SoundDevice/blob/f766e19df9a11219de8543c4594bd9d0513e76e5/product/e02/audio/Acx/Samples/Common/PcmDelivery.cpp): 초기 pre-RUN raw 1을 빈 두 슬롯 및 current=next=0 조건에서 generation 0으로 연결. RUN raw 1은 generation 1. 제출/세대/길이/EOS/보호/credit 및 실제 취득 슬롯 일치 검사. P1 취득 시 검증된 사전 요청의 METHOD_OUT_DIRECT MDL 버퍼에 record header와 원본 PCM 복사, 완료 통지, P2 수신. 공개 [계약](../STEP03/CONTRACT_KO.md)과 [ABI](https://github.com/jjh212/SoundDevice/blob/f766e19df9a11219de8543c4594bd9d0513e76e5/product/e02/audio/Acx/Samples/Shared/PcmContract.h) 유지. 정상 제품에서 진단 ETW를 사용한 전달 금지; 이번 합성 빌드의 ETW는 시험용 관측.
- [기존 수신기](https://github.com/jjh212/SoundDevice/blob/f766e19df9a11219de8543c4594bd9d0513e76e5/product/e02/consumer/PcmReceiver.cpp), [시험기](https://github.com/jjh212/SoundDevice/blob/f766e19df9a11219de8543c4594bd9d0513e76e5/product/e02/tools/PcmStep04Test.cpp): 실제 독립 프로세스 P2, QPC 완료 관측, P1 ETL과 P2 record/PCM 및 합성 P0 토큰 전수 비교. 실제 앱 원본 비교 아님.
- 명칭: 어댑터 Sound-Device, 제조사 DSDPCM, 풀네임 DSDPCM Sound Device. 기존 스피커 핀 유지. 통합 스크립트가 실제 연결 topology로 Render GUID 식별, 기존 이름 백업, 해당 endpoint DeviceDesc 문자열만 DSDPCM으로 변경(FriendlyName 값 부재 유지), QueryValues/SetValue 최소 권한으로 성공. SYSTEM fallback 미사용/미실증. 정확한 live MMDevice 이름 DSDPCM(Sound-Device) 확인 및 성공 설치 유지. 별도 수동 변경 없이 단일 실행; ACL/소유권/전역/다른 장치 변경 없음.
- 이후 일반 RUN refill 수정 후보 323995a6는 설계자 명령에 따라 채택하지 않음. 이번 문서 등록으로 제품 및 실행 스크립트 변경 없음.

## 3. 실제 증거
[실험 ZIP 신원과 결과](evidence/20261210/ArchiveIndex.csv), [제품 44개 Blob](evidence/20261210/ProductBlobs.csv), [핵심 산출물 해시](evidence/20261210/FinalKeyHashes.csv), [최종 비교 결과](evidence/20261210/FinalResults.txt), [이전 동일 제품 실패](evidence/20261210/PreviousFailureResults.txt), [최종 Boundary 원자료 전사](evidence/20261210/FinalBoundary.csv). 8개 제공 ZIP 총 387개 내부 manifest 항목 전수 크기/SHA256 일치. 결과 및 Boundary는 개행 정규화 전사이며 원본 바이트 해시와 다를 수 있다. 원본 ZIP, ETL, PCM, CSV, 로그, 설치 산출물 및 최종 화면은 설계자 제공 원본 그대로 별도 보존 묶음(9개 항목, SHA256 5f4aad3f8f71f5369a5eaa49c116c0d265e2891e411eba64e1582d325b3d359f). 공개 저장소이므로 PC 식별 정보·로컬 경로가 포함된 원본 ZIP/ETL 전체는 Git에 공개 등록하지 않았다. 원본은 검증자에게 별도 전달해야 한다. 과거 E02 R20 콘솔 전사 4회 4,320,000/4,320,000, raw R20 ETL은 이번 첨부에 없음.

22:17: 48kHz PCM16 stereo, exclusive/event, 72 frames, 144,000 신호 + 72 zero-tail, 2,001 records, P1/P2 각각 144,072 frames 전수 일치. 변형/누락/추가/중복/역순/metadata/sequence/P0/ETW loss 0, execution_ok=1, terminal=5/3, script/test exit=0. 구현자 P2.bin 별도 직접 파싱 2,001 records, 144,072 frames 토큰/zero-tail 100% 일치. P1 ETL 자체는 기존 시험기 결과에 의존(별도 ETL decode 미수행). T12 2,001 관측 QPC 10MHz, min/P50/P95/P99/max=0.0042/0.0547/0.0991/0.4390/0.4589ms, 정렬 후 median 및 0-based floor(n*p) 인덱스 사용. STEP05 정식 성능 판정 아님. 실제 설치 SYS/INF 신원 일치, Running, 화면 exact name; loaded-memory attestation 아님. 
22:11 동일 패키지는 1,846 records/132,912 frames 정확한 prefix 후 branch13(raw=1847,current=next=1846,slot_valid=1,slot_packet=1847,ntstatus=3221225532), state/reason=6/6, render event timeout or abort. 반복 재현 여부와 실제 콜백 발생 원인 미확정. 성공 한 번으로 이 실패를 종결하지 않는다.

## 4. 검수 요청 및 이후 과제
D-STEP04-01 정상 전달/빌드/명칭/설치 유지 실제 성공 근거 제출. D-STEP04-09 최초 실패 회귀의 정상 실행 근거 제출하되 동일 제품 중도 실패 이력 OPEN. 기존 D-STEP04-02/03 실제 전원·경쟁 및 기타 기존 OPEN/HOLD 유지. 독립 검증자는 정상 조건 증거 및 계약 보존 여부와 단계 진행을 판단한다. 정식 제품 빌드/배포, 모든 포맷·부하·보호·앱 호환성 PASS 주장 금지.

설계자 신규 현장 보고: 유튜브 재생 시 취득 실패. 유튜브를 재생하면서 게임을 실행하면 일반 소비자의 취득이 중단될 수 있음. 원인·재현 조건·영향 범위 미확정이며 22:11 오류와 인과관계 확정 금지. **설계자 지시: 현재 수정하지 않고 STEP08 애플리케이션별 취득 시험에서 고도화.** [후속 과제](../STEP08/YOUTUBE_CONCURRENT_ACQUISITION_KO.md). 현재 승인 전 추가 구현/빌드/시험 없음.

## 추가 현장 보고 — 독점모드 취득과 타 DAC 동시 재생 (2026-12-10)
설계자 보고 조건: (1) DSDPCM Sound Device에서 독점모드 PCM 취득 중, (2) 다른 DAC가 Windows 기본 출력장치로 설정됨, (3) 해당 타 DAC에서 실제 음원 재생 중, (4) 독점모드 취득 PCM에 노이즈가 포함됨. 이는 YouTube 공유모드 취득 실패 및 복수 앱 동시 재생 문제와 구분하여 관리한다. 디지털 PCM 원자료, 노이즈 유형·발생 위치·재현율·원인과 인과관계는 미확인. 기본 장치 설정만으로 발생한다고 단정하지 않는다.
설계자 지시: STEP04 성공 제품 및 실행 스크립트 동결, 지금 수정하지 않음. STEP08 애플리케이션별 취득 시험에서 [별도 독립 장치 동시 구동 항목](../STEP08/EXCLUSIVE_OTHER_DAC_KO.md)으로 원인 규명 및 고도화. STEP04 검증자가 기존 범위의 검증과 다음 단계 진행 승인 여부를 판단한다.

## 소요 시간
설계자 보고 STEP04 실제 소요 약 4시간. 정확한 착수·종료 시각의 독립 계측값은 아님. 기존 일정표 계획 예산은 변경하지 않음.
