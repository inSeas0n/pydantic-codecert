/-
  BugInjection H8 NonVacuity — Separates clean v2.14.4 from reverted `PR #13967`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.ExtraFieldIsolation
import PydanticCodeCert.BugInjection.Historical.H8.Witness

namespace PydanticCodeCert.BugInjection.Historical.H8

open PydanticCodeCert.Spec.P2
open ConstellationCore.BugCert

theorem clean_accepts_no_extra : (pdEvalH8Clean tdInheritedClosedBenignW).accepted = true := rfl

theorem clean_rejects_inherited_closed_extra :
    (pdEvalH8Clean tdInheritedClosedAttackW).accepted = false := rfl

theorem clean_ne_buggy_h8 : pdEvalH8Clean ≠ pdEvalH8Buggy :=
  nonvacuous_separates pdEvalH8Clean pdEvalH8Buggy tdInheritedClosedAttackW
    (disproof_of_proj_ne (fun o => o.accepted) (by decide))

end PydanticCodeCert.BugInjection.Historical.H8
