# STEP04 — R20 재확인 및 초기 pre-roll 세대 연결 수정

## 기준점 (2026-12-10)
기존 E02 설치 해시 E5472F21F5A63EA9BD93970C8EA8CB71CE159B7931CC0B2931D1CEA4945D037C 일치. 원본 R20 (72 frames, 48 kHz, PCM16 stereo) 재실행 10초×3 + 60초×1 PASS, 4,320,000/4,320,000 frames. 60초 T01 P50 3.0372 ms, P99 3.4688 ms, MAX 3.8761 ms; 지터 P99 0.5430 ms. 설계자 콘솔 전사 기준이며 재시험 원본 ETL은 독립 검증 전이다.

## Field 07 최초 실패
ZIP SHA256 DF70B43615C428651104B72AF0FAC3DA1C8A853E6231D78921E395DD88737BCB. Boundary.csv 6개 이벤트: 첫 제출 raw packet=1/current=0/next=0/running=0/flags=0/288 bytes; RUN 진입 후 두 번째 raw packet=1/current=0/next=0/running=1, branch 13 (slot already valid), P1=0/P2=0, ETW loss=0/malformed=0. 기존 driver 복구 완료. 실패 원인은 최초 두 raw 번호를 동일 세대로 분류한 전달부 조건이다. 두 제출에 대한 실제 취득 payload 일치는 수정 후 기존 P0/P1/P2 gate로 검증해야 한다.

## 변경
제품 fd9ecd00092068198b46a0dbe24d867d2d7d2129. 직전 c2bf59690ca9f57a3abbeb0d292d126b73c0c5fc 대비 PcmDelivery.cpp 한 파일만 변경, 43/44 동일. 최초 RUN 이전 full packet raw=1/current=next=0, 빈 두 슬롯, 정상 sourceStatus 조건에서만 취득 세대 0으로 등록하고 다음 RUN 제출은 기존 raw=1 세대로 등록. E02 실제 링 인덱스/취득 주기, 보호 및 오류 gate, ABI, 명칭 및 검사 기준 변경 없음. TRACE branch 3은 초기 예외 등록을 나타낸다. 임의 무음 삽입/삭제 및 중복 허용 없음. 초기 세대 해석은 관측을 근거로 한 수정 가설이며 실제 공급 성공 판정이 아니다.

## 실행
이전 검증된 드라이버 빌드 캐시와 기존 두 user EXE 재사용. 이전 manifest 및 해시 검증, 제품 트리 정확한 단일 driver blob 변경 검증. 기존 1ms 설정, 72 frames, 기존 설치/서명/복구 gate 유지. Field 모드 단일 증분 빌드 및 시험; 전체 빌드 및 user EXE 재컴파일 금지. STEP04 HOLD / STEP05 미승인, 실제 결과 확보 후 독립 검증.
