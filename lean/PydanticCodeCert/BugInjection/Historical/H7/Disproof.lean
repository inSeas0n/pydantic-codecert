/-
  BugInjection H7 Disproof — Reverted `pydantic/networks.py` `validate_email`
  violates `H7NameEmailNoCrlfSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.TemporalWireSanitization
import PydanticCodeCert.BugInjection.Historical.H7.Witness

namespace PydanticCodeCert.BugInjection.Historical.H7

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P4
open ConstellationCore.ByteSec
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalH7Buggy emailCrLfAttackW
       H7NameEmailNoCrlfSpec (!noCrLfInject emailCrLfAttackW.rawBytes) o.accepted) := by
  intro h
  have ha : (pdEvalH7Buggy emailCrLfAttackW).accepted = false := h rfl
  exact Bool.noConfusion ha

theorem buggy_lf_also_accepted :
    (pdEvalH7Buggy emailLfAttackW).accepted = true := rfl

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (noCrLfInject inp.rawBytes || !(pdEvalH7Buggy inp).accepted) = true) :=
  disproof_forall_bool (fun inp => noCrLfInject inp.rawBytes || !(pdEvalH7Buggy inp).accepted)
    emailCrLfAttackW rfl

end PydanticCodeCert.BugInjection.Historical.H7
