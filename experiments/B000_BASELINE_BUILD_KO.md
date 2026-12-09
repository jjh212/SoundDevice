# B000 — 7개 원본 후보 로컬 빌드 결과

[English](B000_BASELINE_BUILD.md) | 한국어

2026-12-10 KST. [E000](E000_EXPERIMENT_PLAN_KO.md). 설계자 제공 실제 Windows 빌드 기록의 검토 결과: 원본 빌드 7/7 PASS, 런타임·서명·PCM 성능 미검증.

## 환경 및 증거
Windows 11 Pro x64 build 26300(환경 확인 기록), Visual Studio 2026 Community, MSBuild 18.10.1.42706, MSVC 14.51.36231(V2 로그), SDK/WDK 10.0.28000.0. SDK 26100 보존. [고정 소스](../research/R002_SOURCES.md). WIL 서브모듈은 원본이 지정한 [3c00e7f1d8cf9930bbb8e5be3ef0df65c84e8928](https://github.com/microsoft/wil/tree/3c00e7f1d8cf9930bbb8e5be3ef0df65c84e8928), com.h/resource.h 존재 확인.
실제 V3 증거 ZIP SHA-256: ef618bb53588ee7fbfe42210556ef2860cb7ab5826890b04a8854721a5591ff3. 설계자 보유 원본 ZIP에는 로그/CSV/해시 기록이 포함되며 SYS 자체는 미포함. 공개본은 개인정보 경로를 제거한 [결과 CSV](B000_BUILD_RESULTS.csv), [고유 SYS 해시 CSV](B000_SYS_HASHES.csv) 및 아래 발췌/이력이다. 비공개 원자료 ZIP은 공개 다운로드 대상이 아니다. 원자료 기록의 해시를 확인했으며 실제 바이너리 바이트를 검증자가 재해시한 것은 아니다.

## 결과
| ID | 후보 | 종료코드 | SYS 파일 수 | 고유 SYS | 성공 시도 경과(s) |
|---|---|---:|---:|---:|---:|
| E01 | SimpleAudioSample | 0 | 2 | 1 | 906.81 |
| E02 | ACX AudioCodec | 0 | 2 | 1 | 907.53 |
| E03 | Cableloom | 0 | 1 | 1 | 3.32 |
| E04 | SysVAD | 0 | 2 | 1 | 7.64 |
| E05 | SdcaVad | 0 | 6 | 3 | 8.36 |
| E06 | Virtual Audio Driver | 0 | 2 | 1 | 5.49 |
| E07 | DeckX | 0 | 2 | 1 | 4.85 |
17개 파일 기록, 고유 해시 9개(패키지 복사본 제외). E01/E02 경과는 워커 종료 대기 포함, 컴파일 시간 또는 성능 비교 자료 아님. V3는 성공 5개 기록을 복사하기 전 산출물 존재·SHA256 일치를 로컬에서 확인했고 E04/E05를 증분 빌드했다. E04/E05 MSBuild.log 말미 경고 0/오류 0, MSBuild 자체 시간 7.49/8.22초. E03 V2 실행 3.32초, E06/E07 V2 5.49/4.85초. 원본 빌드와 실험 계측 빌드는 별도이다.

## 실패 및 조치 이력
- V1 02:04:09 시작. Start-Process -Wait, /m, 노드 재사용 활성 상태에서 실제 빌드 후 잔류 워커로 장시간 정체. E01/E02 성공; E02 잔류 워커 종료 후 진행. E03 PS1 실행 정책 UnauthorizedAccess, 컴파일 미착수. E04 SYS 생성 로그 이후 정체, 잔류 워커 정리 후에도 진행하지 않아 Ctrl+C 중단(기록 exit -1). E05~E07 미착수.
- V2 02:44:38 시작. MSBuild 직접 실행, /nr:false, MSBUILDDISABLENODEREUSE=1; E03 원본 빌드 명령 직접 실행(정책 변경 없음). E01/E02 해시 보존. E03/E06/E07 성공. E04 error C1083 'wil/com.h' 9건; E05 error C1083 'wil/resource.h' 8건 및 MIDL C4819 경고 3건. V2 콘솔 한글 인코딩 깨짐. E04/E05 실패는 누락된 원본 WIL 서브모듈로 확인.
- V3 02:48:03 시작. git submodule update --init --depth 1 -- wil, 정확 SHA 확인. E04/E05만 증분 빌드; 7/7 성공. 5개 기존 PASS 보존. 실패 원자료를 덮어쓰지 않음.
- 교훈: 사전 의존성 확인, 워커 재사용 방지, 직접 실행 및 가시적 로그, 성공 산출물 보존. 빌드 작업 지연은 PCM 성능 결과가 아니다.

## 재현 명령/범위
6개 솔루션: E01 audio/simpleaudiosample/SimpleAudioSample.sln; E02 audio/Acx/Samples/AudioCodec/Driver/AudioCodec.sln; E04 audio/sysvad/sysvad.sln; E05 audio/SoundWire/Samples/SdcaVad/SDCAVad.sln; E06/E07 각 저장소 VirtualAudioDriver.sln. MSBuild /t:Build /m /nr:false /p:Configuration=Release /p:Platform=x64 /p:WindowsTargetPlatformVersion=10.0.28000.0 /p:SignMode=Off /p:EnableInf2cat=false (V1은 /nr:false 누락). E03 [고정 build-driver.ps1](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/build-driver.ps1)의 cl/link 명령 직접 실행, SDK/WDK 28000, x64. 원본 드라이버 소스 변경 없이 수행. WIL은 Microsoft 저장소의 원본 의존성이다.
드라이버 설치, 테스트 서명, 보호 설정 변경, 실측은 미실행. 빌드 성공은 실행·Bit-perfect·취득 지연·안정성 또는 정식 서명 PASS가 아니다. 다음: E000 개정 기준에 따른 최소 실험 경로와 격리 환경 승인 및 실제 시험.
