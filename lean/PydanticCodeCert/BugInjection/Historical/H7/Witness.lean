/-
  BugInjection H7 Witness (`PR #13897`):
  `validate_email` / `NameEmail` CR/LF header-injection witness.
-/
import PydanticCodeCert.Spec.TemporalWireSanitization

namespace PydanticCodeCert.BugInjection.Historical.H7

open PydanticCodeCert.Spec.P4

def emailCrLfAttackW : NameEmailInput :=
  { rawBytes := [65, 108, 105, 99, 101, 13, 10, 66, 99, 99]
    withinMaxLen := true, emailSyntaxOk := true }

def emailLfAttackW : NameEmailInput :=
  { rawBytes := [65, 108, 105, 99, 101, 10, 66, 99, 99]
    withinMaxLen := true, emailSyntaxOk := true }

def emailBenignW : NameEmailInput :=
  { rawBytes := [65, 108, 105, 99, 101, 32, 60, 97, 64, 98, 46, 99, 111, 62]
    withinMaxLen := true, emailSyntaxOk := true }

end PydanticCodeCert.BugInjection.Historical.H7
