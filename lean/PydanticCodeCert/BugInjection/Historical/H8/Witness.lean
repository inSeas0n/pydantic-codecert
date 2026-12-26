/-
  BugInjection H8 Witness (`PR #13967`):
  Inherited `closed=True` on `TypedDict` subclass bypassed when MRO traversal is omitted.
-/
import PydanticCodeCert.Spec.ExtraFieldIsolation

namespace PydanticCodeCert.BugInjection.Historical.H8

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P2

def tdInheritedClosedAttackW : TypedDictExtraInput :=
  { selfClosed := false, ancestorClosed := true, configExtra := .ignore
    hasExtraKey := true, extraMatchesFieldName := false }

def tdInheritedClosedBenignW : TypedDictExtraInput :=
  { selfClosed := false, ancestorClosed := true, configExtra := .ignore
    hasExtraKey := false, extraMatchesFieldName := false }

end PydanticCodeCert.BugInjection.Historical.H8
