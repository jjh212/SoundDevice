# STEP07 진단 빌드 성공 / INF 스탬핑 검사 정정 (2026-12-10)
[English](BURST_RESUME.md) | 한국어

원본 STEP07_BURST_20261210-231935_de2603c8.zip SHA256 11A805414ADCB740B2D2CACAF477892C70B7D8A3336439DC29D3AF0CE50B9449, manifest 17/17 크기/SHA256 일치. MSBuild 실제 성공 8.78초, 오류/경고 0/0. WDK DriverVer=12/10/2026,23.19.57.826 스탬핑 기록. 기존 검사에서 SYS 동일 또는 INF 해시 차이로 중단; 원인은 INF 자동 스탬핑 차이 유력하나 출력 SYS/INF가 ZIP에 없어 아직 직접 확인 불가. UpdateAttempted=false, Recovery=NOT_NEEDED, PCM 미실행. 기존 제품/진단 소스 및 최초 실행 스크립트 미변경.

[Resume_Burst_Diagnostic.ps1](Resume_Burst_Diagnostic.ps1)은 기존 빌드 결과 경로를 사용하고 원본 manifest 및 17개 원자료와 44개 소스 blob 검증, 링크·스탬핑 출력과 패키지 사본 대조, SYS가 기준과 다름/버전 리소스 확인, 원래 INF와 DriverVer 한 줄을 제외한 모든 행 동일 확인 및 정확한 스탬프 값 확인 후에만 서명·설치. 재컴파일 없음. 기존 출력 바이트 해시는 중단 때 미기록이므로 이번 최초 기록임을 명시. 이전 파일 신원 및 복구 절차 유지. 하나의 60초 진단 후 원래 성공 패키지 복구, 실제 Windows 재개/복구 미검증. 결함 수정 또는 독립 승인 아님. 원본 ZIP은 공개하지 않음.
