import PydanticCodeCert.BugInjection.Historical.H1.Witness
open PydanticCodeCert.Spec.P2 PydanticCodeCert.BugInjection.Historical.H1
theorem neg_01 : (pdEvalH1Buggy v1DcInitAttackW).internalCorrupted = false := by decide
