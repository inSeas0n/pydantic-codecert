/-
  PydanticCodeCert.BugInjection.All — Unified 10/10 BugInjection Re-Export
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
-/
import PydanticCodeCert.BugInjection.Historical.H1.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H1.Disproof
import PydanticCodeCert.BugInjection.Historical.H2.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H2.Disproof
import PydanticCodeCert.BugInjection.Historical.H3.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H3.Disproof
import PydanticCodeCert.BugInjection.Historical.H4.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H4.Disproof
import PydanticCodeCert.BugInjection.Historical.H5.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H5.Disproof
import PydanticCodeCert.BugInjection.Historical.H6.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H6.Disproof
import PydanticCodeCert.BugInjection.Historical.H7.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H7.Disproof
import PydanticCodeCert.BugInjection.Historical.H8.NonVacuity
import PydanticCodeCert.BugInjection.Historical.H8.Disproof
import PydanticCodeCert.BugInjection.Mutants.M1.NonVacuity
import PydanticCodeCert.BugInjection.Mutants.M1.Disproof
import PydanticCodeCert.BugInjection.Mutants.M2.NonVacuity
import PydanticCodeCert.BugInjection.Mutants.M2.Disproof

namespace PydanticCodeCert.BugInjection

/-- Master 10/10 non-vacuity separation theorem across all 8 historical fixes (`H1`–`H8`) and 2 mutants (`M1`–`M2`). -/
theorem all_ten_reversions_disproved :
    (PydanticCodeCert.Spec.P2.pdEvalH1Clean ≠ PydanticCodeCert.Spec.P2.pdEvalH1Buggy) ∧
    (PydanticCodeCert.Spec.P3.pdEvalUniqueItemsClean ≠ PydanticCodeCert.Spec.P3.pdEvalUniqueItemsBuggyH2) ∧
    (PydanticCodeCert.Spec.P4.pdEvalH3Clean ≠ PydanticCodeCert.Spec.P4.pdEvalH3Buggy) ∧
    (PydanticCodeCert.Spec.P4.pdEvalH4Clean ≠ PydanticCodeCert.Spec.P4.pdEvalH4Buggy) ∧
    (PydanticCodeCert.Spec.P1.pdEvalDecimalClean ≠ PydanticCodeCert.Spec.P1.pdEvalDecimalBuggyH5) ∧
    (PydanticCodeCert.Spec.P1.pdEvalByteSizeClean ≠ PydanticCodeCert.Spec.P1.pdEvalByteSizeBuggyH6) ∧
    (PydanticCodeCert.Spec.P4.pdEvalH7Clean ≠ PydanticCodeCert.Spec.P4.pdEvalH7Buggy) ∧
    (PydanticCodeCert.Spec.P2.pdEvalH8Clean ≠ PydanticCodeCert.Spec.P2.pdEvalH8Buggy) ∧
    (PydanticCodeCert.Spec.P1.pdEvalFractionClean ≠ PydanticCodeCert.Spec.P1.pdEvalFractionBuggyM1) ∧
    (PydanticCodeCert.Spec.P2.pdEvalH8Clean ≠ PydanticCodeCert.Spec.P2.pdEvalM2Buggy) :=
  ⟨Historical.H1.clean_ne_buggy_h1,
   Historical.H2.clean_ne_buggy_h2,
   Historical.H3.clean_ne_buggy_h3,
   Historical.H4.clean_ne_buggy_h4,
   Historical.H5.clean_ne_buggy_h5,
   Historical.H6.clean_ne_buggy_h6,
   Historical.H7.clean_ne_buggy_h7,
   Historical.H8.clean_ne_buggy_h8,
   Mutants.M1.clean_ne_buggy_m1,
   Mutants.M2.clean_ne_buggy_m2⟩

end PydanticCodeCert.BugInjection
