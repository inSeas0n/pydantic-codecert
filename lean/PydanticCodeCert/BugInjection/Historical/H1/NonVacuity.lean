/-
  BugInjection H1 NonVacuity — Separates clean v2.14.4 from reverted `CVE-2026-133276`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Proofs.ExtraFieldIsolation
import PydanticCodeCert.BugInjection.Historical.H1.Witness

namespace PydanticCodeCert.BugInjection.Historical.H1

open PydanticCodeCert.Spec.P2
open ConstellationCore.BugCert

theorem clean_allows_benign_extra : (pdEvalH1Clean v1DcBenignExtraW).writtenToDict = true := rfl

theorem clean_blocks_both_reserved :
    (pdEvalH1Clean v1DcInitAttackW).writtenToDict = false ∧
    (pdEvalH1Clean v1DcValAttackW).writtenToDict = false :=
  ⟨rfl, rfl⟩

theorem clean_ne_buggy_h1 : pdEvalH1Clean ≠ pdEvalH1Buggy :=
  nonvacuous_separates pdEvalH1Clean pdEvalH1Buggy v1DcInitAttackW
    (disproof_of_proj_ne (fun o => o.internalCorrupted) (by decide))

end PydanticCodeCert.BugInjection.Historical.H1
