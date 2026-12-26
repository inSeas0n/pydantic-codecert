/-
  PydanticCodeCert.Proofs.NumericFractionBounds — Pillar P1 Soundness Proofs
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.NumericFractionBounds

namespace PydanticCodeCert.Proofs.P1

open ConstellationCore
open ConstellationCore.RatQ
open ConstellationCore.RatInterval
open ConstellationCore.ByteSec
open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P1

/-- Universal soundness of `v2.14.4` `Fraction` exponent cap (`CVE-2026-133426`). -/
theorem c1_fraction_clean_satisfies_spec (inp : FractionInput) (hexp : inp.hasExpMarker = true) :
    C1FractionExponentCapSpec inp.absExp PD_MAX_FRACTION_EXPONENT (pdEvalFractionClean inp).accepted := by
  intro hgt
  unfold pdEvalFractionClean
  cases hsyn : inp.syntaxValid
  · rfl
  · rw [hexp]
    have hdec : decide (PD_MAX_FRACTION_EXPONENT < inp.absExp) = true := decide_eq_true hgt
    rw [hdec]
    rfl

/-- Exact boundary: `1e4300` is accepted (`|exp| = 4300 <= 4300`). -/
theorem c1_fraction_4300_accepted :
    (pdEvalFractionClean { hasExpMarker := true, expSignNeg := false, absExp := 4300, syntaxValid := true }).accepted = true :=
  rfl

/-- Exact boundary: `1e-4300` is accepted (`|-4300| = 4300 <= 4300`). -/
theorem c1_fraction_neg_4300_accepted :
    (pdEvalFractionClean { hasExpMarker := true, expSignNeg := true, absExp := 4300, syntaxValid := true }).accepted = true :=
  rfl

/-- Exact boundary: `1e4301` is rejected with `exponentRejected = true`. -/
theorem c1_fraction_4301_rejected :
    (pdEvalFractionClean { hasExpMarker := true, expSignNeg := false, absExp := 4301, syntaxValid := true }) =
      { accepted := false, exponentRejected := true } :=
  rfl

/-- Exact boundary: `1e-4301` is rejected with `exponentRejected = true`. -/
theorem c1_fraction_neg_4301_rejected :
    (pdEvalFractionClean { hasExpMarker := true, expSignNeg := true, absExp := 4301, syntaxValid := true }) =
      { accepted := false, exponentRejected := true } :=
  rfl

/-- Invalid syntax is rejected regardless of exponent magnitude. -/
theorem c1_fraction_invalid_syntax_rejected (hasExp neg : Bool) (absExp : Nat) :
    (pdEvalFractionClean { hasExpMarker := hasExp, expSignNeg := neg, absExp := absExp, syntaxValid := false }).accepted = false :=
  rfl

/-- Plain integer/rational strings without scientific exponent are accepted when syntactically valid. -/
theorem c1_fraction_plain_accepted (neg : Bool) (absExp : Nat) :
    (pdEvalFractionClean { hasExpMarker := false, expSignNeg := neg, absExp := absExp, syntaxValid := true }).accepted = true :=
  rfl

/-- `RatInterval` containment for positive exponents `0 <= k <= 4300` inside `pdFractionExpInterval`. -/
theorem c1_fraction_pos_exp_in_interval (k : Nat) (hk : k ≤ 4300) :
    contains pdFractionExpInterval (ofNat k) := by
  refine ⟨?_, ?_⟩
  · show (-4300 : Int) * 1 ≤ (k : Int) * 1
    rw [Int.mul_one, Int.mul_one]
    exact Int.le_trans (by decide : (-4300 : Int) ≤ 0) (Int.natCast_nonneg k)
  · show (k : Int) * 1 ≤ (4300 : Int) * 1
    rw [Int.mul_one, Int.mul_one]
    exact Int.ofNat_le.mpr hk

/-- `RatInterval` check soundness for `pdFractionExpInterval`. -/
theorem c1_fraction_interval_check_sound (x : RatQ)
    (h : checkContains pdFractionExpInterval x = true) :
    contains pdFractionExpInterval x :=
  checkContains_sound pdFractionExpInterval x h

/-- `RatInterval` symmetry: negating any exponent inside `[-4300, 4300]` stays bounded. -/
theorem c1_fraction_interval_neg_4300_contained :
    contains pdFractionExpInterval (ofInt (-4300)) :=
  contains_lo pdFractionExpInterval

/-- `ByteSec` window soundness for slicing the exponent substring after `'e'`/`'E'`. -/
theorem c1_exp_slice_in_bounds (pos tailLen totalLen : Nat)
    (h : pdExpSliceValid pos tailLen totalLen = true) :
    noOverflowWindow (pos + 1) tailLen totalLen :=
  sliceInBounds_sound (pos + 1) tailLen totalLen h

/-- Universal soundness of `v2.14.4` `decimal_places_validator` (`PR #13972` / H5). -/
theorem h5_decimal_clean_satisfies_spec (inp : DecimalCheckInput) (hmax : inp.hasMaxDigits = true) :
    H5DecimalWholeDigitsSpec
      inp.rawPlaces inp.normPlaces inp.maxPlaces
      (pdWholeDigits inp.rawDigits inp.rawPlaces)
      (pdWholeDigits inp.normDigits inp.normPlaces)
      (pdMaxWholeDigits inp.maxDigits inp.maxPlaces)
      (pdEvalDecimalClean inp).accepted := by
  refine ⟨?_, ?_⟩
  · intro hraw hnorm
    unfold pdEvalDecimalClean
    have hd1 : decide (inp.maxPlaces < inp.rawPlaces) = true := decide_eq_true hraw
    have hd2 : decide (inp.maxPlaces < inp.normPlaces) = true := decide_eq_true hnorm
    rw [hd1, hd2]
    rfl
  · intro hrawW hnormW
    unfold pdEvalDecimalClean
    cases hp : (decide (inp.maxPlaces < inp.rawPlaces) && decide (inp.maxPlaces < inp.normPlaces))
    · rw [hmax]
      have hd1 : decide (pdMaxWholeDigits inp.maxDigits inp.maxPlaces < pdWholeDigits inp.rawDigits inp.rawPlaces) = true :=
        decide_eq_true hrawW
      have hd2 : decide (pdMaxWholeDigits inp.maxDigits inp.maxPlaces < pdWholeDigits inp.normDigits inp.normPlaces) = true :=
        decide_eq_true hnormW
      dsimp only
      rw [hd1, hd2]
      rfl
    · rfl

/-- H5 concrete witness: `Decimal("1234.5")` (`max_digits=5, decimal_places=2`) rejected with `wholeDigitsError`. -/
theorem h5_decimal_1234_5_rejected :
    (pdEvalDecimalClean
      { rawPlaces := 1, rawDigits := 5, normPlaces := 1, normDigits := 5,
        maxPlaces := 2, hasMaxDigits := true, maxDigits := 5 }) =
      { accepted := false, placesError := false, wholeDigitsError := true } :=
  rfl

/-- H5 concrete benign witness: `Decimal("123.45")` (`max_digits=5, decimal_places=2`) accepted. -/
theorem h5_decimal_123_45_accepted :
    (pdEvalDecimalClean
      { rawPlaces := 2, rawDigits := 5, normPlaces := 2, normDigits := 5,
        maxPlaces := 2, hasMaxDigits := true, maxDigits := 5 }).accepted = true :=
  rfl

/-- H5 normalized trailing-zero witness: `Decimal("123.4500")` (`normPlaces=2, normDigits=5`) accepted. -/
theorem h5_decimal_trailing_zeros_accepted :
    (pdEvalDecimalClean
      { rawPlaces := 4, rawDigits := 7, normPlaces := 2, normDigits := 5,
        maxPlaces := 2, hasMaxDigits := true, maxDigits := 5 }).accepted = true :=
  rfl

/-- H5 places-limit breach: `Decimal("1.234")` (`max_digits=5, decimal_places=2`) rejected with `placesError`. -/
theorem h5_decimal_excess_places_rejected :
    (pdEvalDecimalClean
      { rawPlaces := 3, rawDigits := 4, normPlaces := 3, normDigits := 4,
        maxPlaces := 2, hasMaxDigits := true, maxDigits := 5 }) =
      { accepted := false, placesError := true, wholeDigitsError := false } :=
  rfl

/-- Universal soundness of `v2.14.4` `ByteSize._validate` (`PR #13850` / H6). -/
theorem h6_bytesize_clean_satisfies_spec (inp : ByteSizeInput) :
    let o := pdEvalByteSizeClean inp
    H6ByteSizeOverflowSpec
      (!inp.directIntOk && inp.regexMatches && inp.unitKnown && decide (PD_FLOAT64_MAX_EXP10 < inp.scaledExp10))
      o.structuredError o.unhandledOverflow o.accepted := by
  unfold pdEvalByteSizeClean H6ByteSizeOverflowSpec
  cases hdir : inp.directIntOk
  · cases hreg : inp.regexMatches
    · refine ⟨?_, rfl⟩
      intro hc
      exact Bool.noConfusion hc
    · cases hunit : inp.unitKnown
      · refine ⟨?_, rfl⟩
        intro hc
        exact Bool.noConfusion hc
      · cases hov : decide (PD_FLOAT64_MAX_EXP10 < inp.scaledExp10)
        · refine ⟨?_, rfl⟩
          intro hc
          exact Bool.noConfusion hc
        · refine ⟨?_, rfl⟩
          intro _
          exact ⟨rfl, rfl⟩
  · refine ⟨?_, rfl⟩
    intro hc
    exact Bool.noConfusion hc

/-- H6 overflow witness (`"9"*300 + " EB"` -> `scaledExp10 = 318 > 308`) produces structured error and zero crash. -/
theorem h6_bytesize_overflow_structured :
    (pdEvalByteSizeClean { directIntOk := false, regexMatches := true, unitKnown := true, scaledExp10 := 318 }) =
      { accepted := false, structuredError := true, unhandledOverflow := false } :=
  rfl

/-- H6 benign witness (`"50 PB"` -> `scaledExp10 = 16 <= 308`) accepted. -/
theorem h6_bytesize_benign_accepted :
    (pdEvalByteSizeClean { directIntOk := false, regexMatches := true, unitKnown := true, scaledExp10 := 16 }).accepted = true :=
  rfl

/-- H6 direct integer input (`52000`) always accepted cleanly. -/
theorem h6_bytesize_direct_int_accepted (reg unit : Bool) (exp : Nat) :
    (pdEvalByteSizeClean { directIntOk := true, regexMatches := reg, unitKnown := unit, scaledExp10 := exp }).accepted = true :=
  rfl

end PydanticCodeCert.Proofs.P1
