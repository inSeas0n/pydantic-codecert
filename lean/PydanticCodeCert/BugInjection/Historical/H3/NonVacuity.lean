/-
  BugInjection H3 NonVacuity — Separates clean v2.14.4 from reverted `CVE-2026-133421`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.TemporalWireSanitization
import PydanticCodeCert.BugInjection.Historical.H3.Witness

namespace PydanticCodeCert.BugInjection.Historical.H3

open PydanticCodeCert.Spec.P4
open ConstellationCore.BugCert

theorem clean_accepts_dot : (pdEvalH3Clean dotDurBenignW).matched = true := rfl

theorem clean_rejects_comma_and_alpha :
    (pdEvalH3Clean commaDurAttackW).matched = false ∧
    (pdEvalH3Clean alphaDurAttackW).matched = false :=
  ⟨rfl, rfl⟩

theorem clean_ne_buggy_h3 : pdEvalH3Clean ≠ pdEvalH3Buggy :=
  nonvacuous_separates pdEvalH3Clean pdEvalH3Buggy commaDurAttackW
    (disproof_of_proj_ne (fun o => o.matched) (by decide))

end PydanticCodeCert.BugInjection.Historical.H3
