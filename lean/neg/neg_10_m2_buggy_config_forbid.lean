import PydanticCodeCert.BugInjection.Mutants.M2.Witness
open PydanticCodeCert.Spec.P2 PydanticCodeCert.BugInjection.Mutants.M2
theorem neg_10 : (pdEvalM2Buggy tdConfigForbidAttackW).accepted = false := by decide
