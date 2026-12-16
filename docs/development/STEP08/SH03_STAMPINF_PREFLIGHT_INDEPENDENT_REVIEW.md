# SH03 StampInf 사전검사 독립 검증 및 구현지시서

## 판정

현장 실행 `20261216-162500_bd836b53`는 `PREFLIGHT`에서 종료 코드 2, 완료 0/1로 중단됐다. 계획은 48 kHz float32 stereo, H=S=32 프레임, 정상 재생 30초 1회였다. 행은 `NOT_EXECUTED`다. P01은 미실행, P2 경계와 T01/T02는 미측정이다. 서명 및 설치 전 중단됐고 활성 복구 저널은 없었다. `RECOVERY=NOT_NEEDED`는 복구 절차의 현장 검증을 의미하지 않는다.

## 독립 확인

- 진단 제품 `738b55692537c565b2b4f29f31c242e8235dc2e9`의 제품 트리, 실제 반출 바이트의 무필터 Git blob과 SHA-256, 소스 목록을 대조했다. 62/62개가 일치했다. 체크아웃의 실행기 Git blob `5dcf241190c20ac961ff2620ab5ad653b1d2283e`와 실제 실행 파일의 SHA-256 `E06685B25184DF09EE015516B58EB8843CD138065C31A0ADDA0037D1B8316E75`도 기록과 일치했다.
- MSBuild 로그는 컴파일 및 링크 성공과 경고·오류 0건을 기록했다. 실행기의 `DriverBuildPerformed=false`는 빌더 호출이 패키지 검사를 끝내기 전에 예외로 반환된 결과다. 빌드 전체는 미완료다.
- 출력 및 패키지 SYS의 SHA-256은 모두 `D54283EB23496CD2975B2328D56DF018E7208CCBCCE3BC2ED8F58202E240389A`다. 양쪽 INF도 동일하며 SHA-256은 `F195177A480DD890291A96298C96DF959A35931ECF39FDAA8681B6E0A41D5D22`다. 빌더의 세 비교 중 이전 패키지 고정 INF 해시 `46B29E48239EDD58E189C3F82013521688729C062061137FA71394BC465B313D`와의 비교만 실패했다.
- 로그의 `stampinf.exe -d "*" -v "*"`는 새 `DriverVer = 12/16/2026,16.25.8.676`을 기록했다. 이전 고정 INF 값은 `12/16/2026,3.38.56.857`이다. 새 INF에서 이 한 줄만 메모리상 치환한 결과 이전 파일과 바이트 단위로 일치했다.
- Full 및 Review 분할 압축본의 `7z t`를 별도로 실행했고 각 SHA-256이 제출 목록과 일치했다. Full은 `1593A109665BAED76DB2C949FE1A4B6B9C8401B99606B55D72C07F6D00C3540F`, Review는 `F216F44C9A97D8E091C04BCDDC8BB8BC5C6991828354B8A0D83FD48F25EB890A`다. 위의 산출 INF/SYS 비교는 현장 빌드 트리에 보존된 파일을 사용했다.

## 구현지시

1. 빌더에서 진단 INF의 `DriverVer` 생성과 검증을 일치시켜라. 고정 스탬프를 사용한다면 고정 입력과 원본 바이트의 기대 해시를 명시하라. 빌드별 스탬프를 허용한다면 승인된 기준 INF와의 비교에서 `[Version]` 내 단일 `DriverVer`만 엄격히 예외 처리하고 실제 생성 INF의 원본 해시를 신원에 기록하라. 진단 버전과 기존 패키지의 PnP 선택 및 복구 영향도 확인하라.
2. 출력과 패키지의 SYS/INF 원본 바이트 동일성, 서명·카탈로그 검증, 실제 설치 파일 신원과 기존 복구 패키지의 고정 해시를 유지하라. 고정 소스 반출과 PCM ABI, 48 kHz/32f/30초 단일 조건을 보존하라.
3. 서명 전 독립 검증이 가능하도록 실패 시 기대·실제 해시, `DriverVer`, 컴파일·패키지 검증 단계별 결과를 보존하라. 새 빌드 통과 사례와 예상 밖 INF 변경 거부 사례, 출력·패키지 불일치 거부 사례를 제출하라.
4. 원격 작업 브랜치에 수정과 증거를 커밋하고, 고정 실행기 SHA·blob·승인 요청 명령을 검증자에게 인계하라. 현장 재실행은 해당 수정본의 독립 검토 이후 진행한다.

## English summary

Run `20261216-162500_bd836b53` stopped before signing and installation. All 62 exported product blobs matched. MSBuild compiled and linked with zero warnings and errors. The output and package copies matched byte-for-byte. The only difference from the pinned baseline INF was the dynamically stamped `DriverVer`. Both transfer archives passed independent integrity checks. P01 and the delivery boundary were not exercised. Align the candidate INF version policy and validation, retain byte-level integrity and the existing signer/catalog and recovery checks, provide positive and rejection evidence, and submit a pinned runner for independent review before a field rerun.
