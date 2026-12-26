/-
  BugInjection H6 NonVacuity — Separates clean v2.14.4 from reverted `PR #13850`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.NumericFractionBounds
import PydanticCodeCert.BugInjection.Historical.H6.Witness

namespace PydanticCodeCert.BugInjection.Historical.H6

open PydanticCodeCert.Spec.P1
open ConstellationCore.BugCert

theorem clean_accepts_benign : (pdEvalByteSizeClean byteSizeBenignW).accepted = true := rfl

theorem clean_handles_overflow_cleanly :
    (pdEvalByteSizeClean byteSizeOverflowW).structuredError = true ∧
    (pdEvalByteSizeClean byteSizeOverflowW).unhandledOverflow = false :=
  ⟨rfl, rfl⟩

theorem clean_ne_buggy_h6 : pdEvalByteSizeClean ≠ pdEvalByteSizeBuggyH6 :=
  nonvacuous_separates pdEvalByteSizeClean pdEvalByteSizeBuggyH6 byteSizeOverflowW
    (disproof_of_proj_ne (fun o => o.unhandledOverflow) (by decide))

end PydanticCodeCert.BugInjection.Historical.H6
