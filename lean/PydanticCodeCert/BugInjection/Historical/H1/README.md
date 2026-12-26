# BugInjection Slot `H1` (CVE-2026-133276)

- **Category:** `historical_cve`
- **Advisory / Reference:** `CVE-2026-133276` (`GHSA-r49w-vh47-r4hf`)
- **Upstream Commit:** `b26913fe6bbdefb6a75b00f6cb64fc7c059aba48`
- **Target Python File(s):** `pydantic/v1/dataclasses.py`
- **Patch:** `patches/H1_revert.diff` (SHA-256 `546fcd580274835c1e06ee560f06be61b345e3a293d4ffcf5ae5dc7a4d926192`)
- **Witness Token:** `WITNESS_H1_V1_DATACLASS_PYDANTIC_ATTR_OVERWRITE`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H1.buggy_not_safe`

V1 dataclass Extra.allow rejects reserved __pydantic* kwargs (PR #14103).
