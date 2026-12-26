# BugInjection Slot `M1` (MUTANT-M1-FRACTION-EXPONENT-CAP)

- **Category:** `mutant`
- **Advisory / Reference:** `MUTANT-M1-FRACTION-EXPONENT-CAP` (`GHSA-gj4f-r7mf-jjxh`)
- **Upstream Commit:** `69ed168e9ad465eef4c8d81efb152a93b604daf5`
- **Target Python File(s):** `pydantic/_internal/_generate_schema.py`
- **Patch:** `patches/M1_revert.diff` (SHA-256 `3f80365cf146b150bd270de42fd5787dbacfd451c5034992fcffe5340f6d5132`)
- **Witness Token:** `WITNESS_M1_FRACTION_EXPONENT_CAP_BYPASS_MUTANT`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Mutants.M1.buggy_not_safe`

Mutant bypassing core_schema.fraction_schema() exposes CVE-2026-133426 MAX_FRACTION_EXPONENT=4300 cap.
