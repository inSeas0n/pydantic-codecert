# BugInjection Slot `H8` (PR-13967-TYPEDDICT-CLOSED-MRO)

- **Category:** `historical_cve`
- **Advisory / Reference:** `PR-13967-TYPEDDICT-CLOSED-MRO`
- **Upstream Commit:** `68a839f0712c367f17be497b6850ebcb6825d76c`
- **Target Python File(s):** `pydantic/_internal/_generate_schema.py`
- **Patch:** `patches/H8_revert.diff` (SHA-256 `b66c7221e5b2907fce0793808a15558a2eff397f4dc3348a5178359bdfc1d456`)
- **Witness Token:** `WITNESS_H8_TYPEDDICT_INHERITED_CLOSED_BYPASS`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Historical.H8.buggy_not_safe`

_get_typed_dict_extra_items traverses MRO so subclasses inherit closed=True (PR #13967).
