# 일반 A06-03 두 Enter 현장 독립 판정

**NOT_STARTED / 원복 HOLD.** 실행 `A06-03_20261216-204125_ff50eace`에서 설치 후 앱 선택 대기와 첫 출력 확인 Enter까지 도달했다. 두 번째 재생 확인 Enter는 기록되기 전에 실행기가 `REJECT_OFFLINE_CONFLICT`로 종료했다. 마지막 다섯 대기 표본은 단일 장치, Online=0, Active=Running=Generation=Revoked=0, 관찰 PCM 미확인이었다. 마지막 거부 당시 조건식과 이 기록을 대조하면 ASIO 예약 이벤트가 감지된 것으로 추론된다. 거부 당시 예약 값 자체는 기록되지 않았다. 종료 뒤 같은 시험용 푸바 프로세스와 예약 이벤트가 모두 남아 있음을 읽기 전용으로 확인했다. 30초 캡처와 후보 H/S는 미측정이다. [비공개 Full과 영수증](https://github.com/jjh212/SoundDevice-Evidence/tree/3e267732c9d3867ded4e785848486097e032dc2f/step08/a06-03/results/A06-03_20261216-204125_ff50eace/a71a237c88fdad90)

설계자 현장 설명. 같은 WAV는 SMSL 출력에서 재생되지만, foobar2000의 Output 장치를 `ASIO+DSD : DSDPCM (Sound-Device)`로 설정하면 재생 버튼 단계에서 재생을 시작할 수 없다. 따라서 두 번째 Enter 이전에 막힌 현상으로 기록한다. 버튼이 비활성으로 표시되는지, 클릭이 들어갔지만 시작하지 않는지는 현재 확인되지 않았다. 오프라인 예약 전환과의 인과는 미확정이다.

원격 Full 분할 및 부속 3개를 독립 재해시했다. Full은 20,033바이트, SHA-256 `7960F1081FB5FB3F905633805C1DEDA66E0494ABFD0E48F3F2E9606B0E9BAB87`다. 동일 해시 아카이브에서 단계·D3·관찰기 상태를 확인했다. 캡처 세션을 귀속하지 못해 실행기의 시험 Stop이 거부됐고, 예약 또는 등록 확인에서 원래 드라이버 복구가 HOLD됐다. 원복 저널 SHA-256은 `1D85D68C147A6ACE49407C7679E81BAA0D89F78E6D2CC9EC7791933FE3401EE2`다.

시험을 반복하기 전에 지정 푸바를 정상 종료하고 예약이 해제됐는지 확인한 뒤, 현재 리비전과 일치하는 기존 저널 기반 원복 경로만 평가한다. 두 번째 Enter 이전에 오프라인 상태와 예약이 잠깐 함께 나타나는 실제 시점을 독립적으로 재현해, 종료해야 할 모순과 아직 세대·PCM을 기다리는 시작 과정을 분리한다. 실제 진입의 온라인·정확한 소유권·48 kHz PCM 및 기존 원복 관문은 유지한다. 신규 시험을 승인하지 않는다.

## English summary

The operator confirmed output setup, but the runner rejected an offline-conflict sample before the second confirmation. No PCM window opened. The journal and ASIO reservation remained active after the run. Recover the existing run before any new field attempt.
