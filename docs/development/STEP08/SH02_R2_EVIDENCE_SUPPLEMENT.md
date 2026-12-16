# SH02-R2 — Evidence audit supplement (OPEN)
[Independent directive](https://github.com/jjh212/SoundDevice/blob/f0c2eee7e7a3235292306aa3ac16c3140ed47199/docs/development/STEP08/SH02_R2_INDEPENDENT_REVIEW_KO.md)
2026-12-16. Eight existing Review Row.json records satisfy TraceDebtAddedHns - TraceDebtRepaidHns = TraceResidualDebtHns = R3InternalFinalDebtHns. This is record arithmetic, not raw ETL recomputation. T12 P95 absent; T01/T02 NOT_MEASURED. Table reports Row values, not independent raw validation. 
| Hz | Debt added ms | Repaid ms | Residual ms | P2 jitter P50/P95/P99 ms | T12 P50/P99 ms | Receiver WS/private bytes |
|---|---:|---:|---:|---|---|---|
|44100|1131.9119|1131.9119|0|.146196/.581096/.824304|.0291/.4619|13582336/4255744|
|48000|946.7809|946.7809|0|.152967/.593933/.806633|.0414/.4621|13574144/4243456|
|88200|762.6304|762.6304|0|.157134/.570234/.801666|.0088/.4621|13684736/4345856|
|96000|857.4696|857.4696|0|.154967/.570933/.806333|.0199/.4624|13611008/4292608|
|176400|1040.1265|988.4849|51.6416|.156434/.716166/.834866|.043/.4667|13602816/4296704|
|192000|1079.7116|1079.7116|0|.153667/.683833/.823533|.0418/.4637|13631488/4292608|
|352800|2050.1372|2049.4226|.7146|.154500/.763300/.871600|.0455/.4765|13594624/4304896|
|384000|1138.8307|1138.8307|0|.154567/.740633/.855333|.0434/.4702|13582336/4222976|

Field repack: 405387610 B, SHA256 500b63d51fc2536da29cadb4107c97417006c0656ca8fd3e5ed92807b22fae28. Received: 276824064 B, SHA256 f90628423ce4c88b399ef97ab07412d929cbc4ecfd70e0481b9f4f0ac29edac2.

Field repack 1301 files/79 folders/1275988814 bytes, 7z test PASS per field log. Correct prior successful receipt claim: received Full mismatches. Full/Review manifest and raw PCM/ETL cross-audit OPEN. Full three-generation P02–P06 comparison incomplete. R2 remains not adopted; no product changes or retests. Transfer remains unresolved.
