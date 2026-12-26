/-
  PydanticCodeCert.Proofs.ExtraFieldIsolation — Pillar P2 Soundness Proofs
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.ExtraFieldIsolation

namespace PydanticCodeCert.Proofs.P2

open ConstellationCore.ByteSec
open ConstellationCore.Protocol
open ConstellationCore.BugCert
open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P2

/-- Any byte sequence beginning with `"__pydantic"` is constructively flagged by `pdIsReservedPydanticAttr`. -/
theorem h1_pydantic_prefix_detected (suffix : List Nat) :
    pdIsReservedPydanticAttr (PD_PYDANTIC_PREFIX ++ suffix) = true :=
  isPrefixOf_append PD_PYDANTIC_PREFIX suffix

/-- Concrete witness: `"__pydantic_initialised__"` is reserved. -/
theorem h1_initialised_is_reserved :
    pdIsReservedPydanticAttr
      (PD_PYDANTIC_PREFIX ++ [95, 105, 110, 105, 116, 105, 97, 108, 105, 115, 101, 100, 95, 95]) = true :=
  rfl

/-- Concrete witness: `"__pydantic_validate_values__"` is reserved. -/
theorem h1_validate_values_is_reserved :
    pdIsReservedPydanticAttr
      (PD_PYDANTIC_PREFIX ++ [95, 118, 97, 108, 105, 100, 97, 116, 101, 95, 118, 97, 108, 117, 101, 115, 95, 95]) = true :=
  rfl

/-- Concrete witness: user extra attribute `"ok_extra"` is not reserved. -/
theorem h1_user_extra_not_reserved :
    pdIsReservedPydanticAttr [111, 107, 95, 101, 120, 116, 114, 97] = false :=
  rfl

/-- Universal soundness of `v2.14.4` V1 dataclass `handle_extra_init` (`CVE-2026-133276` / H1). -/
theorem h1_dataclass_clean_satisfies_spec (inp : V1DataclassKwargInput) :
    let o := pdEvalH1Clean inp
    H1DataclassReservedAttrSpec
      (pdIsReservedPydanticAttr inp.attrBytes)
      (decide (inp.policy = .allow))
      o.writtenToDict o.internalCorrupted := by
  unfold pdEvalH1Clean H1DataclassReservedAttrSpec
  cases hpol : inp.policy
  · refine ⟨?_, rfl⟩
    intro _ hall
    exact Bool.noConfusion hall
  · refine ⟨?_, rfl⟩
    intro _ hall
    exact Bool.noConfusion hall
  · cases hres : pdIsReservedPydanticAttr inp.attrBytes
    · refine ⟨?_, rfl⟩
      intro hc _
      exact Bool.noConfusion hc
    · refine ⟨?_, rfl⟩
      intro _ _
      exact ⟨rfl, rfl⟩

/-- Clean `v2.14.4` still allows normal user extra attributes under `extra='allow'`. -/
theorem h1_clean_allows_benign_extra :
    (pdEvalH1Clean { policy := .allow, attrBytes := [111, 107, 95, 101, 120, 116, 114, 97], inDeclaredFields := false }) =
      { writtenToDict := true, internalCorrupted := false } :=
  rfl

/-- Clean `v2.14.4` operational transition system `pdH1SysClean` never violates `noViolation` (`obsSys_clean_safe`). -/
theorem h1_clean_obs_safe (pol : PdExtraPolicy) (attrBytes : List Nat) :
    ∀ st, Reachable (pdH1SysClean pol attrBytes) st → noViolation st := by
  apply obsSys_clean_safe
  · intro s hs
    rw [pdH1InitCore] at hs
    rw [hs]
    rfl
  · intro s s' hstep
    cases hstep with
    | applyKwarg hproc =>
      cases hpol : s.policy
      · rfl
      · rfl
      · cases hres : pdIsReservedPydanticAttr attrBytes <;> rfl

/-- Universal soundness of `v2.14.4` TypedDict MRO `closed` + alias isolation (`PR #13967` + `CVE-2026-133424` / H8 + M2). -/
theorem h8_typeddict_clean_satisfies_spec (inp : TypedDictExtraInput) :
    let o := pdEvalH8Clean inp
    H8TypedDictAliasExtraSpec
      inp.ancestorClosed
      (decide (inp.configExtra = .forbid))
      inp.hasExtraKey
      inp.extraMatchesFieldName
      o.accepted o.fieldOverwritten := by
  unfold pdEvalH8Clean pdResolveTdPolicyClean H8TypedDictAliasExtraSpec
  cases hself : inp.selfClosed
  · cases hanc : inp.ancestorClosed
    · cases hcfg : inp.configExtra
      · refine ⟨?_, ?_, ?_⟩
        · intro hc _; exact Bool.noConfusion hc
        · intro _ hex; rw [hex]; rfl
        · intro _; rfl
      · refine ⟨?_, ?_, ?_⟩
        · intro hc _; exact Bool.noConfusion hc
        · intro hc _; exact Bool.noConfusion hc
        · intro _; rfl
      · refine ⟨?_, ?_, ?_⟩
        · intro hc _; exact Bool.noConfusion hc
        · intro hc _; exact Bool.noConfusion hc
        · intro _; rfl
    · refine ⟨?_, ?_, ?_⟩
      · intro _ hex; rw [hex]; rfl
      · intro _ hex; rw [hex]; rfl
      · intro _; rfl
  · refine ⟨?_, ?_, ?_⟩
    · intro _ hex; rw [hex]; rfl
    · intro _ hex; rw [hex]; rfl
    · intro _; rfl

/-- H8 witness: subclass inheriting `closed=True` from parent rejects extra keys even if `configExtra = .ignore`. -/
theorem h8_inherited_closed_rejects_extra :
    (pdEvalH8Clean
      { selfClosed := false, ancestorClosed := true, configExtra := .ignore,
        hasExtraKey := true, extraMatchesFieldName := false }).accepted = false :=
  rfl

/-- H8 benign witness: subclass inheriting `closed=True` accepts input with no extra keys. -/
theorem h8_inherited_closed_accepts_clean :
    (pdEvalH8Clean
      { selfClosed := false, ancestorClosed := true, configExtra := .ignore,
        hasExtraKey := false, extraMatchesFieldName := false }).accepted = true :=
  rfl

/-- M2 witness: `ConfigDict(extra='forbid')` on non-closed TypedDict rejects extra keys. -/
theorem m2_config_forbid_rejects_extra :
    (pdEvalH8Clean
      { selfClosed := false, ancestorClosed := false, configExtra := .forbid,
        hasExtraKey := true, extraMatchesFieldName := false }).accepted = false :=
  rfl

/-- `CVE-2026-133424` witness: aliased `TypedDict`/dataclass under `extra='allow'` never overwrites declared field. -/
theorem cve133424_aliased_field_not_overwritten (selfC ancC hasEx : Bool) :
    (pdEvalH8Clean
      { selfClosed := selfC, ancestorClosed := ancC, configExtra := .allow,
        hasExtraKey := hasEx, extraMatchesFieldName := true }).fieldOverwritten = false := by
  unfold pdEvalH8Clean pdResolveTdPolicyClean
  cases selfC <;> cases ancC <;> rfl

/-- Universal soundness of `v2.14.4` model extra-key validation (`PR #14135` + `CVE-2026-133429`). -/
theorem c2_model_extra_clean_satisfies_spec (inp : ModelExtraKeyInput) :
    C2CoreExtraAndLinearSpec
      (!inp.keyIsStr && !decide (inp.policy = .ignore))
      (inp.fromJson && !inp.isDeclaredOrActiveAlias && inp.isUnusedFieldOrAliasName && decide (inp.policy = .forbid))
      (pdEvalModelExtraClean inp).accepted 1 1 := by
  cases inp with
  | mk pol kstr decl unused fj =>
    unfold pdEvalModelExtraClean C2CoreExtraAndLinearSpec
    cases kstr
    · cases decl <;> cases pol
      · refine ⟨fun _ => rfl, fun _ => rfl, Nat.le_succ 1⟩
      · refine ⟨fun hc => Bool.noConfusion hc, ?_, Nat.le_succ 1⟩
        intro hc; cases fj <;> cases unused <;> exact Bool.noConfusion hc
      · refine ⟨fun _ => rfl, fun _ => rfl, Nat.le_succ 1⟩
      · refine ⟨fun _ => rfl, fun _ => rfl, Nat.le_succ 1⟩
      · refine ⟨fun hc => Bool.noConfusion hc, ?_, Nat.le_succ 1⟩
        intro hc; cases fj <;> cases unused <;> exact Bool.noConfusion hc
      · refine ⟨fun _ => rfl, fun _ => rfl, Nat.le_succ 1⟩
    · cases decl
      · cases pol
        · refine ⟨fun hc => Bool.noConfusion hc, fun _ => rfl, Nat.le_succ 1⟩
        · refine ⟨fun hc => Bool.noConfusion hc, ?_, Nat.le_succ 1⟩
          intro hc; cases fj <;> cases unused <;> exact Bool.noConfusion hc
        · refine ⟨fun hc => Bool.noConfusion hc, ?_, Nat.le_succ 1⟩
          intro hc; cases fj <;> cases unused <;> exact Bool.noConfusion hc
      · refine ⟨fun hc => Bool.noConfusion hc, ?_, Nat.le_succ 1⟩
        intro hc; cases fj <;> cases unused <;> cases pol <;> exact Bool.noConfusion hc

/-- `PR #14135`: non-string extra key is unconditionally rejected under `allow` and `forbid`. -/
theorem pr14135_non_str_extra_rejected_allow_forbid (decl unused fj : Bool) :
    (pdEvalModelExtraClean
      { policy := .allow, keyIsStr := false, isDeclaredOrActiveAlias := decl,
        isUnusedFieldOrAliasName := unused, fromJson := fj }) =
      { accepted := false, nonStrRejected := true, extraForbidden := false } ∧
    (pdEvalModelExtraClean
      { policy := .forbid, keyIsStr := false, isDeclaredOrActiveAlias := decl,
        isUnusedFieldOrAliasName := unused, fromJson := fj }) =
      { accepted := false, nonStrRejected := true, extraForbidden := false } := by
  unfold pdEvalModelExtraClean
  cases decl <;> exact ⟨rfl, rfl⟩

/-- `CVE-2026-133429` (`PR #13275`): JSON and Python model validation produce identical outcomes on every key. -/
theorem cve133429_json_python_extra_parity (pol : PdExtraPolicy) (kstr decl unused : Bool) :
    pdEvalModelExtraClean
      { policy := pol, keyIsStr := kstr, isDeclaredOrActiveAlias := decl,
        isUnusedFieldOrAliasName := unused, fromJson := true } =
    pdEvalModelExtraClean
      { policy := pol, keyIsStr := kstr, isDeclaredOrActiveAlias := decl,
        isUnusedFieldOrAliasName := unused, fromJson := false } := by
  unfold pdEvalModelExtraClean
  cases kstr <;> cases decl <;> cases pol <;> rfl

/-- `CVE-2026-133429` witness: JSON unused field name (`{"page_size": 50}` with camel alias + `extra='forbid'`) rejected. -/
theorem cve133429_json_unused_alias_forbid_rejected :
    (pdEvalModelExtraClean
      { policy := .forbid, keyIsStr := true, isDeclaredOrActiveAlias := false,
        isUnusedFieldOrAliasName := true, fromJson := true }) =
      { accepted := false, nonStrRejected := false, extraForbidden := true } :=
  rfl

end PydanticCodeCert.Proofs.P2
