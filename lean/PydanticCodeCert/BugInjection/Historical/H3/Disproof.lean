/-
  BugInjection H3 Disproof — Reverted `pydantic/v1/datetime_parse.py` `iso8601_duration_re`
  violates `H3DurationStrictDotSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.TemporalWireSanitization
import PydanticCodeCert.BugInjection.Historical.H3.Witness

namespace PydanticCodeCert.BugInjection.Historical.H3

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P4
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalH3Buggy commaDurAttackW
       H3DurationStrictDotSpec commaDurAttackW.hasNonDotSep
         commaDurAttackW.bodyBytes.length o.scanSteps o.matched o.unhandledCrash) := by
  intro h
  have hm : (pdEvalH3Buggy commaDurAttackW).matched = false := h.1 rfl
  exact Bool.noConfusion hm

theorem buggy_alpha_also_crashes :
    (pdEvalH3Buggy alphaDurAttackW).matched = true ∧
    (pdEvalH3Buggy alphaDurAttackW).unhandledCrash = true :=
  ⟨rfl, rfl⟩

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!(pdEvalH3Buggy inp).unhandledCrash) = true) :=
  disproof_forall_bool (fun inp => !(pdEvalH3Buggy inp).unhandledCrash) commaDurAttackW rfl

end PydanticCodeCert.BugInjection.Historical.H3
