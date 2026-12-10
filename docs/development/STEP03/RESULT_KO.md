# STEP 03 — 공개 소비 계약 선정 결과
[English](RESULT.md) | 한국어

2026-12-10 KST. 인수/검증 승인 `89d392678be0a3e698c964323f8d759d4cde3c8a`, 제품 소스 `5cc243f9772d5d39210c4c414c0f359550d76cf8`. [계약 v1](CONTRACT_KO.md) · [지시서](DIRECTIVE_KO.md) · [STEP02 검증](../STEP02/REVIEW_KO.md).
질문: 기존 정상 P1을 유지하면서 독립 소비자에게 변형 없는 PCM을 낮은 지연·최소 비용으로 공급할 공개 ABI는 무엇인가? 기존 E02 정상 경로와 시험기, 독립 승인 근거를 재사용한다. 실제 P2 성능 증거는 아직 없다.

## 선례 조사 (확인일 2026-12-10 KST)
| ID | 직접 확인한 출처 | 사실 및 적용 |
|---|---|---|
| S1 | [MS ACX SetRenderPacket](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_set_render_packet) · [ACX streaming](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/acx-streaming) | 제출 packet과 EOS 유효 길이(0 허용); 기존 결함 01의 계약 근거 |
| S2 | [MS IOCTL buffer descriptions](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/buffer-descriptions-for-i-o-control-codes) · [Defining IOCTLs](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/defining-i-o-control-codes) | OUT_DIRECT 출력 MDL, 소량 BUFFERED 제어, vendor code/access |
| S3 | [KMDF sample nonpnp.c 939–990](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/general/ioctl/kmdf/sys/nonpnp.c#L939-L990) (Blob a36c98c1898309bb3f6e4e316a8f0e699b292891) | IOCTL_NONPNP_METHOD_OUT_DIRECT에서 RetrieveOutputBuffer 및 RtlCopyMemory. 예제의 범위/완료 길이를 무비판 복사하지 않음. 소스 도입 0 |
| S4 | [OSR Inverted Call Model in KMDF](https://www.osr.com/nt-insider/2013-issue1/inverted-call-model-kmdf/) · [WdfIoQueueRetrieveNextRequest](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfio/nf-wdfio-wdfioqueueretrievenextrequest) · [WdfRequestRetrieveOutputBuffer](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdfrequest/nf-wdfrequest-wdfrequestretrieveoutputbuffer) | pending request completion notification, 수신 credit 유지, dequeue ownership, 버퍼 완료까지 수명 |
| S5 | [Using Control Device Objects](https://learn.microsoft.com/en-us/windows-hardware/drivers/wdf/using-control-device-objects) · [Driver security checklist](https://learn.microsoft.com/en-us/windows-hardware/drivers/driversecurity/driver-security-checklist) | 직접 제어 장치, 최소 권한 및 IOCTL 길이/접근 검증 |
| S6 | [High-resolution timestamps](https://learn.microsoft.com/en-us/windows/desktop/SysInfo/acquiring-high-resolution-time-stamps) · [KeQueryPerformanceCounter](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/wdm/nf-wdm-kequeryperformancecounter) | kernel/user QPC 시간차 측정, 기존 R20 경계 유지 |
| S7 | [기존 STEP02 실제 소스 근거](../STEP02/RESULT_KO.md), [R20 실제 결과](../../../experiments/E01_E02/20261210/R20_originals/Results.csv) | 기존 정상 full-packet P1 실측만 유효, ETW/파일·capture 경로 P2 아님 |

## 후보 판단 및 결정
| 후보 | 실현 가능성 | 목적함수 판단 |
|---|---|---|
| Direct I/O + inverted call | 문헌/실제 샘플 선례 있음 | 채택 후보: 한 번의 payload copy 목표, preposted credit, 명시 완료/수명/오류. RT 대기·중간 FIFO 없이 가능; 실제 request/MDL/스케줄 비용 미측정 |
| 공유 메모리 ring | 기술적으로 가능, 매핑·수명·접근·index 동기화 추가 설계 필요 | 보류: 직접 복사·공유 메모리 잠재 이점 있으나 추가 구현/보안/복구 복잡도 및 latency 우위 미측정. 필요시 후속 증거로 재평가 |
| Buffered I/O | 지원됨 | 데이터 경로 미채택(중간 system buffer 및 추가 copy 가능); 제어에만 채택 |
| 기존 ETW/파일 | 기존 계측/샘플 구현 있음 | P2 제외: 이벤트 손실/결과 무시/파일 경로, 실시간 무손실 계약 아님 |
| 가상 마이크/Loopback | 기존 capture 잔존/종전 연구 | 범위·목적 불일치로 제외 |
문헌상 가능성은 실측 성능이 아니다. 동등 조건에서 검증된 최저 지연 또는 전역 최적 주장 없음. 신규 실험·소스 도입·빌드·설치 0. 실제 최적화·측정은 STEP04/05; 기존 성공 P1을 변경하지 않음.

## 자체검수 및 인수
계약에 P1/P2, 발견/권한, IOCTL·고정 byte layout, actual format·시퀀스·유효 EOS, 소유권·수명, 동기화·credit 한계, QPC, 오류·정상 종료·복구, 두 DSDPCM/독립 소비자 적용, 측정 경계 정의 완료. ABI 세부 및 단일 consumer/source/instance, 한 핸들 한 epoch, no-credit terminal fault, 최소 2 credits, 별도 control device는 구현자 결정이며 검증 요청 대상. 구체적 max payload/pending/locked budget 값은 실제 포맷·할당을 근거로 STEP04 GET_CAPS에서 결정·기록하며 검증자는 이를 확인한다. 무제한 적체 무손실 보장 없음. D-STEP02-01/02 계약 반영, 03 제외/노출 제거 후속; 실제 코드 해소는 OPEN 유지. STEP01 기존 OPEN 보존. 산출물은 이 결과 및 계약 한·영 문서와 위 실제 선례/기존 근거 링크; 새 바이너리·측정치 없음. 실제 Windows 구현·컴파일·성능 미검증. 전체 elapsed 별도 계측 없음. STEP03 설계 완료 후보, 독립 검증 및 STEP04 착수 판정 요청.
