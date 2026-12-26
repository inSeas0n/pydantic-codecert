# BugInjection Slot `H6` (PR-13850-BYTESIZE-OVERFLOW)

- **Category:** `historical_cve`
- **Advisory / Reference:** `PR-13850-BYTESIZE-OVERFLOW`
- **Upstream Commit:** `0384c970e37a59b344e75161eb106ea9996378ba`
- **Target Python File(s):** `pydantic/types.py`
- **Patch:** `patches/H6_revert.diff` (SHA-256 `1380fdba0d01bafe4ac1f017152e7aac2700cceb61e4af823f93e01b0232b547`)
- **Witness Token:** `WITNESS_H6_BYTESIZE_OVERFLOW_CRASH`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H6.buggy_not_safe`

ByteSize._validate converts float-scaling OverflowError into structured byte_size error (PR #13850).
