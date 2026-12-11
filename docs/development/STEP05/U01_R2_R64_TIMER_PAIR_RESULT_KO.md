# R6.4 고해상도 타이머 예약·만료 연결 결과
[English](U01_R2_R64_TIMER_PAIR_RESULT.md) | 한국어

2026-12-12 KST. 사용자가 Visual Studio 2026 Developer PowerShell v18.10.3에서 66b4a7b28e282e3ea7f80a6af51ac720e0d7bf90의 오프라인 ETL 추출기를 컴파일·실행했다. CSV 45,098바이트의 실측 SHA-256 `8AB97C6656AB7E80A6BCAA98EB293F2AFFF3C5D6E0677F7ED6363295EAD1E975`가 제출값과 일치하며 버전 2 PerfInfo 566행(274/292)의 payload 길이를 전수 확인했다. Git에는 상대 시각과 파생 판정만 기록한다.

## 스트림 타이머 식별과 지연 경계

이번 추적의 x64 0x68 payload는 56바이트, 0x69는 64바이트다. 0x69의 추가 선두 64비트 필드를 제외한 본문은 set-event 레이아웃과 맞는다. 구간, 객체 키, due/latest due, period, callback context key 및 flag 바이트를 함께 대조했다. CPU 2에서 반복되는 flags 0x09(콜백이 있는 고해상도) 객체의 예약·만료 완전한 쌍은 25건이다. 이 객체의 만료 27건 모두 선두 QPC 필드 뒤 0~5μs 안에 드라이버 표식 하나가 대응했다. P1 20건과 B58 재예약 7건이다. 다른 키에서는 이 패턴이 지속적으로 재현되지 않았다. 이 시간축으로 스트림 타이머를 식별했으며 해당 Windows 빌드에서 추가 필드의 공식 이름이나 콜백 심볼까지 확인한 것은 아니다. 두 번째 값이 25인 clock-interrupt 27행에서 원시 QPC−첫 값은 1,494,749~1,494,769 ticks, 중앙값 1,494,751이었다. interrupt-time 기준 due를 QPC에 놓은 수치는 이번 표본에서 약 2μs 정도의 근사다. [레이아웃 참고](https://github.com/winsiderss/phnt/blob/master/ntwmi.h#L2917-L2948)

| 구간과 동작 | 직전 P1 뒤 예약 μs | 예약 기한 μs | 만료 선두 QPC μs | 후속 드라이버 표식 μs | 만료 이벤트 헤더 μs |
|---|---:|---:|---:|---:|---:|
| 1617 공급 | 10.2 | 약1054.4 | 2045.4 | P1 2046.8 | 2065.4 |
| 1872 guard | 54.9 | 약473.1 | 566.9 | B58 567.2 | 569.1 |
| 1872 공급 | 567.7 | 약798.5 | 1082.0 | P1 1084.1 | 1137.2 |

1617에서 예약 기한→만료 선두 QPC 약 991μs, 그 뒤 P1까지 1.4μs였다. ETW 만료 이벤트 헤더는 나중에 기록되므로 헤더 시각만 보면 순서가 뒤집힌다. 예약 호출은 직전 P1 직후에 이뤄졌다. 이 간격의 지연은 P1 이전의 실제 타이머 만료 쪽에 집중됐다. Windows가 왜 늦게 만료시켰는지, 180초 시험의 모든 실패가 같은 원인인지, 테스트 3의 B31 미등록 세대 원인은 아직 확인되지 않았다.

## 변경 판단

제품 기준 1cc792f2, R5.2 보호, 무손실 전달과 시험 기준을 유지한다. Windows 문서상 상대 고해상도 타이머도 약 1ms 늦게 만료할 수 있다. 공개 KMDF 고해상도 경로는 이미 executive timer를 할당하고 ExSetTimer로 예약하므로 래퍼 교체로 별도 클럭을 얻을 수 없다. 1617에 대해서는 P2 우선순위, P1 락·직렬화 또는 B58 변경을 지지하는 근거가 없다. 임의 조기 예약, 전역 해상도 고정, 주기 변경은 채택하지 않는다. [Windows 타이머 정확도](https://learn.microsoft.com/en-us/windows-hardware/drivers/kernel/high-resolution-timers) · [KMDF 타이머 소스](https://github.com/microsoft/Windows-Driver-Frameworks/blob/main/src/framework/shared/inc/primitives/km/mxtimerkm.h#L162-L225)

기존 최소 처리 간격·클럭·PCM·수명주기를 보존하며 만료 지연을 줄일 제품 기법을 확보해야 한다. B31 대응도 별도 잔여다. 이번 제출에는 시험 가능한 제품 수정 후보가 없다. 테스트 2·3은 미통과 상태이며 이 두 구간의 추가 추출은 필요 없다.
