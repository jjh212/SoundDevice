# ASIO A02 — SDK 2.3.5 intake, rights review and acquisition adapter self-check
[한국어](A02_SDK_INTAKE_KO.md)

2026-12-14 KST · Implementer · A02 in progress. [Directive](A02.md), [prior core result](A02_CORE_PROGRESS.md), baseline 36c6d56fae0fc683dcb9ecb11efdf79f380e1838.

## SDK and rights
Designer supplied ASIO-SDK_2.3.5_2026-12-10.zip, SHA256 ef5c3d2d6ce0ee83adfd90dad9fc1c77a7e0e82e46218312ff610919503d8da6. ZIP 55 entries, unzip -t zero errors. changes.txt 2.3.5 and Dec 10 archive entries agree with official announcement. No comparison against official server hash. Keep original private; no GitHub upload.
- LICENSE.txt SHA256 74f4688684ca821b3e099a1fa91c55ab6fd832fe897d84a232645e81428c26be
- Steinberg ASIO Licensing Agreement.pdf SHA256 b46eac07115b060d12afc649e7415402a53cb2bddd5a3e6ce99ef36b2885b968
- Steinberg ASIO Usage Guidelines.pdf SHA256 cbda783ef0a591dad47c4503bf75618eec0debe0611715310c3e748e1203ad6f
- common/asio.h SHA256 5d058ea8ae41b34a2f30fe6e5efa036cda213873cf09d58cbc562882669cd8b2
- common/iasiodrv.h SHA256 8e8c9645c4ef1b9ecf85bb5f2740388de2de34244fbb7873d38be3676dd47f05

Included agreement heading 2.3.5 (2026-11-01), §2 SDK-based driver development/product distribution rights and SDK original/modified redistribution restrictions, §4 royalty-free, §9 effective on both signatures, page 8 submission sdklicenseagreements@steinberg.de. Included README FAQ 02.1 allows internal development/testing while processing; complete agreement before external distribution. Actual submission/signature status unconfirmed. Separate internal-development allowance from public distribution rights. Guidelines 2.3.5 §§1–4 and agreement §3 require trademark/official compatibility logo for web/docs/distribution, notice where format limits apply. Preserve DSDPCM name, track release/website/docs compliance separately. ASIO is a registered trademark of Steinberg Media Technologies GmbH. Public record only status/hashes, no SDK text/code/binaries. Keep own SDK-integrated source/executables internal pending contract/public scope verification. Compatibility of publicly buildable project and proprietary SDK distribution restriction remains OPEN.

## EXP-ASIO-A02-C02
Reviewed actual 2.3.5 header ASIOInt32, ASIOBufferInfo, ASIOSamples, ASIOTimeStamp and ASIOOutputReady contract. Do not assume prior long. ASIOStart/Stop, bufferSwitch, OutputReady specification separates prefill B and next-half ownership, unresolved terminal tail, outputReady probing/overload.
Existing CaptureCore.h blob 43a5e63d7e2c9619431805c021013725d385f159 unchanged. Original internal adapter AsioBufferAdapter.h SHA256 52b7d94994030eb1f09c9dd35ae49af2b24364354a91b82224b45feda2752517; AdapterTest.cpp SHA256 7f9aee61409f2ddfebbe2ccbad85c5aace8e75a8c5c403656ec992b6db1e32e1. Internal working path /tmp/sd-asio-a02/sdk-check; originals separately preserved for private chat handoff. No public upload of SDK/internal integration source.
Hypothesis: synthetic fixture can verify stereo PCM32LE mapping and ownership input contract using actual header ABI. Linux x86_64, GCC 14.2/Clang 17, C++20, SDK common include. 48kHz 68f, synthetic QPC, reversed channel descriptors, complete byte comparison of three completed blocks (204f/1632B), prefill/prior-half/terminal release, reject unresolved tail and invalid switch order, restart. Preallocated buffer and serialized scheduler lane assumed. Actual SDK types unlike earlier core. outputReady explicitly returns ASE_NotPresent for now (async generation association not implemented). Actual host ownership unproven.
Reproduce (existing core/internal files and lawfully obtained SDK common path):
`g++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -I. -I"$SDK" sdk-check/AdapterTest.cpp -o sdk-check/adapter-test`; execute.
`clang++ -std=c++20 -Wall -Wextra -Wpedantic -Werror -fsanitize=address,undefined -g -I. -I"$SDK" sdk-check/AdapterTest.cpp -o sdk-check/adapter-test-san`; execute.
Both compiler/test exit 0, no ASan/UBSan errors. Identical actual stdout: PASS actual SDK 2.3.5 header integration: ASIOInt32 width, reversed channel indices, prefill, prior-half completion, exact 3 blocks, terminal release, unresolved tail and invalid switch rejection, restart.
Expected errors are synthetic rejection cases. Windows COM/DLL/registration/real QPC scheduler/actual host P1/external P2/real-time performance unexecuted. Not Native driver completion or P01 PASS. Windows compiler unavailable in current environment. Existing WASAPI source/SYS/ABI unchanged. A02 continues; not an independent completion review request.
