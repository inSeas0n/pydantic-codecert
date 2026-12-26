/-
  BugInjection H5 Disproof — Reverted `decimal_places_validator` violates `H5DecimalWholeDigitsSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.NumericFractionBounds
import PydanticCodeCert.BugInjection.Historical.H5.Witness

namespace PydanticCodeCert.BugInjection.Historical.H5

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P1
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalDecimalBuggyH5 decWholeAttackW
       H5DecimalWholeDigitsSpec
         decWholeAttackW.rawPlaces decWholeAttackW.normPlaces decWholeAttackW.maxPlaces
         (pdWholeDigits decWholeAttackW.rawDigits decWholeAttackW.rawPlaces)
         (pdWholeDigits decWholeAttackW.normDigits decWholeAttackW.normPlaces)
         (pdMaxWholeDigits decWholeAttackW.maxDigits decWholeAttackW.maxPlaces)
         o.accepted) := by
  intro h
  have hacc : (pdEvalDecimalBuggyH5 decWholeAttackW).accepted = false := h.2 (by decide) (by decide)
  exact Bool.noConfusion hacc

theorem buggy_accepts_whole_overflow :
    (pdEvalDecimalBuggyH5 decWholeAttackW).accepted = true ∧
    (pdEvalDecimalBuggyH5 decWholeAttackW).wholeDigitsError = false :=
  ⟨rfl, rfl⟩

theorem buggy_not_forall_safe :
    ¬ (∀ inp,
        (!(inp.hasMaxDigits &&
           decide (pdMaxWholeDigits inp.maxDigits inp.maxPlaces < pdWholeDigits inp.rawDigits inp.rawPlaces) &&
           decide (pdMaxWholeDigits inp.maxDigits inp.maxPlaces < pdWholeDigits inp.normDigits inp.normPlaces)) ||
         !(pdEvalDecimalBuggyH5 inp).accepted) = true) :=
  disproof_forall_bool
    (fun inp =>
      !(inp.hasMaxDigits &&
        decide (pdMaxWholeDigits inp.maxDigits inp.maxPlaces < pdWholeDigits inp.rawDigits inp.rawPlaces) &&
        decide (pdMaxWholeDigits inp.maxDigits inp.maxPlaces < pdWholeDigits inp.normDigits inp.normPlaces)) ||
      !(pdEvalDecimalBuggyH5 inp).accepted)
    decWholeAttackW rfl

end PydanticCodeCert.BugInjection.Historical.H5
