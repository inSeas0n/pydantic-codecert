/-
  BugInjection H6 Disproof — Reverted `ByteSize._validate` violates `H6ByteSizeOverflowSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.NumericFractionBounds
import PydanticCodeCert.BugInjection.Historical.H6.Witness

namespace PydanticCodeCert.BugInjection.Historical.H6

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P1
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalByteSizeBuggyH6 byteSizeOverflowW
       H6ByteSizeOverflowSpec true o.structuredError o.unhandledOverflow o.accepted) := by
  intro h
  have hu : (pdEvalByteSizeBuggyH6 byteSizeOverflowW).unhandledOverflow = false := h.2
  exact Bool.noConfusion hu

theorem buggy_leaks_unhandled_overflow :
    (pdEvalByteSizeBuggyH6 byteSizeOverflowW).unhandledOverflow = true ∧
    (pdEvalByteSizeBuggyH6 byteSizeOverflowW).structuredError = false :=
  ⟨rfl, rfl⟩

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!(pdEvalByteSizeBuggyH6 inp).unhandledOverflow) = true) :=
  disproof_forall_bool (fun inp => !(pdEvalByteSizeBuggyH6 inp).unhandledOverflow) byteSizeOverflowW rfl

end PydanticCodeCert.BugInjection.Historical.H6
