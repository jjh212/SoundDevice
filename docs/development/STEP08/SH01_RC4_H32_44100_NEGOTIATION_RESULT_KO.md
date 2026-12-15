# SH01-rc.4 — 공유 H32 44.1kHz/29f 초기화 계약 실측 결과 및 독립 검수 요청
[English](SH01_RC4_H32_44100_NEGOTIATION_RESULT.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/2386d7db717fdc216c07eaa7639df5bb7548dfae/docs/development/STEP08/SH01_RC4_H32_44100_NEGOTIATION_DIRECTIVE_KO.md) · [준비](SH01_RC4_H32_44100_NEGOTIATION_PREPARATION_KO.md)
2026-12-16 KST · 구현자 · 현장20261216-032405_207a1ba6 · 제품757582f1b3dd83a229ba0eeaa9d5ce2af3f0b12d. **1/1 finalized, P01 FAIL negotiation, 30초 공급 미실행.** 기존 rc.2/rc.3 누적7/8 유지; 신규 합격/Golden 승격 없음.

## 실제 형식 및 초기화
기존 native mix float32 stereo 44100, 이번 명시 PCM16 stereo WAVEFORMATEXTENSIBLE/valid16/mask3/blockAlign4/avg176400, MATCH_FORMAT=1 SetClientProperties S_OK, IsFormatSupported S_OK, fundamental1/min23/target29 legal, default441/max441. 실제 ACX B79/80 확인 encoding1/channel2/container16/valid16/blockAlign4/rate44100/avg176400/tag65534. B81 PCM subtype00000001-0000-0010-8000-00aa00389b71, B82 RAW GUID9e90ea20-b493-4fd1-a1a8-7e1361a956cf, B83 mask3. 앱 요청 및 실제 ACX 포맷 일치에도 동일 오류이므로 float32/PCM16 불일치는 실패의 필수 조건이 아님. 기존 float32 mix 설정 변경 없음. actual running engine H 및 S 미성립; 할당 H29와 정상 스트림 성공 구분. released mix float32/H441. Init QPC578025576518–578025782081, 10MHz, 20.5563ms.
| B / stage | Relative to Initialize begin (ms) | Actual result |
|---|---:|---|
| 79–82 | 18.4949–18.5221 | PCM16 stereo 44100, subtype PCM, RAW GUID |
| 83 stage0–5 | 18.5222–18.5838 | mask3, all five status0 |
| 75/76 | 18.6704/18.6779 | 116B ×2, allocation status0 |
| 77/78/88 | 18.6781–18.6789 | MDL4096B ×2, packet offsets3980/0, bounds1/1, descriptor type2, MDL byte offsets0/0 |
| 85 | 18.7311/18.7316 | GetHWLatency entry/return status0, FIFO128B, Delay0 |
| 86 | 19.2668/19.2773 | FreeRtPackets entry/return |
| HRESULT | 20.5563 | 0x88890016 |
B84 Prepare/B87 Release 관측0; 미관측을 실제 미호출 증명으로 간주하지 않음. B86 반환은 void, NTSTATUS 성공으로 가장하지 않음. 모든22 raw event3 payload 26 ULONG 및 provider/event header 확인, CSV 일대일 일치; ETW_lost/malformed/boundary_malformed0. P0/P2 실물0B, P1/P2 frames0; 정상 공급, debt, jitter, T01/T02/T12, P02–06 steady 성능 미측정. Receiver 실패 구간 자원은 정상 성능 비교에서 제외. Worker terminal cleanup 정상과 P01 합격 별개.

## 유력한 후속 원인 가설
실제 소스 CStreamEngine::GetHWLatency는 고정 FifoSize=128, Delay=0. Microsoft EVT_ACX_STREAM_GET_HW_LATENCY 계약은 FIFO 단위 bytes, delay 100ns. https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/acxstreams/nc-acxstreams-evt_acx_stream_get_hw_latency . 실제 PCM16 H29 packet=116B, FIFO128B=32f, 12B/3f 초과; rc.1 44100/44·59 PCM16 성공 패킷176/236B는 128B 이상, 다른 H32 성공 float32 패킷 최소256B. 관측상 할당 성공→latency 반환→free→HRESULT 실패. FIFO 선언과 단일 packet 크기의 관계를 우선 조사 권고. Windows 내부 거부 조건이나 직접 인과는 아직 입증되지 않음; 두 packet 전체232B와 혼동 금지. 실제 가상 장치의 FIFO 존재 및 크기를 확인한 뒤 근거 있는 반환 계약 수정 여부를 검증자가 결정. 이번 결과만으로 FIFO 축소, 임의 H 변경, 추가 실험 하지 않음.

## 자체검수 및 복구
Full2749365B/Review600374B 직접 SHA256 2/2; 추출173/154 files 21553921/2745278B, 공통154/154 SHA 일치, manifest49/49 bytes/hash, Complete contract/row/manifest 일치. 실제 후보 signed SYS/INF/CAT 실물 및 설치용 복사본 receipt 일치, unsigned SYS 실물 receipt 일치. 변경4 파일 SHA256 및 Git blob 일치, 44개 source map40 unchanged 현장 SHA 기록(보호 전체 실물 직접 비교 아님), tester4 source blob 직접 일치. Windows parser/build/sign/catalog membership/8 mapping self-test PASS, 기존 C4996 warning1. 실제 declaration5000hns/min5215hns, 복구 min10204hns. 복구 SYS/INF/CAT 실물423b0d835d128c24cb6f4b5a08f9cf18a5c3127b4d7ae00322534cf0e1efc0cb/f712d708fc787f1a700e6387062ca0969d9d04a2502acc6526469f4824b53ded/159c9ece32fbe3f27cf9d92c675f98f134710dcefa8db84b9b8f71a48ec6e428 일치. 복구 측정기 144072f/2001records PASS, default roles/device format receipt match, journal 없음. loaded memory/app route/exclusive priority 미검증. Runner actual bytes는 receipt 기준. 신규7조건 반복 없음. 원자료 비공개, 후속 구현/시험은 승인 후.
| Artifact | SHA256 |
|---|---|
| Runner (field receipt) | 39d921b9263318f80722ed854a4b92d92a80b76590869f3933c3c33be1c55e8c |
| Builder | 7b619de137dbbce7b15296bf5d9a74ca2ca98b910debcdfc77afbf18160c8d40 |
| Signed SYS | 73d554eb016d7b086ad272a3b8ba2715fd47138ca9bd2c10f941bd84d8e89936 |
| Unsigned SYS | a9e00d8794fe75f94df4132909564664f507d3300d831eb3b194a30cc7fce183 |
| INF | d0a4e22b4c6baf736f0cd0a0b397b3f9acd894f09aadc991274a2bd5aae1dbc0 |
| CAT | f92c18fb89b666fe7dc997514ec6e1418c8c3c3f2dda1a1572a39f5b9cc16982 |
| Tester EXE | ebd9a7d5e9dbc479f21efbee6348f71ec2224fcca3dae82d658623aa890e7e6a |
| Tester source | ad9314665008bd0470fd1e052ac3513bffd4c8699564544086462547f5da20f4 |
| PcmDelivery.cpp | 8e8993d733d0dc05b045a702c57414f0b0b274f34295a97a04fa24f193a3868c |
| RenderCircuit.cpp | fbeda31ccfddf39480a0a9e68ce1dafca68fcc5213c99cb02feebf5a1b831f57 |
| StreamEngine.cpp | 3e61e57b3dc969021d647897619436d1a492eeadc6e927982ecc537bb181e2a5 |
| StreamEngine.h | de02850e578e932258b71d353171ded297a328ac325738b44252bc25ebce201d |
| Full .001 | 4a8da2e451b8c3eb7c581d76cf995cf6246f1c05f98bc5a8307d1ff819b7c3c5 |
| Review .001 | da16973de91521adf3186413ce342c30ea1297e787a7e60e43d63be55a461338 |
| Derived CSV | 541e3caff723648947df1ebc477c6bbb6679a702aeb6df5d1a5dee5934eaca88 |
