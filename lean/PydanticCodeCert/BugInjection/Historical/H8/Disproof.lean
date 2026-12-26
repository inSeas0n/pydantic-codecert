/-
  BugInjection H8 Disproof — Reverted `_get_typed_dict_extra_items` violates `H8TypedDictAliasExtraSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.ExtraFieldIsolation
import PydanticCodeCert.BugInjection.Historical.H8.Witness

namespace PydanticCodeCert.BugInjection.Historical.H8

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P2
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalH8Buggy tdInheritedClosedAttackW
       H8TypedDictAliasExtraSpec
         tdInheritedClosedAttackW.ancestorClosed
         (decide (tdInheritedClosedAttackW.configExtra = .forbid))
         tdInheritedClosedAttackW.hasExtraKey
         tdInheritedClosedAttackW.extraMatchesFieldName
         o.accepted o.fieldOverwritten) := by
  intro h
  have ha : (pdEvalH8Buggy tdInheritedClosedAttackW).accepted = false := h.1 rfl rfl
  exact Bool.noConfusion ha

theorem buggy_ignores_ancestor_closed :
    (pdEvalH8Buggy tdInheritedClosedAttackW).effectivePolicy = .ignore ∧
    (pdEvalH8Buggy tdInheritedClosedAttackW).accepted = true :=
  ⟨rfl, rfl⟩

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!(inp.ancestorClosed && inp.hasExtraKey) || !(pdEvalH8Buggy inp).accepted) = true) :=
  disproof_forall_bool
    (fun inp => !(inp.ancestorClosed && inp.hasExtraKey) || !(pdEvalH8Buggy inp).accepted)
    tdInheritedClosedAttackW rfl

end PydanticCodeCert.BugInjection.Historical.H8
