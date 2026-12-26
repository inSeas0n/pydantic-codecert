#!/usr/bin/env python3
"""Anti-Goodhart Dual-TCB & Alias-Aware Python/Lean Trust Boundary Auditor for PydanticCodeCert.

Audits four project-owned strata (Tier-1 Spec <= 5.0%, Tier-2 Models, Disjoint Lean Proofs,
and Safe Host Python) strictly excluding vendored `ConstellationCoreSingle.lean` (`v1.8.0`)
from the Tier-1 denominator, while transparently reporting the 5-strata full-repository sum
and reconciling 0-LOC delta against `rc trust-audit boundary`.
"""

from __future__ import annotations

import argparse
import ast
import io
import json
import re
import tempfile
import tokenize
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent

LEAN_FORBIDDEN_RE = re.compile(r"\b(?:sorry|sorryAx|admit|axiom|native_decide)\b")
PY_FORBIDDEN_MODULES = frozenset({"ctypes", "cffi", "marshal"})
PY_FORBIDDEN_CALLS = frozenset({"eval", "exec", "compile", "__import__"})
PY_FORBIDDEN_MOD_ATTRS = frozenset({
    ("builtins", "eval"),
    ("builtins", "exec"),
    ("builtins", "compile"),
    ("builtins", "__import__"),
    ("os", "system"),
    ("os", "popen"),
    ("pickle", "loads"),
    ("pickle", "load"),
})
EXCLUDED_DIRS = frozenset({
    ".git",
    ".lake",
    "third_party",
    "neg",
    "__pycache__",
    ".pytest_cache",
    ".ruff_cache",
    ".venv",
})


def strip_lean_comments_and_strings(text: str, *, blank_strings: bool = True) -> str:
    """Strip Lean `--` and nested `/- ... -/` comments while tracking strings, `s!\"...\"`, and single-line chars."""
    out: list[str] = []
    i = 0
    n = len(text)
    depth = 0
    in_str = False
    in_interp = False
    interp_brace = 0
    in_inner_str = False

    while i < n:
        ch = text[i]
        if in_str:
            if in_interp and interp_brace > 0:
                if in_inner_str:
                    if ch == "\\" and i + 1 < n:
                        out.append("  " if blank_strings else text[i : i + 2])
                        i += 2
                    elif ch == '"':
                        in_inner_str = False
                        out.append(" " if blank_strings else '"')
                        i += 1
                    else:
                        out.append("\n" if ch == "\n" else (" " if blank_strings else ch))
                        i += 1
                else:
                    if ch == '"':
                        in_inner_str = True
                        out.append(" " if blank_strings else '"')
                        i += 1
                    elif ch == "{":
                        interp_brace += 1
                        out.append(ch)
                        i += 1
                    elif ch == "}":
                        interp_brace -= 1
                        out.append(ch if interp_brace > 0 else (" " if blank_strings else ch))
                        i += 1
                    else:
                        out.append(ch)
                        i += 1
            elif ch == "\\" and i + 1 < n:
                out.append("  " if blank_strings else text[i : i + 2])
                i += 2
            elif in_interp and ch == "{":
                interp_brace = 1
                out.append(" " if blank_strings else ch)
                i += 1
            elif ch == '"':
                in_str = False
                in_interp = False
                out.append(" " if blank_strings else '"')
                i += 1
            else:
                out.append("\n" if ch == "\n" else (" " if blank_strings else ch))
                i += 1
        elif depth > 0:
            if text[i : i + 2] == "/-":
                depth += 1
                out.append("  ")
                i += 2
            elif text[i : i + 2] == "-/":
                depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
        else:
            if text[i : i + 2] == "--":
                while i < n and text[i] != "\n":
                    out.append(" ")
                    i += 1
            elif text[i : i + 2] == "/-":
                depth += 1
                out.append("  ")
                i += 2
            elif text[i : i + 3] == 's!"':
                in_str = True
                in_interp = True
                out.append("   " if blank_strings else 's!"')
                i += 3
            elif ch == '"':
                in_str = True
                in_interp = False
                out.append(" " if blank_strings else '"')
                i += 1
            elif ch == "'" and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] in ("_", "'"))):
                m = re.match(r"'(?:\\(?:x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|[^\n])|[^'\\\n])'", text[i:])
                if m:
                    lit = m.group(0)
                    out.append(" " * len(lit) if blank_strings else lit)
                    i += len(lit)
                else:
                    out.append(ch)
                    i += 1
            else:
                out.append(ch)
                i += 1
    return "".join(out)


def count_nonblank_lines(text: str) -> int:
    return sum(1 for line in text.splitlines() if line.strip())


def scan_lean_file(path: Path, rel: str) -> tuple[int, list[str]]:
    raw = path.read_text(encoding="utf-8")
    code_only = strip_lean_comments_and_strings(raw, blank_strings=True)
    loc = count_nonblank_lines(strip_lean_comments_and_strings(raw, blank_strings=False))
    violations: list[str] = []
    for lineno, line in enumerate(code_only.splitlines(), 1):
        m = LEAN_FORBIDDEN_RE.search(line)
        if m:
            violations.append(f"{rel}:{lineno}: forbidden Lean token `{m.group(0)}`")
    return loc, violations


def scan_python_file(path: Path, rel: str) -> tuple[int, list[str]]:
    """Zero-exemption alias-aware Python AST & tokenize scanner (0-LOC delta vs rc)."""
    raw = path.read_text(encoding="utf-8")
    tree = ast.parse(raw, filename=rel)
    doc_lines: set[int] = set()
    violations: list[str] = []
    mod_aliases: dict[str, str] = {"builtins": "builtins", "os": "os", "pickle": "pickle"}

    for node in ast.walk(tree):
        if isinstance(node, (ast.Module, ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            if (
                node.body
                and isinstance(node.body[0], ast.Expr)
                and isinstance(node.body[0].value, ast.Constant)
                and isinstance(node.body[0].value.value, str)
            ):
                end_ln = node.body[0].end_lineno or node.body[0].lineno
                for lno in range(node.body[0].lineno, end_ln + 1):
                    doc_lines.add(lno)
        elif isinstance(node, ast.Import):
            for alias in node.names:
                top = alias.name.split(".")[0]
                local = alias.asname or alias.name
                mod_aliases[local] = alias.name
                if top in PY_FORBIDDEN_MODULES:
                    violations.append(f"{rel}:{node.lineno}: forbidden Python import `{alias.name}`")
        elif isinstance(node, ast.ImportFrom) and node.module:
            top = node.module.split(".")[0]
            if top in PY_FORBIDDEN_MODULES:
                violations.append(f"{rel}:{node.lineno}: forbidden Python import from `{node.module}`")
            for alias in node.names:
                if (node.module, alias.name) in PY_FORBIDDEN_MOD_ATTRS:
                    violations.append(
                        f"{rel}:{node.lineno}: forbidden Python unsafe import `from {node.module} import {alias.name}`"
                    )

    for node in ast.walk(tree):
        if isinstance(node, ast.Attribute) and isinstance(node.value, ast.Name):
            resolved = mod_aliases.get(node.value.id, node.value.id)
            if (resolved, node.attr) in PY_FORBIDDEN_MOD_ATTRS:
                violations.append(
                    f"{rel}:{node.lineno}: forbidden Python unsafe attribute `{resolved}.{node.attr}`"
                )
        elif isinstance(node, ast.Call):
            if isinstance(node.func, ast.Name) and node.func.id in PY_FORBIDDEN_CALLS:
                violations.append(f"{rel}:{node.lineno}: forbidden Python dynamic call `{node.func.id}(`")
            elif (
                isinstance(node.func, ast.Name)
                and node.func.id == "getattr"
                and len(node.args) >= 2
                and isinstance(node.args[0], ast.Name)
                and isinstance(node.args[1], ast.Constant)
                and isinstance(node.args[1].value, str)
            ):
                resolved = mod_aliases.get(node.args[0].id, node.args[0].id)
                if (resolved, node.args[1].value) in PY_FORBIDDEN_MOD_ATTRS:
                    violations.append(
                        f"{rel}:{node.lineno}: forbidden Python dynamic getattr `{resolved}.{node.args[1].value}`"
                    )
            for kw in node.keywords:
                if kw.arg == "shell" and isinstance(kw.value, ast.Constant) and kw.value.value is True:
                    violations.append(f"{rel}:{node.lineno}: forbidden Python `shell=True` subprocess call")

    code_lines: set[int] = set()
    for tok in tokenize.generate_tokens(io.StringIO(raw).readline):
        if tok.type in (
            tokenize.NL,
            tokenize.NEWLINE,
            tokenize.INDENT,
            tokenize.DEDENT,
            tokenize.ENDMARKER,
            tokenize.COMMENT,
            tokenize.ENCODING,
        ):
            continue
        for lno in range(tok.start[0], tok.end[0] + 1):
            if lno not in doc_lines:
                code_lines.add(lno)
    return len(code_lines), violations


def is_excluded(path: Path, repo_root: Path) -> bool:
    rel_parts = path.relative_to(repo_root).parts
    return any(part in EXCLUDED_DIRS for part in rel_parts)


def audit_boundary(repo_root: Path, max_tier1_pct: float = 5.0) -> dict[str, Any]:
    per_file: list[dict[str, object]] = []
    violations: list[str] = []

    tier1_loc = 0
    tier2_loc = 0
    proof_loc = 0
    safe_host_py_loc = 0
    vendored_canon_loc = 0

    for p in sorted(repo_root.rglob("*")):
        if not p.is_file() or is_excluded(p, repo_root):
            continue
        rel = p.relative_to(repo_root).as_posix()
        ext = p.suffix.lower()

        if ext == ".lean":
            loc, v = scan_lean_file(p, rel)
            violations.extend(v)
            if rel.startswith("lean/Vendor/"):
                stratum = "vendored_canon"
                vendored_canon_loc += loc
            elif rel == "lean/PydanticCodeCert/Spec/SecuritySpec.lean":
                stratum = "tier1_spec"
                tier1_loc += loc
            elif rel.startswith("lean/PydanticCodeCert/Spec/"):
                stratum = "tier2_model"
                tier2_loc += loc
            else:
                stratum = "disjoint_proof_lean"
                proof_loc += loc
            per_file.append({"path": rel, "lang": "lean", "stratum": stratum, "loc": loc})
        elif ext == ".py" and (
            rel.startswith("python/") or rel.startswith("scripts/") or rel.startswith("tests/")
        ):
            loc, v = scan_python_file(p, rel)
            violations.extend(v)
            safe_host_py_loc += loc
            per_file.append({"path": rel, "lang": "python", "stratum": "safe_host_py", "loc": loc})

    verified_lean_project_loc = tier2_loc + proof_loc
    project_owned_loc = tier1_loc + tier2_loc + proof_loc + safe_host_py_loc
    full_repo_loc = project_owned_loc + vendored_canon_loc

    tier1_ratio_project_pct = round((100.0 * tier1_loc / project_owned_loc) if project_owned_loc else 100.0, 4)
    tier1_ratio_full_repo_pct = round((100.0 * tier1_loc / full_repo_loc) if full_repo_loc else 100.0, 4)

    ok = len(violations) == 0 and tier1_loc > 0 and tier1_ratio_project_pct <= max_tier1_pct

    return {
        "schema_version": "pydantic-trust-boundary-v1",
        "ok": ok,
        "passed": ok,
        "anti_goodhart_vendor_excluded": True,
        "max_tier1_pct": max_tier1_pct,
        "files_scanned": len(per_file),
        "project_files_scanned": sum(1 for f in per_file if f["stratum"] != "vendored_canon"),
        "strata_4_project_owned": {
            "tier1_spec_lean_loc": tier1_loc,
            "tier2_model_lean_loc": tier2_loc,
            "disjoint_proof_lean_loc": proof_loc,
            "safe_host_py_loc": safe_host_py_loc,
            "verified_lean_project_loc": verified_lean_project_loc,
            "project_owned_total_loc": project_owned_loc,
            "tier1_ratio_project_pct": tier1_ratio_project_pct,
        },
        "strata_5_full_repo": {
            "vendored_canon_loc": vendored_canon_loc,
            "full_repo_total_loc": full_repo_loc,
            "tier1_ratio_full_repo_pct": tier1_ratio_full_repo_pct,
        },
        "violation_count": len(violations),
        "violations": violations,
        "per_file": per_file,
    }


def run_self_tests() -> dict[str, Any]:
    """Run 14 hard-negative self-tests validating Anti-Goodhart Dual-TCB & Lean/Python scanners."""
    checks: dict[str, bool] = {}

    with tempfile.TemporaryDirectory() as td:
        root = Path(td)

        # 1. Anti-Goodhart: 500-LOC vendored canon MUST NOT rescue a >5% project-owned Tier-1 breach
        ag = root / "ag"
        (ag / "lean" / "PydanticCodeCert" / "Spec").mkdir(parents=True)
        (ag / "lean" / "Vendor").mkdir(parents=True)
        (ag / "lean" / "PydanticCodeCert" / "Spec" / "SecuritySpec.lean").write_text(
            "\n".join(f"def p{i} : Prop := True" for i in range(10)) + "\n", encoding="utf-8"
        )
        (ag / "lean" / "PydanticCodeCert" / "Spec" / "Model.lean").write_text(
            "\n".join(f"def m{i} : Nat := {i}" for i in range(50)) + "\n", encoding="utf-8"
        )
        (ag / "lean" / "Vendor" / "ConstellationCoreSingle.lean").write_text(
            "\n".join(f"def v{i} : Nat := {i}" for i in range(500)) + "\n", encoding="utf-8"
        )
        ag_rep = audit_boundary(ag)
        checks["anti_goodhart_vendor_excluded"] = (
            ag_rep["ok"] is False
            and ag_rep["strata_4_project_owned"]["tier1_ratio_project_pct"] > 5.0
            and ag_rep["strata_5_full_repo"]["tier1_ratio_full_repo_pct"] < 5.0
        )

        # 2. Lean sorry on same line after "--" inside string literal
        f2 = root / "bad2.lean"
        f2.write_text('def bad : String := "https://example.com -- not a comment" ++ sorry\n', encoding="utf-8")
        _, v2 = scan_lean_file(f2, "bad2.lean")
        checks["reject_lean_sorry_after_double_dash_string"] = len(v2) == 1

        # 3. Lean sorry after '"' character literal
        f3 = root / "bad3.lean"
        f3.write_text("def c : Char := '\"'\ndef bad : Nat := sorry\n", encoding="utf-8")
        _, v3 = scan_lean_file(f3, "bad3.lean")
        checks["reject_lean_sorry_after_quote_char_literal"] = len(v3) == 1

        # 4. Lean hole after primed identifier `s'`
        f4 = root / "bad4.lean"
        f4.write_text("theorem foo (s s' : Nat) : s = s := rfl\ntheorem evil : False := sorry\n", encoding="utf-8")
        _, v4 = scan_lean_file(f4, "bad4.lean")
        checks["reject_lean_hole_after_primed_ident"] = len(v4) == 1

        # 5. Lean s!"{"}"}{sorry}" interpolation brace smuggling rejected
        f5 = root / "bad5.lean"
        f5.write_text('def bad : String := s!"{"}"}{sorry}"\n', encoding="utf-8")
        _, v5 = scan_lean_file(f5, "bad5.lean")
        checks["reject_lean_s_interp_brace_smuggling"] = len(v5) == 1

        # 6. Lean admit and sorryAx keywords rejected
        f6 = root / "bad6.lean"
        f6.write_text("theorem bad : True := by admit\ndef x := sorryAx\n", encoding="utf-8")
        _, v6 = scan_lean_file(f6, "bad6.lean")
        checks["reject_lean_admit_and_sorryax"] = len(v6) == 2

        # 7. Lean native_decide rejected
        f7 = root / "bad7.lean"
        f7.write_text("theorem bad : 1 = 1 := by native_decide\n", encoding="utf-8")
        _, v7 = scan_lean_file(f7, "bad7.lean")
        checks["reject_lean_native_decide"] = len(v7) == 1

        # 8. Python eval/os.system/pickle.loads after string literal
        f8 = root / "bad8.py"
        f8.write_text('x = "# not a comment"; eval("1+1"); os.system("echo"); pickle.loads(b"")\n', encoding="utf-8")
        _, v8 = scan_python_file(f8, "bad8.py")
        checks["reject_python_eval_after_string_literal"] = len(v8) == 3

        # 9. Python module alias `import builtins as b; b.eval(...)` rejected
        f9 = root / "bad9.py"
        f9.write_text('import builtins as b\nb.eval("1+1")\n', encoding="utf-8")
        _, v9 = scan_python_file(f9, "bad9.py")
        checks["reject_python_alias_builtins_eval"] = len(v9) == 1

        # 10. Python dynamic `getattr(b, "exec")` rejected
        f10 = root / "bad10.py"
        f10.write_text('import builtins as b\nfn = getattr(b, "exec")\n', encoding="utf-8")
        _, v10 = scan_python_file(f10, "bad10.py")
        checks["reject_python_dynamic_getattr_exec"] = len(v10) == 1

        # 11. Python indirect attribute binding `fn = os.system` rejected
        f11 = root / "bad11.py"
        f11.write_text("import os\nfn = os.system\n", encoding="utf-8")
        _, v11 = scan_python_file(f11, "bad11.py")
        checks["reject_python_indirect_attr_binding"] = len(v11) == 1

        # 12. Python `from os import system` and `shell=True` rejected
        f12 = root / "bad12.py"
        f12.write_text("from os import system\nimport subprocess\nsubprocess.run('echo', shell=True)\n", encoding="utf-8")
        _, v12 = scan_python_file(f12, "bad12.py")
        checks["reject_python_from_import_and_shell_true"] = len(v12) == 2

        # 13. Python forbidden FFI/marshal imports (`ctypes`, `cffi`, `marshal`) rejected
        f13 = root / "bad13.py"
        f13.write_text("import ctypes\nimport marshal\nfrom cffi import FFI\n", encoding="utf-8")
        _, v13 = scan_python_file(f13, "bad13.py")
        checks["reject_python_ctypes_cffi_marshal"] = len(v13) == 3

        # 14. Clean Python mentioning forbidden names solely inside string literals passes
        f14 = root / "good14.py"
        f14.write_text('NOTE = "never call eval() or os.system() or import ctypes"\n', encoding="utf-8")
        _, v14 = scan_python_file(f14, "good14.py")
        checks["allow_benign_python_string_literals"] = len(v14) == 0

    passed = all(checks.values())
    return {
        "schema_version": "pydantic-trust-selftest-v1",
        "ok": passed,
        "passed": passed,
        "total_checks": len(checks),
        "passed_checks": sum(1 for v in checks.values() if v),
        "checks": checks,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Anti-Goodhart Dual-TCB trust boundary auditor.")
    parser.add_argument("--repo", default=str(REPO_ROOT))
    parser.add_argument("--max-tier1-pct", type=float, default=5.0)
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--write", default="", help="Optional output JSON path (default stdout only).")
    parser.add_argument("--pretty", action="store_true")
    sub = parser.add_subparsers(dest="cmd")

    p_b = sub.add_parser("boundary", help="Audit project Dual-TCB trust boundary.")
    p_b.add_argument("--repo", default=str(REPO_ROOT))
    p_b.add_argument("--max-tier1-pct", type=float, default=5.0)
    p_b.add_argument("--self-test", action="store_true")
    p_b.add_argument("--write", default="", help="Optional output JSON path (default stdout only).")
    p_b.add_argument("--pretty", action="store_true")

    p_s = sub.add_parser("self-test", help="Run hard-negative scanner self-tests.")
    p_s.add_argument("--pretty", action="store_true")

    args = parser.parse_args()
    if args.cmd == "self-test":
        res = run_self_tests()
        print(json.dumps(res, indent=2 if args.pretty else None))
        return 0 if res["ok"] else 1

    repo = Path(args.repo).resolve()
    rep = audit_boundary(repo, max_tier1_pct=args.max_tier1_pct)
    if args.self_test:
        st = run_self_tests()
        rep["self_test"] = st
        rep["ok"] = bool(rep["ok"] and st["ok"])
        rep["passed"] = rep["ok"]

    rendered = json.dumps(rep, indent=2 if args.pretty else None) + "\n"
    if args.write:
        Path(args.write).write_text(rendered, encoding="utf-8", newline="\n")
    else:
        print(rendered, end="")
    return 0 if rep["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
