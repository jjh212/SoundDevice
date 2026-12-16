# STEP 08 A06 원격 근거 사전검토

## 판정

A06 실행기 `9e3437d6efc12dc36281c6a885e4b274bf01efd9`, blob `bb17e0692e7899ac0fba12d80c41d012566b7687`의 독립 검토에서 사용자 로컬 보관 의존을 확인했다. 해당 실행기로 현장 설치와 재생을 승인하기 전 입력과 증거를 원격 Git에 고정해야 한다. 적응형 로직 3단계와 새 동작의 4단계 검증 순서는 유지한다.

- `Check-Inputs`에 지정된 SYS/INF/CAT, ASIO DLL, 관찰기와 복구 시험기는 고정 해시로 비교한다. 실행기의 경로는 특정 머신의 `D:\SoundDeviceLab`과 사용자 다운로드 폴더를 전제로 한다. 깨끗한 시험 환경에서 원격 근거로 입력을 가져오는 경로가 제출되지 않았다. [실행기 입력 검증 및 경로](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L241) · [고정 입력 경로](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L533)
- `Archive-Field`는 Full/Review 분할 압축, SHA-256, 검사 로그를 만들고 현장 경로를 출력한다. 원격에서 검증할 증거의 커밋·릴리스 자산 또는 승인된 비공개 Git LFS 참조가 연결되지 않았다. [증거 보존 경로](https://github.com/jjh212/SoundDevice/blob/9e3437d6efc12dc36281c6a885e4b274bf01efd9/docs/development/STEP08/Invoke_STEP08_A06_Field.ps1#L514)

## 구현지시

1. 승인 원격 Git에서 고정 리비전의 입력 목록을 가져오고 대상 시험 호스트의 임시 작업경로에 필요한 파일만 준비한다. 공개와 비공개 입력의 접근 권한, 버전, 원본 해시를 유지한다. 기존 승인된 격리 시험 호스트의 인증서·하드웨어·복구 자료를 사용하는 경계는 보존한다.
2. 실행 상태, 판정에 필요한 로그·매니페스트·해시를 원격 Git에 등록하고 검증자가 같은 커밋으로 조회할 수 있게 한다. 대용량 및 비공개 증거에는 승인된 비공개 원격 자산과 고정 해시를 연결한다. 사용자에게 로컬 입력 준비나 압축본 전송 작업을 넘기지 않는다.
3. 수정본의 고정 Git 명령, 깨끗한 입력 준비의 검증 결과와 원격 증거 등록 경로를 제출한다. 완료한 구현은 검증자 채팅에 인계한다. 기존 32f 합격 조건의 재시험을 추가하지 않는다.

[3단계 설계 및 A06 제출 기록](https://github.com/jjh212/SoundDevice/blob/0d0e7aff65a1985f9281af9372a9c9dcab66445b/docs/development/STEP08/STEP08_A06_FIELD_PREPARATION_KO.md) · [사용자 확정 원격 관리 원칙](https://github.com/jjh212/SoundDevice/blob/b14b5b61d559e9c1099f50a7e0718ecfb14903a0/docs/development/STEP08/ADAPTIVE_SUPPLY_VARIABLE_BASELINE_KO.md)
