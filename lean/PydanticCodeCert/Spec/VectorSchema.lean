/-
  PydanticCodeCert.Spec.VectorSchema — Canonical Golden Vector Schema & WireJson SHA-256 Anchor
  Pure-Init Lean 4.37.0 (0 Mathlib, 0 sorry, 0 Classical.choice, 0 Quot.sound).
  Reuses ConstellationCore v1.8.0: WireJson (sha256Hex, jBool, jRow).
-/
import Vendor.ConstellationCoreSingle

namespace PydanticCodeCert.Spec.VectorSchema

open ConstellationCore.WireJson

/-- Canonical JSON boolean encoding is injective (`true` -> `"true"`, `false` -> `"false"`). -/
theorem vector_bool_encoding_canonical :
    jBool true = "true" ∧ jBool false = "false" :=
  ⟨jBool_true, jBool_false⟩

/-- `WireJson.sha256HexChars` always emits exactly 64 lowercase hexadecimal characters. -/
theorem schemaTagDigest_length (bs : List Nat) :
    (sha256HexChars bs).length = 64 :=
  sha256HexChars_length bs

/-- `WireJson.sha256HexChars` emits strictly lowercase hex digits (`0-9`, `a-f`). -/
theorem schemaTagDigest_lower_hex (bs : List Nat) :
    allLowerHex (sha256HexChars bs) = true :=
  sha256HexChars_allLowerHex bs

/-- NIST FIPS 180-4 `"abc"` SHA-256 vector anchored directly via `ConstellationCore.WireJson`. -/
theorem wirejson_sha256_nist_anchored :
    sha256Hex [97, 98, 99] =
      "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" :=
  sha256Hex_abc_nist

end PydanticCodeCert.Spec.VectorSchema
