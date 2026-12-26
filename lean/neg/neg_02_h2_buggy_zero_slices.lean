import PydanticCodeCert.BugInjection.Historical.H2.Witness
open PydanticCodeCert.Spec.P3 PydanticCodeCert.BugInjection.Historical.H2
theorem neg_02 : (pdEvalUniqueItemsBuggyH2 scalarListAttackW).sliceOps = 0 := by decide
