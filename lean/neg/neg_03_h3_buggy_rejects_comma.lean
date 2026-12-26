import PydanticCodeCert.BugInjection.Historical.H3.Witness
open PydanticCodeCert.Spec.P4 PydanticCodeCert.BugInjection.Historical.H3
theorem neg_03 : (pdEvalH3Buggy commaDurAttackW).matched = false := by decide
