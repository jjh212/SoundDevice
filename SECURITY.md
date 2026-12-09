# Security policy

English | [한국어](SECURITY_KO.md)

This project is at initialization and currently has no released driver or supported binary versions.

Report suspected vulnerabilities privately through GitHub's private vulnerability reporting feature if enabled, or use the repository's maintainer contact mechanism to request a private channel without disclosing exploit details publicly. Do not post credentials, personal data, crash dumps with sensitive content, or exploitable kernel details in public issues.

The project intends to minimize kernel attack surface, validate input and buffer lengths, enforce appropriate access controls on PCM transport and device interfaces, avoid collecting or transmitting user audio over networks, and document installation/removal and recovery.

Production releases require actual validation and applicable Microsoft driver signing. Development test signatures must never be presented as production trust. No secret key or certificate credentials may be committed.
