/-
  PydanticCodeCert.Spec.SecuritySpec — Tier-1 Security Specifications
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
  Author: Jordan D. Endres (Independent Researcher, Madison, WI)
  Target: pydantic/pydantic v2.14.4 (commit 1642a816171707dd8c58da6fff8061a59348402c)

  Every predicate formulates an independent semantic security invariant over
  abstract inputs and outputs without referencing Tier-2 model functions.
-/

namespace PydanticCodeCert.Spec

/-- Supported extra-field policies across Pydantic models, dataclasses, and TypedDicts. -/
inductive PdExtraPolicy where
  | forbid
  | ignore
  | allow
  deriving DecidableEq, Repr

/-- H1 (`CVE-2026-133276` / `GHSA-r49w-vh47-r4hf` / PR #14103): Under `extra='allow'`,
    V1 dataclass initialization never writes reserved `__pydantic*` attribute names
    from user kwargs into `self.__dict__`, preventing `__pydantic_initialised__` and
    validation-hook hijacking. -/
def H1DataclassReservedAttrSpec
    (isReservedPydanticAttr extraAllowed writtenToDict internalCorrupted : Bool) : Prop :=
  (isReservedPydanticAttr = true → extraAllowed = true →
      writtenToDict = false ∧ internalCorrupted = false) ∧
  internalCorrupted = false

/-- H2 (`CVE-2026-133422` / `GHSA-49g6-96jj-f7r9` / PR #14101): `ConstrainedList.unique_items_validator`
    detects duplicates on builtin scalar lists in linear time with zero quadratic `v[i:]`
    slices while preserving exact duplicate rejection. -/
def H2UniqueItemsLinearSpec
    (allBuiltinScalars hasDuplicate : Bool)
    (len sliceOps : Nat)
    (accepted : Bool) : Prop :=
  (hasDuplicate = true → accepted = false) ∧
  (hasDuplicate = false → accepted = true) ∧
  (allBuiltinScalars = true → sliceOps = 0 ∧ sliceOps ≤ len)

/-- H3 (`CVE-2026-133421` / `GHSA-jfv7-ghgv-gx4x` / PR #14096): ISO 8601 duration parsing
    accepts strictly `.` (`0x2E`) as the fractional separator, rejecting non-dot separators
    with `DurationError` and bounding regex matching to linear scan steps. -/
def H3DurationStrictDotSpec
    (hasNonDotSep : Bool)
    (inputLen scanSteps : Nat)
    (matched unhandledCrash : Bool) : Prop :=
  (hasNonDotSep = true → matched = false) ∧
  unhandledCrash = false ∧
  scanSteps ≤ inputLen + 1

/-- H4 (`CVE-2021-29510` / `GHSA-5jqp-qgf6-3pvh`): `from_unix_seconds` clamps values
    exceeding `±MAX_NUMBER` before entering the millisecond-watershed division loop,
    guaranteeing bounded termination without infinite loops or date corruption. -/
def H4UnixTimestampBoundSpec
    (exceedsMaxBound clampedToExtreme loopDiverged : Bool)
    (loopIters maxIters : Nat) : Prop :=
  (exceedsMaxBound = true → clampedToExtreme = true ∧ loopIters = 0) ∧
  loopDiverged = false ∧
  loopIters ≤ maxIters

/-- H5 (PR #13972): Python `decimal_places_validator` enforces both fractional places
    and `max_whole_digits = max(max_digits - decimal_places, 0)` across raw and
    trailing-zero-normalized representations. -/
def H5DecimalWholeDigitsSpec
    (rawPlaces normPlaces maxPlaces rawWhole normWhole maxWhole : Nat)
    (accepted : Bool) : Prop :=
  (maxPlaces < rawPlaces → maxPlaces < normPlaces → accepted = false) ∧
  (maxWhole < rawWhole → maxWhole < normWhole → accepted = false)

/-- H6 (PR #13850): `ByteSize._validate` converts float-scaling `OverflowError` into a
    structured `byte_size` validation error with zero uncaught overflow exceptions. -/
def H6ByteSizeOverflowSpec
    (floatOverflows structuredError unhandledOverflow accepted : Bool) : Prop :=
  (floatOverflows = true → structuredError = true ∧ accepted = false) ∧
  unhandledOverflow = false

/-- H7 (PR #13897): `validate_email` / `NameEmail` rejects any CR (`0x0D`) or LF (`0x0A`)
    byte before address parsing, blocking RFC 5322 header injection. -/
def H7NameEmailNoCrlfSpec
    (hasCrOrLf accepted : Bool) : Prop :=
  (hasCrOrLf = true → accepted = false)

/-- H8 (PR #13967, `CVE-2026-133424` / PR #14090) & M2: `TypedDict` inherits `closed=True`
    across its MRO and honors `ConfigDict(extra='forbid')`, while aliased `TypedDict`/dataclass
    fields under `extra='allow'` are never overwritten by extra keys matching the field name. -/
def H8TypedDictAliasExtraSpec
    (ancestorClosed configForbid hasExtraKey extraMatchesFieldName
      accepted fieldOverwritten : Bool) : Prop :=
  (ancestorClosed = true → hasExtraKey = true → accepted = false) ∧
  (configForbid = true → hasExtraKey = true → accepted = false) ∧
  (extraMatchesFieldName = true → fieldOverwritten = false)

/-- C1 (`CVE-2026-133426` / `GHSA-gj4f-r7mf-jjxh` / PR #13944) & M1: `Fraction` string
    validation caps absolute scientific-notation exponent at `maxExp` (`4300`), blocking
    exponential `10^|exp|` allocation DoS. -/
def C1FractionExponentCapSpec
    (absExp maxExp : Nat)
    (accepted : Bool) : Prop :=
  (maxExp < absExp → accepted = false)

/-- C2 (PR #14135, `CVE-2026-133429` / PR #13275, PR #14160, `CVE-2026-133428` / PR #13945):
    Non-string extra keys are rejected whenever extras are stored or forbidden (`allow`/`forbid`),
    JSON unused-alias keys match Python `extra='forbid'` rejection, and per-index sequence
    filtering plus multi-host URL prefix checks scale linearly. -/
def C2CoreExtraAndLinearSpec
    (nonStrExtraActive jsonUnusedAliasForbid accepted : Bool)
    (itemCount workSteps : Nat) : Prop :=
  (nonStrExtraActive = true → accepted = false) ∧
  (jsonUnusedAliasForbid = true → accepted = false) ∧
  workSteps ≤ itemCount + 1

end PydanticCodeCert.Spec
