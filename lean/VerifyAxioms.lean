/-
  VerifyAxioms.lean — Complete 144-Theorem Pure-Init Axiom Audit
  Zero-axiom []: 133 | [propext]: 11 | Classical.choice: 0 | Quot.sound: 0 | sorryAx: 0
-/
import PydanticCodeCert

/-- info: 'PydanticCodeCert.BugInjection.all_ten_reversions_disproved' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.all_ten_reversions_disproved

/-- info: 'PydanticCodeCert.BugInjection.Historical.H1.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H1.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H1.buggy_validate_values_also_corrupts' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H1.buggy_validate_values_also_corrupts

/-- info: 'PydanticCodeCert.BugInjection.Historical.H1.buggy_obs_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H1.buggy_obs_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H1.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H1.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H1.clean_allows_benign_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H1.clean_allows_benign_extra

/-- info: 'PydanticCodeCert.BugInjection.Historical.H1.clean_blocks_both_reserved' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H1.clean_blocks_both_reserved

/-- info: 'PydanticCodeCert.BugInjection.Historical.H1.clean_ne_buggy_h1' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H1.clean_ne_buggy_h1

/-- info: 'PydanticCodeCert.BugInjection.Historical.H2.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H2.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H2.buggy_executes_quadratic_slices' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H2.buggy_executes_quadratic_slices

/-- info: 'PydanticCodeCert.BugInjection.Historical.H2.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H2.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H2.clean_zero_slices_scalar' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H2.clean_zero_slices_scalar

/-- info: 'PydanticCodeCert.BugInjection.Historical.H2.clean_rejects_dup' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H2.clean_rejects_dup

/-- info: 'PydanticCodeCert.BugInjection.Historical.H2.clean_ne_buggy_h2' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H2.clean_ne_buggy_h2

/-- info: 'PydanticCodeCert.BugInjection.Historical.H3.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H3.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H3.buggy_alpha_also_crashes' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H3.buggy_alpha_also_crashes

/-- info: 'PydanticCodeCert.BugInjection.Historical.H3.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H3.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H3.clean_accepts_dot' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H3.clean_accepts_dot

/-- info: 'PydanticCodeCert.BugInjection.Historical.H3.clean_rejects_comma_and_alpha' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H3.clean_rejects_comma_and_alpha

/-- info: 'PydanticCodeCert.BugInjection.Historical.H3.clean_ne_buggy_h3' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H3.clean_ne_buggy_h3

/-- info: 'PydanticCodeCert.BugInjection.Historical.H4.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H4.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H4.buggy_finite_oversized_unclamped' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H4.buggy_finite_oversized_unclamped

/-- info: 'PydanticCodeCert.BugInjection.Historical.H4.buggy_obs_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H4.buggy_obs_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H4.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H4.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H4.clean_clamps_inf_and_oversized' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H4.clean_clamps_inf_and_oversized

/-- info: 'PydanticCodeCert.BugInjection.Historical.H4.clean_preserves_benign' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H4.clean_preserves_benign

/-- info: 'PydanticCodeCert.BugInjection.Historical.H4.clean_ne_buggy_h4' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H4.clean_ne_buggy_h4

/-- info: 'PydanticCodeCert.BugInjection.Historical.H5.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H5.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H5.buggy_accepts_whole_overflow' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H5.buggy_accepts_whole_overflow

/-- info: 'PydanticCodeCert.BugInjection.Historical.H5.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H5.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H5.clean_accepts_123_45' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H5.clean_accepts_123_45

/-- info: 'PydanticCodeCert.BugInjection.Historical.H5.clean_rejects_1234_5' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H5.clean_rejects_1234_5

/-- info: 'PydanticCodeCert.BugInjection.Historical.H5.clean_ne_buggy_h5' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H5.clean_ne_buggy_h5

/-- info: 'PydanticCodeCert.BugInjection.Historical.H6.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H6.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H6.buggy_leaks_unhandled_overflow' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H6.buggy_leaks_unhandled_overflow

/-- info: 'PydanticCodeCert.BugInjection.Historical.H6.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H6.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H6.clean_accepts_benign' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H6.clean_accepts_benign

/-- info: 'PydanticCodeCert.BugInjection.Historical.H6.clean_handles_overflow_cleanly' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H6.clean_handles_overflow_cleanly

/-- info: 'PydanticCodeCert.BugInjection.Historical.H6.clean_ne_buggy_h6' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H6.clean_ne_buggy_h6

/-- info: 'PydanticCodeCert.BugInjection.Historical.H7.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H7.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H7.buggy_lf_also_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H7.buggy_lf_also_accepted

/-- info: 'PydanticCodeCert.BugInjection.Historical.H7.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H7.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H7.clean_accepts_benign' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H7.clean_accepts_benign

/-- info: 'PydanticCodeCert.BugInjection.Historical.H7.clean_rejects_cr_and_lf' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H7.clean_rejects_cr_and_lf

/-- info: 'PydanticCodeCert.BugInjection.Historical.H7.clean_ne_buggy_h7' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H7.clean_ne_buggy_h7

/-- info: 'PydanticCodeCert.BugInjection.Historical.H8.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H8.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H8.buggy_ignores_ancestor_closed' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H8.buggy_ignores_ancestor_closed

/-- info: 'PydanticCodeCert.BugInjection.Historical.H8.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H8.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Historical.H8.clean_accepts_no_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H8.clean_accepts_no_extra

/-- info: 'PydanticCodeCert.BugInjection.Historical.H8.clean_rejects_inherited_closed_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H8.clean_rejects_inherited_closed_extra

/-- info: 'PydanticCodeCert.BugInjection.Historical.H8.clean_ne_buggy_h8' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Historical.H8.clean_ne_buggy_h8

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M1.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M1.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M1.buggy_accepts_neg_4301' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M1.buggy_accepts_neg_4301

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M1.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M1.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M1.clean_accepts_4300' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M1.clean_accepts_4300

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M1.clean_rejects_pos_and_neg_4301' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M1.clean_rejects_pos_and_neg_4301

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M1.clean_ne_buggy_m1' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M1.clean_ne_buggy_m1

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M2.buggy_not_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M2.buggy_not_safe

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M2.buggy_drops_config_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M2.buggy_drops_config_extra

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M2.buggy_not_forall_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M2.buggy_not_forall_safe

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M2.clean_accepts_clean_td' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M2.clean_accepts_clean_td

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M2.clean_rejects_config_forbid_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M2.clean_rejects_config_forbid_extra

/-- info: 'PydanticCodeCert.BugInjection.Mutants.M2.clean_ne_buggy_m2' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.BugInjection.Mutants.M2.clean_ne_buggy_m2

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_four_pillar_crown' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_four_pillar_crown

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_dual_tcb_dominance' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_dual_tcb_dominance

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_anti_goodhart_gaming_refuted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_anti_goodhart_gaming_refuted

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_pairwise_witness_slots_disjoint' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_pairwise_witness_slots_disjoint

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_batch_pillar_flags_all_ok' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_batch_pillar_flags_all_ok

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_parity_rows_exact_agreement' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_parity_rows_exact_agreement

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_parity_count_eq_length' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_parity_count_eq_length

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_all_bug_slots_verified' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_all_bug_slots_verified

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_fraction_cap_interval_margin' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_fraction_cap_interval_margin

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_sublinear_amortized_verified' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_sublinear_amortized_verified

/-- info: 'PydanticCodeCert.Proofs.Compositional.pd_operational_systems_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.Compositional.pd_operational_systems_safe

/-- info: 'PydanticCodeCert.Proofs.P2.h1_pydantic_prefix_detected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h1_pydantic_prefix_detected

/-- info: 'PydanticCodeCert.Proofs.P2.h1_initialised_is_reserved' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h1_initialised_is_reserved

/-- info: 'PydanticCodeCert.Proofs.P2.h1_validate_values_is_reserved' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h1_validate_values_is_reserved

/-- info: 'PydanticCodeCert.Proofs.P2.h1_user_extra_not_reserved' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h1_user_extra_not_reserved

/-- info: 'PydanticCodeCert.Proofs.P2.h1_dataclass_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h1_dataclass_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P2.h1_clean_allows_benign_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h1_clean_allows_benign_extra

/-- info: 'PydanticCodeCert.Proofs.P2.h1_clean_obs_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h1_clean_obs_safe

/-- info: 'PydanticCodeCert.Proofs.P2.h8_typeddict_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h8_typeddict_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P2.h8_inherited_closed_rejects_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h8_inherited_closed_rejects_extra

/-- info: 'PydanticCodeCert.Proofs.P2.h8_inherited_closed_accepts_clean' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.h8_inherited_closed_accepts_clean

/-- info: 'PydanticCodeCert.Proofs.P2.m2_config_forbid_rejects_extra' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.m2_config_forbid_rejects_extra

/-- info: 'PydanticCodeCert.Proofs.P2.cve133424_aliased_field_not_overwritten' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.cve133424_aliased_field_not_overwritten

/-- info: 'PydanticCodeCert.Proofs.P2.c2_model_extra_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.c2_model_extra_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P2.pr14135_non_str_extra_rejected_allow_forbid' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.pr14135_non_str_extra_rejected_allow_forbid

/-- info: 'PydanticCodeCert.Proofs.P2.cve133429_json_python_extra_parity' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.cve133429_json_python_extra_parity

/-- info: 'PydanticCodeCert.Proofs.P2.cve133429_json_unused_alias_forbid_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P2.cve133429_json_unused_alias_forbid_rejected

/-- info: 'PydanticCodeCert.Proofs.P3.h2_all_distinct_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_all_distinct_sound

/-- info: 'PydanticCodeCert.Proofs.P3.h2_all_distinct_complete' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_all_distinct_complete

/-- info: 'PydanticCodeCert.Proofs.P3.h2_unique_items_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_unique_items_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P3.h2_clean_preserves_duplicate_semantics' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_clean_preserves_duplicate_semantics

/-- info: 'PydanticCodeCert.Proofs.P3.h2_clean_scalar_zero_slices' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_clean_scalar_zero_slices

/-- info: 'PydanticCodeCert.Proofs.P3.h2_clean_scalar_linear_steps' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_clean_scalar_linear_steps

/-- info: 'PydanticCodeCert.Proofs.P3.h2_concrete_accept_and_reject' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_concrete_accept_and_reject

/-- info: 'PydanticCodeCert.Proofs.P3.h2_quadratic_separation_256' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.h2_quadratic_separation_256

/-- info: 'PydanticCodeCert.Proofs.P3.pr14160_seq_filter_linear_bound' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.pr14160_seq_filter_linear_bound

/-- info: 'PydanticCodeCert.Proofs.P3.pr14160_satisfies_c2_linear' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.pr14160_satisfies_c2_linear

/-- info: 'PydanticCodeCert.Proofs.P3.pr14160_quadratic_gap_2000' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.pr14160_quadratic_gap_2000

/-- info: 'PydanticCodeCert.Proofs.P3.pr14160_amortized_sublinear' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.pr14160_amortized_sublinear

/-- info: 'PydanticCodeCert.Proofs.P3.cve133428_multihost_single_prefix_check' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.cve133428_multihost_single_prefix_check

/-- info: 'PydanticCodeCert.Proofs.P3.cve133428_multihost_rejects_empty_hosts' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.cve133428_multihost_rejects_empty_hosts

/-- info: 'PydanticCodeCert.Proofs.P3.cve133428_multihost_quadratic_gap_200' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.cve133428_multihost_quadratic_gap_200

/-- info: 'PydanticCodeCert.Proofs.P3.cve133428_batch_prefix_checks_sound' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P3.cve133428_batch_prefix_checks_sound

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_4300_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_4300_accepted

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_neg_4300_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_neg_4300_accepted

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_4301_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_4301_rejected

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_neg_4301_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_neg_4301_rejected

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_invalid_syntax_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_invalid_syntax_rejected

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_plain_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_plain_accepted

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_pos_exp_in_interval' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_pos_exp_in_interval

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_interval_check_sound' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_interval_check_sound

/-- info: 'PydanticCodeCert.Proofs.P1.c1_fraction_interval_neg_4300_contained' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_fraction_interval_neg_4300_contained

/-- info: 'PydanticCodeCert.Proofs.P1.c1_exp_slice_in_bounds' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.c1_exp_slice_in_bounds

/-- info: 'PydanticCodeCert.Proofs.P1.h5_decimal_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h5_decimal_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P1.h5_decimal_1234_5_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h5_decimal_1234_5_rejected

/-- info: 'PydanticCodeCert.Proofs.P1.h5_decimal_123_45_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h5_decimal_123_45_accepted

/-- info: 'PydanticCodeCert.Proofs.P1.h5_decimal_trailing_zeros_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h5_decimal_trailing_zeros_accepted

/-- info: 'PydanticCodeCert.Proofs.P1.h5_decimal_excess_places_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h5_decimal_excess_places_rejected

/-- info: 'PydanticCodeCert.Proofs.P1.h6_bytesize_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h6_bytesize_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P1.h6_bytesize_overflow_structured' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h6_bytesize_overflow_structured

/-- info: 'PydanticCodeCert.Proofs.P1.h6_bytesize_benign_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h6_bytesize_benign_accepted

/-- info: 'PydanticCodeCert.Proofs.P1.h6_bytesize_direct_int_accepted' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P1.h6_bytesize_direct_int_accepted

/-- info: 'PydanticCodeCert.Proofs.P4.h3_duration_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h3_duration_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P4.h3_non_dot_byte_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h3_non_dot_byte_rejected

/-- info: 'PydanticCodeCert.Proofs.P4.h3_dot_accepted_comma_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h3_dot_accepted_comma_rejected

/-- info: 'PydanticCodeCert.Proofs.P4.h4_bounded_div_iters_le_max' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h4_bounded_div_iters_le_max

/-- info: 'PydanticCodeCert.Proofs.P4.h4_unix_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h4_unix_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P4.h4_infinity_clamps_immediately' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h4_infinity_clamps_immediately

/-- info: 'PydanticCodeCert.Proofs.P4.h4_oversized_finite_clamps' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h4_oversized_finite_clamps

/-- info: 'PydanticCodeCert.Proofs.P4.h4_benign_unix_seconds' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h4_benign_unix_seconds

/-- info: 'PydanticCodeCert.Proofs.P4.h4_unix_interval_encloses_bounds' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h4_unix_interval_encloses_bounds

/-- info: 'PydanticCodeCert.Proofs.P4.h4_clean_obs_safe' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h4_clean_obs_safe

/-- info: 'PydanticCodeCert.Proofs.P4.h7_nameemail_clean_satisfies_spec' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h7_nameemail_clean_satisfies_spec

/-- info: 'PydanticCodeCert.Proofs.P4.h7_crlf_payload_rejected' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h7_crlf_payload_rejected

/-- info: 'PydanticCodeCert.Proofs.P4.h7_clean_rejects_header_injection' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h7_clean_rejects_header_injection

/-- info: 'PydanticCodeCert.Proofs.P4.h7_clean_accepts_benign_email' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Proofs.P4.h7_clean_accepts_benign_email

/-- info: 'PydanticCodeCert.Spec.VectorSchema.vector_bool_encoding_canonical' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Spec.VectorSchema.vector_bool_encoding_canonical

/-- info: 'PydanticCodeCert.Spec.VectorSchema.schemaTagDigest_length' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Spec.VectorSchema.schemaTagDigest_length

/-- info: 'PydanticCodeCert.Spec.VectorSchema.schemaTagDigest_lower_hex' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Spec.VectorSchema.schemaTagDigest_lower_hex

/-- info: 'PydanticCodeCert.Spec.VectorSchema.wirejson_sha256_nist_anchored' does not depend on any axioms -/
#guard_msgs (whitespace := lax) in
#print axioms PydanticCodeCert.Spec.VectorSchema.wirejson_sha256_nist_anchored
