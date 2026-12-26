# BugInjection Slot `M2` (MUTANT-M2-TYPEDDICT-CONFIG-FORBID)

- **Category:** `mutant`
- **Advisory / Reference:** `MUTANT-M2-TYPEDDICT-CONFIG-FORBID`
- **Upstream Commit:** `68a839f0712c367f17be497b6850ebcb6825d76c`
- **Target Python File(s):** `pydantic/_internal/_generate_schema.py`
- **Patch:** `patches/M2_revert.diff` (SHA-256 `6d11a1b82e4f70060611a05368adf94f925e33699f477eba04d497e8246c745a`)
- **Witness Token:** `WITNESS_M2_TYPEDDICT_CONFIG_EXTRA_FORBID_MUTANT`
- **Lean Disproof:** `PydanticCodeCert.BugInjection.Mutants.M2.buggy_not_safe`

Mutant dropping extra_behavior = config_extra breaks TypedDict ConfigDict(extra='forbid').
