/-
  BugInjection H7 NonVacuity — Separates clean v2.14.4 from reverted `PR #13897`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.TemporalWireSanitization
import PydanticCodeCert.BugInjection.Historical.H7.Witness

namespace PydanticCodeCert.BugInjection.Historical.H7

open PydanticCodeCert.Spec.P4
open ConstellationCore.BugCert

theorem clean_accepts_benign : (pdEvalH7Clean emailBenignW).accepted = true := rfl

theorem clean_rejects_cr_and_lf :
    (pdEvalH7Clean emailCrLfAttackW).accepted = false ∧
    (pdEvalH7Clean emailLfAttackW).accepted = false :=
  ⟨rfl, rfl⟩

theorem clean_ne_buggy_h7 : pdEvalH7Clean ≠ pdEvalH7Buggy :=
  nonvacuous_separates pdEvalH7Clean pdEvalH7Buggy emailCrLfAttackW
    (disproof_of_proj_ne (fun o => o.accepted) (by decide))

end PydanticCodeCert.BugInjection.Historical.H7
