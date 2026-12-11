# Preserve PCM ValidBits in STEP 05–07 trial reports
[한국어](U01_R2_TRIAL_VALID_BITS_FIX_KO.md) | English

The low-load reports documented Ultra rows with ValidBits=1 while Context retained the actual valid precision. In each runner, Invoke-NormalTrial binds the expected valid bits to the typed integer parameter `$valid`, checks the actual Context against it, and then incorrectly reuses it for boolean validation of Ultra timing metrics. By CSV generation, the timing check coerces the field to 1 for valid data or 0 for invalid data. This also makes the old disabled baseline-comparison expression read the wrong format value if that code is ever enabled.

Rename the four uses in the Ultra metrics block to `$ultraMetricsValid` in the baseline Stage 2/3 runners and in the latest refinement Stage 2 runner. Validate by reverse substitution inside that block and byte comparison outside it. The A4+B39 plan contains eleven Ultra cases with 16, 24, or 32 valid bits. Context matching and run arguments already precede the affected timing block. PCM data, product code, runner pin values, metric thresholds, collection order and test gates are untouched. The historical failed candidate and its recorded results remain historical. Do not use this commit as authorization to run an existing pinned candidate.

This is a reporting correction. It does not stabilize the supply or change the test 2/3 verdict. No Windows test, product build or installation was performed.
