/-
  BugInjection H4 Witness (`CVE-2021-29510` / `GHSA-5jqp-qgf6-3pvh`):
  Unclamped `from_unix_seconds` loops forever on infinity and corrupts oversized timestamps.
-/
import PydanticCodeCert.Spec.TemporalWireSanitization

namespace PydanticCodeCert.BugInjection.Historical.H4

open PydanticCodeCert.Spec.P4

def infUnixAttackW : UnixTimeInput :=
  { isInfinite := true, absUnits := 0 }

def oversizedFiniteAttackW : UnixTimeInput :=
  { isInfinite := false, absUnits := 1000000000000000 }

def benignUnixW : UnixTimeInput :=
  { isInfinite := false, absUnits := 0 }

end PydanticCodeCert.BugInjection.Historical.H4
