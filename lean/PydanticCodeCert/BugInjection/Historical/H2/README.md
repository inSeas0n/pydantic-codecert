# BugInjection Slot `H2` (CVE-2026-133422)

- **Category:** `historical_cve`
- **Advisory / Reference:** `CVE-2026-133422` (`GHSA-49g6-96jj-f7r9`)
- **Upstream Commit:** `6ec75e57f277a820ec583e601167f25fe8dc7c87`
- **Target Python File(s):** `pydantic/v1/types.py`
- **Patch:** `patches/H2_revert.diff` (SHA-256 `35b15e0e936a7fb27c8325d4f9a13267d6e80e24cdc3bd806b5a5e19bb58002d`)
- **Witness Token:** `WITNESS_H2_UNIQUE_ITEMS_QUADRATIC_REGRESSION`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H2.buggy_not_safe`

ConstrainedList.unique_items_validator uses O(n) set check on builtin scalars (PR #14101).
