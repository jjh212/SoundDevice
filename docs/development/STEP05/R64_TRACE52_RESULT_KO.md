# R6.4 결과 — PCM PASS, 시스템 추적 분석 HOLD
[English](R64_TRACE52_RESULT.md)

R64 runner d81da8e9dcf83e51cdc0e01bd54599990e5e87da; R5.2 driver 7b933bdb447f37055ef82d9d49b01ed0c0976ecb; R6.3 tester 517c6722aa15cd9c2731ca085bd98c90263e6b01. ZIP SHA256 E4CA7B1B5D0B2F26C005BF5A6DC71B61A6DAE6339CEA1EB94C37C8ABE3719D68; manifest SHA256 28e239a13472f13ea420fa60487ce0c9ad608f8896283f884e77d5fb9475860f; 61/61 verified.
52 frames, 48k PCM16 stereo, NORMAL, worker0, 10s. P2 raw 9232 records, 480000 synthetic frames and 64 zero tail exact; field P1/P2 gate PASS, all error counters zero, P1 ETL not independently decoded. Driver/tester reuse, no builds/signing, original file/live endpoint recovery reported.
Effective Hz 47985.8430624; drift 2.94966666667ms; phase p-p 6.45276666667ms; jitter P99/max .511666666667/.963466666667ms; >2T 0. T01 P50/P99/max 2.0093/2.6513/3.1035ms; T12 .0694/.506/.7426ms; T02 2.1011/2.8164/3.4152ms. T12 >.3ms 19.9523%. T01/T02 signal-frame weighted, T12 all records, higher percentile. B54 4409, B55 1508/91.1931ms, B56 106/93.9754ms, B58 2292.
System trace CPU_Power.etl reported 784334848 bytes SHA256 D003CB22628CEC5D05CFD6E63DAA49225DB6DDE0E6D38868FD0BBCFEFC46CAB7. WPR status loss0 before stop, save success, xperf tracestats and cswitch exit0. Raw system ETL and exports not supplied, final coverage/loss/alignment unverified. QPC first bracket 53812990801, last 53916435228, freq 10000000. No causal conclusion, no product changes.

기존 PCM 원자료 검사 완료. 시스템 추적은 현장 생성 확인에 한정. TraceStats.txt와 ContextSwitch.txt를 개인정보 검토 후 확보하여 분석 가능성을 판단한다. 748MiB ETL 전체 전송 또는 재시험은 현 단계에서 요구하지 않는다. 집계 자료만으로 패킷별 Ready→Running 또는 C-state 인과를 확정하지 않는다. WPR 계측 부하 가능성 및 통합 승인 미완.
