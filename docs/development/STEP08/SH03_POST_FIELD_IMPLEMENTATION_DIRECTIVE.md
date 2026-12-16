# SH03 검증 완료 후 STEP 08 구현지시서

## 인계 기준

SH03의 48 kHz float32 stereo, H=S=32f, 30초 단일 조건에서 독립 P01과 기본 기능 복구가 통과했다. P2 전달 경계 진단을 종료한다. SH03 결과로 공급 정책을 수정하거나 동일 현장 조건을 다시 실행하지 않는다. 제품 목적은 Windows PCM의 정확하고 안정적인 취득 및 Sound Engine·Sound Processor에 대한 무손실·저지연 공급이다. [SH03 독립 검증 결과](https://github.com/jjh212/SoundDevice/blob/3ae634dc391defd69f742268859d2976c42772a4/docs/development/STEP08/SH03_FIELD_48000_32_INDEPENDENT_REVIEW.md)

## 구현자 작업

1. STEP 08 통합 후보 준비부터 진행한다. 승인된 모드별 성공 소스와 패키지, 재사용할 검증 증거를 고정 SHA로 연결한다. SH03 계측의 진단용 코드는 별도 근거로 보존하고, 일반 제품 후보의 소스 변경 범위와 공개 PCM 계약·ABI·기존 공급 정책 보존 여부를 기록한다.
2. A06-03~06의 기존 증거와 남은 검증을 대조한다. ASIO 실제 재생, 양방향 선점 유지, 후발 요청 거부와 해제 후 새 epoch 공급, 일반 빌드 런타임을 추적한다. STEP 08의 잔여 앱·라우팅·포맷 전환 검증에 복구 후 실제 앱 라우팅과 독점 우선순위를 포함한다. 기존 증거로 입증된 범위는 재사용하고 통합 변경이 영향을 주는 범위에 필요한 실측만 식별한다.
3. ASIO, WASAPI 독점, 앱 공유, Windows 공유 모두 48 kHz 최소 32f, 주파수별 비례 증감, S=H를 적용한다. 완료된 시험과 승인 결과를 계승한다. 기존 68f는 개발 이력으로 보존한다.
4. 실제 통합 후보가 준비되면 소스와 SYS·DLL 신원, 빌드·테스트 결과, 재사용 근거와 남은 승인 항목을 원격 작업 브랜치에 커밋한다. 구현 완료 후 고정 GitHub 링크와 함께 검증자 채팅으로 검증요청서를 자동 발송한다. STEP 09 패키징은 STEP 08의 통합 판정 이후 진행한다. [현행 개발 일정표](https://github.com/jjh212/SoundDevice/blob/main/docs/E02_DEVELOPMENT_SCHEDULE_KO.md)

## English handoff

SH03 diagnosis is complete. The single 48 kHz/32-frame field condition passed P01 and functional rollback. Proceed with STEP 08 integration preparation and the remaining A06 and compatibility checks. Route and exclusive-priority recovery remain open. ASIO, WASAPI exclusive, app shared and Windows shared use a 32-frame minimum at 48 kHz, proportional scaling with sample rate, and S=H. Carry forward completed tests and approvals. Pin the integration source and binary identities, record the verification evidence on the remote branch, and send the fixed verification request when implementation is complete. STEP 09 follows STEP 08 integration disposition.
