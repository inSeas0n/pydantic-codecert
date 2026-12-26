import PydanticCodeCert.BugInjection.Historical.H4.Witness
open PydanticCodeCert.Spec.P4 PydanticCodeCert.BugInjection.Historical.H4
theorem neg_04 : (pdEvalH4Buggy infUnixAttackW).loopDiverged = false := by decide
