# R001 source register / 공용 검색·출처 관리대장

[English report](R001_SEARCH_SCREENING.md) | [한글 보고서](R001_SEARCH_SCREENING_KO.md)

Access date / 확인일: 2026-12-10 KST. Two search rounds, nine query strings. Entries below record returned materials, normalized for duplicates and translated editions; search snippets are not full-document review. Only the pinned files identified below were fetched directly in GitHub; no driver code audit, PDF reading, executable run or benchmark was performed. / 검색 2회, 질의 9개. 중복 및 번역판은 정리했다. 검색 발췌는 전문 검토가 아니다. 아래 고정 파일만 GitHub 직접 취득했다. 드라이버 코드 감사·PDF 분석·실행·성능시험은 수행하지 않았다.

## Search queries / 검색 질의

1. Windows open source virtual audio driver WaveRT PCM capture render endpoint shared memory IOCTL SysVAD bit perfect low latency
2. github Windows virtual audio cable driver open source WaveRT PCM ring buffer capture SysVAD SpatialAudioLab Cableloom
3. site:learn.microsoft.com Windows low latency audio WaveRT exclusive mode IAudioClient3 buffer
4. Windows virtual audio driver open source PCM capture Scream VirtualDrivers VAC virtual audio cable driver GitHub
5. site:github.com/microsoft/Windows-driver-samples audio simpleaudiosample virtual driver render capture
6. Windows ACX virtual audio driver sample open source ACX virtual audio device render stream
7. Windows open source virtual audio cable driver low latency bit perfect github VB cable alternatives driver synchronous shared memory
8. site:learn.microsoft.com WASAPI loopback exclusive mode audio capture shared mode mixer format
9. site:github.com VirtualDrivers Virtual Audio Driver SignPath kernel driver Microsoft attestation signing

## Search results / 검색 결과

| Source / 자료 | URL | Relevance / 분류 |
|---|---|---|
| Microsoft low latency audio | https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/low-latency-audio | DDI / IAudioClient3 |
| Microsoft exclusive streams | https://learn.microsoft.com/en-us/windows/win32/coreaudio/exclusive-mode-streams | exclusive, event buffering / 독점 |
| WaveRT introduction | https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/introducing-the-wavert-port-driver | cyclic buffer / 순환 버퍼 |
| WaveRT understanding | https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/understanding-the-wavert-port-driver | stream architecture / 구조 |
| Wave filters | https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/wave-filters | WaveRT / WaveCyclic / WavePci |
| Playback latency | https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/stream-latency-during-playback | latency components / 지연 요소 |
| Recording latency | https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/stream-latency-during-recording | notifications / 통지 |
| GetDevicePeriod | https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclient-getdeviceperiod | period, buffer / 주기 |
| GetStreamLatency | https://learn.microsoft.com/windows/win32/api/audioclient/nf-audioclient-iaudioclient-getstreamlatency | API reference / API 참고 |
| Initialize | https://learn.microsoft.com/windows/win32/api/audioclient/nf-audioclient-iaudioclient-initialize | event buffering / 이벤트 버퍼 |
| Loopback recording | https://learn.microsoft.com/en-gb/windows/win32/coreaudio/loopback-recording | shared only / 공유 한정 |
| Device formats | https://learn.microsoft.com/windows/win32/coreaudio/device-formats | format negotiation / 포맷 |
| User mode components | https://learn.microsoft.com/en-us/windows/win32/coreaudio/user-mode-audio-components | audio engine / 오디오 엔진 |
| Stream flags | https://learn.microsoft.com/en-us/windows/win32/coreaudio/audclnt-streamflags-xxx-constants | flags / 플래그 |
| Audio sessions | https://learn.microsoft.com/en-us/windows/win32/coreaudio/audio-sessions | reference / 참고 |
| Sample audio drivers | https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/sample-audio-drivers | official sample index / 공식 목록 |
| SysVAD official sample | https://learn.microsoft.com/en-us/samples/microsoft/windows-driver-samples/sysvad-virtual-audio-device-driver-sample/ | C02 |
| SimpleAudioSample | https://github.com/microsoft/Windows-driver-samples/tree/main/audio/simpleaudiosample | C01 |
| SysVAD | https://github.com/microsoft/Windows-driver-samples/tree/main/audio/sysvad | C02 |
| SdcaVad | https://github.com/microsoft/Windows-driver-samples/tree/main/audio/SoundWire/Samples/SdcaVad | C03 |
| AudioCodec | https://github.com/microsoft/Windows-driver-samples/tree/main/audio/Acx/Samples/AudioCodec | C04 (tree / 트리) |
| ICL Forge ACX | https://iainchesworthlabs.github.io/iclforge/platforms/windows-driver-acx/ | C04 derivative / 파생 설명 |
| ICL Forge demo | https://iainchesworthlabs.github.io/iclforge/platforms/windows-demo/ | C04 derivative / 파생 설명 |
| SpatialAudioLab | https://github.com/barralutz/spatial-audio-lab | C05 |
| Cableloom | https://github.com/n3dypop/cableloom | C06 |
| Virtual Audio Driver | https://github.com/VirtualDrivers/Virtual-Audio-Driver | C07 |
| VirtualDrivers organization | https://github.com/VirtualDrivers | C07 reference / 참고 |
| Virtual Audio Driver releases | https://github.com/VirtualDrivers/Virtual-Audio-Driver/releases | C07 SignPath credit; not verified signature / 지원 표기 |
| Synchronous Audio Router | https://github.com/eiz/SynchronousAudioRouter | C08 |
| SAR secondary overview | https://hysenlabs.com/projects/eiz-synchronousaudiorouter | C08 secondary / 2차 출처 |
| Scream | https://github.com/duncanthrax/scream | C09 |
| AudioMirror | https://github.com/JannesP/AudioMirror | C10 |
| DeckX | https://github.com/Nactro-Development/DeckX-Virtual-Audio-Driver/blob/main/README.md | C11 snippet only / 발췌 |
| Virtual Audio Wire | https://github.com/HSpear/virtual-audio-wire | C12 |
| SweetlyAudioDrivers | https://github.com/Whitestagconcepts/SweetlyAudioDrivers | C13 |
| MicDeck | https://github.com/3godzinyL/Virtual-Soundboard-Audio-Windows-Mixer | C14 |
| Virtual Cables | https://github.com/tarekwasfy01/Virtual-Cables | C15 |
| MicyWMD | https://github.com/Mithronn/MicyWMD | reverse direction / 역방향 |
| Micpassthrough | https://github.com/Michalsonix/Micpassthrough | network mic route / 네트워크 |
| Sound2Mic | https://github.com/jorgecafe/sound2mic | application relay / 앱 |
| Muxella guide | https://github.com/TonyJoaca/Muxella/blob/master/docs/VIRTUAL_ENDPOINTS_GUIDE.md | architecture description / 구조 설명 |
| SOF Windows | https://github.com/thesofproject/sof-windows-drv | physical hardware / 물리 장치 |
| audio-router | https://github.com/glorpette/audio-router | app relay / 앱 |
| VST-Applier | https://github.com/YousefMohiey/VST-Applier | DSP app / DSP 앱 |
| MicVST | https://github.com/philipz794/MicVST | DSP app / DSP 앱 |
| VB-CABLE alternatives | https://alternativeto.net/software/vb-audio-cable/?license=opensource&platform=windows | secondary discovery / 추가 검색 |
| VAC alternatives | https://alternativeto.net/software/virtual-audio-cable/?license=opensource&platform=windows | secondary discovery / 추가 검색 |
| Virtual Cables storefront | https://virtual-cables.de/ | different driverless product / 별도 제품 |
| Windows driver sample releases | https://github.com/microsoft/Windows-driver-samples/releases | reference / 참고 |
| SimpleAudioSample adapter.cpp search result | https://github.com/microsoft/Windows-driver-samples/blob/main/audio/simpleaudiosample/Source/Main/adapter.cpp | snippet only, code not audited / 발췌 |
| SimpleAudioSample solution | https://github.com/microsoft/Windows-driver-samples/blob/main/audio/simpleaudiosample/SimpleAudioSample.sln | snippet only / 발췌 |
| SimpleAudioSample issue 1265 | https://github.com/microsoft/Windows-driver-samples/issues/1265 | incidental / 주변 |
| audio-forge releases | https://github.com/FueledByRedBull/audio-forge/releases | incidental / 주변 |
| UTILITY DX guide PDF | https://www.planetadelta.com/wp-content/uploads/2025/06/Utility-DX-Beginners-Guide.pdf#page=22 | returned only; not analyzed / 미분석 |
| WHCP PDF | https://download.microsoft.com/download/A/C/9/AC95E05C-3B35-43F1-86E5-E948A70454E5/Windows%20Hardware%20Compatibilty%20Program_151106.pdf#page=70 | returned only; not analyzed / 미분석 |
| VAC manual PDF | https://documentation.help/Virtual-Audio-Cable/documentation.pdf | returned only; not analyzed / 미분석 |
| Voicemeeter PDF | https://vb-audio.com/Voicemeeter/Voicemeeter_UserManual.pdf#page=9 | returned only; not analyzed / 미분석 |
| ETRI paper PDF | https://ksp.etri.re.kr/ksp/article/file/1189.pdf#page=6 | returned only; not analyzed / 미분석 |

Localized and duplicate pages for exclusive-mode streams, low-latency audio, SysVAD, Virtual Audio Driver, Cableloom, SpatialAudioLab, SweetlyAudioDrivers and Virtual Cables are grouped above. / 해당 중복·지역화 페이지는 위 항목으로 통합했다.

## Pinned GitHub document evidence / 고정 문서 근거

| Repository and file / 저장소·파일 | Commit | Blob SHA | Relevant lines / 위치 |
|---|---|---|---|
| [microsoft/Windows-driver-samples/audio/simpleaudiosample/README.md](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/simpleaudiosample/README.md) | `bc620750290b6bd463a8168ade5e54255ab9cac7` | `f7d41b38f7f34fa3916e566b83296cc4f1b6ff5c` | L15, L121–133 |
| [microsoft/Windows-driver-samples/audio/sysvad/README.md](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/sysvad/README.md) | `bc620750290b6bd463a8168ade5e54255ab9cac7` | `76ef8be285fc190ccef66c91eddd1583ab8b34a8` | L19–21, L209 |
| [microsoft/Windows-driver-samples/audio/SoundWire/Samples/SdcaVad/README.md](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/SoundWire/Samples/SdcaVad/README.md) | `bc620750290b6bd463a8168ade5e54255ab9cac7` | `e440aadf6e3d1092e5f381db329e96f43d369d18` | L16, L139 |
| [microsoft/Windows-driver-samples/LICENSE](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/LICENSE) | `bc620750290b6bd463a8168ade5e54255ab9cac7` | `6ef3ee38d1ce61958787dda3b8c669627b248080` | §3 |
| [barralutz/spatial-audio-lab/README.md](https://github.com/barralutz/spatial-audio-lab/blob/5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7/README.md) | `5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7` | `2859be2ace9c874efa369b659da16b3fa5881798` | L13–14, L29, L45, L52 |
| [n3dypop/cableloom/README.md](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/README.md) | `58f72a6abc0aec3672561c4c81c6618344f64643` | `a4980f4fe0859511c69b585230dbccec466d9822` | L3–5, L74, L97–105 |
| [n3dypop/cableloom/THIRD_PARTY_NOTICES.md](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/THIRD_PARTY_NOTICES.md) | `58f72a6abc0aec3672561c4c81c6618344f64643` | `2f5b3d676a3b2f15c7bb17c7616b645446f3b5fa` | VST SDK (optional) |
| [VirtualDrivers/Virtual-Audio-Driver/README.md](https://github.com/VirtualDrivers/Virtual-Audio-Driver/blob/bb34fba15faf569a6ae9bdea360bc1cf4821354e/README.md) | `bb34fba15faf569a6ae9bdea360bc1cf4821354e` | `454d86a70c835c49d4c0ebe63975204f3c456767` | L5, L41, L152 |
| [VirtualDrivers/Virtual-Audio-Driver/THIRD_PARTY_NOTICES.md](https://github.com/VirtualDrivers/Virtual-Audio-Driver/blob/bb34fba15faf569a6ae9bdea360bc1cf4821354e/THIRD_PARTY_NOTICES.md) | `bb34fba15faf569a6ae9bdea360bc1cf4821354e` | `be0fa73a9bb4b2df3924fdacc6fbcab06f79343c` | MS-PL notice |
| [eiz/SynchronousAudioRouter/README.md](https://github.com/eiz/SynchronousAudioRouter/blob/494ed9a810a0a5bfbf25b62a34605628f635fe6a/README.md) | `494ed9a810a0a5bfbf25b62a34605628f635fe6a` | `c3e2aa707c75328b756b1e272f78c0ebae54031a` | L18–23, L37–38, L95 |
| [duncanthrax/scream/README.md](https://github.com/duncanthrax/scream/blob/d789743c248b11d1df7e5ecc546b1bc60b90cd91/README.md) | `d789743c248b11d1df7e5ecc546b1bc60b90cd91` | `79a75abed017caf2f6a70d8842f4036e01e72463` | L5, L18–19, L119 |
| [JannesP/AudioMirror/README.md](https://github.com/JannesP/AudioMirror/blob/a9618d1ab4114e3e35e8e50ae804a4205315d1f2/README.md) | `a9618d1ab4114e3e35e8e50ae804a4205315d1f2` | `f74672ecb20c06407d529777e8c5e2008591e15d` | unfinished / 미완성 |

Repo metadata: Microsoft MS-PL; SpatialAudioLab license null; Cableloom MIT; Virtual Audio Driver MIT plus MS-PL notices; SAR GPL-3.0; Scream MS-PL; AudioMirror MIT. DeckX metadata did not provide usable branch/license; not verified. Non-truncated tree checks: SpatialAudioLab only found tools/truehdd/LICENSE by license-path filter, no project-wide LICENSE identified; Cableloom and Virtual Audio Driver have root LICENSE and third-party notices; Microsoft root LICENSE and ACX AudioCodec Driver/ReadMe.txt path found. Tree listing is not a content audit. / 저장소 메타데이터 및 트리 확인 결과이며 개별 파일 권리·의존성은 2차 검토한다. 코드 본문을 확인한 것으로 주장하지 않는다.

No actual PCM or timing evidence generated. / PCM·지연 실측 생성 없음.
