/-
  PydanticCodeCert.Spec.NumericFractionBounds — Pillar P1 Tier-2 Models
  Covers:
    - CVE-2026-133426 / GHSA-gj4f-r7mf-jjxh (PR #13944) & Mutant M1: Fraction exponent cap (4300)
    - H5 (PR #13972): Python Decimal `max_digits` + `decimal_places` whole-digit enforcement
    - H6 (PR #13850): ByteSize `OverflowError` conversion to structured `byte_size` error
  Reuses ConstellationCore v1.8.0: RatQ, RatInterval, ByteSec.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.SecuritySpec

namespace PydanticCodeCert.Spec.P1

open ConstellationCore
open ConstellationCore.RatQ
open ConstellationCore.RatInterval
open ConstellationCore.ByteSec
open PydanticCodeCert.Spec

/-- Upstream `pydantic-core/src/validators/fraction.rs` `MAX_FRACTION_EXPONENT`. -/
def PD_MAX_FRACTION_EXPONENT : Nat := 4300

/-- Certified rational exponent interval `[-4300, 4300]` via `ConstellationCore.RatInterval`. -/
def pdFractionExpInterval : QInterval :=
  { lo := ofInt (-4300)
    hi := ofInt 4300
    valid := by decide }

/-- Structured input to `Fraction` string exponent validation (`CVE-2026-133426`). -/
structure FractionInput where
  hasExpMarker : Bool
  expSignNeg : Bool
  absExp : Nat
  syntaxValid : Bool
  deriving DecidableEq, Repr

/-- Signed exponent as exact `RatQ`. -/
def pdSignedExpRat (inp : FractionInput) : RatQ :=
  if inp.expSignNeg then ofInt (- (inp.absExp : Int)) else ofNat inp.absExp

/-- Output of `Fraction` validation. -/
structure FractionOutcome where
  accepted : Bool
  exponentRejected : Bool
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` `Fraction` validator (`core_schema.fraction_schema()` -> `MAX_FRACTION_EXPONENT = 4300`). -/
def pdEvalFractionClean (inp : FractionInput) : FractionOutcome :=
  if !inp.syntaxValid then
    { accepted := false, exponentRejected := false }
  else if inp.hasExpMarker && decide (PD_MAX_FRACTION_EXPONENT < inp.absExp) then
    { accepted := false, exponentRejected := true }
  else
    { accepted := true, exponentRejected := false }

/-- Mutant M1 (`pydantic/_internal/_generate_schema.py` L439): bypasses `core_schema.fraction_schema()`
    with unbounded `no_info_plain_validator_function(Fraction)`. -/
def pdEvalFractionBuggyM1 (inp : FractionInput) : FractionOutcome :=
  if !inp.syntaxValid then
    { accepted := false, exponentRejected := false }
  else
    { accepted := true, exponentRejected := false }

/-- Structured input for H5 (`PR #13972`: `decimal_places_validator` with `max_digits`). -/
structure DecimalCheckInput where
  rawPlaces : Nat
  rawDigits : Nat
  normPlaces : Nat
  normDigits : Nat
  maxPlaces : Nat
  hasMaxDigits : Bool
  maxDigits : Nat
  deriving DecidableEq, Repr

/-- Whole digits before decimal point (saturating `Nat` subtraction matching Python `num_digits - decimal_places`). -/
def pdWholeDigits (digits places : Nat) : Nat :=
  digits - places

/-- Max whole digits allowed (`max(max_digits - decimal_places, 0)`). -/
def pdMaxWholeDigits (maxDigits maxPlaces : Nat) : Nat :=
  maxDigits - maxPlaces

/-- Output of Python `decimal_places_validator`. -/
structure DecimalOutcome where
  accepted : Bool
  placesError : Bool
  wholeDigitsError : Bool
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` `decimal_places_validator` (`pydantic/_internal/_validators.py` L401-420). -/
def pdEvalDecimalClean (inp : DecimalCheckInput) : DecimalOutcome :=
  if decide (inp.maxPlaces < inp.rawPlaces) && decide (inp.maxPlaces < inp.normPlaces) then
    { accepted := false, placesError := true, wholeDigitsError := false }
  else if inp.hasMaxDigits then
    let maxWhole := pdMaxWholeDigits inp.maxDigits inp.maxPlaces
    let rawWhole := pdWholeDigits inp.rawDigits inp.rawPlaces
    let normWhole := pdWholeDigits inp.normDigits inp.normPlaces
    if decide (maxWhole < rawWhole) && decide (maxWhole < normWhole) then
      { accepted := false, placesError := false, wholeDigitsError := true }
    else
      { accepted := true, placesError := false, wholeDigitsError := false }
  else
    { accepted := true, placesError := false, wholeDigitsError := false }

/-- Reverted H5 (`PR #13972` reverted): omits `max_digits` whole-digits guard in `decimal_places_validator`. -/
def pdEvalDecimalBuggyH5 (inp : DecimalCheckInput) : DecimalOutcome :=
  if decide (inp.maxPlaces < inp.rawPlaces) && decide (inp.maxPlaces < inp.normPlaces) then
    { accepted := false, placesError := true, wholeDigitsError := false }
  else
    { accepted := true, placesError := false, wholeDigitsError := false }

/-- Structured input for H6 (`PR #13850`: `ByteSize._validate` float-scaling overflow). -/
structure ByteSizeInput where
  directIntOk : Bool
  regexMatches : Bool
  unitKnown : Bool
  scaledExp10 : Nat
  deriving DecidableEq, Repr

/-- IEEE-754 float64 finite decimal-exponent ceiling (`1e308`). -/
def PD_FLOAT64_MAX_EXP10 : Nat := 308

/-- Output of `ByteSize._validate`. -/
structure ByteSizeOutcome where
  accepted : Bool
  structuredError : Bool
  unhandledOverflow : Bool
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` `ByteSize._validate` (`pydantic/types.py` L2158-2180). -/
def pdEvalByteSizeClean (inp : ByteSizeInput) : ByteSizeOutcome :=
  if inp.directIntOk then
    { accepted := true, structuredError := false, unhandledOverflow := false }
  else if !inp.regexMatches then
    { accepted := false, structuredError := true, unhandledOverflow := false }
  else if !inp.unitKnown then
    { accepted := false, structuredError := true, unhandledOverflow := false }
  else if decide (PD_FLOAT64_MAX_EXP10 < inp.scaledExp10) then
    { accepted := false, structuredError := true, unhandledOverflow := false }
  else
    { accepted := true, structuredError := false, unhandledOverflow := false }

/-- Reverted H6 (`PR #13850` reverted): omits `except OverflowError:` so huge scaled floats crash uncaught. -/
def pdEvalByteSizeBuggyH6 (inp : ByteSizeInput) : ByteSizeOutcome :=
  if inp.directIntOk then
    { accepted := true, structuredError := false, unhandledOverflow := false }
  else if !inp.regexMatches then
    { accepted := false, structuredError := true, unhandledOverflow := false }
  else if !inp.unitKnown then
    { accepted := false, structuredError := true, unhandledOverflow := false }
  else if decide (PD_FLOAT64_MAX_EXP10 < inp.scaledExp10) then
    { accepted := false, structuredError := false, unhandledOverflow := true }
  else
    { accepted := true, structuredError := false, unhandledOverflow := false }

/-- Byte-window guard connecting `ByteSec.sliceInBounds` to `Fraction` exponent parsing offset. -/
def pdExpSliceValid (markerPos tailLen totalLen : Nat) : Bool :=
  sliceInBounds (markerPos + 1) tailLen totalLen

end PydanticCodeCert.Spec.P1
