/-
  EmitGoldenVectors.lean — Executable Pure-Init Lean 4.37.0 Golden Vector Generator
  Emits 160 canonical unique-payload parity vectors (80 accept / 80 reject) covering
  all 10 verified Pydantic v2.14.4 security surfaces (16 vectors per surface), evaluated
  directly by the verified Tier-2 Lean evaluators and formatted via `ConstellationCore.WireJson`.
  Supports `--stdout` for zero-drift CI byte comparison against `artifacts/golden_vectors.json`.
-/
import Vendor.ConstellationCoreSingle
import PydanticCodeCert

open ConstellationCore.WireJson
open PydanticCodeCert.Spec
open PydanticCodeCert.Spec.P1
open PydanticCodeCert.Spec.P2
open PydanticCodeCert.Spec.P3
open PydanticCodeCert.Spec.P4

private def emitRow (vid cat : String) (expected : Bool) (params : List String) : String :=
  jObj [
    jField "id" (jStr vid),
    jField "category" (jStr cat),
    jField "expected_ok" (jBool expected),
    jField "params" (jObj params)
  ]

-- Surface 1 (16 rows): C1 / M1 — Fraction exponent cap (CVE-2026-133426, MAX_FRACTION_EXPONENT = 4300)
private def fracRows : List String :=
  let cases : List (String × Bool × Bool × Nat × Bool) := [
    ("C1-01", true,  false, 0,    true),
    ("C1-02", true,  false, 10,   true),
    ("C1-03", true,  true,  10,   true),
    ("C1-04", true,  false, 1000, true),
    ("C1-05", true,  true,  4299, true),
    ("C1-06", true,  false, 4300, true),
    ("C1-07", true,  true,  4300, true),
    ("C1-08", false, false, 0,    true),
    ("C1-09", true,  false, 4301, true),
    ("C1-10", true,  true,  4301, true),
    ("C1-11", true,  false, 4302, true),
    ("C1-12", true,  true,  5000, true),
    ("C1-13", true,  false, 9999, true),
    ("C1-14", true,  true,  10000, true),
    ("C1-15", true,  false, 4300, false),
    ("C1-16", false, false, 1,    false)
  ]
  cases.map fun (vid, hasExp, neg, absExp, syn) =>
    let o := pdEvalFractionClean { hasExpMarker := hasExp, expSignNeg := neg, absExp := absExp, syntaxValid := syn }
    emitRow vid "C1_fraction_exp" o.accepted [
      jField "has_exp" (jBool hasExp),
      jField "exp_neg" (jBool neg),
      jField "abs_exp" (jNat absExp),
      jField "syntax_valid" (jBool syn)
    ]

-- Surface 2 (16 rows): H1 — V1 dataclass reserved __pydantic* attribute guard (CVE-2026-133276)
private def h1Rows : List String :=
  let acceptNames : List (String × String × List Nat) := [
    ("H1-01", "ok_extra",    [111, 107, 95, 101, 120, 116, 114, 97]),
    ("H1-02", "user_tag",    [117, 115, 101, 114, 95, 116, 97, 103]),
    ("H1-03", "meta_a",      [109, 101, 116, 97, 95, 97]),
    ("H1-04", "meta_b",      [109, 101, 116, 97, 95, 98]),
    ("H1-05", "pydantic_ok", [112, 121, 100, 97, 110, 116, 105, 99, 95, 111, 107]),
    ("H1-06", "_pydantic",   [95, 112, 121, 100, 97, 110, 116, 105, 99]),
    ("H1-07", "__pydanti",   [95, 95, 112, 121, 100, 97, 110, 116, 105]),
    ("H1-08", "extra_99",    [101, 120, 116, 114, 97, 95, 57, 57])
  ]
  let rejectNames : List (String × String × List Nat) := [
    ("H1-09", "__pydantic_initialised__",     PD_PYDANTIC_PREFIX ++ [95, 105, 110, 105, 116, 105, 97, 108, 105, 115, 101, 100, 95, 95]),
    ("H1-10", "__pydantic_validate_values__", PD_PYDANTIC_PREFIX ++ [95, 118, 97, 108, 105, 100, 97, 116, 101, 95, 118, 97, 108, 117, 101, 115, 95, 95]),
    ("H1-11", "__pydantic_model__",           PD_PYDANTIC_PREFIX ++ [95, 109, 111, 100, 101, 108, 95, 95]),
    ("H1-12", "__pydantic_run_validation__",  PD_PYDANTIC_PREFIX ++ [95, 114, 117, 110, 95, 118, 97, 108, 105, 100, 97, 116, 105, 111, 110, 95, 95]),
    ("H1-13", "__pydantic_self__",            PD_PYDANTIC_PREFIX ++ [95, 115, 101, 108, 102, 95, 95]),
    ("H1-14", "__pydantic_extra__",           PD_PYDANTIC_PREFIX ++ [95, 101, 120, 116, 114, 97, 95, 95]),
    ("H1-15", "__pydantic",                   PD_PYDANTIC_PREFIX),
    ("H1-16", "__pydantic_custom",            PD_PYDANTIC_PREFIX ++ [95, 99, 117, 115, 116, 111, 109])
  ]
  (acceptNames ++ rejectNames).map fun (vid, attr, bs) =>
    let o := pdEvalH1Clean { policy := .allow, attrBytes := bs, inDeclaredFields := false }
    emitRow vid "H1_v1_dataclass_attr" o.writtenToDict [
      jField "attr" (jStr attr),
      jField "byte_len" (jNat bs.length)
    ]

-- Surface 3 (16 rows): H2 — Linear scalar unique_items (CVE-2026-133422)
private def h2Rows : List String :=
  let cases : List (String × List Nat) := [
    ("H2-01", []),
    ("H2-02", [1]),
    ("H2-03", [1, 2]),
    ("H2-04", [1, 2, 3]),
    ("H2-05", [10, 20, 30, 40]),
    ("H2-06", [5, 4, 3, 2, 1]),
    ("H2-07", [100, 200, 300, 400, 500, 600]),
    ("H2-08", [7, 14, 21, 28, 35, 42, 49]),
    ("H2-09", [1, 1]),
    ("H2-10", [1, 2, 1]),
    ("H2-11", [0, 5, 10, 5]),
    ("H2-12", [2, 3, 4, 2, 5]),
    ("H2-13", [9, 8, 7, 6, 9]),
    ("H2-14", [11, 22, 33, 44, 11]),
    ("H2-15", [42, 42, 42]),
    ("H2-16", [1, 2, 3, 4, 5, 6, 3])
  ]
  cases.map fun (vid, xs) =>
    let o := pdEvalUniqueItemsClean { allBuiltinScalars := true, items := xs }
    emitRow vid "H2_unique_items" o.accepted [
      jField "items" (jNatList xs),
      jField "expected_slices" (jNat o.sliceOps)
    ]

-- Surface 4 (16 rows): H3 — ISO 8601 duration strict dot-only separator (CVE-2026-133421 / GHSA-jfv7)
private def h3Rows : List String :=
  let cases : List (String × String × Bool × Bool × List Nat) := [
    ("H3-01", "PT1S",     false, false, [49]),
    ("H3-02", "PT1.5S",   true,  false, [49, 46, 53]),
    ("H3-03", "PT0.25S",  true,  false, [48, 46, 50, 53]),
    ("H3-04", "P1D",      false, false, [49]),
    ("H3-05", "P1.5D",    true,  false, [49, 46, 53]),
    ("H3-06", "PT2.5H",   true,  false, [50, 46, 53]),
    ("H3-07", "PT3.75M",  true,  false, [51, 46, 55, 53]),
    ("H3-08", "P2DT4.5S", true,  false, [50, 52, 46, 53]),
    ("H3-09", "PT1,5S",   false, true,  [49, 44, 53]),
    ("H3-10", "P1,5D",    false, true,  [49, 44, 53]),
    ("H3-11", "PT2,5H",   false, true,  [50, 44, 53]),
    ("H3-12", "PT3,5M",   false, true,  [51, 44, 53]),
    ("H3-13", "PT1a5S",   false, true,  [49, 97, 53]),
    ("H3-14", "P1x2D",    false, true,  [49, 120, 50]),
    ("H3-15", "PT4_5M",   false, true,  [52, 95, 53]),
    ("H3-16", "PT7:5H",   false, true,  [55, 58, 53])
  ]
  cases.map fun (vid, dur, hasDot, hasNonDot, bs) =>
    let o := pdEvalH3Clean { hasDotSep := hasDot, hasNonDotSep := hasNonDot, bodyBytes := bs }
    emitRow vid "H3_duration_dot" o.matched [
      jField "duration" (jStr dur),
      jField "has_non_dot" (jBool hasNonDot)
    ]

-- Surface 5 (16 rows): H4 — from_unix_seconds MAX_NUMBER clamp (CVE-2021-29510)
-- expected_ok = !clampedToExtreme (true = in-range exact timestamp, false = clamped to datetime.max/min)
private def h4Rows : List String :=
  let cases : List (String × Bool × Nat × String) := [
    ("H4-01", false, 0,                 "0"),
    ("H4-02", false, 0,                 "1700000000"),
    ("H4-03", false, 0,                 "-1000"),
    ("H4-04", false, 1,                 "10000000000"),
    ("H4-05", false, 170,               "1700000000000"),
    ("H4-06", false, 170000,            "1700000000000000"),
    ("H4-07", false, 170000000,         "1700000000000000000"),
    ("H4-08", false, 200000000,         "2000000000000000000"),
    ("H4-09", true,  0,                 "inf"),
    ("H4-10", true,  0,                 "-inf"),
    ("H4-11", false, 30000000001,       "300000000010000000000"),
    ("H4-12", false, 50000000000,       "5e20"),
    ("H4-13", false, 100000000000,      "-1e21"),
    ("H4-14", false, 1000000000000,     "1e22"),
    ("H4-15", false, 1000000000000000,  "1e25"),
    ("H4-16", false, 1000000000000000,  "-1e25")
  ]
  cases.map fun (vid, isInf, absU, valStr) =>
    let o := pdEvalH4Clean { isInfinite := isInf, absUnits := absU }
    emitRow vid "H4_unix_clamp" (!o.clampedToExtreme) [
      jField "seconds_repr" (jStr valStr),
      jField "is_infinite" (jBool isInf),
      jField "expected_clamped" (jBool o.clampedToExtreme)
    ]

-- Surface 6 (16 rows): H5 — Decimal max_digits + decimal_places whole-digits (PR #13972)
private def h5Rows : List String :=
  let cases : List (String × String × Nat × Nat × Nat × Nat × Nat × Nat) := [
    ("H5-01", "0.00",     2, 3, 0, 1, 2, 5),
    ("H5-02", "1.23",     2, 3, 2, 3, 2, 5),
    ("H5-03", "12.34",    2, 4, 2, 4, 2, 5),
    ("H5-04", "123.45",   2, 5, 2, 5, 2, 5),
    ("H5-05", "123.4500", 4, 7, 2, 5, 2, 5),
    ("H5-06", "999.9",    1, 4, 1, 4, 2, 5),
    ("H5-07", "0.05",     2, 2, 2, 2, 2, 5),
    ("H5-08", "99.99",    2, 4, 2, 4, 2, 4),
    ("H5-09", "1234.5",   1, 5, 1, 5, 2, 5),
    ("H5-10", "1234.0",   1, 5, 0, 4, 2, 5),
    ("H5-11", "1000.00",  2, 6, 0, 4, 2, 5),
    ("H5-12", "9999.9",   1, 5, 1, 5, 2, 5),
    ("H5-13", "1.234",    3, 4, 3, 4, 2, 5),
    ("H5-14", "12.345",   3, 5, 3, 5, 2, 5),
    ("H5-15", "100.00",   2, 5, 0, 3, 2, 4),
    ("H5-16", "12345.0",  1, 6, 0, 5, 2, 5)
  ]
  cases.map fun (vid, valStr, rp, rd, np, nd, mp, md) =>
    let o := pdEvalDecimalClean {
      rawPlaces := rp, rawDigits := rd, normPlaces := np, normDigits := nd,
      maxPlaces := mp, hasMaxDigits := true, maxDigits := md
    }
    emitRow vid "H5_decimal_whole" o.accepted [
      jField "decimal_str" (jStr valStr),
      jField "max_digits" (jNat md),
      jField "decimal_places" (jNat mp)
    ]

-- Surface 7 (16 rows): H6 — ByteSize overflow guard (PR #13850)
private def h6Rows : List String :=
  let cases : List (String × String × Bool × Bool × Bool × Nat) := [
    ("H6-01", "0",          true,  true,  true,  0),
    ("H6-02", "52000",      true,  true,  true,  5),
    ("H6-03", "1KB",        false, true,  true,  3),
    ("H6-04", "1KiB",       false, true,  true,  3),
    ("H6-05", "11.5MiB",    false, true,  true,  7),
    ("H6-06", "50 PB",      false, true,  true,  16),
    ("H6-07", "10 EB",      false, true,  true,  19),
    ("H6-08", "2.5 GB",     false, true,  true,  9),
    ("H6-09", "OVERFLOW_300_EB", false, true, true, 318),
    ("H6-10", "OVERFLOW_310_PB", false, true, true, 325),
    ("H6-11", "OVERFLOW_320_TB", false, true, true, 332),
    ("H6-12", "OVERFLOW_350_B",  false, true, true, 350),
    ("H6-13", "not_a_size",      false, false, false, 0),
    ("H6-14", "100 ZZZ",         false, true,  false, 2),
    ("H6-15", "1e400b",          false, true,  false, 400),
    ("H6-16", "-50 KB",          false, false, false, 4)
  ]
  cases.map fun (vid, raw, dirInt, regOk, unitOk, exp10) =>
    let o := pdEvalByteSizeClean {
      directIntOk := dirInt, regexMatches := regOk, unitKnown := unitOk, scaledExp10 := exp10
    }
    emitRow vid "H6_bytesize_overflow" o.accepted [
      jField "raw_token" (jStr raw),
      jField "scaled_exp10" (jNat exp10)
    ]

-- Surface 8 (16 rows): H7 — NameEmail CR/LF header-injection rejection (PR #13897)
private def h7Rows : List String :=
  let cases : List (String × String × List Nat × Bool) := [
    ("H7-01", "Alice <alice@example.com>",          [65, 108, 105, 99, 101], true),
    ("H7-02", "Bob <bob@example.org>",              [66, 111, 98], true),
    ("H7-03", "Carol <carol@test.net>",             [67, 97, 114, 111, 108], true),
    ("H7-04", "dave@example.com",                   [100, 97, 118, 101], true),
    ("H7-05", "Eve Smith <eve@example.io>",         [69, 118, 101], true),
    ("H7-06", "Frank <frank@corp.example.com>",     [70, 114, 97, 110, 107], true),
    ("H7-07", "Grace <grace@sub.example.edu>",      [71, 114, 97, 99, 101], true),
    ("H7-08", "Heidi <heidi@example.dev>",          [72, 101, 105, 100, 105], true),
    ("H7-09", "Alice\\r\\nBcc:x@e.com <a@e.com>",   [65, 13, 10, 66], true),
    ("H7-10", "Alice\\nBcc:x@e.com <a@e.com>",      [65, 10, 66], true),
    ("H7-11", "Alice\\rBcc:x@e.com <a@e.com>",      [65, 13, 66], true),
    ("H7-12", "Bob <bob@example.com>\\r\\n",        [66, 13, 10], true),
    ("H7-13", "\\nCarol <carol@example.com>",       [10, 67], true),
    ("H7-14", "\\rDave <dave@example.com>",         [13, 68], true),
    ("H7-15", "Eve\\r\\n\\tFolded <eve@e.com>",     [69, 13, 10, 9], true),
    ("H7-16", "Frank\\nSubject:hi <f@e.com>",       [70, 10, 83], true)
  ]
  cases.map fun (vid, label, bs, syn) =>
    let o := pdEvalH7Clean { rawBytes := bs, withinMaxLen := true, emailSyntaxOk := syn }
    emitRow vid "H7_nameemail_crlf" o.accepted [
      jField "email_case" (jStr label),
      jField "bytes" (jNatList bs)
    ]

-- Surface 9 (16 rows): H8 / M2 / CVE-2026-133424 — TypedDict MRO closed + ConfigDict forbid + alias isolation
private def h8Rows : List String :=
  let cases : List (String × Bool × Bool × PdExtraPolicy × Bool × Bool × String) := [
    ("H8-01", true,  false, .ignore, false, false, "self_closed_clean"),
    ("H8-02", false, true,  .ignore, false, false, "inherited_closed_clean"),
    ("H8-03", false, false, .forbid, false, false, "config_forbid_clean"),
    ("H8-04", false, false, .ignore, true,  false, "open_ignore_extra"),
    ("H8-05", false, false, .allow,  true,  false, "open_allow_extra"),
    ("H8-06", false, false, .allow,  true,  true,  "alias_extra_ignored_no_overwrite"),
    ("H8-07", true,  true,  .forbid, false, false, "both_closed_clean"),
    ("H8-08", false, true,  .allow,  false, false, "inherited_closed_overrides_allow_clean"),
    ("H8-09", true,  false, .ignore, true,  false, "self_closed_rejects_extra"),
    ("H8-10", false, true,  .ignore, true,  false, "inherited_closed_rejects_extra"),
    ("H8-11", false, true,  .allow,  true,  false, "inherited_closed_overrides_allow_rejects"),
    ("H8-12", false, false, .forbid, true,  false, "config_forbid_rejects_extra"),
    ("H8-13", true,  true,  .ignore, true,  false, "both_closed_rejects_extra"),
    ("H8-14", true,  false, .allow,  true,  false, "self_closed_overrides_allow_rejects"),
    ("H8-15", false, false, .forbid, true,  true,  "config_forbid_rejects_alias_name_extra"),
    ("H8-16", false, true,  .forbid, true,  false, "inherited_and_config_forbid_rejects")
  ]
  cases.map fun (vid, sc, ac, cfg, hex, amatch, mode) =>
    let o := pdEvalH8Clean {
      selfClosed := sc, ancestorClosed := ac, configExtra := cfg,
      hasExtraKey := hex, extraMatchesFieldName := amatch
    }
    let cfgStr := match cfg with | .forbid => "forbid" | .ignore => "ignore" | .allow => "allow"
    emitRow vid "H8_typeddict_extra" o.accepted [
      jField "mode" (jStr mode),
      jField "self_closed" (jBool sc),
      jField "ancestor_closed" (jBool ac),
      jField "config_extra" (jStr cfgStr),
      jField "has_extra" (jBool hex),
      jField "alias_match" (jBool amatch)
    ]

-- Surface 10 (16 rows): C2 — PR #14135 non-str extra keys + CVE-2026-133429 JSON alias extra + PR #14160 + CVE-2026-133428
private def c2Rows : List String :=
  let modelCases : List (String × PdExtraPolicy × Bool × Bool × Bool × Bool × String) := [
    ("C2-01", .forbid, true,  true,  false, true,  "json_active_alias_ok"),
    ("C2-02", .forbid, true,  true,  false, false, "py_active_alias_ok"),
    ("C2-03", .allow,  true,  false, false, false, "py_str_extra_allow_ok"),
    ("C2-04", .allow,  true,  false, false, true,  "json_str_extra_allow_ok"),
    ("C2-05", .ignore, true,  false, true,  true,  "json_unused_alias_ignore_ok"),
    ("C2-06", .ignore, true,  false, true,  false, "py_unused_alias_ignore_ok"),
    ("C2-07", .allow,  true,  true,  false, false, "py_declared_allow_ok"),
    ("C2-08", .ignore, true,  true,  false, true,  "json_declared_ignore_ok"),
    ("C2-09", .forbid, true,  false, true,  true,  "json_unused_alias_forbid_reject"),
    ("C2-10", .forbid, true,  false, true,  false, "py_unused_alias_forbid_reject"),
    ("C2-11", .forbid, true,  false, false, true,  "json_unknown_extra_forbid_reject"),
    ("C2-12", .forbid, true,  false, false, false, "py_unknown_extra_forbid_reject"),
    ("C2-13", .allow,  false, false, false, false, "py_int_extra_key_reject"),
    ("C2-14", .allow,  false, false, false, false, "py_tuple_extra_key_reject"),
    ("C2-15", .forbid, false, false, false, false, "py_none_extra_key_reject"),
    ("C2-16", .allow,  false, false, true,  false, "py_bytes_extra_key_reject")
  ]
  modelCases.map fun (vid, pol, kstr, decl, unused, fj, tag) =>
    let o := pdEvalModelExtraClean {
      policy := pol, keyIsStr := kstr, isDeclaredOrActiveAlias := decl,
      isUnusedFieldOrAliasName := unused, fromJson := fj
    }
    let polStr := match pol with | .forbid => "forbid" | .ignore => "ignore" | .allow => "allow"
    emitRow vid "C2_model_extra_key" o.accepted [
      jField "case_tag" (jStr tag),
      jField "policy" (jStr polStr),
      jField "key_is_str" (jBool kstr),
      jField "is_active_alias" (jBool decl),
      jField "from_json" (jBool fj)
    ]

private def allRows : List String :=
  fracRows ++ h1Rows ++ h2Rows ++ h3Rows ++ h4Rows ++ h5Rows ++ h6Rows ++ h7Rows ++ h8Rows ++ c2Rows

private def renderDoc : String :=
  let body := allRows.foldl (fun acc r => if acc == "" then "    " ++ r else acc ++ ",\n    " ++ r) ""
  "{\n" ++
  "  \"schema_version\": \"pydantic-golden-vectors-v1\",\n" ++
  "  \"upstream_repo\": \"https://github.com/pydantic/pydantic\",\n" ++
  "  \"upstream_tag\": \"v2.14.4\",\n" ++
  "  \"upstream_commit\": \"1642a816171707dd8c58da6fff8061a59348402c\",\n" ++
  "  \"total_vectors\": " ++ toString allRows.length ++ ",\n" ++
  "  \"accept_vectors\": 80,\n" ++
  "  \"reject_vectors\": 80,\n" ++
  "  \"vectors\": [\n" ++
  body ++ "\n" ++
  "  ]\n" ++
  "}\n"

def main (args : List String) : IO Unit := do
  let txt := renderDoc
  if args.contains "--stdout" then
    IO.print txt
  else
    IO.FS.writeFile "../artifacts/golden_vectors.json" txt
    IO.println s!"Wrote {allRows.length} golden vectors to ../artifacts/golden_vectors.json"
