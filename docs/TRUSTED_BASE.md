# Anti-Goodhart Dual-TCB & Trusted Computing Base Audit (`PydanticCodeCert v1.0.0`)

**Target Upstream:** `pydantic/pydantic` tag `v2.14.4` (commit `1642a816171707dd8c58da6fff8061a59348402c`, `MIT`, `pydantic-core==2.50.5`)  
**Vendored Shared Canon:** `ConstellationCoreSingle.lean` `v1.8.0` (`10.5281/zenodo.25642332`, LF SHA-256 `6c03d106dc17f9a59e4173aea73acaeedc53fd0a3c4b6d0042de9156b7b7d0b9`)  
**Auditor:** `scripts/trust_audit.py` (`14/14` hard-negative self-tests) reconciled against `rc trust-audit boundary . --exclude-dir third_party --exclude-dir neg` (**exact `0`-LOC delta**, `9,545 == 9,545` code LOC across `56` scanned files).

---

## 1. Anti-Goodhart 4-Strata Project-Owned Accounting (Vendor Strictly Excluded)

Per Anti-Goodhart Dual-TCB discipline, the vendored `5,169`-LOC `ConstellationCoreSingle.lean` library is **strictly excluded** from the Tier-1 specification denominator (enforced by the `anti_goodhart_vendor_excluded` negative unit test inside `scripts/trust_audit.py` and `PydanticCodeCert.Proofs.Compositional.pd_anti_goodhart_gaming_refuted`).

| Stratum | Scope | Files | Code LOC | Share of Project-Owned (`4,376`) |
| :--- | :--- | :---: | :---: | :---: |
| **Stratum 1 (Tier-1 Spec)** | `lean/PydanticCodeCert/Spec/SecuritySpec.lean` | `1` | **`60`** | **`1.3711%`** (`<= 5.00%`) |
| **Stratum 2 (Tier-2 Models)** | `lean/PydanticCodeCert/Spec/*.lean` (ex-Tier-1) | `5` | `503` | `11.4945%` |
| **Stratum 3 (Disjoint Lean Proofs)** | `Proofs/`, `BugInjection/`, root/audit/emitter `.lean` | `40` | `2031` | `46.4122%` |
| **Stratum 4 (Safe Host Python)** | `python/`, `scripts/`, `tests/` (`0` `ctypes`/`eval`/`shell=True`) | `9` | `1782` | `40.7221%` |
| **4-Strata Project-Owned Total** | All project-owned code (`third_party/` & `neg/` excluded) | **`55`** | **`4376`** | **`100.0000%`** |

---

## 2. Transparent 5-Strata Full-Repository Sum & `rc` Reconciliation

| Stratum | Files | Code LOC | Share of Full Repo (`9,545`) |
| :--- | :---: | :---: | :---: |
| Strata 1–4 (Project-Owned Total) | `55` | `4376` | `45.8460%` |
| **Stratum 5 (Vendored `ConstellationCore v1.8.0`, Excluded)** | `1` | `5169` | `54.1540%` |
| **5-Strata Full-Repository Total** | **`56`** | **`9545`** | **`100.0000%`** (`Tier-1 = 0.6286%`) |

- **`rc trust-audit boundary` Exact Match:** `files_scanned = 56`, `total_loc = 9545`, `sorry_count = 0`, `beta_audit = 0.0`, delta = **`0` LOC**.
- **Transitive Tier-1 Import Closure:** `lean/PydanticCodeCert/Spec/SecuritySpec.lean` has **zero imports** (`0` transitive imports); its normative surface and transitive closure are identically `60` LOC (`1.3711% <= 5.00%`).

---

## 3. Tier-2 Model Per-Module LOC Breakdown

| Module (`artifacts/trust_boundary_report.json`) | Code LOC |
| :--- | :---: |
| `lean/PydanticCodeCert/Spec/ExtraFieldIsolation.lean` | `177` |
| `lean/PydanticCodeCert/Spec/LinearComplexityBounds.lean` | `76` |
| `lean/PydanticCodeCert/Spec/NumericFractionBounds.lean` | `110` |
| `lean/PydanticCodeCert/Spec/TemporalWireSanitization.lean` | `123` |
| `lean/PydanticCodeCert/Spec/VectorSchema.lean` | `17` |
| **Tier-2 Model Subtotal** | **`503`** |

---

## 4. Modeling Boundaries & Explicit Assumptions

1. **Hybrid Python + Compiled Rust (`pydantic-core`) Split:** `pydantic/pydantic@v2.14.4` ships pure Python validation/schema code under `third_party/pydantic/pydantic/` paired with the compiled Rust extension `pydantic_core==2.50.5` (`third_party/pydantic/pydantic-core/src/`). All `10/10` isolated `TemporaryDirectory()` CVE-reintroduction diffs (`H1`–`H8`, `M1`–`M2`) patch real Python files inside `third_party/pydantic/pydantic/` so CPython exercises every mutation live without Rust recompilation; `M1` tests the `CVE-2026-133426` `Fraction` exponent cap boundary by diverting `pydantic/_internal/_generate_schema.py` away from `core_schema.fraction_schema()`. All V2 `pydantic-core` invariants (`CVE-2026-133426`, `CVE-2026-133429`, `CVE-2026-133428`, `CVE-2026-133424`, `PR #14135`, `PR #14160`) are formally proved in Lean + Z3 and verified live against `pydantic_core==2.50.5` inside `python/verify_parity.py` (`160/160` vectors + auxiliary live checks).
2. **Optional `email-validator` Boundary (`H7`):** Because `email-validator` is an optional third-party extra not installed in minimal Python environments, `H7` (`PR #13897`) stubs strictly the external `pydantic.networks.email_validator` module attribute while executing `pydantic/networks.py`'s unmodified `validate_email()` CR/LF rejection guard verbatim.
3. **Finite Oversized Witness for `H4` (`CVE-2021-29510`):** Reverted `from_unix_seconds(float('inf'))` enters an infinite division loop; live `TemporaryDirectory()` CVE-reintro exercises finite `1e25 > MAX_NUMBER (3e20)` (which terminates in 5 iterations and returns corrupted year `2286` instead of `datetime.max`), while Lean (`H4/Disproof.lean`) and Z3 (`W04`) prove divergence on `isInfinite = true` directly.
4. **Trust Kernel & Axiom Ceiling:** Verification rests on the Lean `4.37.0` Pure-`Init` kernel independently replayed by `5/5` external kernels (`con-leche`, `con-ron`, `lean-kernel-challenge`, `leanchecker-paranoid`, `nanoda_bin`), with axioms strictly `<= {propext}` (`133 []`, `11 [propext]`, `0 Classical.choice`, `0 Quot.sound`, `0 sorryAx`, `0 native_decide`).
