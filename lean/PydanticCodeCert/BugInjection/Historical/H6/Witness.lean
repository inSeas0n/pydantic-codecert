/-
  BugInjection H6 Witness (`PR #13850`):
  `ByteSize._validate` uncaught `OverflowError` on huge float-scaled byte strings.
-/
import PydanticCodeCert.Spec.NumericFractionBounds

namespace PydanticCodeCert.BugInjection.Historical.H6

open PydanticCodeCert.Spec.P1

def byteSizeOverflowW : ByteSizeInput :=
  { directIntOk := false, regexMatches := true, unitKnown := true, scaledExp10 := 318 }

def byteSizeBenignW : ByteSizeInput :=
  { directIntOk := false, regexMatches := true, unitKnown := true, scaledExp10 := 16 }

end PydanticCodeCert.BugInjection.Historical.H6
