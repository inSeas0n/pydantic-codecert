# Security Policy

## Scope

`PydanticCodeCert` (`v1.0.0`) is an independent, read-only formal verification and non-vacuity
`BugInjection/` disproof campaign targeting **`pydantic/pydantic` release tag `v2.14.4`**
(commit `1642a816171707dd8c58da6fff8061a59348402c`, `MIT`, paired with `pydantic-core==2.50.5`).

All historical security advisories, PR fixes, and structural mutants formalized in this repository
are **already patched upstream** in `pydantic/pydantic@v2.14.4`. Defensive live-edge auditing of
`v2.14.4` found **`0` unpatched upstream defects** (`CLEAR_PUBLIC_PATCHED_UPSTREAM`,
`auto_embargo_latched = false`).

## Reporting Vulnerabilities in Upstream `pydantic/pydantic`

If you discover a security vulnerability in Pydantic itself, **do not open a public issue**.
Follow Pydantic's official responsible disclosure channel verbatim:

- **GitHub Security Advisories:** <https://github.com/pydantic/pydantic/security/advisories/new>
- **Upstream Security Policy:** <https://github.com/pydantic/pydantic/blob/v2.14.4/SECURITY.md>

Include the affected Pydantic version(s), a minimal reproducible example (MRE), and the relevant
section of Pydantic's threat model (validation bypass, super-linear DoS, or `pydantic-core`
memory safety).

## Reporting Issues in `PydanticCodeCert` Verification Artifacts

To report a proof-model discrepancy, soundness concern, or harness defect in `PydanticCodeCert`
itself, contact Jordan D. Endres (`jdendres93@gmail.com`, ORCID `0009-0007-1081-324X`) or open a
private advisory on `https://github.com/inSeas0n/pydantic-codecert`.

## Safety Boundaries for `BugInjection/` Reversions

All `patches/*.diff` reversion artifacts are strictly educational and verification-only diffs for
already-patched historical fixes or structural boundary mutants. They are executed exclusively
inside ephemeral `TemporaryDirectory()` copies via `rc trust-audit cve-reintro` and
`scripts/run_py_witness.py` with `live_repo_unchanged = true`.

---

*Independent personal research by Jordan D. Endres with AI assistance from Gemini 4 Neon (XHigh);
not affiliated with, endorsed by, or sponsored by Pydantic Services Inc., Samuel Colvin, the
Pydantic Contributors, Google LLC, Google DeepMind, Alphabet Inc., or Springer Nature / Nature
Portfolio.*
