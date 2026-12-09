# R001 — 1차 검색전형: Windows PCM 취득

[English](R001_SEARCH_SCREENING.md) | 한국어

일자: 2026-12-10 (KST). 1차 전형만 수행했다. 관련성이 편입 기준이며 소스 도입·구현·정식 서명 승인 후보는 없다. [공용 검색·출처 관리대장](R001_SOURCES.md) 참조. 2회 검색과 고정 README, 저장소 메타데이터, 라이선스·고지, 일부 트리 확인이 이번 전형의 증거이며 제품 소스 감사나 실제 실행시험은 아니다.

## 검색 목적 및 범위

기존 Windows 가상 오디오 엔드포인트와 무손실 PCM 전달 구현을 활용하며 확립된 기술의 중복 연구를 하지 않는다. 절대조건은 합의한 경계의 PCM 정확 일치 및 샘플 누락·중복 0건. 충족 후보 중 취득·전달 지연시간 최소화. 공유·독점은 수단이다. 취득 전용으로 DSP·물리 출력·네트워크·비공개 구성요소 의존을 제외한다. 기존 물리 엔드포인트 WASAPI Loopback과 VB-CABLE은 비교 자료이지 폐기된 기존 구조를 복원하는 제안이 아니다.

## 기존 기술 확인 (문헌 근거)

- Microsoft는 WaveRT 순환 버퍼·저지연 DDI, 이벤트 기반 WASAPI 공유/독점 버퍼링 및 IAudioClient3 소형 공유 엔진 주기를 문서화했다. 실제 지원 주기는 장치·드라이버 및 앱 설정에 의존하며 우리 실측 지연을 증명하지 않는다.
- 독점 모드는 공유 엔진을 우회하지만 지원 포맷이 필요하다. 공유 엔진 변환·믹싱은 앱 원본 PCM을 변경할 수 있다. 앱 원본과 장치 입력 경계를 구분하고 동일시하지 않는다. WASAPI Loopback은 공유 스트림에서 동작하며 독점 모드를 지원하지 않는다.
- PortCls/WaveRT와 ACX는 드라이버 프레임워크, WASAPI/KS는 인터페이스, 공유/독점은 스트리밍 모드, 링/IOCTL/공유 매핑은 전달 수단 후보이다. 후속 단계에서 완전한 취득·전달 경로 단위로 비교한다.
- 고정된 공식 SysVAD README는 취득·루프백의 톤 생성 시뮬레이션 및 기능 부재로 예상되는 일부 HLK 실패를 명시한다. 재사용 가능한 기반이지 실제 PCM 전달의 증거는 아니다.

## 1차 후보 — 관련 구현 및 참고 기반 15개

| ID | 후보 | 라이선스 근거(승인 아님) | 편입 이유 | 미확인 / 후속 전형 |
|---|---|---|---|---|
| C01 | SimpleAudioSample | MS-PL | WaveRT 가상 스피커·마이크 공식 기본 구현 | 실제 재생 바이트 추출 및 불필요 기능 제거 |
| C02 | SysVAD | MS-PL | WaveRT 다중 장치 공식 구현 및 파생 사례 | 기본 취득·루프백은 톤 생성. 실제 취득 경로 미완성 |
| C03 | SdcaVad | MS-PL (root) | ACX/SDCA 가상 장치 공식 구현 | 대상 OS/WDK, SDCA 복잡도, 실제 PCM 경로 |
| C04 | ACX AudioCodec / ICL Forge | MS-PL (Microsoft root); ICL terms unknown | 하드웨어 없는 ACX 재생 회로 파생 사례 | 원본·파생 소스·라이선스·전달부 확인; null sink는 폐기 경로 |
| C05 | SpatialAudioLab | No repo license detected; reuse unapproved | 시험용 SysVAD와 커널→사용자 취득 링 보고 | 메타데이터·트리에서 프로젝트 라이선스 미확인; 공간음향 의존성·비공개 장치 상태·실제 링 구현 |
| C06 | Cableloom | MIT metadata/README | PortCls/WaveRT 쌍 엔드포인트, 정수 큐·클럭·통계 | 48kHz 스테레오 PCM16/24/32 한정, float 미지원; 큐 지연은 총지연 아님, 미서명 |
| C07 | Virtual Audio Driver | MIT + MS-PL notices | SysVAD/SimpleAudioSample 파생, 광범위 포맷 표방·서명 사례 | 직접 PCM 전달 미확인; 맞춤 연동 별도 안내; 실제 패키지 서명 확인 |
| C08 | Synchronous Audio Router | GPL-3.0 metadata | WaveRT→ASIO, 동기 클럭 | 물리 ASIO·DAW 의존 및 라이선스 호환성; 1~2ms 버퍼 주장은 실측 아님 |
| C09 | Scream | MS-PL | 가상 사운드카드 raw PCM 출력, 공유 메모리 경로 검토 가치 | 네트워크 제외; 로컬 전용 경로·구조·Windows 지원 확인 |
| C10 | AudioMirror | MIT metadata; upstream terms review | SysVAD 파생 스피커→마이크 케이블 | 미완성 명시, 오래된 개발 활동, 실제 소스·제3자 조건 |
| C11 | DeckX Virtual Audio Driver | Unknown; repo metadata unavailable | 가상 케이블·저지연 주장·SignPath 워크플로 | 검색 발췌만 확인, 저장소 접근·라이선스·실측 확인 |
| C12 | Virtual Audio Wire | Unknown | MSVAD 기반 가상 오디오 장치 설명 | 실제 전달·라이선스·지원·유지보수 |
| C13 | SweetlyAudioDrivers | Unknown | MSVAD 스피커→마이크 순환 버퍼 설명 | 실제 코드·라이선스·무변형·시간·독립성 |
| C14 | MicDeck / Virtual-Soundboard-Audio-Windows-Mixer | Unknown | WaveRT 드라이버·공유 링 설명 | 믹서·처리에서 순수 취득 분리; 실제 코드·라이선스 |
| C15 | Virtual Cables (USB/IP) | Unknown; dependency review | 대체 가상 USB 오디오 경로, 로컬 링 설명 | USB/IP 의존성·네트워크 제외·포맷·실제 드라이버 요건 |

C01~C04는 드라이버 기반, C05~C10은 직접 관련 구현·구조 참고, C11~C15는 추가 검색 후보이다. C05 및 C11~C15는 공개 페이지가 있다는 이유만으로 오픈소스 도입을 승인하지 않는다. 대체 경로도 후보로 유지하며 이 단계에서 지연 순위를 확정하지 않는다.

## 기타 검색 결과 및 1차 구현 후보 제외

MicyWMD(사용자→마이크 역방향), Sound2Mic·Micpassthrough·VST-Applier·MicVST·audio-router(앱 수준 라우팅 또는 처리), Muxella 가이드(구조 설명), JACK/win-capture-audio/virtual-audio-capture-grabber-device(API 의존 또는 취득 유틸리티), SOF Windows 드라이버(물리 하드웨어), ICL Forge null sink(C04 관련 참고), 상용 케이블 안내, 오디오 세션·일반 포맷/API 문서는 참고자료이며 독립적인 주 구현 후보에는 편입하지 않았다. 일부 검색 결과는 주변 주제·중복·번역 페이지이다. 출처 관리대장 참조. PDF 본문은 분석하지 않았다. 이번 제외는 2차의 기술적 불가능 판정이 아니다.

## 주요 발견 및 후속 전형

Cableloom README는 무변형 정수 큐, 고정 지원 포맷, 48~480프레임 큐 지연 설정을 설명한다. 설계 정보이지 Bit-perfect·지연 실측 증거는 아니다. SpatialAudioLab은 취득 링을 설명하나 저장소 메타데이터와 잘리지 않은 트리에서 프로젝트 전체 라이선스를 확인하지 못했다(개별 도구 LICENSE는 전체 프로젝트 이용 권리를 부여하지 않는다). Virtual Audio Driver는 자체 MIT 코드와 Microsoft MS-PL 소스를 구분하고 공개 릴리스 페이지에서 SignPath 지원을 표시한다. 이는 커널 카탈로그 신뢰, 지원 범위, 우리 프로젝트의 자격을 입증하지 않는다. Microsoft MS-PL 제3조는 해당 라이선스의 소스 배포 시 고지 유지 및 MS-PL 적용을 요구한다.

2차: 실제 무변형 PCM 독립 전달 가능성, 지원 환경·포맷, 적법 재사용·배포 여부를 판단하는 데 필요한 소스와 의존성만 확인한다. 기존 구현 우선, 불가능 입증 시 제외, 근거 부족 시 보류. 3차: 목적함수 및 설계 근거 기준 선발. 4차: 최종 후보만 시험하고 동등 조건에서 전체 PCM 시퀀스·누락·중복·실측 지연을 비교한다. 이번 보고서에는 실측, 빌드, 구현, 라이선스 선정 또는 서명 승인 결과가 없다.
