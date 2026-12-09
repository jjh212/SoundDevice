# R002 source register / 소스 근거 관리대장

[English](R002_FEASIBILITY.md) | [한국어](R002_FEASIBILITY_KO.md)

Accessed / 확인일: 2026-12-10 KST. Pinned targeted files and selected relevant line positions (not a full source/security audit). Repository tree and metadata checks supplement [R001](R001_SOURCES.md). No tests run. / 고정 파일 및 관련 위치 집중 확인(전체 코드·보안 감사 아님). 저장소 트리와 메타데이터 조회를 병행했다. 실행시험 없음.

## Repository revisions / 저장소 리비전

| Key | Repository | Commit |
|---|---|---|
| M | [microsoft/Windows-driver-samples](https://github.com/microsoft/Windows-driver-samples/tree/bc620750290b6bd463a8168ade5e54255ab9cac7) | `bc620750290b6bd463a8168ade5e54255ab9cac7` |
| P | [barralutz/spatial-audio-lab](https://github.com/barralutz/spatial-audio-lab/tree/5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7) | `5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7` |
| B | [n3dypop/cableloom](https://github.com/n3dypop/cableloom/tree/58f72a6abc0aec3672561c4c81c6618344f64643) | `58f72a6abc0aec3672561c4c81c6618344f64643` |
| V | [VirtualDrivers/Virtual-Audio-Driver](https://github.com/VirtualDrivers/Virtual-Audio-Driver/tree/bb34fba15faf569a6ae9bdea360bc1cf4821354e) | `bb34fba15faf569a6ae9bdea360bc1cf4821354e` |
| R | [eiz/SynchronousAudioRouter](https://github.com/eiz/SynchronousAudioRouter/tree/494ed9a810a0a5bfbf25b62a34605628f635fe6a) | `494ed9a810a0a5bfbf25b62a34605628f635fe6a` |
| S | [duncanthrax/scream](https://github.com/duncanthrax/scream/tree/d789743c248b11d1df7e5ecc546b1bc60b90cd91) | `d789743c248b11d1df7e5ecc546b1bc60b90cd91` |
| A | [JannesP/AudioMirror](https://github.com/JannesP/AudioMirror/tree/a9618d1ab4114e3e35e8e50ae804a4205315d1f2) | `a9618d1ab4114e3e35e8e50ae804a4205315d1f2` |
| D | [DeckX-Development/DeckX-Virtual-Audio-Driver](https://github.com/DeckX-Development/DeckX-Virtual-Audio-Driver/tree/22d6a01efb2071e635c781d7a751d41e6da87696) | `22d6a01efb2071e635c781d7a751d41e6da87696` |
| W | [HSpear/virtual-audio-wire](https://github.com/HSpear/virtual-audio-wire/tree/8a83202ff5c9f26416773c1ac1a26786c7da5e80) | `8a83202ff5c9f26416773c1ac1a26786c7da5e80` |
| T | [Whitestagconcepts/SweetlyAudioDrivers](https://github.com/Whitestagconcepts/SweetlyAudioDrivers/tree/bf5c11c035ca0e48452238fae969bca4d0961845) | `bf5c11c035ca0e48452238fae969bca4d0961845` |
| K | [3godzinyL/Virtual-Soundboard-Audio-Windows-Mixer](https://github.com/3godzinyL/Virtual-Soundboard-Audio-Windows-Mixer/tree/4ec7e53c0ac37291187d92f3d75bf88af469895c) | `4ec7e53c0ac37291187d92f3d75bf88af469895c` |
| U | [tarekwasfy01/Virtual-Cables](https://github.com/tarekwasfy01/Virtual-Cables/tree/8a819c29971d30a73955178ac8a3aac00b1a5230) | `8a819c29971d30a73955178ac8a3aac00b1a5230` |
| L | [microsoft/Windows-driver-samples](https://github.com/microsoft/Windows-driver-samples/tree/2ee527bfeb0aeb6be11f0a8b6dce4011b358ce89) | `2ee527bfeb0aeb6be11f0a8b6dce4011b358ce89` |

## Retrieved source files / 조회 파일

| ID | Key / file | Blob SHA | Relevant lines / 관련 위치 |
|---|---|---|---|
| C01 | [M: audio/simpleaudiosample/Source/Main/minwavertstream.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/simpleaudiosample/Source/Main/minwavertstream.cpp) | `c189c9390838013b8b40183ecf874f5dacda82ae` | 1336–1450; 1506 |
| C02 | [M: audio/sysvad/EndpointsCommon/minwavertstream.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/sysvad/EndpointsCommon/minwavertstream.cpp) | `adea0c824c0830fd213fd2f7061160e7f111c556` | 1431–1550; 1608 |
| C03 | [M: audio/SoundWire/Samples/SdcaVad/SdcaVDsp/streamengine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/SoundWire/Samples/SdcaVad/SdcaVDsp/streamengine.cpp) | `a979a1297f72fd05f161c3c7e034c16b7c4a3817` | 600–649; 742–758; 863–886 |
| C04 | [M: audio/Acx/Samples/AudioCodec/Driver/Device.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/AudioCodec/Driver/Device.cpp) | `7e9a0a3c6d273771b9d71ae72dea7e26e583aa34` | 233–255 |
| C04 | [M: audio/Acx/Samples/Common/StreamEngine.cpp](https://github.com/microsoft/Windows-driver-samples/blob/bc620750290b6bd463a8168ade5e54255ab9cac7/audio/Acx/Samples/Common/StreamEngine.cpp) | `be90bac6bb986eb135323a87f1d6f4accf67849a` | 774–784; 851–867; 986–1009 |
| C05 | [P: driver/README.md](https://github.com/barralutz/spatial-audio-lab/blob/5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7/driver/README.md) | `ede16368ba17c9039331f2ea9f71835f1f9bbf5b` | 7–38; 49–52; 70–71 |
| C05 | [P: patches/windows-driver-samples/SpatialAudioLab.patch](https://github.com/barralutz/spatial-audio-lab/blob/5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7/patches/windows-driver-samples/SpatialAudioLab.patch) | `c3773a8d2c6ec2bee1a08f22b4c9d54f4c968480` | 56–230; 664–980 |
| C05 | [P: src/mat_capture_client.cpp](https://github.com/barralutz/spatial-audio-lab/blob/5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7/src/mat_capture_client.cpp) | `f10a9f2743f1b09a4551fd7e8018adc52dea757c` | 92–162; 325–403 |
| C05 | [P: patches/README.md](https://github.com/barralutz/spatial-audio-lab/blob/5c689815680f3ea5b09fb35ea4dbe63a3dc5bfb7/patches/README.md) | `6e74a9f8338ebf2cbecf50507a1f8bac2bf033c7` | 12; 21 |
| C05 | [L: LICENSE](https://github.com/microsoft/Windows-driver-samples/blob/2ee527bfeb0aeb6be11f0a8b6dce4011b358ce89/LICENSE) | `6ef3ee38d1ce61958787dda3b8c669627b248080` | §3 |
| C06 | [B: driver/core.hpp](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/core.hpp) | `d3c59101aa711260be6eeefafaa719538af353a2` | 4–41; 48–60 |
| C06 | [B: driver/adapter.cpp](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/adapter.cpp) | `426ad4e96fb837ed8e2ad8a848337be68c6d005f` | 39–105 |
| C06 | [B: driver/stream.cpp](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/driver/stream.cpp) | `a28114668d5041d287142841ce4dd7802f2472a6` | 2; 84–92 |
| C06 | [B: LICENSE](https://github.com/n3dypop/cableloom/blob/58f72a6abc0aec3672561c4c81c6618344f64643/LICENSE) | `650dbce7cf43c7e101b0407e46eb066ab9df1a5f` | MIT |
| C07 | [V: Source/Main/minwavertstream.cpp](https://github.com/VirtualDrivers/Virtual-Audio-Driver/blob/bb34fba15faf569a6ae9bdea360bc1cf4821354e/Source/Main/minwavertstream.cpp) | `a71aef30b5ac889fe33b0979c571b8f944f9caf8` | 1392–1455; 1507 |
| C08 | [R: SynchronousAudioRouter/wavert.cpp](https://github.com/eiz/SynchronousAudioRouter/blob/494ed9a810a0a5bfbf25b62a34605628f635fe6a/SynchronousAudioRouter/wavert.cpp) | `d09e2f38ec63a5cfb79d0b60357387bca2aead3f` | 1–100 |
| C08 | [R: SarAsio/sarclient.cpp](https://github.com/eiz/SynchronousAudioRouter/blob/494ed9a810a0a5bfbf25b62a34605628f635fe6a/SarAsio/sarclient.cpp) | `6a4414ebb596b45d1261bc07216db29f713e56f1` | 1–15; 505; 549 |
| C09 | [S: Scream/minstream.cpp](https://github.com/duncanthrax/scream/blob/d789743c248b11d1df7e5ecc546b1bc60b90cd91/Scream/minstream.cpp) | `4c5197f81a970f3cb5fdd01fbc52436cea870579` | 151–155; 642–706 |
| C09 | [S: Scream/ivshmemsavedata.cpp](https://github.com/duncanthrax/scream/blob/d789743c248b11d1df7e5ecc546b1bc60b90cd91/Scream/ivshmemsavedata.cpp) | `e1112865babf5ee4557e203c68a5716d05bff018` | 22–83; 93–164 |
| C10 | [A: AudioMirror/MiniportWaveRTStream.cpp](https://github.com/JannesP/AudioMirror/blob/a9618d1ab4114e3e35e8e50ae804a4205315d1f2/AudioMirror/MiniportWaveRTStream.cpp) | `6fc4983b5496edc4823bbdfce39b159ffed708e0` | 1–35; 401–408; 1083–1086; 1244–1280 |
| C10 | [A: AudioMirror/RingBuffer.cpp](https://github.com/JannesP/AudioMirror/blob/a9618d1ab4114e3e35e8e50ae804a4205315d1f2/AudioMirror/RingBuffer.cpp) | `d1c99ce0f3fd685e9ae7b16051883d2b98be8666` | 109–150 |
| C10 | [A: LICENSE.md](https://github.com/JannesP/AudioMirror/blob/a9618d1ab4114e3e35e8e50ae804a4205315d1f2/LICENSE.md) | `bdb09dbe3336e3e704a0930cd236fa51b4289c01` | MIT |
| C11 | [D: Source/Main/minwavertstream.cpp](https://github.com/DeckX-Development/DeckX-Virtual-Audio-Driver/blob/22d6a01efb2071e635c781d7a751d41e6da87696/Source/Main/minwavertstream.cpp) | `3cce66fab358f3cb39a42ce6388cb4922d9d17f7` | 12–185; 1565–1624 |
| C11 | [D: LICENSE](https://github.com/DeckX-Development/DeckX-Virtual-Audio-Driver/blob/22d6a01efb2071e635c781d7a751d41e6da87696/LICENSE) | `adf74e903f4c9adb2d61a04f52506941fcb518ea` | MIT |
| C11 | [D: THIRD_PARTY_NOTICES.md](https://github.com/DeckX-Development/DeckX-Virtual-Audio-Driver/blob/22d6a01efb2071e635c781d7a751d41e6da87696/THIRD_PARTY_NOTICES.md) | `be0fa73a9bb4b2df3924fdacc6fbcab06f79343c` | 3–5; 31–32 |
| C12 | [W: README.md](https://github.com/HSpear/virtual-audio-wire/blob/8a83202ff5c9f26416773c1ac1a26786c7da5e80/README.md) | `7b4765398fa0c6413fd7d8c2b4fc458581e74523` | 14–30 |
| C12 | [W: Microsoft Virtual Audio Device Driver Sample/C++/simple/minwave.cpp](https://github.com/HSpear/virtual-audio-wire/blob/8a83202ff5c9f26416773c1ac1a26786c7da5e80/Microsoft%20Virtual%20Audio%20Device%20Driver%20Sample/C%2B%2B/simple/minwave.cpp) | `fed1e5c4c6b849abb9e5309dd427afeee1e683b5` | 3; 321–339 |
| C12 | [W: Microsoft Virtual Audio Device Driver Sample/license.rtf](https://github.com/HSpear/virtual-audio-wire/blob/8a83202ff5c9f26416773c1ac1a26786c7da5e80/Microsoft%20Virtual%20Audio%20Device%20Driver%20Sample/license.rtf) | `93a8878d8bc48065345764667016231daa724284` | 2; 17–22 |
| C13 | [T: README.md](https://github.com/Whitestagconcepts/SweetlyAudioDrivers/blob/bf5c11c035ca0e48452238fae969bca4d0961845/README.md) | `856165059c1ec8262df33f626420eaab8b827185` | 9–10 |
| C13 | [T: basewave.cpp](https://github.com/Whitestagconcepts/SweetlyAudioDrivers/blob/bf5c11c035ca0e48452238fae969bca4d0961845/basewave.cpp) | `0c3f25a866444fe2f737f16d48396634921829cc` | 1–125; 1215–1255 |
| C13 | [T: simple/minwave.cpp](https://github.com/Whitestagconcepts/SweetlyAudioDrivers/blob/bf5c11c035ca0e48452238fae969bca4d0961845/simple/minwave.cpp) | `d416abd813649c31e68b50b1285a18d78d155ca8` | 3; 11; 197 |
| C13 | [T: LICENSE](https://github.com/Whitestagconcepts/SweetlyAudioDrivers/blob/bf5c11c035ca0e48452238fae969bca4d0961845/LICENSE) | `e54f674ad30ea63e0a8d62e7a5a084dff780a776` | 1–5 |
| C14 | [K: drivers/micdeck-vad/driver/src/virtual_cable.cpp](https://github.com/3godzinyL/Virtual-Soundboard-Audio-Windows-Mixer/blob/4ec7e53c0ac37291187d92f3d75bf88af469895c/drivers/micdeck-vad/driver/src/virtual_cable.cpp) | `20430d3c208029dafab4a603b3ee2dc631bcb741` | 8–13; 45–90 |
| C14 | [K: drivers/micdeck-vad/docs/KNOWN_GAPS.md](https://github.com/3godzinyL/Virtual-Soundboard-Audio-Windows-Mixer/blob/4ec7e53c0ac37291187d92f3d75bf88af469895c/drivers/micdeck-vad/docs/KNOWN_GAPS.md) | `3ecfeb6483a542c0df68a4db52744b8121c7eba6` | 3–17 |
| C14 | [K: drivers/micdeck-vad/LICENSE.md](https://github.com/3godzinyL/Virtual-Soundboard-Audio-Windows-Mixer/blob/4ec7e53c0ac37291187d92f3d75bf88af469895c/drivers/micdeck-vad/LICENSE.md) | `e7356325f1755def1f7dc814946ab74d34504d61` | MIT |
| C15 | [U: README.md](https://github.com/tarekwasfy01/Virtual-Cables/blob/8a819c29971d30a73955178ac8a3aac00b1a5230/README.md) | `489a6eedb2416c5d9ed54f46b10e6bc82ead506d` | 4–9; 49–72; 96–117 |
| C15 | [U: src/internal/audio/ring.go](https://github.com/tarekwasfy01/Virtual-Cables/blob/8a819c29971d30a73955178ac8a3aac00b1a5230/src/internal/audio/ring.go) | `204b2c0a923dfb18873db98ad406416b95e57140` | 38–75 |
| C15 | [U: LICENSE.txt](https://github.com/tarekwasfy01/Virtual-Cables/blob/8a819c29971d30a73955178ac8a3aac00b1a5230/LICENSE.txt) | `682d4736b287a10aaf307376ae1b4a41eb1e9502` | BSD-2-Clause |

## Metadata/tree observations and access limitations / 메타데이터·트리 확인 및 접근 한계

- Non-truncated recursive trees inspected for Microsoft sample repository, C05–C10, C12–C15; C11 source tree inspected after repository move. C11 original owner Nactro-Development returned a redirect to repository ID 1365809268; numeric endpoint was unavailable through the connector. New owner DeckX-Development resolved successfully; pinned sources listed above. / 원래 주소 리다이렉트, 숫자 ID 경로 접근 불가, 새 주소 소스 확인.
- C05 root project-wide license not identified; nested driver submodule points to L and tools/truehdd has a separate license. Overlay file exists. Do not infer permission from public access. / 전체 라이선스 미확인.
- C12 metadata license null; bundled sample license.rtf checked, platform limitation explicitly present. C13 metadata MIT-0, root grant inspected, upstream Microsoft copyright retained but original rights unresolved. C14 MIT metadata and driver license inspected; C15 BSD-2-Clause metadata and root license inspected. / 메타데이터와 개별 원본 권리를 구분.
- C04 ICL Forge derivative was not directly retrieved; only official Microsoft ACX base is passed. / ICL 파생 미조회, 공식 기반 한정 통과.
- All previously consulted R001 material remains linked rather than copied. Source register lists targeted material retrieved in this stage; no claim of complete file-by-file license clearance. / 이전 조사자료 참조 유지, 파일별 전체 권리 검증 완료 주장 금지.
