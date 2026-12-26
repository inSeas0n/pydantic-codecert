import PydanticCodeCert.BugInjection.Historical.H6.Witness
open PydanticCodeCert.Spec.P1 PydanticCodeCert.BugInjection.Historical.H6
theorem neg_06 : (pdEvalByteSizeBuggyH6 byteSizeOverflowW).unhandledOverflow = false := by decide
