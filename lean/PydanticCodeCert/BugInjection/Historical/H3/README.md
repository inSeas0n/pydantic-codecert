# BugInjection Slot `H3` (CVE-2026-133421)

- **Category:** `historical_cve`
- **Advisory / Reference:** `CVE-2026-133421` (`GHSA-jfv7-ghgv-gx4x`)
- **Upstream Commit:** `62791e66a9f8f118e465ed760c9e2ede9ae3055e`
- **Target Python File(s):** `pydantic/v1/datetime_parse.py`
- **Patch:** `patches/H3_revert.diff` (SHA-256 `2c4ebcfa8c029fff119f5f08a3d8fb1c2856db436b64a9ac53f2af00bfd6f200`)
- **Witness Token:** `WITNESS_H3_ISO8601_DURATION_NON_DOT_SEPARATOR`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H3.buggy_not_safe`

iso8601_duration_re strictly escapes decimal dot to block non-dot separators and ReDoS (PR #14096).
