# E03~E07 공통 시험기 — P1 및 시간 부여 규격
[English](P1_BOUNDARIES.md)

P0: 기존 WASAPI 송신기의 ReleaseBuffer 직전 QPC. P1: 원래 드라이버가 렌더 DMA/패킷에서 PCM을 실제 인수하는 경계, 후단 큐 출력 금지. 원래 실제 처리 단위를 유지하며 분할 ETW 전송은 같은 seq/total/qpc로 재조립한다. 후보마다 동일 경계인지, 시간 부여 위치와 블록 내 불확실성을 별도 확인한다.

| 후보 | P1 및 QPC | 상태 |
|---|---|---|
| E03 | Adapter::tick render DMA decode 직후, DelayLine push 이전 PCM16; 마지막 decode 직후 QPC를 실제 tick 전체에 부여, 앞 프레임에는 상한 근사. | 정적 연결, Windows 미검증 |
| E04 | 원래 SysVAD 렌더 DMA 실제 읽기 경계 및 timestamp 미확정 | 미검증/미구현 |
| E05 | 원래 SdcaVad 렌더 패킷 실제 인수 경계 및 timestamp 미확정 | 미검증/미구현 |
| E06 | 원래 Virtual Audio Driver 렌더 DMA 실제 읽기 경계 및 timestamp 미확정 | 미검증/미구현 |
| E07 | 원래 DeckX 렌더 PCM 실제 인수 경계 및 timestamp 미확정 | 미검증/미구현 |

E02는 기존 원본 렌더 packet QPC 방식 보존; 공통 시험기에 소급 적용하지 않는다. 다른 후보에서 E03 timestamp를 가정하지 않는다. 실제 후보별 config는 검증한 연결부에 한해 추가한다. E03 skip event ID 2는 elapsed>limit 원래 분기에서 읽지 않고 건너뛴 frames를 관측; E04~07은 연결 여부 미확정. 공통 스키마에서 미관측은 NA.
