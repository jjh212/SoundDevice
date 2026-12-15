# ASIO A04 — S=H functional regression verification and 30-second real-use load preparation
[한국어](A04_SH_REGRESSION_RESULT_KO.md)

2026-12-15 KST · Implementer · [Directive](A04_SH_DIRECT_SUPPLY_DIRECTIVE.md) · [Direct field result](A04_SH30_RESULT.md).

Normal functional sessions 10/10, API checks 369/369, expected-fault/recovery 4/4, IPC 7/7 PASS. Frozen direct DLL, no product rebuild. Submitted archive independently SHA256 verified, libarchive extraction of 153 files/50565542B, manifest 152/152 size/hash verified. Actual held product sources 15/15 and test sources 7/7 match field identities; runner digest verified. Binary identities field-reported, not separately supplied; pre/post DLL hash identical in field record. Windows10.0.26300.0, 14:34:11.8707875–14:34:59.0239382 KST; configure/build/lifecycle/boundary/IPC exit0; existing C4324 warnings, no errors, temporary registration cleanup reported.

Normal sessions total 20.09262 seconds, about two seconds each, actual PCM32LE type18 with 16/24/32-bit left-aligned fixture, not separate 16/24 ASIO sample-type negotiation. 2,972,356 frames and 15,071 single-span records. Both raw streams independently compared byte-for-byte with NumPy-generated fixture; generation/seq/epoch/first_frame/H=S/exact/proof/QPC/span offset0/flags0 verified, normal terminal and read-only data mapping reported. P0 deterministic fixture and metadata, no separate raw. Same object epochs1..9, recreated COM object epoch1, restart same buffers and rate changes. Short functional tests, not 30/180s performance tests. Driver reset request/general hosts/actual apps remain open.
| Session | rate | H=S | epoch | exact frames | records |
|---|---:|---:|---:|---:|---:|
|01 start|48000|64|1|96576|1509|
|02 restart same buffers|48000|64|2|96128|1502|
|03 rate change|44100|59|3|88854|1506|
|04 rate change|88200|118|4|176882|1499|
|05 rate change|96000|128|5|193024|1508|
|06 rate change|176400|235|6|354850|1510|
|07 rate change|192000|256|7|384512|1502|
|08 rate change|352800|470|8|710170|1511|
|09 rate change|384000|512|9|774656|1513|
|10 recreate COM object|48000|64|1|96704|1511|
| Total ||||2972356|15071|

Partial write, duplicate, offlane expected faults: exact valid prefixes 128/256/128 frames, intended abnormal terminal/child1/driver_fault1. Recovery 4224f/33 records independently exact, stop0/child0/normal1, 4/4. IPC 7/7 oldhello/disconnect/badack/noack/drain/exit/recover. Actual old magic/control2 hello rejected at hello stage opened0, nonce0, handle61→61. Disconnect/badack/noack opened0 and handle61→61. Drain/recover each 128f single record, normal0/1 respectively. TransportTest independent IPC fixture, not comprehensive DLL cross-account/remote ACL proof.

Remaining: Run_ASIO_A04_SH_Load30.ps1 verifies frozen direct DLL/Host/Consumer and 15 sources, single 48k H=S64 30-second measurement, no rebuild. Preserve earlier unconfirmed load record. Designer starts normal foobar DSD512 playback on separate physical DAC before execution, no synchronized timing. Before/after foobar* and browser process snapshots, separate declared load from actual DAC-format evidence. Verify DLL hash after run, preserve temporary COM registration/cleanup, full/review 400MiB native 7z and hashes. Static adaptation and digest checked; Windows parser/execution unverified. After load evidence, consolidate for independent review. No new 32 exploration or repeat of successful evidence. C03/WASAPI unchanged, A05 only after independent A04 approval. Raw/restricted sources private.
| Artifact | SHA256 |
|---|---|
|Full archive (6445101 B)|69988e6116acf681adc55502ae81c072b31c44d09b884b5cf63b15b9635511ee|
|Regression runner|0e8f9215aa5224f61840ec36123f9bbdf104875caea316b194e2365ff804fe70|
|Frozen direct DLL (field report)|23fdb11f468f937f2de5b7925feb964be2b3ead22d9ca35c8bb9ea9171a34073|
|LifecycleHost.exe (field report)|dcf86bdb13a498606af07992784bd896a8c84ecec986bfac14709837e41f2d04|
|FormatConsumer.exe (field report)|f4327b7172a5bf484c363918656df275734f23bacb2ef2cd5fdf69bbcd44eaf5|
|BoundaryTest.exe (field report)|4037fef0f26eb072c43c795642ae6c9d1aacce9e31cd923129c409c26fc9097d|
|ConsumerTest.exe (field report)|c5335ea8bded666755015f6fa41344b571b8e1dfc4cf9d6f49e04a156f9090eb|
|TransportTest.exe (field report)|e3af6360fb7177938b2d7f4912582d34321b5b37b76f79314c1cbde8139a6c7b|
|Run_ASIO_A04_SH_Load30.ps1|505f170426fa85150fdae4b2320d86178d3f50fa9ef97cb8e825d6132ba7c20b|
