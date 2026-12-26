#!/usr/bin/env python3
"""Origin-locked live CPython BugInjection witness runner for `pydantic/pydantic@v2.14.4`.

Drives unmodified `third_party/pydantic` (or a patched `TemporaryDirectory()` copy via
`--pydantic-root` / `PYDANTIC_EXPECTED_SRC`) across all 10 BugInjection slots (`H1`–`H8`, `M1`–`M2`).
Clean `v2.14.4` prints `PASS_CLEAN_<ID>` and exits `0`; reverted/mutated code emits the
canonical `WITNESS_*` token and exits `1`.
"""

from __future__ import annotations

import argparse
import datetime
import importlib
import sys
import types
import warnings
from decimal import Decimal
from fractions import Fraction
from pathlib import Path
from typing import Annotated, Any

from typing_extensions import TypedDict

REPO_ROOT = Path(__file__).resolve().parent.parent
if str(REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(REPO_ROOT))


def _load_env_mod() -> Any:
    return importlib.import_module("python.pydantic_env")

WITNESS_TOKENS: dict[str, str] = {
    "H1": "WITNESS_H1_V1_DATACLASS_PYDANTIC_ATTR_OVERWRITE",
    "H2": "WITNESS_H2_UNIQUE_ITEMS_QUADRATIC_REGRESSION",
    "H3": "WITNESS_H3_ISO8601_DURATION_NON_DOT_SEPARATOR",
    "H4": "WITNESS_H4_UNIX_TIMESTAMP_CLAMP_BYPASS",
    "H5": "WITNESS_H5_DECIMAL_WHOLE_DIGITS_BYPASS",
    "H6": "WITNESS_H6_BYTESIZE_OVERFLOW_CRASH",
    "H7": "WITNESS_H7_NAMEEMAIL_CRLF_INJECTION",
    "H8": "WITNESS_H8_TYPEDDICT_INHERITED_CLOSED_BYPASS",
    "M1": "WITNESS_M1_FRACTION_EXPONENT_CAP_BYPASS_MUTANT",
    "M2": "WITNESS_M2_TYPEDDICT_CONFIG_EXTRA_FORBID_MUTANT",
}


def _patch_attr(obj: Any, attr: str, value: Any) -> None:
    setattr(obj, attr, value)


class _CountingSliceList(list[int]):
    """Subclasses `list` strictly to observe whether `unique_items_validator` executes `v[i:]` slices."""

    def __init__(self, values: range) -> None:
        super().__init__(values)
        self.slice_count = 0

    def __getitem__(self, idx: Any) -> Any:
        if isinstance(idx, slice):
            self.slice_count += 1
        return super().__getitem__(idx)


def check_h1(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        from pydantic.v1 import dataclasses as v1_dc

        @v1_dc.dataclass(config={"extra": "allow"})
        class V1AllowDC:
            x: int

        dc_ctor: Any = V1AllowDC
        inst = dc_ctor(x=1, __pydantic_initialised__=False, ok_extra=42)
        if getattr(inst, "__pydantic_initialised__", None) is not True:
            failures.append("clause1:__pydantic_initialised___overwritten_to_False")
        if getattr(inst, "ok_extra", None) != 42:
            failures.append("clause1:benign_extra_missing")

        bypassed = False
        try:
            dc_ctor(x="not_an_int", __pydantic_validate_values__=lambda: None)
            bypassed = True
        except Exception:
            bypassed = False
        if bypassed:
            failures.append("clause2:__pydantic_validate_values___hijacked_validation_bypass")
    return failures


def check_h2(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        from pydantic.v1.types import ConstrainedList

        csl = _CountingSliceList(range(256))
        out = ConstrainedList.unique_items_validator(csl)
        if out is None or len(out) != 256:
            failures.append("clause1:valid_scalar_list_altered")
        if csl.slice_count != 0:
            failures.append(f"clause2:quadratic_slice_regression_count={csl.slice_count}")

        dup_rejected = False
        try:
            ConstrainedList.unique_items_validator([1, 2, 1])
        except ValueError:
            dup_rejected = True
        if not dup_rejected:
            failures.append("clause3:duplicate_scalar_not_rejected")
    return failures


def check_h3(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        from pydantic.v1.datetime_parse import iso8601_duration_re, parse_duration
        from pydantic.v1.errors import DurationError

        if parse_duration("PT1.5S") != datetime.timedelta(seconds=1.5):
            failures.append("clause1:benign_dot_duration_failed")
        for bad in ("PT1,5S", "P1a2D", "PT1x2M"):
            if iso8601_duration_re.match(bad) is not None:
                failures.append(f"clause2:non_dot_regex_matched={bad}")
            try:
                parse_duration(bad)
                failures.append(f"clause3:non_dot_accepted={bad}")
            except DurationError:
                pass
            except ValueError as exc:
                failures.append(f"clause3:unhandled_float_ValueError={bad}:{exc}")
    return failures


def check_h4(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        from pydantic.v1.datetime_parse import from_unix_seconds

        # Finite value strictly > MAX_NUMBER (3e20) terminates fast even when reverted,
        # cleanly distinguishing clamped datetime.max from loop-corrupted 2286-11-20.
        big_dt = from_unix_seconds(1e25)
        if big_dt != datetime.datetime.max:
            failures.append(f"clause1:oversized_not_clamped_to_max={big_dt.isoformat()}")
        neg_dt = from_unix_seconds(-1e25)
        if neg_dt != datetime.datetime.min:
            failures.append(f"clause2:neg_oversized_not_clamped_to_min={neg_dt.isoformat()}")
    return failures


def check_h5(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    ta = pydantic_mod.TypeAdapter(Annotated[Any, pydantic_mod.Field(max_digits=5, decimal_places=2)])
    if ta.validate_python(Decimal("123.45")) != Decimal("123.45"):
        failures.append("clause1:benign_decimal_failed")

    rejected_whole = False
    try:
        ta.validate_python(Decimal("1234.5"))
    except pydantic_mod.ValidationError as exc:
        if any(e["type"] == "decimal_whole_digits" for e in exc.errors()):
            rejected_whole = True
    if not rejected_whole:
        failures.append("clause2:decimal_whole_digits_1234_5_bypassed")
    return failures


def check_h6(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    ta = pydantic_mod.TypeAdapter(pydantic_mod.ByteSize)
    if int(ta.validate_python("50 KB")) != 50_000:
        failures.append("clause1:benign_bytesize_failed")

    caught_structured = False
    try:
        ta.validate_python("9" * 300 + " EB")
    except pydantic_mod.ValidationError as exc:
        if any(e["type"] == "byte_size" for e in exc.errors()):
            caught_structured = True
    except OverflowError:
        failures.append("clause2:unhandled_OverflowError_leaked")
    if not caught_structured and not failures:
        failures.append("clause2:overflow_bytesize_not_rejected")
    return failures


def check_h7(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    import pydantic.networks as pn
    from pydantic_core import PydanticCustomError

    orig_ev = pn.email_validator
    try:
        _patch_attr(
            pn,
            "email_validator",
            types.SimpleNamespace(
                validate_email=lambda addr, check_deliverability=False: types.SimpleNamespace(
                    local_part=addr.split("@")[0], normalized=addr
                ),
                EmailNotValidError=ValueError,
            ),
        )
        ok_name, ok_email = pn.validate_email("Alice <alice@example.com>")
        if ok_name != "Alice" or ok_email != "alice@example.com":
            failures.append("clause1:benign_name_email_failed")

        for payload in (
            "Alice\r\nBcc: evil@example.com <alice@example.com>",
            "Alice\nBcc: evil@example.com <alice@example.com>",
        ):
            rejected_crlf = False
            try:
                pn.validate_email(payload)
            except PydanticCustomError as exc:
                if "Carriage return and line feed" in str(exc):
                    rejected_crlf = True
            if not rejected_crlf:
                failures.append(f"clause2:crlf_header_injection_bypassed={payload!r}")
    finally:
        _patch_attr(pn, "email_validator", orig_ev)
    return failures


def check_h8(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []

    class BaseClosedTD(TypedDict, closed=True):
        a: int

    class SubClosedTD(BaseClosedTD):
        pass

    ta = pydantic_mod.TypeAdapter(SubClosedTD)
    if ta.validate_python({"a": 1}) != {"a": 1}:
        failures.append("clause1:benign_sub_closed_td_failed")

    rejected = False
    try:
        ta.validate_python({"a": 1, "c": 99})
    except pydantic_mod.ValidationError as exc:
        if any(e["type"] == "extra_forbidden" for e in exc.errors()):
            rejected = True
    if not rejected:
        failures.append("clause2:inherited_closed_typeddict_extra_bypassed")
    return failures


def check_m1(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []
    ta = pydantic_mod.TypeAdapter(Fraction)
    if ta.validate_python("1e4300") != Fraction(10**4300):
        failures.append("clause1:benign_1e4300_failed")

    for bad in ("1e4301", "1e-4301"):
        rejected = False
        try:
            ta.validate_python(bad)
        except pydantic_mod.ValidationError as exc:
            if any(e["type"] == "fraction_parsing" for e in exc.errors()):
                rejected = True
        if not rejected:
            failures.append(f"clause2:fraction_exponent_cap_bypassed={bad}")
    return failures


def check_m2(pydantic_mod: Any) -> list[str]:
    failures: list[str] = []

    class StrictConfigTD(TypedDict):
        a: int

    _patch_attr(StrictConfigTD, "__pydantic_config__", pydantic_mod.ConfigDict(extra="forbid"))
    ta = pydantic_mod.TypeAdapter(StrictConfigTD)
    if ta.validate_python({"a": 1}) != {"a": 1}:
        failures.append("clause1:benign_strict_config_td_failed")

    rejected = False
    try:
        ta.validate_python({"a": 1, "evil_extra": 2})
    except pydantic_mod.ValidationError as exc:
        if any(e["type"] == "extra_forbidden" for e in exc.errors()):
            rejected = True
    if not rejected:
        failures.append("clause2:typeddict_config_extra_forbid_bypassed")
    return failures


CASE_HANDLERS = {
    "H1": check_h1,
    "H2": check_h2,
    "H3": check_h3,
    "H4": check_h4,
    "H5": check_h5,
    "H6": check_h6,
    "H7": check_h7,
    "H8": check_h8,
    "M1": check_m1,
    "M2": check_m2,
}


def main() -> int:
    parser = argparse.ArgumentParser(description="Live CPython witness runner for PydanticCodeCert.")
    parser.add_argument("--case", required=True, help="Case ID (H1..H8, M1, M2, or ALL).")
    parser.add_argument("--pydantic-root", default=None, help="Override path to third_party/pydantic.")
    args = parser.parse_args()

    pydantic_mod, _core_mod, resolved_root = _load_env_mod().load_pinned_pydantic(args.pydantic_root)
    cases = list(CASE_HANDLERS.keys()) if args.case == "ALL" else [args.case]

    any_fail = False
    for cid in cases:
        if cid not in CASE_HANDLERS:
            print(f"UNKNOWN_CASE:{cid}", file=sys.stderr)
            return 2
        failures = CASE_HANDLERS[cid](pydantic_mod)
        if failures:
            any_fail = True
            token = WITNESS_TOKENS[cid]
            print(f"{token} ({len(failures)} clause(s) violated from {resolved_root.name}): {'; '.join(failures)}")
        else:
            print(f"PASS_CLEAN_{cid}")

    return 1 if any_fail else 0


if __name__ == "__main__":
    raise SystemExit(main())
