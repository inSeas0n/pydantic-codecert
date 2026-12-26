/-
  BugInjection M2 Disproof — Mutant `_generate_schema.py` violates `H8TypedDictAliasExtraSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.ExtraFieldIsolation
import PydanticCodeCert.BugInjection.Mutants.M2.Witness

namespace PydanticCodeCert.BugInjection.Mutants.M2

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P2
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalM2Buggy tdConfigForbidAttackW
       H8TypedDictAliasExtraSpec
         tdConfigForbidAttackW.ancestorClosed
         (decide (tdConfigForbidAttackW.configExtra = .forbid))
         tdConfigForbidAttackW.hasExtraKey
         tdConfigForbidAttackW.extraMatchesFieldName
         o.accepted o.fieldOverwritten) := by
  intro h
  have ha : (pdEvalM2Buggy tdConfigForbidAttackW).accepted = false := h.2.1 rfl rfl
  exact Bool.noConfusion ha

theorem buggy_drops_config_extra :
    (pdEvalM2Buggy tdConfigForbidAttackW).effectivePolicy = .ignore ∧
    (pdEvalM2Buggy tdConfigForbidAttackW).accepted = true :=
  ⟨rfl, rfl⟩

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!(decide (inp.configExtra = .forbid) && inp.hasExtraKey) ||
               !(pdEvalM2Buggy inp).accepted) = true) :=
  disproof_forall_bool
    (fun inp => !(decide (inp.configExtra = .forbid) && inp.hasExtraKey) ||
                !(pdEvalM2Buggy inp).accepted)
    tdConfigForbidAttackW rfl

end PydanticCodeCert.BugInjection.Mutants.M2
