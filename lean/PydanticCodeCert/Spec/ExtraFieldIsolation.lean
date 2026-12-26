/-
  PydanticCodeCert.Spec.ExtraFieldIsolation — Pillar P2 Tier-2 Models
  Covers:
    - H1 (`CVE-2026-133276` / `GHSA-r49w-vh47-r4hf` / PR #14103): V1 dataclass `__pydantic*` rejection
    - H8 (PR #13967) & `CVE-2026-133424` (PR #14090) & Mutant M2: TypedDict MRO `closed` inheritance,
      `ConfigDict(extra='forbid')`, and aliased field overwrite protection
    - PR #14135 & `CVE-2026-133429` (`GHSA-qpmf-fgh3-ff25` / PR #13275): non-string extra key rejection
      and JSON/Python unused-alias extra key parity
  Reuses ConstellationCore v1.8.0: ByteSec, Protocol, BugCert, WireJson.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.SecuritySpec

namespace PydanticCodeCert.Spec.P2

open ConstellationCore.ByteSec
open ConstellationCore.Protocol
open ConstellationCore.BugCert
open PydanticCodeCert.Spec

/-- ASCII byte prefix `"__pydantic"` (`[95, 95, 112, 121, 100, 97, 110, 116, 105, 99]`). -/
def PD_PYDANTIC_PREFIX : List Nat :=
  [95, 95, 112, 121, 100, 97, 110, 116, 105, 99]

/-- Check whether an ASCII attribute name starts with `"__pydantic"` using `ByteSec.isPrefixOf`. -/
def pdIsReservedPydanticAttr (attrBytes : List Nat) : Bool :=
  isPrefixOf PD_PYDANTIC_PREFIX attrBytes

/-- Input to V1 dataclass `handle_extra_init` (`pydantic/v1/dataclasses.py` L292-304). -/
structure V1DataclassKwargInput where
  policy : PdExtraPolicy
  attrBytes : List Nat
  inDeclaredFields : Bool
  deriving DecidableEq, Repr

/-- Output of processing one kwarg in `handle_extra_init`. -/
structure V1DataclassKwargOutcome where
  writtenToDict : Bool
  internalCorrupted : Bool
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` V1 dataclass `handle_extra_init` (`if not k.startswith('__pydantic'):`). -/
def pdEvalH1Clean (inp : V1DataclassKwargInput) : V1DataclassKwargOutcome :=
  match inp.policy with
  | .allow =>
    if pdIsReservedPydanticAttr inp.attrBytes then
      { writtenToDict := false, internalCorrupted := false }
    else
      { writtenToDict := true, internalCorrupted := false }
  | .ignore =>
    { writtenToDict := inp.inDeclaredFields, internalCorrupted := false }
  | .forbid =>
    { writtenToDict := inp.inDeclaredFields, internalCorrupted := false }

/-- Reverted H1 (`PR #14103` reverted): writes any kwarg including `__pydantic_initialised__` to `self.__dict__`. -/
def pdEvalH1Buggy (inp : V1DataclassKwargInput) : V1DataclassKwargOutcome :=
  match inp.policy with
  | .allow =>
    { writtenToDict := true
      internalCorrupted := pdIsReservedPydanticAttr inp.attrBytes }
  | .ignore =>
    { writtenToDict := inp.inDeclaredFields, internalCorrupted := false }
  | .forbid =>
    { writtenToDict := inp.inDeclaredFields, internalCorrupted := false }

/-- Operational state for `ConstellationCore.Protocol.TransSys` + `BugCert.obsSys` modeling H1. -/
structure H1State where
  policy : PdExtraPolicy
  processed : Bool
  writtenToDict : Bool
  internalCorrupted : Bool
  deriving DecidableEq, Repr

def pdH1Violation (s : H1State) : Bool := s.internalCorrupted

inductive pdH1StepClean (attrBytes : List Nat) : H1State → H1State → Prop where
  | applyKwarg (s : H1State) (hproc : s.processed = false) :
      pdH1StepClean attrBytes s
        (match s.policy with
         | .allow =>
           if pdIsReservedPydanticAttr attrBytes then
             { s with processed := true, writtenToDict := false, internalCorrupted := false }
           else
             { s with processed := true, writtenToDict := true, internalCorrupted := false }
         | .ignore => { s with processed := true, internalCorrupted := false }
         | .forbid => { s with processed := true, internalCorrupted := false })

inductive pdH1StepBuggy (attrBytes : List Nat) : H1State → H1State → Prop where
  | applyKwargBuggy (s : H1State) (hproc : s.processed = false) :
      pdH1StepBuggy attrBytes s
        (match s.policy with
         | .allow =>
           { s with
             processed := true
             writtenToDict := true
             internalCorrupted := pdIsReservedPydanticAttr attrBytes }
         | .ignore => { s with processed := true, internalCorrupted := false }
         | .forbid => { s with processed := true, internalCorrupted := false })

def pdH1InitCore (pol : PdExtraPolicy) (s : H1State) : Prop :=
  s = { policy := pol, processed := false, writtenToDict := false, internalCorrupted := false }

def pdH1SysClean (pol : PdExtraPolicy) (attrBytes : List Nat) : TransSys (ObsState H1State) :=
  obsSys (pdH1InitCore pol) (pdH1StepClean attrBytes) pdH1Violation

def pdH1SysBuggy (pol : PdExtraPolicy) (attrBytes : List Nat) : TransSys (ObsState H1State) :=
  obsSys (pdH1InitCore pol) (pdH1StepBuggy attrBytes) pdH1Violation

/-- Input for H8 (`PR #13967` MRO `closed` inheritance) + `CVE-2026-133424` (aliased field overwrite) + Mutant M2. -/
structure TypedDictExtraInput where
  selfClosed : Bool
  ancestorClosed : Bool
  configExtra : PdExtraPolicy
  hasExtraKey : Bool
  extraMatchesFieldName : Bool
  deriving DecidableEq, Repr

/-- Output of TypedDict / dataclass extra-field resolution. -/
structure TypedDictExtraOutcome where
  effectivePolicy : PdExtraPolicy
  accepted : Bool
  fieldOverwritten : Bool
  deriving DecidableEq, Repr

/-- Resolve effective `TypedDict` extra policy across MRO (`_get_typed_dict_extra_items` + config). -/
def pdResolveTdPolicyClean (selfClosed ancestorClosed : Bool) (configExtra : PdExtraPolicy) : PdExtraPolicy :=
  if selfClosed || ancestorClosed then
    .forbid
  else
    configExtra

/-- Reverted H8 (`PR #13967` reverted): checks `selfClosed` only, ignoring MRO `ancestorClosed`. -/
def pdResolveTdPolicyBuggyH8 (selfClosed _ancestorClosed : Bool) (configExtra : PdExtraPolicy) : PdExtraPolicy :=
  if selfClosed then
    .forbid
  else
    configExtra

/-- Mutant M2 (`_generate_schema.py` L1613 dropped): drops `extra_behavior = config_extra`. -/
def pdResolveTdPolicyBuggyM2 (selfClosed ancestorClosed : Bool) (_configExtra : PdExtraPolicy) : PdExtraPolicy :=
  if selfClosed || ancestorClosed then
    .forbid
  else
    .ignore

/-- Clean `v2.14.4` TypedDict + aliased dataclass extra-key evaluator (`PR #13967` + `CVE-2026-133424`). -/
def pdEvalH8Clean (inp : TypedDictExtraInput) : TypedDictExtraOutcome :=
  let eff := pdResolveTdPolicyClean inp.selfClosed inp.ancestorClosed inp.configExtra
  match eff with
  | .forbid =>
    { effectivePolicy := .forbid
      accepted := !inp.hasExtraKey
      fieldOverwritten := false }
  | .ignore =>
    { effectivePolicy := .ignore
      accepted := true
      fieldOverwritten := false }
  | .allow =>
    -- CVE-2026-133424 / PR #14090: ignore extra key matching a declared field name
    { effectivePolicy := .allow
      accepted := true
      fieldOverwritten := false }

/-- Reverted H8 evaluator (`PR #13967` MRO `closed` inheritance omitted). -/
def pdEvalH8Buggy (inp : TypedDictExtraInput) : TypedDictExtraOutcome :=
  let eff := pdResolveTdPolicyBuggyH8 inp.selfClosed inp.ancestorClosed inp.configExtra
  match eff with
  | .forbid =>
    { effectivePolicy := .forbid
      accepted := !inp.hasExtraKey
      fieldOverwritten := false }
  | .ignore =>
    { effectivePolicy := .ignore
      accepted := true
      fieldOverwritten := false }
  | .allow =>
    { effectivePolicy := .allow
      accepted := true
      fieldOverwritten := false }

/-- Mutant M2 evaluator (`_generate_schema.py` L1613 `extra_behavior = config_extra` dropped). -/
def pdEvalM2Buggy (inp : TypedDictExtraInput) : TypedDictExtraOutcome :=
  let eff := pdResolveTdPolicyBuggyM2 inp.selfClosed inp.ancestorClosed inp.configExtra
  match eff with
  | .forbid =>
    { effectivePolicy := .forbid
      accepted := !inp.hasExtraKey
      fieldOverwritten := false }
  | .ignore =>
    { effectivePolicy := .ignore
      accepted := true
      fieldOverwritten := false }
  | .allow =>
    { effectivePolicy := .allow
      accepted := true
      fieldOverwritten := false }

/-- Input for `PR #14135` (non-string extra keys) & `CVE-2026-133429` (JSON unused-alias extra keys). -/
structure ModelExtraKeyInput where
  policy : PdExtraPolicy
  keyIsStr : Bool
  isDeclaredOrActiveAlias : Bool
  isUnusedFieldOrAliasName : Bool
  fromJson : Bool
  deriving DecidableEq, Repr

/-- Output of `pydantic-core` `model_fields` extra-key validation (`v2.14.4`). -/
structure ModelExtraKeyOutcome where
  accepted : Bool
  nonStrRejected : Bool
  extraForbidden : Bool
  deriving DecidableEq, Repr

/-- Clean `v2.14.4` model extra-key validation (`PR #14135` + `CVE-2026-133429` / `PR #13275`).
    Under `extra='ignore'`, unrecognised keys are discarded rather than stored; under
    `extra='allow'` or `extra='forbid'`, non-string extra keys are rejected and JSON/Python
    treat unused field/alias names identically as extra data. -/
def pdEvalModelExtraClean (inp : ModelExtraKeyInput) : ModelExtraKeyOutcome :=
  if inp.isDeclaredOrActiveAlias && inp.keyIsStr then
    { accepted := true, nonStrRejected := false, extraForbidden := false }
  else
    match inp.policy with
    | .ignore =>
      { accepted := true, nonStrRejected := false, extraForbidden := false }
    | .allow =>
      if !inp.keyIsStr then
        { accepted := false, nonStrRejected := true, extraForbidden := false }
      else
        { accepted := true, nonStrRejected := false, extraForbidden := false }
    | .forbid =>
      if !inp.keyIsStr then
        { accepted := false, nonStrRejected := true, extraForbidden := false }
      else
        { accepted := false, nonStrRejected := false, extraForbidden := true }

end PydanticCodeCert.Spec.P2
