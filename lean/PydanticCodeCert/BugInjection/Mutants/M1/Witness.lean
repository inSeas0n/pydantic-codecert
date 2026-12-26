/-
  BugInjection M1 Witness (Structural Mutant on `CVE-2026-133426` / `GHSA-gj4f-r7mf-jjxh` boundary):
  Replacing `core_schema.fraction_schema()` in `_generate_schema.py` bypasses `MAX_FRACTION_EXPONENT = 4300`.
-/
import PydanticCodeCert.Spec.NumericFractionBounds

namespace PydanticCodeCert.BugInjection.Mutants.M1

open PydanticCodeCert.Spec.P1

def fracExp4301AttackW : FractionInput :=
  { hasExpMarker := true, expSignNeg := false, absExp := 4301, syntaxValid := true }

def fracExpNeg4301AttackW : FractionInput :=
  { hasExpMarker := true, expSignNeg := true, absExp := 4301, syntaxValid := true }

def fracExp4300BenignW : FractionInput :=
  { hasExpMarker := true, expSignNeg := false, absExp := 4300, syntaxValid := true }

end PydanticCodeCert.BugInjection.Mutants.M1
