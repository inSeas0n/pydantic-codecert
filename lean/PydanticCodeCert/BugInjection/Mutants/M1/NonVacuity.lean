/-
  BugInjection M1 NonVacuity — Separates clean v2.14.4 from unbounded `Fraction` mutant M1.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.NumericFractionBounds
import PydanticCodeCert.BugInjection.Mutants.M1.Witness

namespace PydanticCodeCert.BugInjection.Mutants.M1

open PydanticCodeCert.Spec.P1
open ConstellationCore.BugCert

theorem clean_accepts_4300 : (pdEvalFractionClean fracExp4300BenignW).accepted = true := rfl

theorem clean_rejects_pos_and_neg_4301 :
    (pdEvalFractionClean fracExp4301AttackW).accepted = false ∧
    (pdEvalFractionClean fracExpNeg4301AttackW).accepted = false :=
  ⟨rfl, rfl⟩

theorem clean_ne_buggy_m1 : pdEvalFractionClean ≠ pdEvalFractionBuggyM1 :=
  nonvacuous_separates pdEvalFractionClean pdEvalFractionBuggyM1 fracExp4301AttackW
    (disproof_of_proj_ne (fun o => o.accepted) (by decide))

end PydanticCodeCert.BugInjection.Mutants.M1
