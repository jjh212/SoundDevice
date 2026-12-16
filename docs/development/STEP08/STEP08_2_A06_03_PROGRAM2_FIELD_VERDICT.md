# STEP 08.2 A06-03 프로그램 2 현장 판정 / Program 2 field verdict

**08.2 종결 HOLD.** 실행 `20261216-234210_a07d69d8`은 최종 승인된 명령으로 수행한 실제 푸바 48 kHz `H=S=32f` 재생·정지 1회다. 프로그램 1 설치는 PASS다. 현장 실행기 `e5878ed683915f834312f809d543503c1966ae14`, 계측 소스 `e1b762d519d80899764cbf3a61e9560b0f25cef4`, 바이너리 매니페스트 `049cd5ef8eeae995e80d0bbe18be8b981a24e6a6`. [현장 승인](https://github.com/jjh212/SoundDevice/blob/f4e625844e5d44e111ad0a047cf344b8e414ec41/docs/development/STEP08/STEP08_2_A06_03_PROGRAM2_FIELD_APPROVAL.md)

| 항목 | 독립 판정 |
| --- | --- |
| 공급과 PCM | 동일 epoch에서 P1/P2 약 11.2268초, P2 16,838개·538,816 프레임이 연속이다. 전체 캡처의 양 채널 PCM은 준비 WAV의 반복 파형과 비트 단위로 일치했다. 반복 파형이므로 원본의 유일한 시작 위치는 확정할 수 없다. 기존 30초 전량 일치 PASS를 계승한다. |
| 마지막 2T 초과 | P1 80건, P2 85건 모두 각 초과 직전 위상으로 복귀했다. 두 경계의 마지막 초과는 순번 24692, 복귀는 순번 24771로 약 51.8 ms 뒤다. |
| 앱 정지와 공급 종료 | PID 10576·인스턴스 359487358852·epoch 1의 활성 ASIO `ACTIVE_STOP` 반환값은 0이다. 동일 epoch의 정상 공급 terminal과 수신기 종료 코드 0을 확인했다. 그 뒤의 `IDLE_STOP`은 활성 종료 근거에서 제외했다. |
| 종료 부채 | 동일 스트림의 `EXIT_DEBT`에 10 MHz 기준 19,088틱(**1.9088 ms**)이 기록됐다. 요구값 0을 충족하지 못해 `TERMINAL_DEBT_NONZERO`로 종결 HOLD다. |

고정 판독기로 원본 ETL을 다시 해석해 기록된 4개 이벤트를 대조했다. 이벤트 및 버퍼 유실과 형식 오류는 0이다. 이 세션은 종료 시점의 양수 부채를 입증한다. 추가 현장 실행을 하지 않았다.

## English

**08.2 remains HOLD.** The actual foobar2000 field run connected at 48 kHz and `H=S=32f`, produced 16,838 contiguous records and 538,816 frames over approximately 11.2268 seconds, and returned a normal transport terminal plus a successful active ASIO Stop on the same stream. The final gap above 2T recovered on both boundaries after about 51.8 ms. The independent ETL replay confirmed 19,088 ticks (1.9088 ms) of scheduler debt at 10 MHz. This fails the zero terminal-debt criterion. The capture matches the repeating reference waveform bit for bit, and the existing 30-second PCM PASS remains valid.

## 원자료 해시 / Raw file hashes

비공개 현장 원본은 현장 PC 실행 폴더 `20261216-234210_a07d69d8`에 보존했다. / The private originals are retained in the run directory on the field PC.

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Captured.wav` | 4310572 | `F7C8F4E2BA52E0DFCF52949A02C7947D885822D0EF6E4BC26469FF1804F2BF46` |
| `CaptureResult.txt` | 303 | `13CA6EB348CA08B848A2472885A54A4F2E4A993B441B03053D591906B4BE16C7` |
| `MeasurementTrace.csv` | 353 | `7E422AD9A9BAF199A65929E92EB1640F49526F8682507EA5CD490575F6592F8C` |
| `MeasurementTrace.etl` | 32768 | `5F87CC52367A2C7F0C905C12754F38EC8970E87FC36639AAA594362B7327734C` |
| `P2.csv` | 1158133 | `3E5C24FA0687288FA4B7A986B772F538765DEE8E38FF9C3424154F149EB4C09F` |
| `ProducerIdentity.json` | 1505 | `74A1711FEE415F1BEDA58FC9F6986DB289749FEE5692BF7BFE4F923305A75DE4` |
| `StopEvidenceResult.json` | 3375 | `59283BB7725BE4CD344A9D750E008D6642FB9A0368E219B8C4ACE28820954852` |
| `TraceDecode.log` | 93 | `DB8C0ACA7EDC8D53FA622C3096A5549F35271343022411F6EE92958FBBE7361B` |
