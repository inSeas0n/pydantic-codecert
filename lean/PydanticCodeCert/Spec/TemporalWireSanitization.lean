/-
  PydanticCodeCert.Spec.TemporalWireSanitization — Pillar P4 Tier-2 Models
  Covers:
    - H3 (`CVE-2026-133421` / `GHSA-jfv7-ghgv-gx4x` / PR #14096): strict `.`-only ISO 8601 duration
    - H4 (`CVE-2021-29510` / `GHSA-5jqp-qgf6-3pvh`): `from_unix_seconds` `MAX_NUMBER` bound clamping
    - H7 (PR #13897): `validate_email` / `NameEmail` CR/LF header-injection rejection
  Reuses ConstellationCore v1.8.0: ByteSec, RatQ, RatInterval, Protocol, BugCert.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.SecuritySpec

namespace PydanticCodeCert.Spec.P4

open ConstellationCore
open ConstellationCore.ByteSec
open ConstellationCore.RatQ
open ConstellationCore.RatInterval
open ConstellationCore.Protocol
open ConstellationCore.BugCert
open PydanticCodeCert.Spec

/-- ASCII predicate for digit `'0'..'9'` (`48..57`). -/
def pdIsAsciiDigit (b : Nat) : Bool :=
  decide (48 ≤ b) && decide (b ≤ 57)

/-- ASCII dot `'.'` (`46`). -/
def PD_ASCII_DOT : Nat := 46

/-- Check whether a fractional duration body `[digits, sep, digits]` uses strictly `'.'`. -/
def pdHasOnlyDotSep : List Nat → Bool
  | [] => true
  | b :: bs =>
    if pdIsAsciiDigit b || decide (b = PD_ASCII_DOT) then
      pdHasOnlyDotSep bs
    else
      false

/-- Structured input for H3 (`PR #14096`: ISO 8601 duration fractional separator). -/
structure DurationInput where
  hasDotSep : Bool
  hasNonDotSep : Bool
  bodyBytes : List Nat
  deriving DecidableEq, Repr

structure DurationOutcome where
  matched : Bool
  unhandledCrash : Bool
  scanSteps : Nat
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` `iso8601_duration_re` (`\d+(\.\d+)?`): rejects any non-dot separator cleanly. -/
def pdEvalH3Clean (inp : DurationInput) : DurationOutcome :=
  if inp.hasNonDotSep then
    { matched := false, unhandledCrash := false, scanSteps := inp.bodyBytes.length }
  else if !pdHasOnlyDotSep inp.bodyBytes then
    { matched := false, unhandledCrash := false, scanSteps := inp.bodyBytes.length }
  else
    { matched := true, unhandledCrash := false, scanSteps := inp.bodyBytes.length }

/-- Reverted H3 (`PR #14096` reverted): unescaped `.` matches non-dot separators and crashes `float()`. -/
def pdEvalH3Buggy (inp : DurationInput) : DurationOutcome :=
  if inp.hasNonDotSep then
    { matched := true, unhandledCrash := true, scanSteps := inp.bodyBytes.length * inp.bodyBytes.length }
  else
    { matched := pdHasOnlyDotSep inp.bodyBytes, unhandledCrash := false, scanSteps := inp.bodyBytes.length }

/-- Scaled `MAX_NUMBER` bound (`3e20` represented in units of `10^10`, so `MS_WATERSHED = 2`, `MAX_NUMBER_UNITS = 30000000000`). -/
def PD_UNIX_MAX_BOUND : Nat := 30000000000

/-- Maximum millisecond-watershed divisions (`1000^4 = 10^12 > 3e20 / 2e10 = 1.5e10`). -/
def PD_UNIX_MAX_ITERS : Nat := 4

/-- Certified rational unix-timestamp safe interval `[-30000000000, 30000000000]`. -/
def pdUnixBoundInterval : QInterval :=
  { lo := ofInt (-30000000000)
    hi := ofInt 30000000000
    valid := by decide }

/-- Structured input for H4 (`CVE-2021-29510`: `from_unix_seconds`). -/
structure UnixTimeInput where
  isInfinite : Bool
  absUnits : Nat
  deriving DecidableEq, Repr

structure UnixTimeOutcome where
  clampedToExtreme : Bool
  loopIters : Nat
  loopDiverged : Bool
  deriving DecidableEq, Repr

/-- Bounded division step count for values within `PD_UNIX_MAX_BOUND`. -/
def pdBoundedDivIters (absUnits : Nat) : Nat :=
  if decide (absUnits ≤ 2) then 0
  else if decide (absUnits ≤ 2000) then 1
  else if decide (absUnits ≤ 2000000) then 2
  else if decide (absUnits ≤ 2000000000) then 3
  else 4

/-- Clean `v2.14.4` `from_unix_seconds` (`pydantic/v1/datetime_parse.py` L77-86). -/
def pdEvalH4Clean (inp : UnixTimeInput) : UnixTimeOutcome :=
  if inp.isInfinite || decide (PD_UNIX_MAX_BOUND < inp.absUnits) then
    { clampedToExtreme := true, loopIters := 0, loopDiverged := false }
  else
    { clampedToExtreme := false, loopIters := pdBoundedDivIters inp.absUnits, loopDiverged := false }

/-- Reverted H4 (`CVE-2021-29510` reverted): omits `MAX_NUMBER` clamp before `while abs(seconds) > MS_WATERSHED:`. -/
def pdEvalH4Buggy (inp : UnixTimeInput) : UnixTimeOutcome :=
  if inp.isInfinite then
    { clampedToExtreme := false, loopIters := 5, loopDiverged := true }
  else if decide (PD_UNIX_MAX_BOUND < inp.absUnits) then
    { clampedToExtreme := false, loopIters := 5, loopDiverged := false }
  else
    { clampedToExtreme := false, loopIters := pdBoundedDivIters inp.absUnits, loopDiverged := false }

/-- Operational state for H4 `ConstellationCore.Protocol.TransSys` + `BugCert.obsSys`. -/
structure H4State where
  isInfinite : Bool
  exceedsBound : Bool
  stepped : Bool
  clamped : Bool
  diverged : Bool
  deriving DecidableEq, Repr

def pdH4Violation (s : H4State) : Bool :=
  s.diverged || (s.stepped && s.exceedsBound && !s.clamped)

inductive pdH4StepClean : H4State → H4State → Prop where
  | clampOrDiv (s : H4State) (hstep : s.stepped = false) :
      pdH4StepClean s
        (if s.isInfinite || s.exceedsBound then
          { s with stepped := true, clamped := true, diverged := false }
         else
          { s with stepped := true, clamped := false, diverged := false })

inductive pdH4StepBuggy : H4State → H4State → Prop where
  | divWithoutClamp (s : H4State) (hstep : s.stepped = false) :
      pdH4StepBuggy s
        { s with stepped := true, clamped := false, diverged := s.isInfinite }

def pdH4InitCore (isInf exc : Bool) (s : H4State) : Prop :=
  s = { isInfinite := isInf, exceedsBound := exc, stepped := false, clamped := false, diverged := false }

def pdH4SysClean (isInf exc : Bool) : TransSys (ObsState H4State) :=
  obsSys (pdH4InitCore isInf exc) pdH4StepClean pdH4Violation

def pdH4SysBuggy (isInf exc : Bool) : TransSys (ObsState H4State) :=
  obsSys (pdH4InitCore isInf exc) pdH4StepBuggy pdH4Violation

/-- Structured input for H7 (`PR #13897`: `validate_email` / `NameEmail` CR/LF rejection). -/
structure NameEmailInput where
  rawBytes : List Nat
  withinMaxLen : Bool
  emailSyntaxOk : Bool
  deriving DecidableEq, Repr

structure NameEmailOutcome where
  accepted : Bool
  rejectedCrLf : Bool
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` `validate_email` (`pydantic/networks.py` L1378-1394) using `ByteSec.noCrLfInject`. -/
def pdEvalH7Clean (inp : NameEmailInput) : NameEmailOutcome :=
  if !inp.withinMaxLen then
    { accepted := false, rejectedCrLf := false }
  else if !noCrLfInject inp.rawBytes then
    { accepted := false, rejectedCrLf := true }
  else
    { accepted := inp.emailSyntaxOk, rejectedCrLf := false }

/-- Reverted H7 (`PR #13897` reverted): omits `if '\r' in value or '\n' in value:` guard. -/
def pdEvalH7Buggy (inp : NameEmailInput) : NameEmailOutcome :=
  if !inp.withinMaxLen then
    { accepted := false, rejectedCrLf := false }
  else
    { accepted := inp.emailSyntaxOk, rejectedCrLf := false }

end PydanticCodeCert.Spec.P4
