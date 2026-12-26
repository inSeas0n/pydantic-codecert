import PydanticCodeCert.BugInjection.Historical.H5.Witness
open PydanticCodeCert.Spec.P1 PydanticCodeCert.BugInjection.Historical.H5
theorem neg_05 : (pdEvalDecimalBuggyH5 decWholeAttackW).accepted = false := by decide
