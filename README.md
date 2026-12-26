<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
    <img alt="PydanticCodeCert v1.0.0: Pure-Init Lean 4.37.0 and Native CPython Real-Code Formal Verification Suite for pydantic/pydantic v2.14.4" src="assets/hero-light.svg" width="100%">
  </picture>
</p>

<!-- fleet:constellation:start -->
> **[@inSeas0n Research Constellation](https://github.com/inSeas0n)** · [Pillar III · Formal Verification & Silicon](https://jordanendres.com/systems) · Related: [`constellation-core`](https://doi.org/10.5281/zenodo.25642332) · [`urllib3-codecert`](https://doi.org/10.5281/zenodo.25482278) · [`aiohttp-codecert`](https://doi.org/10.5281/zenodo.25501956) · [`undici-codecert`](https://doi.org/10.5281/zenodo.25631995) · [Agent Index](llms.txt) · [Security Policy](SECURITY.md)
<!-- fleet:constellation:end -->

# PydanticCodeCert: Pure-Init Lean 4.37.0 & Native CPython Verification Suite for `pydantic/pydantic` (`v2.14.4`)

[![Lean 4.37.0](https://img.shields.io/badge/Lean-4.37.0%20Pure--Init-1A73E8)](lean/lean-toolchain)
[![Palomar 5/5](https://img.shields.io/badge/Palomar-5%2F5%20Kernels-0D7A44)](comparator.json)
[![CPython Parity](https://img.shields.io/badge/CPython%20Parity-160%2F160%20(r%3D1.0)-7C3AED)](artifacts/parity_report.json)
[![CVE Reintro](https://img.shields.io/badge/TempDir%20CVE--Reintro-10%2F10%20Caught-0D7A44)](artifacts/rc_cve_reintro_receipt.json)
[![Dual TCB](https://img.shields.io/badge/Tier--1%20Dual%20TCB-1.3711%25-C5221F)](docs/TRUSTED_BASE.md)
[![License](https://img.shields.io/badge/License-MIT%20%7C%20CC0%20%7C%20CC--BY--4.0-465366)](LICENSE)

Pure-`Init` Lean `4.37.0` (`0` Mathlib, `0 sorry`, `0 native_decide`, `0 Classical.choice`, `0 Quot.sound`)
real-code formal verification and `BugInjection/` disproof suite targeting **`pydantic/pydantic`**
pinned read-only at **`v2.14.4`** (commit `1642a816171707dd8c58da6fff8061a59348402c`, `MIT`,
paired with `pydantic-core==2.50.5`). Consumes verbatim **`ConstellationCore v1.8.0`**
(`10.5281/zenodo.25642332`) across `8/13` pillars (`BugCert`, `ByteSec`, `CertComb`, `PairwiseWitness`,
`Protocol`, `RatInterval`, `RatQ`, `WireJson`) and drives unmodified upstream Python directly via an
origin-locked CPython harness (`CLEAR_PUBLIC_PATCHED_UPSTREAM`).

## Key Verified Results

| Gate | Measured Result | Artifact |
| :--- | :--- | :--- |
| **Lean 4.37.0 (`lean/`)** | **104 / 104** jobs (`47` modules: `46` project + `1` vendored `Core v1.8.0`), **144** project public theorems (`133 []`, `11 [propext]`, `0` choice/`Quot.sound`/`sorryAx`) | [`VerifyAxioms.lean`](lean/VerifyAxioms.lean) |
| **Z3 Pre-Lock** | **12 / 12 `PROVED_UNSAT`** (`PD01`–`PD12`) + **11 / 11 `WITNESS_SAT`** (`W01`–`W11`, including Anti-Goodhart vendor gaming detection) | [`z3_prelock_report.json`](artifacts/z3_prelock_report.json) |
| **Palomar 5-Kernel Replay** | **5 / 5 kernels** (`con-leche`, `con-ron`, `lean-kernel-challenge`, `leanchecker-paranoid`, `nanoda_bin`), **94** `#guard_msgs` pins (`83 []`, `11 [propext]`) | [`comparator.json`](comparator.json) |
| **Live CPython Parity** | **160 / 160** unique vectors (`80` accept / `80` reject, `r = 1.0`, `max_abs_drift = 0.0`, `0` inline re-implementations, live `PR #14160` + `CVE-2026-133428` verified) | [`parity_report.json`](artifacts/parity_report.json) |
| **`BugInjection/` & CVE-Reintro** | **10 / 10** disproofs (`H1`–`H8` + `M1`–`M2`, `0 sorry`) + **10 / 10 `PASS_BUG_CAUGHT`** in isolated `TemporaryDirectory()` (`live_repo_unchanged = true`) | [`rc_cve_reintro_receipt.json`](artifacts/rc_cve_reintro_receipt.json) |
| **Anti-Goodhart Dual TCB** | **Tier-1:** `60` LOC (**`1.3711%`** `<= 5.00%` of `4,376` project LOC; `0`-LOC delta vs. `rc`) · **Vendor (`5,169`):** excl. (`9,545` full, `0.6286%`) | [`TRUSTED_BASE.md`](docs/TRUSTED_BASE.md) |
| **Controls & Exports** | **10 / 10** `lean/neg/neg_*.lean` fail (`rc = 1`); **14 / 14** `trust_audit` + **5 / 5** scrubber self-tests; **20** pinned files; **10** HF rows + **4** Harbor `1.3` seeds (`R1`–`R4`) | [`REPORT.md`](docs/REPORT.md) |

## `10 / 10` Certified Advisory & Mutant Matrix (`v2.14.4`)

| ID | Advisory / Commit | Target Python Surface (`third_party/pydantic/`) | Security Invariant | `WITNESS_*` Token (`10/10` Caught) |
| :---: | :--- | :--- | :--- | :--- |
| `H1` | `CVE-2026-133276` / `GHSA-r49w-vh47-r4hf` (`b26913fe`) | `pydantic/v1/dataclasses.py` | Reject reserved `__pydantic*` kwargs under `Extra.allow` | `WITNESS_H1_V1_DATACLASS_PYDANTIC_ATTR_OVERWRITE` |
| `H2` | `CVE-2026-133422` / `GHSA-49g6-96jj-f7r9` (`6ec75e57`) | `pydantic/v1/types.py` | Linear-time `set` duplicate check (`0` slices) on scalar `unique_items` | `WITNESS_H2_UNIQUE_ITEMS_QUADRATIC_REGRESSION` |
| `H3` | `CVE-2026-133421` / `GHSA-jfv7-ghgv-gx4x` (`62791e66`) | `pydantic/v1/datetime_parse.py` | Strict `.`-only decimal separator in `iso8601_duration_re` | `WITNESS_H3_ISO8601_DURATION_NON_DOT_SEPARATOR` |
| `H4` | `CVE-2021-29510` / `GHSA-5jqp-qgf6-3pvh` (`a84cfacf`) | `pydantic/v1/datetime_parse.py` | Clamp `from_unix_seconds` beyond `+-MAX_NUMBER` before loop | `WITNESS_H4_UNIX_TIMESTAMP_CLAMP_BYPASS` |
| `H5` | `PR #13972` (`0b1dcd0e`, `v2.14.1`) | `pydantic/_internal/{_validators,_known_annotated_metadata}.py` | Enforce `max_whole_digits` in Python `decimal_places_validator` | `WITNESS_H5_DECIMAL_WHOLE_DIGITS_BYPASS` |
| `H6` | `PR #13850` (`0384c970`, `v2.14.0`) | `pydantic/types.py` | Catch `OverflowError` cleanly in `ByteSize._validate` | `WITNESS_H6_BYTESIZE_OVERFLOW_CRASH` |
| `H7` | `PR #13897` (`199b6ff8`, `v2.14.0`) | `pydantic/networks.py` | Reject CR/LF bytes in `validate_email` / `NameEmail` | `WITNESS_H7_NAMEEMAIL_CRLF_INJECTION` |
| `H8` | `PR #13967` (`68a839f0`, `v2.14.1`) | `pydantic/_internal/_generate_schema.py` | Propagate `TypedDict` `closed=True` across full MRO | `WITNESS_H8_TYPEDDICT_INHERITED_CLOSED_BYPASS` |
| `M1` | Mutant (`CVE-2026-133426` / `GHSA-gj4f-r7mf-jjxh`) | `pydantic/_internal/_generate_schema.py` | Keep `core_schema.fraction_schema()` `MAX_FRACTION_EXPONENT=4300` | `WITNESS_M1_FRACTION_EXPONENT_CAP_BYPASS_MUTANT` |
| `M2` | Mutant (`PR #13967` / `ConfigDict(extra='forbid')`) | `pydantic/_internal/_generate_schema.py` | Preserve `extra_behavior = config_extra` on `TypedDict` schemas | `WITNESS_M2_TYPEDDICT_CONFIG_EXTRA_FORBID_MUTANT` |

Additional `pydantic-core` V2 security properties formally proved in Lean, Z3, and verified live at `160/160` parity include `CVE-2026-133426` (`Fraction` exponent cap `4300`), `PR #14135` (non-string extra key rejection), `CVE-2026-133429` (JSON/Python unused-alias extra parity), `CVE-2026-133424` (aliased `TypedDict`/dataclass extra overwrite isolation), `PR #14160` (linear per-index `include`/`exclude` serialization), and `CVE-2026-133428` (single-pass multi-host URL prefix validation).

## Quick Local Verification (`0 B` GPU)

```powershell
# Run from the repository root (pydantic-codecert/)
$env:CUDA_VISIBLE_DEVICES = '-1'; $env:HIPPO_TELEMETRY = '0'; $env:CONNECTOME_DISABLE_LEDGER = '1'; $env:ELAN_NO_UPDATE = '1'; $env:PYTHONUTF8 = '1'; $env:PYTHONDONTWRITEBYTECODE = '1'
Push-Location lean; lake build PydanticCodeCert VerifyAxioms Challenge EmitGoldenVectors; Pop-Location
python -B python/verify_parity.py --strict --pretty
python -B python/run_witness.py --case ALL
python -B scripts/trust_audit.py boundary --repo . --self-test --pretty
python -B scripts/verify_all.py --strict --skip-lean-build --pretty
pytest tests/ -v -p no:cacheprovider
ruff check --no-cache python/ scripts/ tests/
ty check
```

## Attribution, Licensing & Non-Affiliation

- **Author:** Jordan D. Endres (`Independent Researcher`, Madison, WI · ORCID [`0009-0007-1081-324X`](https://orcid.org/0009-0007-1081-324X) · [`jordanendres.com`](https://jordanendres.com))
- **AI Verification Assistance:** Developed with AI assistance from **Gemini 4 Neon (XHigh)**; all Z3 pre-locks, Pure-`Init` Lean `4.37.0` proofs, `BugInjection/` disproofs, `lean/neg/` refutations, origin-locked live CPython parity runs, isolated `TemporaryDirectory()` CVE-reintroduction checks, and `5/5` independent kernel replays were independently machine-verified.
- **Licenses:** Code: [`MIT`](LICENSE) · Data & receipts: [`CC0-1.0`](LICENSE-DATA-CC0) · Documentation: [`CC-BY-4.0`](LICENSE-DOCS-CC-BY-4.0). Upstream `pydantic/pydantic` remains under `MIT`.
- **Affiliation Disclaimer:** Independent personal research by Jordan D. Endres; not affiliated with, endorsed by, or sponsored by Pydantic Services Inc., Samuel Colvin, the Pydantic Contributors, Google LLC, Google DeepMind, Alphabet Inc., or Springer Nature / Nature Portfolio.
