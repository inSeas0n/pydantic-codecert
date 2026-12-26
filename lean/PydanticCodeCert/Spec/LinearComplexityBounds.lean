/-
  PydanticCodeCert.Spec.LinearComplexityBounds — Pillar P3 Tier-2 Models
  Covers:
    - H2 (`CVE-2026-133422` / `GHSA-49g6-96jj-f7r9` / PR #14101): linear scalar `unique_items`
    - PR #14160 (`v2.14.3`): linear-time per-index `include`/`exclude` sequence serialization
    - CVE-2026-133428 (`GHSA-955g-x97g-8mcp` / PR #13945): single-pass multi-host URL prefix validation
  Reuses ConstellationCore v1.8.0: PairwiseWitness, CertComb, RatQ (SublinearGrowth).
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.SecuritySpec

namespace PydanticCodeCert.Spec.P3

open ConstellationCore
open ConstellationCore.RatQ
open ConstellationCore.PairwiseWitness
open ConstellationCore.CertComb
open PydanticCodeCert.Spec

/-- Constructive linear duplicate check using an accumulator list (`List Nat` model of `set(v)`). -/
def pdNatMem : Nat → List Nat → Bool
  | _, [] => false
  | x, y :: ys => if decide (x = y) then true else pdNatMem x ys

/-- Exact pairwise distinctness predicate using `ConstellationCore.PairwiseWitness.checkAllNatPairs`. -/
def pdAllDistinct (xs : List Nat) : Bool :=
  checkAllNatPairs (fun a b => !decide (a = b)) xs

/-- Linear-time scalar `unique_items` step/slice accounting model (`PR #14101`). -/
structure UniqueItemsInput where
  allBuiltinScalars : Bool
  items : List Nat
  deriving DecidableEq, Repr

structure UniqueItemsOutcome where
  accepted : Bool
  sliceOps : Nat
  compareSteps : Nat
  deriving DecidableEq, Repr

/-- Quadratic slice step count `n * (n - 1) / 2` for unpatched `any(v in v[i:] ...)`. -/
def pdQuadPairs (n : Nat) : Nat :=
  (n * (n - 1)) / 2

/-- Clean `v2.14.4` `ConstrainedList.unique_items_validator` (`pydantic/v1/types.py` L615-628). -/
def pdEvalUniqueItemsClean (inp : UniqueItemsInput) : UniqueItemsOutcome :=
  let unique := pdAllDistinct inp.items
  if inp.allBuiltinScalars then
    { accepted := unique
      sliceOps := 0
      compareSteps := inp.items.length }
  else
    { accepted := unique
      sliceOps := inp.items.length
      compareSteps := pdQuadPairs inp.items.length }

/-- Reverted H2 (`PR #14101` reverted): always runs quadratic `v[i:]` scan even on builtin scalars. -/
def pdEvalUniqueItemsBuggyH2 (inp : UniqueItemsInput) : UniqueItemsOutcome :=
  let unique := pdAllDistinct inp.items
  { accepted := unique
    sliceOps := inp.items.length
    compareSteps := pdQuadPairs inp.items.length }

/-- Input for `PR #14160` per-index `include`/`exclude` sequence serialization (`v2.14.3`). -/
structure SeqFilterInput where
  seqLen : Nat
  includeCount : Nat
  useIndexedFilter : Bool
  deriving DecidableEq, Repr

structure SeqFilterOutcome where
  steps : Nat
  linearBoundOk : Bool
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` indexed sequence filter (`PR #14160`): O(n) single-pass lookup per element. -/
def pdEvalSeqFilterClean (inp : SeqFilterInput) : SeqFilterOutcome :=
  { steps := inp.seqLen
    linearBoundOk := true }

/-- Pre-`PR #14160` quadratic per-index filter: rescans `include`/`exclude` set for every index. -/
def pdEvalSeqFilterBuggy (inp : SeqFilterInput) : SeqFilterOutcome :=
  { steps := inp.seqLen * (inp.includeCount + 1)
    linearBoundOk := decide (inp.seqLen * (inp.includeCount + 1) ≤ inp.seqLen + 1) }

/-- Input for `CVE-2026-133428` (`GHSA-955g-x97g-8mcp` / `PR #13945`) multi-host URL validation. -/
structure MultiHostUrlInput where
  hostCount : Nat
  prefixLen : Nat
  schemeValid : Bool
  deriving DecidableEq, Repr

structure MultiHostUrlOutcome where
  accepted : Bool
  prefixChecks : Nat
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` multi-host URL validator: validates URL prefix once (`1`), then `hostCount` hosts. -/
def pdEvalMultiHostClean (inp : MultiHostUrlInput) : MultiHostUrlOutcome :=
  if !inp.schemeValid || decide (inp.hostCount = 0) then
    { accepted := false, prefixChecks := 1 }
  else
    { accepted := true, prefixChecks := 1 }

/-- Pre-`v2.14.0` quadratic multi-host URL validator: re-validates growing prefix per host. -/
def pdEvalMultiHostBuggy (inp : MultiHostUrlInput) : MultiHostUrlOutcome :=
  if !inp.schemeValid || decide (inp.hostCount = 0) then
    { accepted := false, prefixChecks := inp.hostCount }
  else
    { accepted := true, prefixChecks := inp.hostCount * inp.hostCount }

/-- Per-element cost function `1` proving `SublinearGrowth` amortized overhead (`hConst one`). -/
def pdAmortizedPerItemCost : Nat → RatQ :=
  hConst RatQ.one

end PydanticCodeCert.Spec.P3
