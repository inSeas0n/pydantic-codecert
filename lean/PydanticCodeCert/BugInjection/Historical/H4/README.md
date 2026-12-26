# BugInjection Slot `H4` (CVE-2021-29510)

- **Category:** `historical_cve`
- **Advisory / Reference:** `CVE-2021-29510` (`GHSA-5jqp-qgf6-3pvh`)
- **Upstream Commit:** `a84cfacf9caf08bef8edca076c3325c3cf49475d`
- **Target Python File(s):** `pydantic/v1/datetime_parse.py`
- **Patch:** `patches/H4_revert.diff` (SHA-256 `92bfb29bff463c50e3f3bae5bfd08efbc167170e48ea1a850d17dc024c87ea36`)
- **Witness Token:** `WITNESS_H4_UNIX_TIMESTAMP_CLAMP_BYPASS`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H4.buggy_not_safe`

from_unix_seconds clamps values beyond +/-MAX_NUMBER before millisecond division loop.
