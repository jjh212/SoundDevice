# R1 runner parser defect correction
[한국어](R1_RUNNER_PARSE_FIX_KO.md)

Initial runner 66c39f78bbee8117be0447689078f168e10ead5f stopped before execution due to PowerShell parser errors. JavaScript replacement-string expansion interpreted the regex anchor followed by a quote as a suffix replacement, truncating the INF check and duplicating the signing block. Operator console: line 299 unexpected token, missing parentheses/braces, unterminated string. No build, install, or PCM trial ran. Preserve failed revision. Restore complete INF check, remove duplicate signing block; candidate 41f846ec8770d63bb033d272453bf32135c2b81b and prior tester unchanged. Actual Windows parser/run not yet verified; invocation checks ParseFile before execution.
