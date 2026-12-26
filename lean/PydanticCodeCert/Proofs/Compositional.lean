/-
  PydanticCodeCert.Proofs.Compositional — Pillar P5 Compositional & Anti-Goodhart Theorems
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
  Reuses ConstellationCore v1.8.0 across all 8 pillars:
    RatQ, RatInterval, ByteSec, WireJson, Protocol, PairwiseWitness, BugCert, CertComb.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.NumericFractionBounds
import PydanticCodeCert.Proofs.ExtraFieldIsolation
import PydanticCodeCert.Proofs.LinearComplexityBounds
import PydanticCodeCert.Proofs.TemporalWireSanitization
import PydanticCodeCert.Spec.VectorSchema

namespace PydanticCodeCert.Proofs.Compositional

open ConstellationCore
open ConstellationCore.RatQ
open ConstellationCore.RatInterval
open ConstellationCore.ByteSec
open ConstellationCore.WireJson
open ConstellationCore.Protocol
open ConstellationCore.PairwiseWitness
open ConstellationCore.BugCert
open ConstellationCore.CertComb
open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P1
open PydanticCodeCert.Spec.P2
open PydanticCodeCert.Spec.P3
open PydanticCodeCert.Spec.P4

/-- Universal Four-Pillar Capstone Crown Theorem: simultaneously certifies P1 (`Fraction`/`Decimal`/`ByteSize`),
    P2 (`V1 Dataclass`/`TypedDict`/`ModelExtra`), P3 (`unique_items`/`SeqFilter`/`MultiHostUrl`),
    and P4 (`ISO 8601 duration`/`from_unix_seconds`/`NameEmail`). -/
theorem pd_four_pillar_crown
    (fInp : FractionInput) (hfExp : fInp.hasExpMarker = true)
    (dInp : DecimalCheckInput) (hdMax : dInp.hasMaxDigits = true)
    (bInp : ByteSizeInput)
    (dcInp : V1DataclassKwargInput)
    (tdInp : TypedDictExtraInput)
    (meInp : ModelExtraKeyInput)
    (uInp : UniqueItemsInput)
    (sfInp : SeqFilterInput)
    (mhInp : MultiHostUrlInput)
    (durInp : DurationInput)
    (uxInp : UnixTimeInput)
    (emInp : NameEmailInput) :
    C1FractionExponentCapSpec fInp.absExp PD_MAX_FRACTION_EXPONENT (pdEvalFractionClean fInp).accepted ∧
    H5DecimalWholeDigitsSpec dInp.rawPlaces dInp.normPlaces dInp.maxPlaces
      (pdWholeDigits dInp.rawDigits dInp.rawPlaces)
      (pdWholeDigits dInp.normDigits dInp.normPlaces)
      (pdMaxWholeDigits dInp.maxDigits dInp.maxPlaces)
      (pdEvalDecimalClean dInp).accepted ∧
    H6ByteSizeOverflowSpec
      (!bInp.directIntOk && bInp.regexMatches && bInp.unitKnown && decide (PD_FLOAT64_MAX_EXP10 < bInp.scaledExp10))
      (pdEvalByteSizeClean bInp).structuredError
      (pdEvalByteSizeClean bInp).unhandledOverflow
      (pdEvalByteSizeClean bInp).accepted ∧
    H1DataclassReservedAttrSpec
      (pdIsReservedPydanticAttr dcInp.attrBytes)
      (decide (dcInp.policy = .allow))
      (pdEvalH1Clean dcInp).writtenToDict
      (pdEvalH1Clean dcInp).internalCorrupted ∧
    H8TypedDictAliasExtraSpec
      tdInp.ancestorClosed (decide (tdInp.configExtra = .forbid))
      tdInp.hasExtraKey tdInp.extraMatchesFieldName
      (pdEvalH8Clean tdInp).accepted (pdEvalH8Clean tdInp).fieldOverwritten ∧
    C2CoreExtraAndLinearSpec
      (!meInp.keyIsStr && !decide (meInp.policy = .ignore))
      (meInp.fromJson && !meInp.isDeclaredOrActiveAlias && meInp.isUnusedFieldOrAliasName && decide (meInp.policy = .forbid))
      (pdEvalModelExtraClean meInp).accepted 1 1 ∧
    H2UniqueItemsLinearSpec
      uInp.allBuiltinScalars (!pdAllDistinct uInp.items)
      uInp.items.length (pdEvalUniqueItemsClean uInp).sliceOps
      (pdEvalUniqueItemsClean uInp).accepted ∧
    (pdEvalSeqFilterClean sfInp).steps ≤ sfInp.seqLen + 1 ∧
    (pdEvalMultiHostClean mhInp).prefixChecks = 1 ∧
    H3DurationStrictDotSpec durInp.hasNonDotSep durInp.bodyBytes.length
      (pdEvalH3Clean durInp).scanSteps (pdEvalH3Clean durInp).matched (pdEvalH3Clean durInp).unhandledCrash ∧
    H4UnixTimestampBoundSpec
      (uxInp.isInfinite || decide (PD_UNIX_MAX_BOUND < uxInp.absUnits))
      (pdEvalH4Clean uxInp).clampedToExtreme (pdEvalH4Clean uxInp).loopDiverged
      (pdEvalH4Clean uxInp).loopIters PD_UNIX_MAX_ITERS ∧
    H7NameEmailNoCrlfSpec (!noCrLfInject emInp.rawBytes) (pdEvalH7Clean emInp).accepted :=
  ⟨P1.c1_fraction_clean_satisfies_spec fInp hfExp,
   P1.h5_decimal_clean_satisfies_spec dInp hdMax,
   P1.h6_bytesize_clean_satisfies_spec bInp,
   P2.h1_dataclass_clean_satisfies_spec dcInp,
   P2.h8_typeddict_clean_satisfies_spec tdInp,
   P2.c2_model_extra_clean_satisfies_spec meInp,
   P3.h2_unique_items_clean_satisfies_spec uInp,
   (P3.pr14160_seq_filter_linear_bound sfInp).1,
   (P3.cve133428_multihost_single_prefix_check mhInp).1,
   P4.h3_duration_clean_satisfies_spec durInp,
   P4.h4_unix_clean_satisfies_spec uxInp,
   P4.h7_nameemail_clean_satisfies_spec emInp⟩

/-- Anti-Goodhart Dual-TCB Dominance: if project-owned Tier-1 ratio `t1 / proj <= 1/20` (5%),
    then the full-repo ratio `t1 / (proj + vendor)` is also `<= 1/20` for any `vendor >= 0`. -/
theorem pd_dual_tcb_dominance (t1 proj vendor : Nat) (hp : 0 < proj)
    (hproj : RatQ.le ⟨(t1 : Int), proj, hp⟩ ⟨1, 20, by decide⟩) :
    RatQ.le ⟨(t1 : Int), proj + vendor, Nat.lt_of_lt_of_le hp (Nat.le_add_right proj vendor)⟩
      ⟨1, 20, by decide⟩ := by
  show (t1 : Int) * (20 : Nat) ≤ (1 : Int) * ((proj + vendor : Nat) : Int)
  have h1 : (t1 : Int) * (20 : Nat) ≤ (1 : Int) * (proj : Int) := hproj
  have h2 : (proj : Int) ≤ ((proj + vendor : Nat) : Int) := Int.ofNat_le.mpr (Nat.le_add_right proj vendor)
  rw [Int.one_mul] at h1 ⊢
  exact Int.le_trans h1 h2

/-- Anti-Goodhart Gaming Refutation: a 500-LOC vendored canon cannot rescue a `10 / 60 = 16.67%`
    project-owned Tier-1 violation (`10/560 < 1/20` yet `1/20 < 10/60`). -/
theorem pd_anti_goodhart_gaming_refuted :
    RatQ.lt ⟨1, 20, by decide⟩ ⟨10, 60, by decide⟩ ∧
    RatQ.lt ⟨10, 560, by decide⟩ ⟨1, 20, by decide⟩ :=
  ⟨by decide, by decide⟩

/-- Pairwise disjointness across all 10 canonical BugInjection slot identifiers (`1..10`) via `PairwiseWitness`. -/
theorem pd_pairwise_witness_slots_disjoint :
    ∀ (i j : Nat)
      (hi : i < ([1, 2, 3, 4, 5, 6, 7, 8, 9, 10] : List Nat).length)
      (hj : j < ([1, 2, 3, 4, 5, 6, 7, 8, 9, 10] : List Nat).length),
      i < j →
      ([1, 2, 3, 4, 5, 6, 7, 8, 9, 10] : List Nat)[i] ≠
        ([1, 2, 3, 4, 5, 6, 7, 8, 9, 10] : List Nat)[j] :=
  P3.h2_all_distinct_sound [1, 2, 3, 4, 5, 6, 7, 8, 9, 10] (by decide)

/-- Batch pillar flag soundness via `ConstellationCore.CertComb.checkAll_sound`. -/
theorem pd_batch_pillar_flags_all_ok (flags : List Bool)
    (h : checkAll (fun b => b) flags = true) :
    ∀ b ∈ flags, b = true :=
  checkAll_sound (fun b => b) flags h

/-- Exact parity agreement lifting via `ConstellationCore.BugCert.allParityMatch_sound`. -/
theorem pd_parity_rows_exact_agreement (rows : List ParityRow)
    (h : allParityMatch rows = true) :
    ∀ r ∈ rows, r.leanAccept = r.implAccept :=
  allParityMatch_sound rows h

/-- Exact parity count equals vector count whenever `allParityMatch rows = true`. -/
theorem pd_parity_count_eq_length (rows : List ParityRow)
    (h : allParityMatch rows = true) :
    countParityMatches rows = rows.length :=
  countParityMatches_eq_length_of_allMatch rows h

/-- All BugInjection slots passing implies every clause of every slot passes (`BugCert.allSlotsPass_sound`). -/
theorem pd_all_bug_slots_verified (slots : List SlotSummary)
    (h : allSlotsPass slots = true) :
    ∀ s ∈ slots, ∀ c ∈ s.clauses, c = ClauseResult.pass :=
  allSlotsPass_sound slots h

/-- `RatInterval` containment + `RatQ` margin composition for `Fraction` exponent cap `[-4300, 4300]`. -/
theorem pd_fraction_cap_interval_margin :
    contains pdFractionExpInterval (ofInt 4300) ∧
    checkMargin (ofInt 4300) (ofInt 4301) RatQ.one = true ∧
    RatQ.lt (ofInt 4300) (ofInt 4301) :=
  ⟨contains_hi pdFractionExpInterval,
   by decide,
   checkMargin_strict (gap := RatQ.one) (by decide) (by decide)⟩

/-- `RatQ.SublinearGrowth` amortized overhead theorem lifted to Compositional pillar. -/
theorem pd_sublinear_amortized_verified :
    SublinearGrowth pdAmortizedPerItemCost ∧
    SublinearGrowth hLog2Int :=
  ⟨P3.pr14160_amortized_sublinear, hLog2Int_sublinear⟩

/-- Combined operational transition-system safety across H1 (`pdH1SysClean`) and H4 (`pdH4SysClean`). -/
theorem pd_operational_systems_safe (pol : PdExtraPolicy) (attrBytes : List Nat) (isInf exc : Bool) :
    (∀ st, Reachable (pdH1SysClean pol attrBytes) st → noViolation st) ∧
    (∀ st, Reachable (pdH4SysClean isInf exc) st → noViolation st) :=
  ⟨P2.h1_clean_obs_safe pol attrBytes, P4.h4_clean_obs_safe isInf exc⟩

end PydanticCodeCert.Proofs.Compositional
