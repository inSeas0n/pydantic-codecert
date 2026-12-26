# PydanticCodeCert Technical Report: Pure-Init Lean 4.37.0 & Native CPython Real-Code Formal Verification of `pydantic/pydantic` (`v2.14.4`)

**Author:** Jordan D. Endres (`Independent Researcher`, Madison, WI · ORCID `0009-0007-1081-324X` · `https://jordanendres.com`)  
**AI Verification Assistance:** Antigravity (`Gemini 4 Neon (XHigh)`) · **Date:** `2026-12-25` · **Release:** `v1.0.0`  
**Target Upstream:** `https://github.com/pydantic/pydantic` tag `v2.14.4` (commit `1642a816171707dd8c58da6fff8061a59348402c`, `MIT`, paired with `pydantic-core==2.50.5`)  
**Vendored Shared Proof Canon:** `ConstellationCore v1.8.0` (`https://doi.org/10.5281/zenodo.25642332`, `285,720 B`, LF SHA-256 `6c03d106dc17f9a59e4173aea73acaeedc53fd0a3c4b6d0042de9156b7b7d0b9`)

> **Non-Affiliation Notice:** Independent personal research by Jordan D. Endres. Zero affiliation with, endorsement by, or sponsorship from Pydantic Services Inc., Samuel Colvin, the Pydantic Contributors, Google LLC, Google DeepMind, Alphabet Inc., or Springer Nature / Nature Portfolio.

---

## 1. Executive Summary

`PydanticCodeCert` delivers a machine-checked, Pure-`Init` Lean `4.37.0` [1] formal verification and non-vacuity `BugInjection/` disproof campaign targeting the Python data-validation library `pydantic/pydantic` pinned read-only at release tag `v2.14.4` (`commit 1642a816171707dd8c58da6fff8061a59348402c`, `pydantic-core==2.50.5`, synced `pydantic.v1==1.10.27`) [6]. Across `47` positive Pure-`Init` Lean modules (`46` project-owned + `1` verbatim vendored `ConstellationCoreSingle.lean v1.8.0` [5], `104/104` Lake jobs, `0` Mathlib, `0 sorry`, `0 native_decide`, `0 Classical.choice`, `0 Quot.sound`), the suite proves **`144` audited project-owned public theorems** (`133` zero-axiom `[]`, `11` `[propext]`) covering eight live-verified historical Python fixes (`H1`–`H8`), two structural mutants (`M1`–`M2`), and six V2 `pydantic-core` security properties across five formal pillars (`P1`–`P5`).

Prior to Lean mechanization, `scripts/z3_prelock.py` verified twelve formal security invariants (`PD01`–`PD12`: `12/12 PROVED_UNSAT`) and eleven counterexample / Anti-Goodhart witnesses (`W01`–`W11`: `11/11 WITNESS_SAT`) in the Z3 SMT solver [2]. Every Lean model is empirically grounded against unmodified upstream Python source (`third_party/pydantic/`, `20` LF-canonical SHA-256-locked files) using an origin-locked Native CPython harness (`python/pydantic_env.py`, `python/verify_parity.py`, `python/run_witness.py`; `ruff` and `ty check` `0` diagnostics):

- **Live Differential Parity:** **`160 / 160`** unique Lean-emitted golden vectors (`16` per surface across `10` verified surfaces, `80` accept + `80` reject) achieve **`agreement_rate = 1.0`**, **`pearson_r = 1.0`**, **`max_abs_drift = 0.0`**, and `status = "CLEAR_PUBLIC_PATCHED_UPSTREAM"` (`auto_embargo_latched = false`, `0` unpatched defects found).
- **Isolated `TemporaryDirectory()` CVE-Reintroduction:** **`10 / 10` `PASS_BUG_CAUGHT`** across all `8` historical Python reverse patches (`H1`–`H8`) and `2` structural mutants (`M1`–`M2`) via `rc trust-audit cve-reintro` with fail-closed `SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS` scrubbing (`5/5` hard-negative scrubber self-tests) and `live_repo_unchanged = true`.
- **Palomar 5-Kernel Replay & Anti-Goodhart Dual TCB:** `94` headline theorems pinned in `lean/Challenge.lean` (`83 []`, `11 [propext]`) replay cleanly across `5/5` independent Lean `4.37.0` kernels (`con-leche`, `con-ron`, `lean-kernel-challenge`, `leanchecker-paranoid`, `nanoda_bin`), `10/10` lowercase negative controls (`lean/neg/neg_*.lean`) are rejected by the kernel (`rc = 1`), and the Tier-1 specification (`lean/PydanticCodeCert/Spec/SecuritySpec.lean`, `60` LOC) occupies **`1.3711%`** (`<= 5.00%`) of `4,376` project-owned code LOC (`0`-LOC delta vs. `rc trust-audit boundary`; `0.6286%` across `9,545` full-repo LOC including `5,169` excluded vendored canon LOC).

---

## 2. Five-Pillar Formal Architecture & `ConstellationCore v1.8.0` Consumption

To verify all ten security surfaces without duplicating foundational proof libraries, `PydanticCodeCert` vendors `ConstellationCoreSingle.lean v1.8.0` [5] verbatim into `lean/Vendor/` and directly consumes **`8/13` pillars** (`BugCert`, `ByteSec`, `CertComb`, `PairwiseWitness`, `Protocol`, `RatInterval`, `RatQ`, `WireJson`).

### 2.1 Pillar-by-Pillar Security Invariants & Grounding

1. **Pillar P1 — Numeric, `Fraction`, `Decimal` & `ByteSize` Bounds (`Spec/NumericFractionBounds.lean`, `Proofs/NumericFractionBounds.lean`):**
   - **`C1` (`CVE-2026-133426` / `GHSA-gj4f-r7mf-jjxh`, PR `#13944`, commit `69ed168e9ad4`) & `M1`:** Formalizes `MAX_FRACTION_EXPONENT = 4300` over exact `ConstellationCore.RatQ` and `ConstellationCore.RatInterval` (`[-4300, 4300]`) plus `ConstellationCore.ByteSec.sliceInBounds`, proving `PydanticCodeCert.Proofs.P1.c1_fraction_clean_satisfies_spec`, `PydanticCodeCert.Proofs.P1.c1_fraction_4300_accepted`, `PydanticCodeCert.Proofs.P1.c1_fraction_4301_rejected`, `PydanticCodeCert.Proofs.P1.c1_fraction_pos_exp_in_interval`, `PydanticCodeCert.Proofs.P1.c1_fraction_interval_check_sound`, and `PydanticCodeCert.Proofs.P1.c1_exp_slice_in_bounds`.
   - **`H5` (PR `#13972`, commit `0b1dcd0efefb`, `v2.14.1`):** Proves `PydanticCodeCert.Proofs.P1.h5_decimal_clean_satisfies_spec`, `PydanticCodeCert.Proofs.P1.h5_decimal_1234_5_rejected`, `PydanticCodeCert.Proofs.P1.h5_decimal_123_45_accepted`, and `PydanticCodeCert.Proofs.P1.h5_decimal_trailing_zeros_accepted`: Python `decimal_places_validator` enforces `max_whole_digits = max(max_digits - decimal_places, 0)` on both raw and trailing-zero-normalized tuples.
   - **`H6` (PR `#13850`, commit `0384c970e37a`, `v2.14.0`):** Proves `PydanticCodeCert.Proofs.P1.h6_bytesize_clean_satisfies_spec` and `PydanticCodeCert.Proofs.P1.h6_bytesize_overflow_structured`: `ByteSize._validate` converts float-multiplication `OverflowError` into structured `byte_size` validation errors with zero uncaught crashes.
2. **Pillar P2 — Extra-Field, MRO `closed` & Alias Isolation (`Spec/ExtraFieldIsolation.lean`, `Proofs/ExtraFieldIsolation.lean`):**
   - **`H1` (`CVE-2026-133276` / `GHSA-r49w-vh47-r4hf`, PR `#14103`, commit `b26913fe6bbd`):** Uses `ConstellationCore.ByteSec.isPrefixOf` and `ConstellationCore.BugCert.obsSys` to prove `PydanticCodeCert.Proofs.P2.h1_pydantic_prefix_detected`, `PydanticCodeCert.Proofs.P2.h1_dataclass_clean_satisfies_spec`, and operational reachability safety `PydanticCodeCert.Proofs.P2.h1_clean_obs_safe`: V1 dataclass `Extra.allow` never writes `__pydantic*` kwargs (`__pydantic_initialised__`, `__pydantic_validate_values__`) into `self.__dict__`.
   - **`H8` (PR `#13967`, commit `68a839f0712c`), `CVE-2026-133424` (`GHSA-3r8g-cqwr-jr29`, PR `#14090`, commit `34491f5328f1`) & `M2`:** Proves `PydanticCodeCert.Proofs.P2.h8_typeddict_clean_satisfies_spec`, `PydanticCodeCert.Proofs.P2.h8_inherited_closed_rejects_extra`, `PydanticCodeCert.Proofs.P2.m2_config_forbid_rejects_extra`, and `PydanticCodeCert.Proofs.P2.cve133424_aliased_field_not_overwritten`: `_get_typed_dict_extra_items` traverses the full MRO for `closed=True`, `ConfigDict(extra='forbid')` stays active, and aliased `TypedDict`/dataclass fields under `extra='allow'` cannot be overwritten by extra keys matching declared field names.
   - **`PR #14135` (commit `bb7e4d733632`) & `CVE-2026-133429` (`GHSA-qpmf-fgh3-ff25`, PR `#13275`, commit `4c65dbda9970`):** Grounded in JSON object key semantics [4], proves `PydanticCodeCert.Proofs.P2.c2_model_extra_clean_satisfies_spec`, `PydanticCodeCert.Proofs.P2.pr14135_non_str_extra_rejected_allow_forbid`, and `PydanticCodeCert.Proofs.P2.cve133429_json_python_extra_parity`: non-string extra keys are rejected whenever extras are stored or forbidden (`allow`/`forbid`), and JSON validation matches Python identically on unused alias/field names.
3. **Pillar P3 — Linear Complexity Bounds (`Spec/LinearComplexityBounds.lean`, `Proofs/LinearComplexityBounds.lean`):**
   - **`H2` (`CVE-2026-133422` / `GHSA-49g6-96jj-f7r9`, PR `#14101`, commit `6ec75e57f277`):** Uses `ConstellationCore.PairwiseWitness.checkAllNatPairs_sound` and `checkAllNatPairs_complete` to prove `PydanticCodeCert.Proofs.P3.h2_all_distinct_sound`, `PydanticCodeCert.Proofs.P3.h2_unique_items_clean_satisfies_spec`, `PydanticCodeCert.Proofs.P3.h2_clean_preserves_duplicate_semantics`, and `PydanticCodeCert.Proofs.P3.h2_clean_scalar_zero_slices`: builtin scalar lists execute linear `set` duplicate detection with `0` quadratic `v[i:]` slices.
   - **`PR #14160` (commit `ee9008ea4d3f`, `v2.14.3`) & `CVE-2026-133428` (`GHSA-955g-x97g-8mcp`, PR `#13945`, commit `b4028f9d87e3`):** Proves `PydanticCodeCert.Proofs.P3.pr14160_seq_filter_linear_bound`, `PydanticCodeCert.Proofs.P3.pr14160_amortized_sublinear` (`ConstellationCore.RatQ.SublinearGrowth`), `PydanticCodeCert.Proofs.P3.cve133428_multihost_single_prefix_check`, and `PydanticCodeCert.Proofs.P3.cve133428_batch_prefix_checks_sound` (`ConstellationCore.CertComb.checkAll_sound`).
4. **Pillar P4 — Temporal & Wire Header Sanitization (`Spec/TemporalWireSanitization.lean`, `Proofs/TemporalWireSanitization.lean`):**
   - **`H3` (`CVE-2026-133421` / `GHSA-jfv7-ghgv-gx4x`, PR `#14096`, commit `62791e66a9f8`):** Proves `PydanticCodeCert.Proofs.P4.h3_duration_clean_satisfies_spec` and `PydanticCodeCert.Proofs.P4.h3_non_dot_byte_rejected`: escaping `\.` in `iso8601_duration_re` rejects non-dot separators cleanly without `float()` crashes or quadratic backtracking.
   - **`H4` (`CVE-2021-29510` / `GHSA-5jqp-qgf6-3pvh`, commit `a84cfacf9caf`):** Proves `PydanticCodeCert.Proofs.P4.h4_bounded_div_iters_le_max`, `PydanticCodeCert.Proofs.P4.h4_unix_clean_satisfies_spec`, `PydanticCodeCert.Proofs.P4.h4_unix_interval_encloses_bounds`, and operational reachability safety `PydanticCodeCert.Proofs.P4.h4_clean_obs_safe`: clamping inputs exceeding `+-MAX_NUMBER` guarantees termination in `<= 4` divisions (`0` on infinite or oversized timestamps).
   - **`H7` (PR `#13897`, commit `199b6ff8c138`, `v2.14.0`):** Grounded in RFC 5322 §2.2 header-line folding rules [3], proves `PydanticCodeCert.Proofs.P4.h7_nameemail_clean_satisfies_spec` and `PydanticCodeCert.Proofs.P4.h7_crlf_payload_rejected` (`ConstellationCore.ByteSec.noCrLfInject_sound`): any CR (`0x0D`) or LF (`0x0A`) byte in `NameEmail` input is rejected prior to address parsing.
5. **Pillar P5 — Compositional Safety, Dual-TCB & Non-Vacuity (`Proofs/Compositional.lean`, `Spec/VectorSchema.lean`, `BugInjection/All.lean`):**
   - Proves the universal four-pillar crown conjunction `PydanticCodeCert.Proofs.Compositional.pd_four_pillar_crown`, Anti-Goodhart Dual-TCB dominance `PydanticCodeCert.Proofs.Compositional.pd_dual_tcb_dominance` and gaming refutation `PydanticCodeCert.Proofs.Compositional.pd_anti_goodhart_gaming_refuted`, pairwise disjointness `PydanticCodeCert.Proofs.Compositional.pd_pairwise_witness_slots_disjoint`, parity exactness `PydanticCodeCert.Proofs.Compositional.pd_parity_rows_exact_agreement`, NIST SHA-256 anchor `PydanticCodeCert.Spec.VectorSchema.wirejson_sha256_nist_anchored`, and master ten-slot disproof `PydanticCodeCert.BugInjection.all_ten_reversions_disproved`.

---

## 3. Exhaustive Per-Module Axiom Audit (`lean/VerifyAxioms.lean`)

All `144` public project-owned theorems are pinned via `#guard_msgs (whitespace := lax) in #print axioms` in `lean/VerifyAxioms.lean` with **`133` zero-axiom `[]`**, **`11` `[propext]`**, and **`0` occurrences of `Classical.choice`, `Quot.sound`, `sorryAx`, or `native_decide`**:

| Module Namespace | Public Theorems | Zero-Axiom `[]` | `[propext]` Only | Disallowed Axioms |
| :--- | :---: | :---: | :---: | :---: |
| `PydanticCodeCert.Proofs.P1` | `20` | `17` | `3` | `0` |
| `PydanticCodeCert.Proofs.P2` | `16` | `16` | `0` | `0` |
| `PydanticCodeCert.Proofs.P3` | `16` | `14` | `2` | `0` |
| `PydanticCodeCert.Proofs.P4` | `14` | `13` | `1` | `0` |
| `PydanticCodeCert.Proofs.Compositional` | `11` | `7` | `4` | `0` |
| `PydanticCodeCert.Spec.VectorSchema` | `4` | `3` | `1` | `0` |
| `PydanticCodeCert.BugInjection.Historical.H1`–`H8` | `50` | `50` | `0` | `0` |
| `PydanticCodeCert.BugInjection.Mutants.M1`–`M2` | `12` | `12` | `0` | `0` |
| `PydanticCodeCert.BugInjection` (`All.lean`) | `1` | `1` | `0` | `0` |
| **Total Project-Owned Public Theorems** | **`144`** | **`133`** | **`11`** | **`0`** |

---

## 4. Live CPython Parity, Isolated CVE-Reintro & Disjoint Exports

1. **Origin-Locked Native CPython Parity (`160/160`, `r = 1.0`, `max_abs_drift = 0.0`):** `python/pydantic_env.py` inserts `third_party/pydantic` at `sys.path[0]`, evicts ambient `pydantic` modules, and enforces strict path-origin and version equality (`pydantic==2.14.4`, `pydantic_core==2.50.5`) without `assert`. `python/verify_parity.py` executes all `160` unique golden vectors (`80` accept / `80` reject) directly against live upstream APIs plus auxiliary live checks for `PR #14160` per-index `include`/`exclude` serialization and `CVE-2026-133428` 64-host `PostgresDsn` parsing (`0` mismatches, `0` crashes, `CLEAR_PUBLIC_PATCHED_UPSTREAM`).
2. **Isolated `TemporaryDirectory()` CVE-Reintroduction (`10/10 PASS_BUG_CAUGHT`):** Every unified reverse diff in `patches/{H1..H8,M1,M2}_revert.diff` targets real Python files inside `third_party/pydantic/pydantic/`, passes `git -C third_party/pydantic apply --ignore-whitespace --check`, and executes inside an ephemeral `TemporaryDirectory()` managed by `rc trust-audit cve-reintro` (`live_repo_unchanged = true`). `scripts/run_py_witness.py` scrubs `WITNESS_*` tokens on any Python syntax/indentation/import error (`5/5` hard-negative self-tests passing).
3. **Public HF Export vs. Holdout Harbor `1.3` Seeds (`0` Overlap):** `artifacts/hf_bug_injection_export.json` emits `10` schema-homogeneous rows (`language = "python"`, `domain = "python_data_validation_security"`, `auto_embargo_latched = false`), while `artifacts/codecert_bench_seeds.json` (`schema_version = "codecert-bench-seeds-v1.3"`) isolates `4` strictly disjoint Harbor `1.3` seeds (`R1` `pydantic/json_schema.py` PR `#14254`, `R2` `pydantic/_internal/_signature.py` PR `#14255`, `R3` `pydantic/_internal/_validators.py` PR `#13912`, `R4` `pydantic/types.py` `SecretStr`/`SecretBytes` constant-time equality) verified live against `third_party/pydantic@v2.14.4` with `0` overlaps.

---

## 5. References

1. Leonardo de Moura and Sebastian Ullrich, "The Lean 4 Theorem Prover and Programming Language," *Automated Deduction -- CADE 28*, Lecture Notes in Computer Science, vol. 12699, pp. 625–635, Springer, 2021. DOI: `10.1007/978-3-030-79876-5_37`.
2. Leonardo de Moura and Nikolaj Bjørner, "Z3: An Efficient SMT Solver," *Tools and Algorithms for the Construction and Analysis of Systems (TACAS 2008)*, Lecture Notes in Computer Science, vol. 4963, pp. 337–340, Springer, 2008. DOI: `10.1007/978-3-540-78800-3_24`.
3. Pete Resnick, "Internet Message Format," IETF RFC 5322, October 2008. DOI: `10.17487/RFC5322`.
4. Tim Bray, "The JavaScript Object Notation (JSON) Data Interchange Format," IETF RFC 8259, December 2017. DOI: `10.17487/RFC8259`.
5. Jordan D. Endres, "ConstellationCore: Pure-Init Lean 4.37.0 13-Pillar Shared Proof Canon," Version 1.8.0, Zenodo, 2026. DOI: `10.5281/zenodo.25642332`.
6. Samuel Colvin, Victorien Plot, David Hewitt, and the Pydantic Contributors, "pydantic/pydantic: Data validation using Python type hints (Release v2.14.4)," GitHub Software Repository, November 2026. URL: `https://github.com/pydantic/pydantic/tree/v2.14.4`.
