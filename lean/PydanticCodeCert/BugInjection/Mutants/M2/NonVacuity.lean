/-
  BugInjection M2 NonVacuity — Separates clean v2.14.4 from mutant M2.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.ExtraFieldIsolation
import PydanticCodeCert.BugInjection.Mutants.M2.Witness

namespace PydanticCodeCert.BugInjection.Mutants.M2

open PydanticCodeCert.Spec.P2
open ConstellationCore.BugCert

theorem clean_accepts_clean_td : (pdEvalH8Clean tdConfigForbidBenignW).accepted = true := rfl

theorem clean_rejects_config_forbid_extra :
    (pdEvalH8Clean tdConfigForbidAttackW).accepted = false := rfl

theorem clean_ne_buggy_m2 : pdEvalH8Clean ≠ pdEvalM2Buggy :=
  nonvacuous_separates pdEvalH8Clean pdEvalM2Buggy tdConfigForbidAttackW
    (disproof_of_proj_ne (fun o => o.accepted) (by decide))

end PydanticCodeCert.BugInjection.Mutants.M2
