/-
  BugInjection H2 NonVacuity — Separates clean v2.14.4 from reverted `CVE-2026-133422`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.LinearComplexityBounds
import PydanticCodeCert.BugInjection.Historical.H2.Witness

namespace PydanticCodeCert.BugInjection.Historical.H2

open PydanticCodeCert.Spec.P3
open ConstellationCore.BugCert

theorem clean_zero_slices_scalar : (pdEvalUniqueItemsClean scalarListAttackW).sliceOps = 0 := rfl

theorem clean_rejects_dup : (pdEvalUniqueItemsClean scalarDupW).accepted = false := rfl

theorem clean_ne_buggy_h2 : pdEvalUniqueItemsClean ≠ pdEvalUniqueItemsBuggyH2 :=
  nonvacuous_separates pdEvalUniqueItemsClean pdEvalUniqueItemsBuggyH2 scalarListAttackW
    (disproof_of_proj_ne (fun o => o.sliceOps) (by decide))

end PydanticCodeCert.BugInjection.Historical.H2
