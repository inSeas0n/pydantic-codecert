/-
  BugInjection H4 NonVacuity — Separates clean v2.14.4 from reverted `CVE-2021-29510`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.TemporalWireSanitization
import PydanticCodeCert.BugInjection.Historical.H4.Witness

namespace PydanticCodeCert.BugInjection.Historical.H4

open PydanticCodeCert.Spec.P4
open ConstellationCore.BugCert

theorem clean_clamps_inf_and_oversized :
    (pdEvalH4Clean infUnixAttackW).clampedToExtreme = true ∧
    (pdEvalH4Clean oversizedFiniteAttackW).clampedToExtreme = true :=
  ⟨rfl, rfl⟩

theorem clean_preserves_benign : (pdEvalH4Clean benignUnixW).clampedToExtreme = false := rfl

theorem clean_ne_buggy_h4 : pdEvalH4Clean ≠ pdEvalH4Buggy :=
  nonvacuous_separates pdEvalH4Clean pdEvalH4Buggy infUnixAttackW
    (disproof_of_proj_ne (fun o => o.loopDiverged) (by decide))

end PydanticCodeCert.BugInjection.Historical.H4
