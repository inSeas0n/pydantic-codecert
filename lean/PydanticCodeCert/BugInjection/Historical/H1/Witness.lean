/-
  BugInjection H1 Witness (`CVE-2026-133276` / `GHSA-r49w-vh47-r4hf` / PR #14103):
  Reserved `__pydantic*` kwargs under `Extra.allow` on V1 dataclasses.
-/
import PydanticCodeCert.Spec.ExtraFieldIsolation

namespace PydanticCodeCert.BugInjection.Historical.H1

open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P2

def v1DcInitAttackW : V1DataclassKwargInput :=
  { policy := .allow
    attrBytes := PD_PYDANTIC_PREFIX ++ [95, 105, 110, 105, 116, 105, 97, 108, 105, 115, 101, 100, 95, 95]
    inDeclaredFields := false }

def v1DcValAttackW : V1DataclassKwargInput :=
  { policy := .allow
    attrBytes := PD_PYDANTIC_PREFIX ++ [95, 118, 97, 108, 105, 100, 97, 116, 101, 95, 118, 97, 108, 117, 101, 115, 95, 95]
    inDeclaredFields := false }

def v1DcBenignExtraW : V1DataclassKwargInput :=
  { policy := .allow
    attrBytes := [111, 107, 95, 101, 120, 116, 114, 97]
    inDeclaredFields := false }

end PydanticCodeCert.BugInjection.Historical.H1
