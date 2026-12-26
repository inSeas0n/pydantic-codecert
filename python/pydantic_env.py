#!/usr/bin/env python3
"""Origin- and version-locked loader for read-only `third_party/pydantic` (`v2.14.4`).

Prevents ambient `site-packages` spoofing during both live parity runs and isolated
`TemporaryDirectory()` CVE-reintroduction runs (`PYDANTIC_EXPECTED_SRC`). Never uses
`assert` so checks remain enforced even under `python -O`.
"""

from __future__ import annotations

import importlib
import os
import sys
from pathlib import Path
from types import ModuleType

REPO_ROOT = Path(__file__).resolve().parent.parent
PINNED_PYDANTIC_VERSION = "2.14.4"
PINNED_PYDANTIC_CORE_VERSION = "2.50.5"


def resolve_pydantic_root(override: str | Path | None = None) -> Path:
    if override is not None:
        return Path(override).resolve()
    env_src = os.environ.get("PYDANTIC_EXPECTED_SRC", "").strip()
    if env_src:
        return Path(env_src).resolve()
    return (REPO_ROOT / "third_party" / "pydantic").resolve()


def load_pinned_pydantic(override: str | Path | None = None) -> tuple[ModuleType, ModuleType, Path]:
    """Import `pydantic` strictly from `expected_root` and verify exact pinned versions."""
    expected_root = resolve_pydantic_root(override)
    if not (expected_root / "pydantic" / "__init__.py").is_file():
        raise RuntimeError(f"Expected pydantic checkout missing at {expected_root}")

    expected_str = str(expected_root)
    if expected_str not in sys.path:
        sys.path.insert(0, expected_str)
    elif sys.path[0] != expected_str:
        sys.path.remove(expected_str)
        sys.path.insert(0, expected_str)

    # Clear any ambient pydantic modules loaded from a different root
    stale = [
        name
        for name, mod in list(sys.modules.items())
        if (name == "pydantic" or name.startswith("pydantic."))
        and getattr(mod, "__file__", None) is not None
        and not Path(str(mod.__file__)).resolve().is_relative_to(expected_root)
    ]
    for name in stale:
        del sys.modules[name]

    pydantic_mod = importlib.import_module("pydantic")
    pydantic_core_mod = importlib.import_module("pydantic_core")

    mod_file = getattr(pydantic_mod, "__file__", None)
    if mod_file is None:
        raise RuntimeError("Imported pydantic module has no __file__ attribute")
    actual_path = Path(str(mod_file)).resolve()
    if not actual_path.is_relative_to(expected_root):
        raise RuntimeError(
            f"Origin lock violation: pydantic loaded from {actual_path}, expected under {expected_root}"
        )

    actual_ver = str(getattr(pydantic_mod, "__version__", ""))
    if actual_ver != PINNED_PYDANTIC_VERSION:
        raise RuntimeError(
            f"Version lock violation: pydantic=={actual_ver!r}, expected {PINNED_PYDANTIC_VERSION!r}"
        )

    actual_core_ver = str(getattr(pydantic_core_mod, "__version__", ""))
    if actual_core_ver != PINNED_PYDANTIC_CORE_VERSION:
        raise RuntimeError(
            f"Core version lock violation: pydantic_core=={actual_core_ver!r}, "
            f"expected {PINNED_PYDANTIC_CORE_VERSION!r}"
        )

    return pydantic_mod, pydantic_core_mod, expected_root
