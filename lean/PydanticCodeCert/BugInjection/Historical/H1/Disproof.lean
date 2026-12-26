/-
  BugInjection H1 Disproof — Reverted `pydantic/v1/dataclasses.py` violates
  `H1DataclassReservedAttrSpec` and `pdH1SysBuggy` operational safety.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.ExtraFieldIsolation
import PydanticCodeCert.BugInjection.Historical.H1.Witness

namespace PydanticCodeCert.BugInjection.Historical.H1

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P2
open ConstellationCore.Protocol
open ConstellationCore.BugCert

theorem buggy_not_safe :
    ¬ (let o := pdEvalH1Buggy v1DcInitAttackW
       H1DataclassReservedAttrSpec
         (pdIsReservedPydanticAttr v1DcInitAttackW.attrBytes)
         (decide (v1DcInitAttackW.policy = .allow))
         o.writtenToDict o.internalCorrupted) := by
  intro h
  have hc : (pdEvalH1Buggy v1DcInitAttackW).internalCorrupted = false := h.2
  exact Bool.noConfusion hc

theorem buggy_validate_values_also_corrupts :
    (pdEvalH1Buggy v1DcValAttackW).internalCorrupted = true ∧
    (pdEvalH1Buggy v1DcValAttackW).writtenToDict = true :=
  ⟨rfl, rfl⟩

theorem buggy_obs_not_safe :
    ¬ (∀ st, Reachable (pdH1SysBuggy .allow v1DcInitAttackW.attrBytes) st → noViolation st) := by
  let s0 : H1State :=
    { policy := .allow, processed := false, writtenToDict := false, internalCorrupted := false }
  let s1 : H1State :=
    { policy := .allow, processed := true, writtenToDict := true, internalCorrupted := true }
  exact obsSys_buggy_refutes_safe (s0 := s0) (s1 := s1) rfl
    (pdH1StepBuggy.applyKwargBuggy s0 rfl) rfl

theorem buggy_not_forall_safe :
    ¬ (∀ inp, (!(pdEvalH1Buggy inp).internalCorrupted) = true) :=
  disproof_forall_bool (fun inp => !(pdEvalH1Buggy inp).internalCorrupted)
    v1DcInitAttackW rfl

end PydanticCodeCert.BugInjection.Historical.H1
