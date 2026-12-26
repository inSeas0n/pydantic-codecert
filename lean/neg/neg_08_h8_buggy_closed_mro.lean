import PydanticCodeCert.BugInjection.Historical.H8.Witness
open PydanticCodeCert.Spec.P2 PydanticCodeCert.BugInjection.Historical.H8
theorem neg_08 : (pdEvalH8Buggy tdInheritedClosedAttackW).accepted = false := by decide
