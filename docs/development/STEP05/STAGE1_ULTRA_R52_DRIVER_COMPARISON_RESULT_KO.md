# STEP05·06·07 — U01 단일 driver 비교시험 결과 및 독립 검증 요청
[English](STAGE1_ULTRA_R52_DRIVER_COMPARISON_RESULT.md)

2026-12-11 KST. [승인](https://github.com/jjh212/SoundDevice/blob/6fd1216cac5eb0eae8d92c8e55df84ee43a01e96/docs/development/STEP05/STAGE1_ULTRA_R52_CAUSAL_ISOLATION_REVIEW_KO.md), [원인분리](STAGE1_ULTRA_R52_CAUSAL_ISOLATION_KO.md). A52 60초 1회 소진. PCM 전체 PASS, 연속성 FAIL, 통합 HOLD. 추가 실행/수정 없음.

## 신원 및 자체검수
ZIP STEP07_U01_A52_Comparison_20261211-210627_4fe63837.zip, 31558852B, SHA256 1953B4F86F505B39E1A87132096DDF221A87B3268AD865749EF97C0D2CBDD5C9.
Runner b844f81a76ec5fddcb9dfa0103f2e19aba83aba3, blob e4e51811b67d863b3989e3dfd3e2ff073a590491, SHA256 493125191B5FE4D3322F82B43B3EED3852E88EF792E980ED050E8684EDFD7599.
Driver source 2c55c4da7c5d1da600f80c998bb9f4c9123b2fb7; SYS 50DC2071B6645C659411121F9A5C3F10EB71F889D9529766A3083FA4FDFD6CD5; INF AB4553CFE130966DF5B91F8838F5F42AF371AD420981C6217F0CC9507A26D599; CAT 5D6D297F2F872DE1A08710EF6E76647B9B8AE02E6814A647E93A4C7C5E32B661. Tester source f9db0a61f6a49137d9bf96bfddc85d07f9eae78e; EXE FF7E03962D1472B8CCDBD8F056F846550F83FD0EA71E04112FB1CEE087992041.

첨부 ZIP 직접 SHA256, 84/84 manifest bytes/hash 확인, manifest 외 추가 없음. 실제 SYS/INF/CAT/tester/runner 5/5 승인값 일치, runner Git blob 직접 재계산 일치. Parser0 Windows PS5.1.26100.10248, build/sign0, binary reuse true. 원본 driver/tester ZIP 검증 및 manifest1014/83, source map44/44는 현장 provenance 기록; 복사된 원본 build/status/manifest/source map 각 SHA 직접 대조 일치. 원본 두 ZIP 전체를 별도로 읽은 것은 아님. 서명/catalog/trust 및 install/restore는 현장 보고, 원본 driver file/live endpoint 복구 확인 보고(loaded-memory attestation 아님). 단일 실행 승인 marker 포함. P1 ETL 독립 decode 미수행. 대용량 raw는 사용자 제출본 보존, Git에 미게시.

## 실측
| Metric | R6.2 NORMAL | Pre-U01 original | U01 failure 1 | U01 failure 2 | Pre-U01 driver + U01 tester |
|---|---:|---:|---:|---:|---:|
| Full 60s PCM | yes | yes | no | no | yes |
| Exact frames | 2880072 | full | 1839240 | 1916980 | 2880072 |
| T01 P50/P99/max ms | 2.0375/2.6525/3.4762 | 2.0378/2.7099/3.3464 | unavailable | unavailable | 1.9937/2.6625/3.5129 |
| T12 P50/P99/max ms | .0355/.4503/.7576 | .0400/.5139/.7426 | unavailable | unavailable | .0884/.4629/.7514 |
| T02 P50/P99/max ms | 2.0832/2.7738/3.5080 | 2.0896/2.7988/3.3840 | unavailable | unavailable | 2.1202/2.8311/3.6198 |
| Jitter P99/max ms | .4858667/.9528667 | .482267/1.107267 | .4763667/1.0206667 | .4636667/1.2487667 | .4756667/1.2684667 |
| Absolute ppm | 9.2436875 | 14.752315 | 24.1303613 | 19.9798663 | 3.4234215 |
| Phase P-P ms | 4.0192667 | 5.976333 | 3.5903667 | 6.1958667 | 4.2368333 |
| >2T | 0 | 1 | 0 | 1 | 2 |
| B11 late | 0 | 0 | 1 | 1 | 0 |
| Process CPU one core % | 2.9893 | 5.771 | unavailable here | 10.7191 | 7.9540 |

R6.2/직전 원본/최초 실패는 이전 보고서 수치; 재시험/비교는 제출 자료. 실패 prefix와 60초 전체 수치의 비교는 제한적. A52 48k16 stereo exclusive/event NORMAL7 credits, requested10833HNS, minimum10204, declared10000. 21:06:54.644~21:07:56.069 KST 시험 실행. P1/P2 현장 55386 records/2880072 frames 전수 일치, 오류0, execution_ok1, ETW lost/malformed0. P2.bin 17280432B=55386×312, seed2762450592 및 기존 synthetic token 수식으로 2880000 signal+72 zero tail 직접 전수 대조 오류0. P2 header/observation 주요 필드(version/header/session/seq/first_frame/P1/P2 QPC/freq/packet/flags/frames/payload/rate/channels/bit depth/align/encoding/mask/reserved0)55386/55386 일치. Terminal104B 직접 decode state5/reason3, accepted=published55386/2880072, first_missing Unknown, missing0, pending/inflight0, terminal QPC307235891873, fault packet Unknown. Boundary events43932, malformed/lost0, B11/B13/B53=0. B54=21560, B55=7887/518.3959ms repaid, B56=594/518.5162ms added, B57=54/last lead .26ms, B58=13815. B56-B55 누적 최대3.3277ms/최종.1203ms, reconstructed debt not independent internal state attestation.

Clock interval55383, signal span2879916 frames/59998.4554ms, nominal59998.25ms, drift+.2054ms, effective47999.8356758Hz, min/max gap .7568/2.3518ms. P1 raw observation adjacent gap >2T: packet9819→9820 2.1700ms (10.6365246s from first P1), packet21141→21142 2.3518ms (22.9037532s); 전체 PCM 손실 없음. R6.2 목표 초과 T01 P99/max, T12 P50/P99, T02 P50/P99/max, max jitter, phase, continuity. R2 초과 max jitter, continuity. CPU Resources 첫/끝 차분 단일코어7.9540%, peak WS31485952B, max private22323200B, kernel-only 아님.

## 원인분리 결론
동일 U01 tester에서 이전 signed driver 전체 교체 후 60초 완료, late0. 관측 startup 제외 generation i pre-ReleaseBuffer→P1(i-1) minimum margin .2325ms vs 동일 U01 재시험 .0471ms(실패 generation .0464ms), median .9387 vs .7554ms, QPC 10MHz. 실제 callback 등록/ReleaseBuffer return 지연은 별도 관측 아님. 경합 여유 개선을 지지하나 단일 비통제 실행이며 classifier 특정 줄/스케줄러/부하 인과 확정 금지. 이전 driver도 2T 초과 및 성능 미달; 채택 아님. 우선 U01 StreamEngine cached classifier 변경 및 동일 48k16/52 실시간 경로 대조, 기존 40표현/32매핑과 보호계약 유지; 추가 구현/실험은 검증 승인 필요. 
Preflight/BeforeA/AfterA 각 Chrome18, WebView2 6, audiodg1, Explorer1. 사용자 usage note 미입력, 실제 재생/외부 출력 경로 미보고. 일반 실사용 허용, 무부하/통제부하/게임 실증 주장 금지.

## 결과 상태
Exit0은 수집 완료(COLLECTED_REVIEW_PENDING), PCM tester exit1은 clock continuity 미달, Normal0/1, 53 out-of-scope HOLD, 보완0초, C06 및 Stage2/3 미실행. 전체 HOLD, EOS/in-flight/C08/C09/과거 raw HOLD. 제품/시험기/실행기 추가 수정 없음. 승인 소진; 검증자 독립 검토 및 다음 조치 판단 요청. 사용자 추가 현장 작업 없음.
