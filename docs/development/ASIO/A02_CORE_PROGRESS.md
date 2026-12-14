# ASIO A02 — SDK-independent acquisition core and official SDK acquisition status
[한국어](A02_CORE_PROGRESS_KO.md)

2026-12-14 KST · Implementer · A02 in progress, not complete.
[Approved directive](A02.md), baseline 8727e3446ca24fce7954ce1f9e2c877643cfd104, codex/asio-development.
D1 Proprietary, D2 separate ASIO architecture, D3 retain first active source. Existing successful WASAPI source/SYS/ABI v1 unchanged.

## SDK acquisition and rights
Official announcement https://forums.steinberg.net/t/asio-2-3-5-sdk-released/1048398 (2026-12-10) confirms 2.3.5 and updated agreement/guidelines. On 2026-12-14 https://www.steinberg.net/en/company/developers.html and https://www.steinberg.net/developers/ returned JS-required pages, https://www.steinberg.net/asiosdk and https://sdk.steinberg.net inaccessible; legacy o.steinberg.net redirected to product downloads. Execution container also failed official domain DNS resolution. Official ZIP/latest agreement/guidelines/SHA256 not obtained. No mirror substitution. [Official FAQ](https://forums.steinberg.net/t/asio-sdk-proprietary-licensing-faq/1044024) 01.2–01.7, 02.1, 03.3, 04: legal name/Individual Developer, royalty-free, signed agreement PDF to sdklicenseagreements@steinberg.de, internal development/testing allowed while processing, both signatures before external distribution, current agreement/guidelines prevail. No SDK import/use before actual package and rights verified. No executed agreement, application, payment or external distribution. ASIO is a registered trademark of Steinberg Media Technologies GmbH.

One essential designer action: obtain official 2.3.5 SDK and agreement/guidelines from developer page. Keep original locally; provide ZIP filename/hash and necessary agreement/guideline details within permitted sharing scope. Do not upload personal agreement data or restricted SDK original to public GitHub. For individual application use official agreement, legal name, Individual Developer, address/technical contact and signed PDF submission (no invented old form). Do not resubmit if already submitted. Windows PowerShell SHA256: Get-FileHash -Algorithm SHA256 -LiteralPath <downloaded ZIP path>. After rights confirmed, do not stop internal development solely awaiting countersignature.

## Actual implementation
product/asio/CaptureCore.h: original SDK- and Windows-API-independent PCM32LE P1 core. Two-half ticket(epoch/generation/index) issuance and explicit completion ownership input. Actual completion is future SDK adapter responsibility; callback invocation/return not assumed completion. Stereo planar byte gather into interleaved; QPC/firstFrame/generation/proof; preallocated 16-slot SPSC ring, max 4096f internal capacity (not host support claim). Serialized producer lane; control requires quiescence; concurrent callback adapter and actual multithreaded tests not implemented. Latched order/generation/size/clock/full/incomplete fault; no overwrite/fabricated PCM, drain and new epoch. 68f rate mapping and rational tick computation without accumulated rounding. Actual QPC invocation/scheduler, COM/DLL registration, SDK queries/host negotiation/outputReady, cross-API ownership enforcement, P2 IPC/reblocking not implemented. Core::pop is internal consumption, not P2. Core receives host ownership proof from adapter; Proof enum itself is not real evidence.

## EXP-ASIO-A02-C01 Actual self-check
Hypothesis: synthetic data can verify capture core byte rearrangement and generation/order/full/stop contract without SDK. Linux x86_64 container, GCC 14.2.0, Clang 17.0.0, C++20. Stimulus fixed stereo byte pattern, synthetic QPC, 48kHz 128f, candidate 32/64/68/72/128f and eight rate mappings. No real-time ASIO environment/load. Source blobs CaptureCore.h 43a5e63d7e2c9619431805c021013725d385f159; CaptureCoreTest.cpp 2b1c07e8fef1b87e37b2809e774980cabb83a6bd; CMakeLists.txt bd52904f897be86d0bc0f6265a7da095ce568e69.
Reproduce from product/asio:
```sh
g++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -O2 CaptureCoreTest.cpp -o core-test
./core-test
clang++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -O1 -g -fsanitize=address,undefined CaptureCoreTest.cpp -o core-test-san
./core-test-san
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
ctest --test-dir build --output-on-failure
```
Actual: GCC and Clang ASan+UBSan exit 0, CTest 1/1. [Run record](../../../experiments/ASIO/A02/C01/core-test.txt). First 128f block both channels 1024B complete memcmp, prefill/terminal synthetic tokens, stale/duplicate/overwrite/reorder/size/clock/unfinished reject, full preserves 16 records (metadata), restart and 10,000-block ring reuse sequence/firstFrame/QPC, candidate frames/mapping/overflow checked. No complete PCM comparison over 10,000 blocks. No actual ASIO P0/P1/P2, latency or P01–P06. Expected errors exercise rejection; not real host failures. Windows build/registration/load/actual ownership unexecuted. No restricted code/SDK/audio/binary published. Not A02 completion or independent approval request. Continue with adapter and actual host test once SDK verified.
