# SH01-rc.2 — 독점 R3 재사용 및 공유 H32 8조건 실측 결과 독립 검수 요청
[English](SH01_RC2_H32_EXCLUSIVE_REUSE_RESULT.md) · [지시서](https://github.com/jjh212/SoundDevice/blob/c94d6b3669d04c9aa92578a82139fec60d0420e5/docs/development/STEP08/SH01_RC2_H32_EXCLUSIVE_REUSE_DIRECTIVE_KO.md) · [준비](SH01_RC2_H32_EXCLUSIVE_REUSE_PREPARATION_KO.md)
2026-12-16 KST · 구현자 · 20261216-022714_3cc53a90. **8/8 finalized, 7/8 정상 30초 PCM 일치, B11/B13/B31=0, P01 구현자 6 PASS/1 HOLD/1 FAIL.** 44.1/29 초기화 실패 지속, 88.2/59 종료 내부 부채1.8148ms. R3 공급중단 개선 증거 보존 권고, 최종 채택/승격 없음.

## 검수 및 복구
Fix01에서 rc.1 CAT 고정 SHA256 63자리 오기를 원래 64자리로 복구; 최초 실행 0/8, build/install 없음. 수정본 실제 parser runner/builder PASS, MSVC/WDK 빌드/기존 서명자/catalog membership/8 매핑 성공, 기존 sscanf C4996 경고1건. 제품 3bab03b503fd7594a49da7c5d745736a104d9a59. Full393015854B/Review9281721B 직접 SHA256 2/2, 실제 추출1178/1138 files 1261052158/49744037B, 공통1138/1138 및 8 manifest978/978 직접 해시/크기 일치, Complete receipt 계약/row/manifest 일치. P1 ETL G2 event2 TraceChunk104B 및 P2 96B Record+QPC 실제 전수 대조 314790 records/40129402 frames exact, event3 boundary204987 multiset CSV 일치. 44.1 no PCM. 나머지7 실제 float32 stereo, H=S. 실제 시계열에서 P1/P2 endpoint rate, >2T, short, jitter P99, drift, span 재계산 일치. B67/B68 실제 각1개 unique seq 확인, 종료/peak 직접 재계산. 소스 지도44개 중4 변경/40 동일 현장 기록, 제출된 변경4 파일 SHA256 직접 일치. 기존 보호 전체 소스 직접 비교 아님. SYS/INF/CAT 실물과 설치 복사본/receipt 직접 일치. rollback 실물 SYS/INF/CAT 기존 기준과 일치, 144072f 3초 기능 복구 PASS, min10204hns 복귀, journal 없음. 후보 property DECLARATION_MATCH, base/RAW/DEFAULT5000hns, actual min5215hns. 실제 복구 기능 성공과 route/priority 독립 검증 미완결 구분. T01/T02 미측정(P0 mixer correspondence 없음). T12 취득→소비 경계, 물리 DAC 지연 아님.

## 실제 성능
| Fs / H | P2 rate % | Peak / final internal debt ms | P1 / P2 >2T | P2 short | P2 jitter P99 ms | T12 P99 ms | Receiver / render CPU one-core % | P01 |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| 44100 / 29 | — | — | — | — | — | — | — | FAIL negotiation |
| 48000 / 32 | 100.000966 | 34.4505 / 0 | 497 / 1365 | 1625 | .787533 | .4424 | 8.19195 / 1.197667 | PASS |
| 88200 / 59 | 99.992576 | 16.0368 / 1.8148 | 541 / 1430 | 1783 | .791666 | .4426 | 9.22757 / 1.457996 | HOLD |
| 96000 / 64 | 100.000284 | 8.7143 / 0 | 494 / 1303 | 1583 | .786533 | .4419 | 9.64048 / 1.718397 | PASS |
| 176400 / 118 | 100.002183 | 9.5894 / 0 | 486 / 1120 | 1170 | .777266 | .4377 | 9.12298 / 1.510056 | PASS |
| 192000 / 128 | 99.997893 | 7.2575 / 0 | 518 / 1229 | 1284 | .785033 | .4390 | 8.81255 / 1.405963 | PASS |
| 352800 / 235 | 100.000819 | 12.9187 / 0 | 578 / 1373 | 1355 | .789300 | .4404 | 10.72920 / .885221 | PASS |
| 384000 / 256 | 100.000006 | 8.4108 / 0 | 561 / 1339 | 1328 | .788133 | .4389 | 10.83710 / 1.405955 | PASS |

7개 P2 endpoint span 합계209.9967645s. R3 실제 B63 관측7/7, B69 refill rearm119건, B70 unresolved0. B71은 샘플만. 기존 중단88.2/176.4/384k 모두 정상30초. 기존 rc.1과 동일 정상 관측4개(48/96/192/352.8) P1 >2T2959→2087(-29.47%), P2 >2T3495→5270(+50.79%). rc.2 전체7 P1/P2 >2T3675/9159. P2 짧은 간격 및 T12/CPU 증가; 경계별 개선과 회귀 구분. 기존 rc.1 trace 부채와 rc.2 실제 internal 직접값 동일 계측으로 간주하지 않음. 44.1 29f native mix float32 동일, MATCH_FORMAT=0, IsFormatSupported S_OK, min23 fundamental1 legal, InitializeSharedAudioStream0x88890016 지속. 원인 미확정. 88.2 실제 부채 잔존 HOLD; 나머지6 P01 정상 시간축 회복 PASS 권고(새 P03 합격수치 관문 없음). 공급 안정성 최종 채택은 별도. 단일 실측 인과/재현성 보장 없음. 기존 32 목표 유지, 추가 실험/수정/48·64 재시험/Golden 승격 없이 검증자 판정 대기. 비공개 PCM/raw 미게시.
| Artifact | SHA256 |
|---|---|
| Fix01 runner | 678022757323e47dd3f32568412af596ce320b1b5c1448d891cd7847fb7eab17 |
| Fix01 builder | 29734ba3b5802fe2025f74eea078e378cb57fa198ff2903efba9715efb90cfd2 |
| Signed SYS | 4d984456c2d9d7ab6be3cf48faa227d7d48207fb9d6b8d25d8c885d530103833 |
| INF | 5c1492c446e81af4d5aa0bc45e3ba335dc482949b8682643bd932305d4face8c |
| CAT | 6762f73807729330baa4c34729c7d50026f0586602857fb4a887ae96f05911ba |
| Tester EXE (field receipt) | 7fd863caecf3566b640a37697908b793c52865b81e9efb3f745daf6f3fa287ff |
| Full .001 | 285e8fec99ffb6f546bf37bf5b962d2ab2a45c468ace30894b5e13e7867885f6 |
| Review .001 | b07dfa324e2f83d4edc770d93a1d605b441e096dbb922cba547b2dcf18d3b465 |
| Derived CSV | 850a5c9918568d76ae451d446ededceb10a40c127ef7befaedb9f51ceedd0f6b |
