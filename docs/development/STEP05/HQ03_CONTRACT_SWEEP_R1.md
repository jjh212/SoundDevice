# HQ03-R1 — C2059 correction and restart
[한국어](HQ03_CONTRACT_SWEEP_R1_KO.md)

Field failure 2026-12-11: STEP07_HQ03_ContractSweep_20261211-153648_51ff231a.zip SHA256 E2D6DA329D5B6FD8B43BF9FD03DEE845F49721E478B4D2F562ECA61BBC639732, 554232 bytes, manifest 36/36 matched. 2ms Device.cpp(42,2) C2059: missing closing brace in RAW initializer, shared by seven variants. Tester built, driver build/sign 0, tests0/8, UpdateAttempted=false, Recovery=NOT_NEEDED. Original product and 1ms signed package untouched. Do not execute failed runner fb57ed9bfd50b2bd204a083b30025693e562d4f5.
Fix: replace only three numeric literals 10000 inside successful 1ms declaration block. Full source comparison of all seven variants to baseline verifies no other differences. Baseline comment retained; actual declaration and table identify variant. Same tester and gates. Actual WDK build not performed. Clone successful HQ02-B cache, not failed cache. Same 4800 frames, 60s each, 1/2/4/8/16/32/64/100ms. Preserve signing/recovery gates.

|ms|HNS|Source SHA|Device.cpp blob|
|---:|---:|---|---|
|2|20000|c7a284f4ee8a02df821ac374c7eb40dd65f5144f|df2dd4260dc91424b71f11182d5f709030e3eeed|
|4|40000|0491af7f408bc46648edb600b617e2d0c42ed959|6a927561229cadca360cf7bd74d17e813528505f|
|8|80000|a8752bf841b1ea2a73bf97a5cd1ab82b3627f534|2259a3ca9582caad23108e1989a4f99f3529c9c9|
|16|160000|84a771104301b6a5e18386771dacbf6c69eb4058|d0ee39ea10d643b5b0f35f4faa99d5bd8c399d39|
|32|320000|9b410eda0b2dec4e2600ab8b3f05c4fc481a7d2e|fe0947219e589b911a47350b222d05b570458710|
|64|640000|e1c6db09371da7c4802d57d7b06a0b9c9b1e141b|c4bfb18e4587722b751c6b8db4ecb3fdbc4a4a55|
|100|1000000|bc77c8bc93eca377694f799fbfc784cc09c42254|ef95a564fc1cb4403800f9c603e7c3b702f97b4e|

Supersedes candidate SHAs in [prior plan](HQ03_CONTRACT_SWEEP.md). FIX/PCM/clock/ABI unchanged. No quality measurements or product approval.