#!/usr/bin/env python3
"""Comprehensive archival & live-parity verification suite for PydanticCodeCert v1.0.0."""

from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parent.parent
LEAN_DIR = REPO_ROOT / "lean"
THIRD_PARTY_PYDANTIC = REPO_ROOT / "third_party" / "pydantic"

ALLOWED_PUBLIC_CODECERT_SLUGS = frozenset({
    "pydantic-codecert",
    "urllib3-codecert",
    "aiohttp-codecert",
    "undici-codecert",
    "libcrux-codecert",
    "wasmtime-codecert",
})

HOST_LEAK_RE = re.compile(
    r"(?:[A-Za-z]:[/\\](?:Us" + r"ers|Anti" + r"gravity)|AppData[/\\]Local[/\\]Temp|/Us" + r"ers/)"
)
CODECERT_SLUG_RE = re.compile(r"\b[a-z0-9_-]+-codecert\b")


def _sha256_lf(path: Path) -> str:
    return hashlib.sha256(path.read_bytes().replace(b"\r\n", b"\n")).hexdigest()


def _run_py(args: list[str]) -> subprocess.CompletedProcess[str]:
    env = dict(os.environ)
    env["CUDA_VISIBLE_DEVICES"] = "-1"
    env["HIPPO_TELEMETRY"] = "0"
    env["CONNECTOME_DISABLE_LEDGER"] = "1"
    env["ELAN_NO_UPDATE"] = "1"
    env["PYTHONUTF8"] = "1"
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    return subprocess.run(
        [sys.executable, "-B", *args],
        cwd=str(REPO_ROOT),
        env=env,
        capture_output=True,
        text=True,
        encoding="utf-8",
        check=False,
    )


def test_constellation_core_v180_pin_verbatim() -> None:
    pin = json.loads((REPO_ROOT / "artifacts" / "constellation_core_pin.json").read_text(encoding="utf-8"))
    assert pin["version"] == "1.8.0"
    assert pin["git_tag"] == "v1.8.0"
    assert pin["anti_goodhart_vendor_excluded"] is True
    assert pin["pillars_reused_count"] >= 7
    vendor_file = REPO_ROOT / pin["vendored_path"]
    assert vendor_file.is_file()
    raw = vendor_file.read_bytes()
    assert b"\r\n" not in raw
    assert hashlib.sha256(raw).hexdigest() == pin["sha256"]
    assert pin["sha256"].startswith("6c03d106")


def test_upstream_pin_live_sha256_and_version() -> None:
    pin = json.loads((REPO_ROOT / "artifacts" / "upstream_pin.json").read_text(encoding="utf-8"))
    assert pin["upstream_repo"] == "https://github.com/pydantic/pydantic"
    assert pin["upstream_tag"] == "v2.14.4"
    assert pin["license"] == "MIT"
    assert len(pin["upstream_commit"]) == 40
    assert pin["file_count"] == len(pin["files"]) >= 16
    assert THIRD_PARTY_PYDANTIC.is_dir(), "third_party/pydantic checkout required for live pin verification"
    for rel, meta in pin["files"].items():
        fp = THIRD_PARTY_PYDANTIC / rel
        assert fp.is_file(), f"Missing pinned upstream file: {rel}"
        assert len(meta["sha256"]) == 64
        assert _sha256_lf(fp) == meta["sha256"], f"Upstream SHA-256 mismatch for {rel}"


def test_lean_axiom_pins_zero_choice_zero_quot_and_ntfs_lowercase_neg() -> None:
    va_text = (LEAN_DIR / "VerifyAxioms.lean").read_text(encoding="utf-8")
    ch_text = (LEAN_DIR / "Challenge.lean").read_text(encoding="utf-8")

    va_info_lines = [line for line in va_text.splitlines() if line.startswith("/-- info:")]
    ch_info_lines = [line for line in ch_text.splitlines() if line.startswith("/-- info:")]
    assert len(va_info_lines) >= 100
    assert len(ch_info_lines) >= 50

    for line in va_info_lines + ch_info_lines:
        assert "Classical.choice" not in line
        assert "Quot.sound" not in line
        assert "sorryAx" not in line
        assert "Lean.ofReduceBool" not in line
        assert "Lean.trustCompiler" not in line

    neg_dir = LEAN_DIR / "neg"
    neg_names = sorted(p.name for p in neg_dir.glob("*.lean"))
    assert len(neg_names) == 10
    assert [n for n in neg_names if n.startswith("Neg")] == []
    assert all(n.startswith("neg_") for n in neg_names)
    assert not (REPO_ROOT / "lean-toolchain").exists(), "Never create a repo-root lean-toolchain"


def test_comparator_hash_mirror_and_file_digests() -> None:
    comp_root = json.loads((REPO_ROOT / "comparator.json").read_text(encoding="utf-8"))
    comp_sub = json.loads((REPO_ROOT / "comparator" / "pydantic.json").read_text(encoding="utf-8"))
    assert comp_root == comp_sub
    assert comp_root["lake_dir"] == "lean"
    assert comp_root["solution_module"] == "PydanticCodeCert"
    assert comp_root["permitted_axioms"] == ["propext"]
    assert "files" not in comp_root

    # Canonical Palomar comparator-hash-v1 check
    h = hashlib.sha256()
    h.update(b"comparator-hash-v1\x00")
    for rel in sorted(["lean/lake-manifest.json", "lean/lakefile.toml", "lean/lean-toolchain"]):
        h.update(rel.encode("utf-8") + b"\x00")
        h.update((REPO_ROOT / rel).read_bytes().replace(b"\r\n", b"\n") + b"\x00")
    assert comp_root["comparator_hash"] == h.hexdigest()

    for rel, expected in comp_root["file_sha256"].items():
        fp = REPO_ROOT / rel
        assert fp.is_file(), f"Missing comparator file: {rel}"
        assert _sha256_lf(fp) == expected, f"Stale comparator file_sha256 for {rel}"


def test_z3_prelock_and_live_parity_and_witnesses() -> None:
    r_z3 = _run_py(["scripts/z3_prelock.py"])
    assert r_z3.returncode == 0, r_z3.stderr
    z3_rep = json.loads(r_z3.stdout)
    assert z3_rep["ok"] is True
    assert z3_rep["unsat_passed"] == z3_rep["unsat_total"] >= 8
    assert z3_rep["sat_passed"] == z3_rep["sat_total"] >= 8

    r_par = _run_py(["python/verify_parity.py", "--strict"])
    assert r_par.returncode == 0, r_par.stderr
    par = json.loads(r_par.stdout)
    assert par["ok"] is True
    assert par["total_vectors"] == par["matched_vectors"] == par["unique_payload_count"] == 160
    assert par["accept_vectors"] == 80 and par["reject_vectors"] == 80
    assert par["agreement_rate"] == 1.0 and par["pearson_r"] == 1.0 and par["max_abs_drift"] == 0.0
    assert par["crash_count"] == 0 and par["mismatch_count"] == 0

    r_wit = _run_py(["python/run_witness.py", "--case", "ALL"])
    assert r_wit.returncode == 0, r_wit.stderr
    for cid in ("H1", "H2", "H3", "H4", "H5", "H6", "H7", "H8", "M1", "M2"):
        assert f"PASS_CLEAN_{cid}" in r_wit.stdout

    r_sc = _run_py(["scripts/run_py_witness.py", "--self-test"])
    assert r_sc.returncode == 0, r_sc.stderr
    assert json.loads(r_sc.stdout)["ok"] is True


def test_trust_audit_dual_tcb_and_selftest_and_disk_parity() -> None:
    r_tb = _run_py(["scripts/trust_audit.py", "boundary", "--repo", ".", "--self-test"])
    assert r_tb.returncode == 0, r_tb.stderr
    tb = json.loads(r_tb.stdout)
    assert tb["ok"] is True
    assert tb["anti_goodhart_vendor_excluded"] is True
    assert tb["self_test"]["ok"] is True
    assert tb["self_test"]["passed_checks"] == tb["self_test"]["total_checks"] == 14
    assert tb["strata_4_project_owned"]["tier1_ratio_project_pct"] <= 5.0

    disk_tb = json.loads((REPO_ROOT / "artifacts" / "trust_boundary_report.json").read_text(encoding="utf-8"))
    assert disk_tb["strata_4_project_owned"] == tb["strata_4_project_owned"]
    assert disk_tb["strata_5_full_repo"] == tb["strata_5_full_repo"]


def test_bug_injection_exports_seeds_and_patch_three_way_parity() -> None:
    hf = json.loads((REPO_ROOT / "artifacts" / "hf_bug_injection_export.json").read_text(encoding="utf-8"))
    seeds = json.loads((REPO_ROOT / "artifacts" / "codecert_bench_seeds.json").read_text(encoding="utf-8"))
    spec = json.loads((REPO_ROOT / "artifacts" / "cve_reintro_spec.json").read_text(encoding="utf-8"))
    rc_reintro = json.loads((REPO_ROOT / "artifacts" / "rc_cve_reintro_receipt.json").read_text(encoding="utf-8"))
    live_audit = json.loads((REPO_ROOT / "artifacts" / "live_audit_report.json").read_text(encoding="utf-8"))

    assert hf["schema_version"] == "hf-bug-injection-export-v1.4"
    assert hf["language"] == "python"
    assert hf["auto_embargo_latched"] is False
    assert hf["total_rows"] == len(hf["rows"]) == 10
    assert live_audit["status"] == "CLEAR_PUBLIC_PATCHED_UPSTREAM"
    assert live_audit["auto_embargo_latched"] is False
    assert live_audit["unpatched_defects_found"] == 0

    key_sets = [set(row.keys()) for row in hf["rows"]]
    assert all(ks == key_sets[0] for ks in key_sets), "HF export rows must be schema-homogeneous"

    spec_by_id = {c["case_id"]: c for c in spec["cases"]}
    rc_by_id = {c["case_id"]: c for c in rc_reintro["cases"]}
    core_ghsas = {row["ghsa_id"] for row in hf["rows"] if row["ghsa_id"] is not None}

    for row in hf["rows"]:
        cid = row["bug_id"]
        assert cid == row["case_id"]
        assert row["cve_reintro_status"] == "PASS_BUG_CAUGHT"
        assert rc_by_id[cid]["verdict"] == "PASS_BUG_CAUGHT"
        patch_path = REPO_ROOT / row["patch"]
        assert patch_path.is_file()
        file_sha = _sha256_lf(patch_path)
        inline_sha = hashlib.sha256(row["patch_diff"].replace("\r\n", "\n").encode("utf-8")).hexdigest()
        assert row["patch_sha256"] == file_sha == inline_sha == spec_by_id[cid]["patch_sha256"]
        assert (REPO_ROOT / row["lean_file"]).is_file()

    # Verify Harbor 1.3 seeds are strictly disjoint and reference live v2.14.4 files/symbols
    assert seeds["harbor_schema_version"] == "1.3"
    assert seeds["total_seeds"] == len(seeds["seeds"]) == 4
    assert seeds["core_overlap_count"] == 0 and seeds["hf_export_overlap_count"] == 0
    for s in seeds["seeds"]:
        assert s["ghsa_id"] is None or s["ghsa_id"] not in core_ghsas
        for tf in s["target_files"]:
            fp = THIRD_PARTY_PYDANTIC / tf
            assert fp.is_file(), f"Seed {s['seed_id']} references missing upstream file {tf}"
            txt = fp.read_text(encoding="utf-8")
            for sym in s["symbols"]:
                assert sym in txt, f"Seed {s['seed_id']} symbol {sym} missing in {tf}"


def test_docs_theorem_membership_counts_and_zero_leaks() -> None:
    # 1. Fail-closed required docs + UX budget
    for rel in (
        "README.md",
        "AGENTS.md",
        "llms.txt",
        "SECURITY.md",
        "CITATION.cff",
        ".zenodo.json",
        "codemeta.json",
        "formalization.yaml",
        "docs/REPORT.md",
        "docs/TRUSTED_BASE.md",
        "assets/hero-light.svg",
        "assets/hero-dark.svg",
    ):
        assert (REPO_ROOT / rel).is_file(), f"Required release file missing: {rel}"

    assert len((REPO_ROOT / "llms.txt").read_bytes()) <= 2560
    assert len((REPO_ROOT / "AGENTS.md").read_bytes()) <= 2048

    # 2. Golden vector count locked across README, llms.txt, REPORT.md, formalization.yaml
    gv = json.loads((REPO_ROOT / "artifacts" / "golden_vectors.json").read_text(encoding="utf-8"))
    total_v = str(gv["total_vectors"])
    for rel in ("README.md", "llms.txt", "docs/REPORT.md", "formalization.yaml"):
        txt = (REPO_ROOT / rel).read_text(encoding="utf-8")
        assert total_v in txt, f"Golden vector count {total_v} missing from {rel}"

    # 3. Every backticked Lean theorem name in docs/REPORT.md exists in VerifyAxioms.lean
    va_text = (LEAN_DIR / "VerifyAxioms.lean").read_text(encoding="utf-8")
    verified_fqns = set(re.findall(r"#print axioms\s+([A-Za-z0-9_.']+)", va_text))
    report_text = (REPO_ROOT / "docs" / "REPORT.md").read_text(encoding="utf-8")
    cited_thms = re.findall(r"`(PydanticCodeCert\.(?:Proofs|Spec\.VectorSchema|BugInjection)\.[A-Za-z0-9_.']+)`", report_text)
    assert len(cited_thms) >= 15
    for fqn in cited_thms:
        leaf = fqn.rsplit(".", 1)[-1]
        if leaf == "lean" or leaf[0].isupper() or fqn in {
            "PydanticCodeCert.Proofs.P1",
            "PydanticCodeCert.Proofs.P2",
            "PydanticCodeCert.Proofs.P3",
            "PydanticCodeCert.Proofs.P4",
            "PydanticCodeCert.Proofs.Compositional",
            "PydanticCodeCert.Spec.VectorSchema",
            "PydanticCodeCert.BugInjection",
        }:
            continue
        assert fqn in verified_fqns, f"docs/REPORT.md cites unverified theorem {fqn}"

    # 4. Zero host-path leaks & strict public codecert slug allowlist across all tracked text files
    skip_dirs = {".git", ".lake", "third_party", "__pycache__", ".pytest_cache", ".ruff_cache", ".venv"}
    for p in sorted(REPO_ROOT.rglob("*")):
        if not p.is_file() or any(part in skip_dirs for part in p.relative_to(REPO_ROOT).parts):
            continue
        raw = p.read_bytes()
        assert not raw.startswith(b"\xef\xbb\xbf"), f"UTF-8 BOM detected in {p}"
        assert b"\r\n" not in raw, f"CRLF detected in {p}"
        txt = raw.decode("utf-8")
        assert not HOST_LEAK_RE.search(txt), f"Workstation path leak in {p.relative_to(REPO_ROOT)}"
        for m in CODECERT_SLUG_RE.findall(txt):
            assert m in ALLOWED_PUBLIC_CODECERT_SLUGS, f"Unallowlisted codecert slug {m!r} in {p.relative_to(REPO_ROOT)}"


if __name__ == "__main__":
    raise SystemExit(pytest.main([__file__, "-v", "-p", "no:cacheprovider"]))
