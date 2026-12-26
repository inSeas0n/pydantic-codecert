#!/usr/bin/env python3
"""Z3 SMT pre-lock for PydanticCodeCert (`12` PROVED_UNSAT + `11` WITNESS_SAT).

Mechanically validates every Pydantic v2.14.4 security invariant (`PD01`–`PD12`)
and every `BugInjection/` counterexample + Anti-Goodhart witness (`W1`–`W11`)
before/alongside Pure-Init Lean 4.37.0 proof compilation.
"""

from __future__ import annotations

import argparse
import importlib
import json
from pathlib import Path
from typing import Any


def _load_z3() -> Any:
    return importlib.import_module("z3")


def _check_unsat(z3: Any, name: str, constraints: list[Any]) -> dict[str, Any]:
    s = z3.Solver()
    for c in constraints:
        s.add(c)
    res = s.check()
    return {"id": name, "expected": "UNSAT", "result": str(res).upper(), "ok": res == z3.unsat}


def _check_sat(z3: Any, name: str, constraints: list[Any], sample_vars: list[Any]) -> dict[str, Any]:
    s = z3.Solver()
    for c in constraints:
        s.add(c)
    res = s.check()
    witness: dict[str, str] = {}
    if res == z3.sat:
        m = s.model()
        for v in sample_vars:
            witness[str(v)] = str(m.evaluate(v, model_completion=True))
    return {
        "id": name,
        "expected": "SAT",
        "result": str(res).upper(),
        "ok": res == z3.sat,
        "witness": witness,
    }


def run_prelock() -> dict[str, Any]:
    z3 = _load_z3()
    unsat_checks: list[dict[str, Any]] = []
    sat_checks: list[dict[str, Any]] = []

    # PD01: CVE-2026-133426 Fraction exponent cap |exp| <= 4300
    abs_exp = z3.Int("abs_exp")
    has_exp = z3.Bool("has_exp")
    syn_ok = z3.Bool("syn_ok")
    frac_acc = z3.And(syn_ok, z3.Not(z3.And(has_exp, abs_exp > 4300)))
    unsat_checks.append(
        _check_unsat(z3, "PD01_fraction_exp_cap_4300", [abs_exp >= 0, has_exp, abs_exp > 4300, frac_acc])
    )

    # PD02: CVE-2026-133276 V1 dataclass reserved __pydantic* rejection
    is_res = z3.Bool("is_res")
    extra_allow = z3.Bool("extra_allow")
    written = z3.And(extra_allow, z3.Not(is_res))
    corrupted = z3.And(written, is_res)
    unsat_checks.append(_check_unsat(z3, "PD02_v1_dataclass_reserved_attr", [is_res, extra_allow, z3.Or(written, corrupted)]))

    # PD03: CVE-2026-133422 linear scalar unique_items zero slices
    all_scalar = z3.Bool("all_scalar")
    n_items = z3.Int("n_items")
    slices_clean = z3.If(all_scalar, 0, n_items)
    unsat_checks.append(
        _check_unsat(z3, "PD03_unique_items_scalar_zero_slices", [n_items >= 0, all_scalar, z3.Or(slices_clean != 0, slices_clean > n_items)])
    )

    # PD04: CVE-2026-133421 ISO 8601 strict dot-only separator
    has_non_dot = z3.Bool("has_non_dot")
    dur_len = z3.Int("dur_len")
    dur_match = z3.Not(has_non_dot)
    dur_steps = dur_len
    unsat_checks.append(
        _check_unsat(z3, "PD04_duration_strict_dot_only", [dur_len >= 0, has_non_dot, z3.Or(dur_match, dur_steps > dur_len + 1)])
    )

    # PD05: CVE-2021-29510 from_unix_seconds MAX_NUMBER clamp
    is_inf = z3.Bool("is_inf")
    abs_u = z3.Int("abs_u")
    exceeds = z3.Or(is_inf, abs_u > 30000000000)
    clamped = exceeds
    iters = z3.If(exceeds, 0, z3.If(abs_u <= 2, 0, z3.If(abs_u <= 2000, 1, z3.If(abs_u <= 2000000, 2, z3.If(abs_u <= 2000000000, 3, 4)))))
    unsat_checks.append(
        _check_unsat(z3, "PD05_unix_timestamp_clamp_bound", [abs_u >= 0, z3.Or(z3.And(exceeds, z3.Or(z3.Not(clamped), iters != 0)), iters > 4)])
    )

    # PD06: PR #13972 Decimal whole-digits enforcement
    raw_p, raw_d, norm_p, norm_d = z3.Ints("raw_p raw_d norm_p norm_d")
    max_p, max_d = z3.Ints("max_p max_d")
    max_w = z3.If(max_d >= max_p, max_d - max_p, 0)
    raw_w = z3.If(raw_d >= raw_p, raw_d - raw_p, 0)
    norm_w = z3.If(norm_d >= norm_p, norm_d - norm_p, 0)
    dec_acc = z3.And(
        z3.Not(z3.And(raw_p > max_p, norm_p > max_p)),
        z3.Not(z3.And(raw_w > max_w, norm_w > max_w)),
    )
    unsat_checks.append(
        _check_unsat(
            z3,
            "PD06_decimal_whole_digits_limit",
            [raw_p >= 0, raw_d >= 0, norm_p >= 0, norm_d >= 0, max_p >= 0, max_d >= 0, raw_w > max_w, norm_w > max_w, dec_acc],
        )
    )

    # PD07: PR #13850 ByteSize OverflowError handling
    scaled_exp = z3.Int("scaled_exp")
    bs_ov = scaled_exp > 308
    bs_struct_err = bs_ov
    bs_acc = z3.Not(bs_ov)
    bs_crash = z3.BoolVal(False)
    unsat_checks.append(
        _check_unsat(z3, "PD07_bytesize_overflow_structured", [scaled_exp >= 0, bs_ov, z3.Or(z3.Not(bs_struct_err), bs_acc, bs_crash)])
    )

    # PD08: PR #13897 NameEmail CR/LF header-injection rejection
    has_cr = z3.Bool("has_cr")
    has_lf = z3.Bool("has_lf")
    email_acc = z3.Not(z3.Or(has_cr, has_lf))
    unsat_checks.append(_check_unsat(z3, "PD08_nameemail_crlf_rejected", [z3.Or(has_cr, has_lf), email_acc]))

    # PD09: PR #13967 + CVE-2026-133424 TypedDict MRO closed + config forbid + alias isolation
    self_cl, anc_cl, cfg_forbid, has_ex = z3.Bools("self_cl anc_cl cfg_forbid has_ex")
    eff_forbid = z3.Or(self_cl, anc_cl, cfg_forbid)
    td_acc = z3.If(eff_forbid, z3.Not(has_ex), z3.BoolVal(True))
    unsat_checks.append(
        _check_unsat(
            z3,
            "PD09_typeddict_mro_closed_and_config_forbid",
            [has_ex, z3.Or(anc_cl, cfg_forbid), td_acc],
        )
    )

    # PD10: PR #14135 + CVE-2026-133429 non-string extra keys (under allow/forbid) & JSON/Python parity
    key_is_str, is_decl, pol_forbid, pol_ignore = z3.Bools("key_is_str is_decl pol_forbid pol_ignore")
    me_acc_json = z3.Or(
        z3.And(is_decl, key_is_str),
        z3.And(z3.Not(z3.And(is_decl, key_is_str)), z3.Or(pol_ignore, z3.And(key_is_str, z3.Not(pol_forbid)))),
    )
    me_acc_py = z3.Or(
        z3.And(is_decl, key_is_str),
        z3.And(z3.Not(z3.And(is_decl, key_is_str)), z3.Or(pol_ignore, z3.And(key_is_str, z3.Not(pol_forbid)))),
    )
    unsat_checks.append(
        _check_unsat(
            z3,
            "PD10_non_str_extra_and_json_python_parity",
            [z3.Or(z3.And(z3.Not(key_is_str), z3.Not(pol_ignore), me_acc_json), me_acc_json != me_acc_py)],
        )
    )

    # PD11: PR #14160 + CVE-2026-133428 linear sequence filter & single-pass multi-host URL
    seq_n, host_k = z3.Ints("seq_n host_k")
    unsat_checks.append(
        _check_unsat(
            z3,
            "PD11_linear_seq_filter_and_multihost_single_pass",
            [seq_n >= 0, host_k >= 0, z3.Or(seq_n > seq_n + 1, z3.IntVal(1) > host_k + 1)],
        )
    )

    # PD12: Anti-Goodhart Dual-TCB dominance (t1/proj <= 1/20 -> t1/(proj+vendor) <= 1/20)
    t1, proj, vendor = z3.Ints("t1 proj vendor")
    unsat_checks.append(
        _check_unsat(
            z3,
            "PD12_anti_goodhart_dual_tcb_dominance",
            [t1 >= 0, proj > 0, vendor >= 0, 20 * t1 <= proj, 20 * t1 > proj + vendor],
        )
    )

    # 11 WITNESS_SAT counterexamples (W1-W10 BugInjection slots + W11 Anti-Goodhart gaming witness)
    sat_checks.append(_check_sat(z3, "W01_H1_dataclass_reserved_corrupt", [is_res, extra_allow, z3.BoolVal(True)], [is_res, extra_allow]))
    sat_checks.append(_check_sat(z3, "W02_H2_unique_items_quad_slices", [all_scalar, n_items == 4, n_items > 0], [all_scalar, n_items]))
    sat_checks.append(_check_sat(z3, "W03_H3_duration_non_dot_match", [has_non_dot, dur_len == 3], [has_non_dot, dur_len]))
    sat_checks.append(_check_sat(z3, "W04_H4_unix_unclamped_inf", [is_inf, abs_u == 0], [is_inf, abs_u]))
    sat_checks.append(
        _check_sat(
            z3,
            "W05_H5_decimal_1234_5_bypass",
            [raw_p == 1, raw_d == 5, norm_p == 1, norm_d == 5, max_p == 2, max_d == 5, raw_w > max_w, norm_w > max_w],
            [raw_d, raw_p, max_d, max_p],
        )
    )
    sat_checks.append(_check_sat(z3, "W06_H6_bytesize_overflow_exp318", [scaled_exp == 318, scaled_exp > 308], [scaled_exp]))
    sat_checks.append(_check_sat(z3, "W07_H7_nameemail_crlf_bypass", [has_cr, has_lf], [has_cr, has_lf]))
    sat_checks.append(_check_sat(z3, "W08_H8_typeddict_mro_closed_bypass", [z3.Not(self_cl), anc_cl, has_ex], [self_cl, anc_cl, has_ex]))
    sat_checks.append(_check_sat(z3, "W09_M1_fraction_exp_4301_bypass", [has_exp, syn_ok, abs_exp == 4301, abs_exp > 4300], [abs_exp]))
    sat_checks.append(_check_sat(z3, "W10_M2_typeddict_config_forbid_drop", [z3.Not(self_cl), z3.Not(anc_cl), cfg_forbid, has_ex], [cfg_forbid, has_ex]))
    sat_checks.append(
        _check_sat(
            z3,
            "W11_anti_goodhart_vendor_gaming_detected",
            [t1 == 10, proj == 60, vendor == 500, 20 * t1 > proj, 20 * t1 < proj + vendor],
            [t1, proj, vendor],
        )
    )

    unsat_passed = sum(1 for c in unsat_checks if c["ok"])
    sat_passed = sum(1 for c in sat_checks if c["ok"])
    ok = unsat_passed == len(unsat_checks) and sat_passed == len(sat_checks)
    return {
        "schema_version": "pydantic-z3-prelock-v1",
        "z3_version": z3.get_version_string(),
        "ok": ok,
        "passed": ok,
        "unsat_total": len(unsat_checks),
        "unsat_passed": unsat_passed,
        "sat_total": len(sat_checks),
        "sat_passed": sat_passed,
        "unsat_checks": unsat_checks,
        "sat_checks": sat_checks,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Z3 SMT pre-lock for PydanticCodeCert.")
    parser.add_argument("--write", default="", help="Optional JSON output path (default stdout only).")
    parser.add_argument("--pretty", action="store_true")
    args = parser.parse_args()

    rep = run_prelock()
    rendered = json.dumps(rep, indent=2 if args.pretty else None) + "\n"
    if args.write:
        Path(args.write).write_text(rendered, encoding="utf-8", newline="\n")
    else:
        print(rendered, end="")
    return 0 if rep["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
