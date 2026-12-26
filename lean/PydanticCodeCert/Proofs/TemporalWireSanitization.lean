/-
  PydanticCodeCert.Proofs.TemporalWireSanitization — Pillar P4 Soundness Proofs
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert.Spec.TemporalWireSanitization

namespace PydanticCodeCert.Proofs.P4

open ConstellationCore
open ConstellationCore.ByteSec
open ConstellationCore.RatQ
open ConstellationCore.RatInterval
open ConstellationCore.Protocol
open ConstellationCore.BugCert
open ConstellationCore.CertComb
open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P4

/-- Universal soundness of `v2.14.4` ISO 8601 duration parser (`CVE-2026-133421` / `GHSA-jfv7-ghgv-gx4x` / H3). -/
theorem h3_duration_clean_satisfies_spec (inp : DurationInput) :
    let o := pdEvalH3Clean inp
    H3DurationStrictDotSpec inp.hasNonDotSep inp.bodyBytes.length o.scanSteps o.matched o.unhandledCrash := by
  unfold pdEvalH3Clean H3DurationStrictDotSpec
  cases hnd : inp.hasNonDotSep
  · cases hdot : pdHasOnlyDotSep inp.bodyBytes
    · exact ⟨fun hc => Bool.noConfusion hc, rfl, Nat.le_succ _⟩
    · exact ⟨fun hc => Bool.noConfusion hc, rfl, Nat.le_succ _⟩
  · exact ⟨fun _ => rfl, rfl, Nat.le_succ _⟩

/-- Structural lemma: any non-digit, non-dot byte (`',' = 44`, `'a' = 97`, etc.) fails `pdHasOnlyDotSep`. -/
theorem h3_non_dot_byte_rejected (b : Nat) (bs : List Nat)
    (hnd : pdIsAsciiDigit b = false) (hdot : b ≠ PD_ASCII_DOT) :
    pdHasOnlyDotSep (b :: bs) = false := by
  unfold pdHasOnlyDotSep
  rw [hnd]
  have hd : decide (b = PD_ASCII_DOT) = false := decide_eq_false hdot
  rw [hd]
  rfl

/-- Concrete witnesses for H3: `"1.5"` (`[49, 46, 53]`) matches while `"1,5"` (`[49, 44, 53]`) is rejected cleanly. -/
theorem h3_dot_accepted_comma_rejected :
    (pdEvalH3Clean { hasDotSep := true, hasNonDotSep := false, bodyBytes := [49, 46, 53] }).matched = true ∧
    (pdEvalH3Clean { hasDotSep := false, hasNonDotSep := true, bodyBytes := [49, 44, 53] }) =
      { matched := false, unhandledCrash := false, scanSteps := 3 } :=
  ⟨rfl, rfl⟩

/-- `pdBoundedDivIters` is universally bounded by `PD_UNIX_MAX_ITERS` (`4`). -/
theorem h4_bounded_div_iters_le_max (n : Nat) :
    pdBoundedDivIters n ≤ PD_UNIX_MAX_ITERS := by
  unfold pdBoundedDivIters PD_UNIX_MAX_ITERS
  cases h0 : decide (n ≤ 2)
  · cases h1 : decide (n ≤ 2000)
    · cases h2 : decide (n ≤ 2000000)
      · cases h3 : decide (n ≤ 2000000000)
        · exact Nat.le_refl 4
        · exact Nat.le_succ 3
      · exact Nat.le_trans (Nat.le_succ 2) (Nat.le_succ 3)
    · exact Nat.le_trans (Nat.le_succ 1) (Nat.le_trans (Nat.le_succ 2) (Nat.le_succ 3))
  · exact Nat.zero_le 4

/-- Universal soundness of `v2.14.4` `from_unix_seconds` (`CVE-2021-29510` / `GHSA-5jqp-qgf6-3pvh` / H4). -/
theorem h4_unix_clean_satisfies_spec (inp : UnixTimeInput) :
    let o := pdEvalH4Clean inp
    H4UnixTimestampBoundSpec
      (inp.isInfinite || decide (PD_UNIX_MAX_BOUND < inp.absUnits))
      o.clampedToExtreme o.loopDiverged o.loopIters PD_UNIX_MAX_ITERS := by
  unfold pdEvalH4Clean H4UnixTimestampBoundSpec
  cases h : (inp.isInfinite || decide (PD_UNIX_MAX_BOUND < inp.absUnits))
  · exact ⟨fun hc => Bool.noConfusion hc, rfl, h4_bounded_div_iters_le_max inp.absUnits⟩
  · exact ⟨fun _ => ⟨rfl, rfl⟩, rfl, Nat.zero_le PD_UNIX_MAX_ITERS⟩

/-- H4 infinity witness: `float('inf')` clamps immediately in `0` loop iterations without divergence. -/
theorem h4_infinity_clamps_immediately (u : Nat) :
    (pdEvalH4Clean { isInfinite := true, absUnits := u }) =
      { clampedToExtreme := true, loopIters := 0, loopDiverged := false } :=
  rfl

/-- H4 oversized finite witness (`1e25` -> `absUnits = 10^15 > 3e10`): clamps in `0` iterations. -/
theorem h4_oversized_finite_clamps :
    (pdEvalH4Clean { isInfinite := false, absUnits := 1000000000000000 }) =
      { clampedToExtreme := true, loopIters := 0, loopDiverged := false } :=
  rfl

/-- H4 benign timestamp (`1700000000` s -> `absUnits = 0`): `0` divisions, not clamped. -/
theorem h4_benign_unix_seconds :
    (pdEvalH4Clean { isInfinite := false, absUnits := 0 }) =
      { clampedToExtreme := false, loopIters := 0, loopDiverged := false } :=
  rfl

/-- `RatInterval` containment for `pdUnixBoundInterval`: `0` and `PD_UNIX_MAX_BOUND` stay enclosed. -/
theorem h4_unix_interval_encloses_bounds :
    contains pdUnixBoundInterval RatQ.zero ∧
    contains pdUnixBoundInterval (ofNat PD_UNIX_MAX_BOUND) :=
  ⟨⟨by decide, by decide⟩, contains_hi pdUnixBoundInterval⟩

/-- Operational safety of `pdH4SysClean` via `ConstellationCore.BugCert.obsSys_clean_safe`. -/
theorem h4_clean_obs_safe (isInf exc : Bool) :
    ∀ st, Reachable (pdH4SysClean isInf exc) st → noViolation st := by
  apply obsSys_clean_safe
  · intro s hs
    rw [pdH4InitCore] at hs
    rw [hs]
    rfl
  · intro s s' hstep
    cases hstep with
    | clampOrDiv hst =>
      cases hinf : s.isInfinite <;> cases hexc : s.exceedsBound <;> rfl

/-- Universal soundness of `v2.14.4` `validate_email` / `NameEmail` (`PR #13897` / H7). -/
theorem h7_nameemail_clean_satisfies_spec (inp : NameEmailInput) :
    H7NameEmailNoCrlfSpec (!noCrLfInject inp.rawBytes) (pdEvalH7Clean inp).accepted := by
  unfold pdEvalH7Clean H7NameEmailNoCrlfSpec
  cases hlen : inp.withinMaxLen
  · intro _; rfl
  · cases hcrlf : noCrLfInject inp.rawBytes
    · intro _; rfl
    · intro hc; exact Bool.noConfusion hc

/-- `ByteSec` smuggling theorem: any `NameEmail` containing CR (`13`) or LF (`10`) anywhere fails `noCrLfInject`. -/
theorem h7_crlf_payload_rejected (pfx sfx : List Nat) (b : Nat) (hb : b = 13 ∨ b = 10) :
    noCrLfInject (pfx ++ b :: sfx) = false := by
  have hmem : b ∈ pfx ++ b :: sfx := by
    induction pfx with
    | nil => exact List.Mem.head sfx
    | cons x xs ih => exact List.Mem.tail x ih
  apply bool_eq_false_of_not_true
  intro hok
  have hsound := noCrLfInject_sound (pfx ++ b :: sfx) hok
  have hno := hsound b hmem
  cases hb with
  | inl h13 => exact hno.1 h13
  | inr h10 => exact hno.2 h10

/-- Clean `v2.14.4` `NameEmail` rejects embedded CRLF injection (`"Alice\r\nBcc:..."`) with `rejectedCrLf = true`. -/
theorem h7_clean_rejects_header_injection :
    (pdEvalH7Clean
      { rawBytes := [65, 108, 105, 99, 101, 13, 10, 66, 99, 99],
        withinMaxLen := true, emailSyntaxOk := true }) =
      { accepted := false, rejectedCrLf := true } :=
  rfl

/-- Clean `v2.14.4` `NameEmail` accepts benign RFC 5322 `"Alice <a@b.co>"`. -/
theorem h7_clean_accepts_benign_email :
    (pdEvalH7Clean
      { rawBytes := [65, 108, 105, 99, 101, 32, 60, 97, 64, 98, 46, 99, 111, 62],
        withinMaxLen := true, emailSyntaxOk := true }) =
      { accepted := true, rejectedCrLf := false } :=
  rfl

end PydanticCodeCert.Proofs.P4
