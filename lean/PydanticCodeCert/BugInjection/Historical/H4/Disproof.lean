/-
  BugInjection H4 Disproof — Reverted `from_unix_seconds` violates `H4UnixTimestampBoundSpec`
  and `pdH4SysBuggy` operational safety.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.TemporalWireSanitization
import PydanticCodeCert.BugInjection.Historical.H4.Witness

namespace PydanticCodeCert.BugInjection.Historical.H4

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P4
open ConstellationCore.Protocol
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalH4Buggy infUnixAttackW
       H4UnixTimestampBoundSpec true o.clampedToExtreme o.loopDiverged o.loopIters PD_UNIX_MAX_ITERS) := by
  intro h
  have hd : (pdEvalH4Buggy infUnixAttackW).loopDiverged = false := h.2.1
  exact Bool.noConfusion hd

theorem buggy_finite_oversized_unclamped :
    (pdEvalH4Buggy oversizedFiniteAttackW).clampedToExtreme = false ∧
    (pdEvalH4Buggy oversizedFiniteAttackW).loopIters = 5 :=
  ⟨rfl, rfl⟩

theorem buggy_obs_not_safe :
    ¬ (∀ st, Reachable (pdH4SysBuggy true true) st → noViolation st) := by
  let s0 : H4State :=
    { isInfinite := true, exceedsBound := true, stepped := false, clamped := false, diverged := false }
  let s1 : H4State :=
    { isInfinite := true, exceedsBound := true, stepped := true, clamped := false, diverged := true }
  exact obsSys_buggy_refutes_safe (s0 := s0) (s1 := s1) rfl
    (pdH4StepBuggy.divWithoutClamp s0 rfl) rfl

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!(pdEvalH4Buggy inp).loopDiverged) = true) :=
  disproof_forall_bool (fun inp => !(pdEvalH4Buggy inp).loopDiverged) infUnixAttackW rfl

end PydanticCodeCert.BugInjection.Historical.H4
