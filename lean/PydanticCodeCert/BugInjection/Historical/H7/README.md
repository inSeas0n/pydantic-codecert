# BugInjection Slot `H7` (PR-13897-NAMEEMAIL-CRLF)

- **Category:** `historical_cve`
- **Advisory / Reference:** `PR-13897-NAMEEMAIL-CRLF`
- **Upstream Commit:** `199b6ff8c138566999feccc20717ed73ac1a15db`
- **Target Python File(s):** `pydantic/networks.py`
- **Patch:** `patches/H7_revert.diff` (SHA-256 `1a0e6f474625225b45ac29e422775b2b117255ddc64a37e772484a5d3e452f09`)
- **Witness Token:** `WITNESS_H7_NAMEEMAIL_CRLF_INJECTION`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H7.buggy_not_safe`

validate_email / NameEmail rejects CR (0x0D) and LF (0x0A) header-injection bytes (PR #13897).
