/-
  BugInjection H2 Disproof — Reverted `pydantic/v1/types.py` violates `H2UniqueItemsLinearSpec`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.LinearComplexityBounds
import PydanticCodeCert.BugInjection.Historical.H2.Witness

namespace PydanticCodeCert.BugInjection.Historical.H2

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P3
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalUniqueItemsBuggyH2 scalarListAttackW
       H2UniqueItemsLinearSpec
         scalarListAttackW.allBuiltinScalars
         (!pdAllDistinct scalarListAttackW.items)
         scalarListAttackW.items.length
         o.sliceOps o.accepted) := by
  intro h
  have hzero : (pdEvalUniqueItemsBuggyH2 scalarListAttackW).sliceOps = 0 := (h.2.2 rfl).1
  exact Nat.noConfusion hzero

theorem buggy_executes_quadratic_slices :
    (pdEvalUniqueItemsBuggyH2 scalarListAttackW).sliceOps = 4 ∧
    (pdEvalUniqueItemsBuggyH2 scalarListAttackW).compareSteps = 6 :=
  ⟨rfl, rfl⟩

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!inp.allBuiltinScalars || decide ((pdEvalUniqueItemsBuggyH2 inp).sliceOps = 0)) = true) :=
  disproof_forall_bool
    (fun inp => !inp.allBuiltinScalars || decide ((pdEvalUniqueItemsBuggyH2 inp).sliceOps = 0))
    scalarListAttackW rfl

end PydanticCodeCert.BugInjection.Historical.H2
