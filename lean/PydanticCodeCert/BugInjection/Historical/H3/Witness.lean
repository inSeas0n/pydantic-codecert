/-
  BugInjection H3 Witness (`CVE-2026-133421` / `GHSA-jfv7-ghgv-gx4x` / PR #14096):
  Unescaped `.` in `iso8601_duration_re` accepts non-dot separators and triggers quadratic backtracking.
-/
import PydanticCodeCert.Spec.TemporalWireSanitization

namespace PydanticCodeCert.BugInjection.Historical.H3

open PydanticCodeCert.Spec.P4

def commaDurAttackW : DurationInput :=
  { hasDotSep := false, hasNonDotSep := true, bodyBytes := [49, 44, 53] }

def alphaDurAttackW : DurationInput :=
  { hasDotSep := false, hasNonDotSep := true, bodyBytes := [49, 97, 53] }

def dotDurBenignW : DurationInput :=
  { hasDotSep := true, hasNonDotSep := false, bodyBytes := [49, 46, 53] }

end PydanticCodeCert.BugInjection.Historical.H3
