# BugInjection Slot `H5` (PR-13972-DECIMAL-WHOLE-DIGITS)

- **Category:** `historical_cve`
- **Advisory / Reference:** `PR-13972-DECIMAL-WHOLE-DIGITS`
- **Upstream Commit:** `0b1dcd0efefbbf4a472779f5d6e0e2006e64a3fe`
- **Target Python File(s):** `pydantic/_internal/_known_annotated_metadata.py`, `pydantic/_internal/_validators.py`
- **Patch:** `patches/H5_revert.diff` (SHA-256 `316eecd7b7415ed0f7546575ec6f3a16112d39883d00b9450e1c958f17d1edb0`)
- **Witness Token:** `WITNESS_H5_DECIMAL_WHOLE_DIGITS_BYPASS`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H5.buggy_not_safe`

Python decimal_places_validator enforces max_whole_digits = max(max_digits - decimal_places, 0) (PR #13972).
