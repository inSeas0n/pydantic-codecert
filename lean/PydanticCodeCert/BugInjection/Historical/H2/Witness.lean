/-
  BugInjection H2 Witness (`CVE-2026-133422` / `GHSA-49g6-96jj-f7r9` / PR #14101):
  Linear-time scalar `unique_items` vs reverted quadratic `v[i:]` scan.
-/
import PydanticCodeCert.Spec.LinearComplexityBounds

namespace PydanticCodeCert.BugInjection.Historical.H2

open PydanticCodeCert.Spec.P3

def scalarListAttackW : UniqueItemsInput :=
  { allBuiltinScalars := true, items := [1, 2, 3, 4] }

def scalarDupW : UniqueItemsInput :=
  { allBuiltinScalars := true, items := [1, 2, 1] }

end PydanticCodeCert.BugInjection.Historical.H2
