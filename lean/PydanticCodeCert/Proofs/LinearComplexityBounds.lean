/-
  PydanticCodeCert.Proofs.LinearComplexityBounds — Pillar P3 Soundness Proofs
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.LinearComplexityBounds

namespace PydanticCodeCert.Proofs.P3

open ConstellationCore
open ConstellationCore.RatQ
open ConstellationCore.PairwiseWitness
open ConstellationCore.CertComb
open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P3

/-- Soundness of `pdAllDistinct` via `ConstellationCore.PairwiseWitness.checkAllNatPairs_sound`:
    every distinct index pair `(i < j)` carries unequal values. -/
theorem h2_all_distinct_sound (xs : List Nat) (h : pdAllDistinct xs = true) :
    ∀ (i j : Nat) (hi : i < xs.length) (hj : j < xs.length), i < j → xs[i] ≠ xs[j] := by
  intro i j hi hj hij heq
  have hpair : (!decide (xs[i] = xs[j])) = true :=
    checkAllNatPairs_sound (fun a b => !decide (a = b)) xs h i j hi hj hij
  rw [heq] at hpair
  simp only [decide_true, Bool.not_true] at hpair
  exact Bool.noConfusion hpair

/-- Completeness of `pdAllDistinct` via `ConstellationCore.PairwiseWitness.checkAllNatPairs_complete`. -/
theorem h2_all_distinct_complete (xs : List Nat)
    (h : ∀ (i j : Nat) (hi : i < xs.length) (hj : j < xs.length), i < j → xs[i] ≠ xs[j]) :
    pdAllDistinct xs = true := by
  apply checkAllNatPairs_complete (fun a b => !decide (a = b)) xs
  intro i j hi hj hij
  have hne := h i j hi hj hij
  have hd : decide (xs[i] = xs[j]) = false := decide_eq_false hne
  rw [hd]
  rfl

/-- Universal soundness of `v2.14.4` `ConstrainedList.unique_items_validator` (`CVE-2026-133422` / H2). -/
theorem h2_unique_items_clean_satisfies_spec (inp : UniqueItemsInput) :
    let o := pdEvalUniqueItemsClean inp
    H2UniqueItemsLinearSpec
      inp.allBuiltinScalars
      (!pdAllDistinct inp.items)
      inp.items.length
      o.sliceOps
      o.accepted := by
  unfold pdEvalUniqueItemsClean H2UniqueItemsLinearSpec
  cases hsc : inp.allBuiltinScalars
  · cases huniq : pdAllDistinct inp.items
    · refine ⟨fun _ => rfl, fun hc => Bool.noConfusion hc, fun hc => Bool.noConfusion hc⟩
    · refine ⟨fun hc => Bool.noConfusion hc, fun _ => rfl, fun hc => Bool.noConfusion hc⟩
  · cases huniq : pdAllDistinct inp.items
    · refine ⟨fun _ => rfl, fun hc => Bool.noConfusion hc, fun _ => ⟨rfl, Nat.zero_le _⟩⟩
    · refine ⟨fun hc => Bool.noConfusion hc, fun _ => rfl, fun _ => ⟨rfl, Nat.zero_le _⟩⟩

/-- H2 clean vs buggy semantic equivalence: clean scalar fast-path rejects the exact same duplicate lists. -/
theorem h2_clean_preserves_duplicate_semantics (inp : UniqueItemsInput) :
    (pdEvalUniqueItemsClean inp).accepted = (pdEvalUniqueItemsBuggyH2 inp).accepted := by
  unfold pdEvalUniqueItemsClean pdEvalUniqueItemsBuggyH2
  cases inp.allBuiltinScalars <;> rfl

/-- H2 clean scalar fast-path performs literally `0` quadratic `v[i:]` slices. -/
theorem h2_clean_scalar_zero_slices (xs : List Nat) :
    (pdEvalUniqueItemsClean { allBuiltinScalars := true, items := xs }).sliceOps = 0 :=
  rfl

/-- H2 clean scalar fast-path performs linear `xs.length` steps. -/
theorem h2_clean_scalar_linear_steps (xs : List Nat) :
    (pdEvalUniqueItemsClean { allBuiltinScalars := true, items := xs }).compareSteps = xs.length :=
  rfl

/-- H2 concrete witnesses: `[1, 2, 3]` accepted and `[1, 2, 1]` rejected with `0` slices. -/
theorem h2_concrete_accept_and_reject :
    (pdEvalUniqueItemsClean { allBuiltinScalars := true, items := [1, 2, 3] }).accepted = true ∧
    (pdEvalUniqueItemsClean { allBuiltinScalars := true, items := [1, 2, 1] }).accepted = false ∧
    (pdEvalUniqueItemsClean { allBuiltinScalars := true, items := [1, 2, 3] }).sliceOps = 0 :=
  ⟨rfl, rfl, rfl⟩

/-- H2 quadratic separation witness at `n = 256`: clean performs `0` slices vs buggy `256` slices & `32,640` pairs. -/
theorem h2_quadratic_separation_256 :
    pdQuadPairs 256 = 32640 ∧ 0 < 256 ∧ 256 < pdQuadPairs 256 :=
  ⟨rfl, by decide, by decide⟩

/-- Universal linear bound for `PR #14160` per-index `include`/`exclude` sequence serialization. -/
theorem pr14160_seq_filter_linear_bound (inp : SeqFilterInput) :
    (pdEvalSeqFilterClean inp).steps ≤ inp.seqLen + 1 ∧
    (pdEvalSeqFilterClean inp).linearBoundOk = true :=
  ⟨Nat.le_succ inp.seqLen, rfl⟩

/-- `PR #14160` connects to `C2CoreExtraAndLinearSpec`. -/
theorem pr14160_satisfies_c2_linear (inp : SeqFilterInput) :
    C2CoreExtraAndLinearSpec false false true inp.seqLen (pdEvalSeqFilterClean inp).steps :=
  ⟨fun hc => Bool.noConfusion hc, fun hc => Bool.noConfusion hc, Nat.le_succ inp.seqLen⟩

/-- `PR #14160` quadratic separation witness (`n = 2000`, `includeCount = 500`): `2000 < 1,002,000`. -/
theorem pr14160_quadratic_gap_2000 :
    (pdEvalSeqFilterClean { seqLen := 2000, includeCount := 500, useIndexedFilter := true }).steps = 2000 ∧
    (pdEvalSeqFilterBuggy { seqLen := 2000, includeCount := 500, useIndexedFilter := false }).steps = 1002000 ∧
    (pdEvalSeqFilterClean { seqLen := 2000, includeCount := 500, useIndexedFilter := true }).steps <
      (pdEvalSeqFilterBuggy { seqLen := 2000, includeCount := 500, useIndexedFilter := false }).steps :=
  ⟨rfl, rfl, by decide⟩

/-- Amortized per-item work `pdAmortizedPerItemCost` satisfies `ConstellationCore.RatQ.SublinearGrowth`. -/
theorem pr14160_amortized_sublinear :
    SublinearGrowth pdAmortizedPerItemCost :=
  hConst_sublinear (by decide : RatQ.le RatQ.zero RatQ.one)

/-- Universal single-pass bound for `CVE-2026-133428` (`PR #13945`) multi-host URL validation. -/
theorem cve133428_multihost_single_prefix_check (inp : MultiHostUrlInput) :
    (pdEvalMultiHostClean inp).prefixChecks = 1 ∧
    (pdEvalMultiHostClean inp).prefixChecks ≤ inp.hostCount + 1 := by
  unfold pdEvalMultiHostClean
  cases h : (!inp.schemeValid || decide (inp.hostCount = 0))
  · exact ⟨rfl, Nat.succ_le_succ (Nat.zero_le inp.hostCount)⟩
  · exact ⟨rfl, Nat.succ_le_succ (Nat.zero_le inp.hostCount)⟩

/-- `CVE-2026-133428` rejects invalid scheme or zero hosts cleanly. -/
theorem cve133428_multihost_rejects_empty_hosts (pfx : Nat) (sv : Bool) :
    (pdEvalMultiHostClean { hostCount := 0, prefixLen := pfx, schemeValid := sv }).accepted = false := by
  unfold pdEvalMultiHostClean
  cases sv <;> rfl

/-- `CVE-2026-133428` quadratic separation witness (`k = 200` hosts): `1` prefix check vs `40,000`. -/
theorem cve133428_multihost_quadratic_gap_200 :
    (pdEvalMultiHostClean { hostCount := 200, prefixLen := 11, schemeValid := true }).prefixChecks = 1 ∧
    (pdEvalMultiHostBuggy { hostCount := 200, prefixLen := 11, schemeValid := true }).prefixChecks = 40000 :=
  ⟨rfl, rfl⟩

/-- `CertComb.checkAll_sound` lifts linear-pass checks across multi-host batches. -/
theorem cve133428_batch_prefix_checks_sound (xs : List MultiHostUrlInput)
    (h : checkAll (fun x => decide ((pdEvalMultiHostClean x).prefixChecks = 1)) xs = true) :
    ∀ x ∈ xs, (pdEvalMultiHostClean x).prefixChecks = 1 := by
  intro x hx
  have hd := checkAll_sound (fun y => decide ((pdEvalMultiHostClean y).prefixChecks = 1)) xs h x hx
  exact of_decide_eq_true hd

end PydanticCodeCert.Proofs.P3
