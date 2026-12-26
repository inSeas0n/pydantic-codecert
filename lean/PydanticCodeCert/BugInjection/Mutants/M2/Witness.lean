/-
  BugInjection M2 Witness (Structural Mutant on `TypedDict` `ConfigDict(extra='forbid')`):
  Dropping `extra_behavior = config_extra` in `_generate_schema.py` silently accepts forbidden extras.
-/
import PydanticCodeCert.Spec.ExtraFieldIsolation

namespace PydanticCodeCert.BugInjection.Mutants.M2

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P2

def tdConfigForbidAttackW : TypedDictExtraInput :=
  { selfClosed := false, ancestorClosed := false, configExtra := .forbid
    hasExtraKey := true, extraMatchesFieldName := false }

def tdConfigForbidBenignW : TypedDictExtraInput :=
  { selfClosed := false, ancestorClosed := false, configExtra := .forbid
    hasExtraKey := false, extraMatchesFieldName := false }

end PydanticCodeCert.BugInjection.Mutants.M2
