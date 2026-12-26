import PydanticCodeCert.BugInjection.Mutants.M1.Witness
open PydanticCodeCert.Spec.P1 PydanticCodeCert.BugInjection.Mutants.M1
theorem neg_09 : (pdEvalFractionBuggyM1 fracExp4301AttackW).accepted = false := by decide
