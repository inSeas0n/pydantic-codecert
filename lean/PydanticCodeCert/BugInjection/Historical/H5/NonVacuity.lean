/-
  BugInjection H5 NonVacuity — Separates clean v2.14.4 from reverted `PR #13972`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.NumericFractionBounds
import PydanticCodeCert.BugInjection.Historical.H5.Witness

namespace PydanticCodeCert.BugInjection.Historical.H5

open PydanticCodeCert.Spec.P1
open ConstellationCore.BugCert

theorem clean_accepts_123_45 : (pdEvalDecimalClean decBenignW).accepted = true := rfl

theorem clean_rejects_1234_5 : (pdEvalDecimalClean decWholeAttackW).accepted = false := rfl

theorem clean_ne_buggy_h5 : pdEvalDecimalClean ≠ pdEvalDecimalBuggyH5 :=
  nonvacuous_separates pdEvalDecimalClean pdEvalDecimalBuggyH5 decWholeAttackW
    (disproof_of_proj_ne (fun o => o.accepted) (by decide))

end PydanticCodeCert.BugInjection.Historical.H5
