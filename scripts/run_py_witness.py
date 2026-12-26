#!/usr/bin/env python3
"""Anti-mirage CPython witness wrapper and scrubber for `rc trust-audit cve-reintro`.

Invokes `python/run_witness.py` strictly against `PYDANTIC_EXPECTED_SRC` (the patched
`TemporaryDirectory()` copy). If the child fails with a Python syntax, indentation, or
import error (indicating a broken reverse patch rather than a genuine semantic witness),
every `WITNESS_*` substring is scrubbed and `SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS` is emitted.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent

WITNESS_TOKEN_RE = re.compile(r"\bWITNESS_[A-Z0-9_]+\b")
IMPORT_OR_SYNTAX_RE = re.compile(
    r"\b(?:SyntaxError|IndentationError|TabError|ImportError|ModuleNotFoundError|INTERNALERROR)\b"
)


def scrub_witness_output(rc: int, stdout: str, stderr: str) -> tuple[int, str, str]:
    """Scrub `WITNESS_*` tokens whenever child output shows a syntax/import/collection error."""
    combined = f"{stdout}\n{stderr}"
    if rc in (2, 3, 4, 5) or IMPORT_OR_SYNTAX_RE.search(combined):
        clean_out = WITNESS_TOKEN_RE.sub("SCRUBBED_TOKEN", stdout)
        clean_err = WITNESS_TOKEN_RE.sub("SCRUBBED_TOKEN", stderr)
        return (rc if rc != 0 else 2), clean_out, f"SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS\n{clean_err}".strip() + "\n"
    return rc, stdout, stderr


def run_self_tests() -> dict[str, Any]:
    """Run 5 hard-negative anti-mirage scrubber self-tests."""
    checks: dict[str, bool] = {}

    # 1. SyntaxError with spoofed WITNESS_* token MUST be scrubbed
    rc1, out1, err1 = scrub_witness_output(1, "WITNESS_H1_SPOOF\n", "SyntaxError: invalid syntax\n")
    checks["scrub_syntax_error_spoof"] = (
        rc1 != 0 and "WITNESS_" not in out1 and "WITNESS_" not in err1 and "SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS" in err1
    )

    # 2. ImportError with spoofed WITNESS_* token MUST be scrubbed
    rc2, out2, err2 = scrub_witness_output(1, "WITNESS_H2_SPOOF\n", "ModuleNotFoundError: No module named 'pydantic'\n")
    checks["scrub_import_error_spoof"] = (
        rc2 != 0 and "WITNESS_" not in out2 and "WITNESS_" not in err2 and "SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS" in err2
    )

    # 3. IndentationError with spoofed WITNESS_* token MUST be scrubbed
    rc3, out3, err3 = scrub_witness_output(1, "", "IndentationError: unexpected indent WITNESS_H3_SPOOF\n")
    checks["scrub_indentation_error_spoof"] = (
        rc3 != 0 and "WITNESS_" not in err3 and "SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS" in err3
    )

    # 4. Exit code 2 (collection/CLI error) MUST be scrubbed even without traceback text
    rc4, out4, err4 = scrub_witness_output(2, "WITNESS_M1_SPOOF\n", "")
    checks["scrub_exit_code_2_spoof"] = (
        rc4 == 2 and "WITNESS_" not in out4 and "SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS" in err4
    )

    # 5. Genuine witness (rc=1, clean semantic witness output) MUST pass through untouched
    rc5, out5, err5 = scrub_witness_output(1, "WITNESS_H1_V1_DATACLASS_PYDANTIC_ATTR_OVERWRITE (1 clause)\n", "")
    checks["preserve_genuine_witness"] = (
        rc5 == 1 and "WITNESS_H1_V1_DATACLASS_PYDANTIC_ATTR_OVERWRITE" in out5 and "SYNTAX_OR_IMPORT" not in err5
    )

    ok = all(checks.values())
    return {
        "schema_version": "pydantic-witness-scrubber-selftest-v1",
        "ok": ok,
        "passed": ok,
        "total_checks": len(checks),
        "passed_checks": sum(1 for v in checks.values() if v),
        "checks": checks,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Anti-mirage CPython witness wrapper.")
    parser.add_argument("--case", default="", help="BugInjection case ID (H1..H8, M1, M2, ALL).")
    parser.add_argument("--pydantic-root", default=None, help="Path to third_party/pydantic.")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--pretty", action="store_true")
    args = parser.parse_args()

    if args.self_test:
        rep = run_self_tests()
        print(json.dumps(rep, indent=2 if args.pretty else None))
        return 0 if rep["ok"] else 1

    if not args.case:
        print("SYNTAX_OR_IMPORT_ERROR_NOT_WITNESS: missing --case", file=sys.stderr)
        return 2

    target_root = Path(args.pydantic_root).resolve() if args.pydantic_root else (Path.cwd() / "third_party" / "pydantic").resolve()
    env = dict(os.environ)
    env["CUDA_VISIBLE_DEVICES"] = "-1"
    env["HIPPO_TELEMETRY"] = "0"
    env["CONNECTOME_DISABLE_LEDGER"] = "1"
    env["ELAN_NO_UPDATE"] = "1"
    env["PYTHONUTF8"] = "1"
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    env["PYDANTIC_EXPECTED_SRC"] = str(target_root)

    cmd = [
        sys.executable,
        "-B",
        str(Path.cwd() / "python" / "run_witness.py"),
        "--case",
        args.case,
        "--pydantic-root",
        str(target_root),
    ]
    proc = subprocess.run(cmd, env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", check=False)
    rc, out, err = scrub_witness_output(proc.returncode, proc.stdout, proc.stderr)
    if out:
        sys.stdout.write(out)
    if err:
        sys.stderr.write(err)
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
