# 일반 A06-03 원래 드라이버 복구 독립 판정

실행 `A06-03_20261216-195417_650f8656`. **복구 PASS / RECOVERED.** 복구 전용 승인 경로에서 후보 엔드포인트 주기 조회가 성공했다(기본 100,000·최소 5,215, 단위 100ns). 이후 D3는 `Devices=1, Online=1, Active=0, Running=0, LastGeneration=0, Revoked=0`이었다. 기존 SYS·INF·CAT 바인딩 및 기본 출력 역할·포맷의 원복을 확인했다. 합성 PCM은 P1/P2 144,072프레임 전량 일치, 정상 terminal, 복구 검사 PASS다. 활성 복구 저널은 해제됐다.

사용자가 실행한 복구본을 같은 RunId의 새 경로에 게시했고 Full 1분할 및 부속 3파일을 원격에서 독립 재해시했다. Full 1,288,312바이트와 SHA-256 `CC16071160EB0948B79B46C6A8079654A139FD4BB2D15953FA76A83F54B8D90F`가 영수증과 일치한다. 같은 해시의 Full에서 원복 전 주기·D3와 최종 바인딩을 확인했다. [복구 Full 및 영수증](https://github.com/jjh212/SoundDevice-Evidence/tree/b2e3edcda507015d986a7f5914d9c3b6e6ac2e77/step08/a06-03/results/A06-03_20261216-195417_650f8656/440b8c3d1a9cd7b5)

복구 후 실제 앱 라우팅 및 독점 우선권 확인은 대기다. 후보 A06-03의 실제 ASIO 30초 공급, H/S와 P01은 미측정이다. 기존 시험의 APP 대기 중 유휴 전환 관문 검토가 남아 있으며, 복구 PASS는 새 현장 재생 승인에 적용되지 않는다. [복구 승인](https://github.com/jjh212/SoundDevice/blob/0d8b61ba8fe9b731b0a16d9b8b425ad272656a66/docs/development/STEP08/STEP08_A06_03_RECOVERY_ONLY_PERIOD_APPROVAL_KO.md)

## English summary

Ordinary A06-03 recovery is complete. The original driver binding, default output roles and format were restored; all 144,072 recovery PCM frames matched and the active recovery journal cleared. The private remote bundle was independently checked. Candidate ASIO playback and post-recovery application routing and priority remain open.
