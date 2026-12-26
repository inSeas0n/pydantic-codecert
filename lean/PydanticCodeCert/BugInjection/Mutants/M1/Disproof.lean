/-
  BugInjection M1 Disproof — Mutant `_generate_schema.py` violates `C1FractionExponentCapSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.NumericFractionBounds
import PydanticCodeCert.BugInjection.Mutants.M1.Witness

namespace PydanticCodeCert.BugInjection.Mutants.M1

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P1
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (C1FractionExponentCapSpec fracExp4301AttackW.absExp PD_MAX_FRACTION_EXPONENT
        (pdEvalFractionBuggyM1 fracExp4301AttackW).accepted) := by
  intro h
  have ha : (pdEvalFractionBuggyM1 fracExp4301AttackW).accepted = false := h (by decide)
  exact Bool.noConfusion ha

theorem buggy_accepts_neg_4301 :
    (pdEvalFractionBuggyM1 fracExpNeg4301AttackW).accepted = true := rfl

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!(inp.hasExpMarker && decide (PD_MAX_FRACTION_EXPONENT < inp.absExp)) ||
               !(pdEvalFractionBuggyM1 inp).accepted) = true) :=
  disproof_forall_bool
    (fun inp => !(inp.hasExpMarker && decide (PD_MAX_FRACTION_EXPONENT < inp.absExp)) ||
                !(pdEvalFractionBuggyM1 inp).accepted)
    fracExp4301AttackW rfl

end PydanticCodeCert.BugInjection.Mutants.M1
