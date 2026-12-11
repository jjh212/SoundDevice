# R6.4 PerfInfo 원시 헤더 검증 결과
[English](U01_R2_R64_PERFINFO_RESULT.md) | 한국어

2026-12-12 KST. 전달한 두 구간의 실제 해시를 사용자 출력과 대조했다. 1617은 4,572,923바이트, SHA-256 C153A4647524529356437A1983F2E0F633917EAE4892D76A7BFE5D34AFF82BD8이다. 1872는 150,598바이트, SHA-256 1F3ECF4D1DEF3B1AAEF1373552DAF5A04E2321E9C19AD03B86B410D4133A5431이다. 호스트 추적 원문은 공개 Git에 등록하지 않는다.

원시 헤더와 이벤트 20,984쌍을 파싱했다. xperf가 추가한 행에는 CPU·원시 QPC·상대 시각이 있었고 네 번째 16진수 필드는 전부 0이었다. 해석되지 않은 classic 이벤트 본문은 MOF 길이까지 10개 메타데이터 필드만 제공한다. 타이머 객체와 payload가 없으므로 xperf 텍스트 추출은 여기서 종료한다.

모든 원시 행에서 QPC와 상대 시각을 대조한 원점은 53810469451 ticks로 일치했다. 종전 추정 중심보다 0.7μs 보정해 P1 간격 9,229건을 다시 분류했다. 초기 coarse-only 요청군 장간격 75/1002건, fine-only 2/2505건이다. 장간격 정의는 명목+486μs 초과 그대로다. CPU 2의 1617 구간(2046.8μs)에서는 이전 P1 뒤 첫 0x4f clock-interrupt 기록이 1975.8μs, 첫 0x50 expiration-start가 1976.6μs에 나타났다. 같은 CPU의 1872 대조(1084.1μs)는 0x4f가 62.2/566.0/568.6/1077.6μs에서 관측됐다. CPU 대응 전체에서 0x4f 1회 구간은 장간격 83/1794건, 2회 구간은 12/4652건이다. 이는 간격 안에서 센 기술 통계다. ReadyThread 발행 CPU는 Sound Device 타이머 CPU의 직접 신원이 아니다. 해당 드라이버의 예약·만료·콜백은 아직 연결하지 못했다.

1617에서 CPU 2의 FLUSH RANGE IPI 수신 171건, 1872에서는 0건이었다. CPU 2의 보고 처리시간 합계는 2μs다. 기록 단위의 양자화 및 간접 스케줄링 효과는 포함하지 않는다. 약 0.96ms의 간격 차이를 IPI 직접 점유로 설명할 근거는 없다. 1617 구간에서 해석된 TimerDPC 한 건은 afd.sys에 해당하며 스트림 타이머 콜백 신원은 확보하지 못했다.

다음 확인은 Windows ETW 소비 API로 기존 ETL을 직접 열고 두 고정 구간의 PerfInfo timer opcode UserData만 추출한다. [소스](Export_R64_PerfInfoPayload.cpp) · [EVENT_RECORD](https://learn.microsoft.com/en-us/windows/win32/api/evntcons/ns-evntcons-event_record). 오프라인 변환이므로 드라이버 변경, 재생, 추가 추적은 없다. 사용자 Windows의 기존 x64 MSVC 개발자 셸에서 실행한다. Windows 컴파일·실행 미확인이다. CSV에는 주소가 들어갈 수 있어 비공개로 전달한다. 이벤트 길이·시간 대조 및 동일 타이머 객체 연결 후에만 예약·만료·콜백을 구분한다. 시간 근접만으로 제품 수정 후보를 채택할 수 없다. 테스트 2는 실패 상태고 테스트 3은 테스트 2 합격 이후에 진행한다.
