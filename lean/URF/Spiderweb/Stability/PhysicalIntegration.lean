import URF.Spiderweb.Stability.PhysicalCycle

namespace SpiderwebPhysicalSharpness

open Spiderweb
open SpiderwebStability

def physicalSupport : Finset (Fin 3) := {1}

def physicalTargets : Finset (Fin 3) := {2}

def physicalSourceIndex : ↥physicalSupport :=
  ⟨1, by decide⟩

def physicalTargetIndex : ↥physicalTargets :=
  ⟨2, by decide⟩

theorem physical_source_value
    (k : ↥physicalSupport) :
    k.val = 1 := by
  have hk := k.property
  simpa only [physicalSupport, Finset.mem_singleton]
    using hk

theorem physical_target_value
    (j : ↥physicalTargets) :
    j.val = 2 := by
  have hj := j.property
  simpa only [physicalTargets, Finset.mem_singleton]
    using hj

theorem physical_source_univ :
    (Finset.univ : Finset ↥physicalSupport) =
      {physicalSourceIndex} := by
  ext k
  simp only [Finset.mem_univ,
    Finset.mem_singleton, true_iff]
  apply Subtype.ext
  exact physical_source_value k

theorem physical_target_univ :
    (Finset.univ : Finset ↥physicalTargets) =
      {physicalTargetIndex} := by
  ext j
  simp only [Finset.mem_univ,
    Finset.mem_singleton, true_iff]
  apply Subtype.ext
  exact physical_target_value j

theorem physical_source_sum
    (f : ↥physicalSupport → ℝ) :
    (∑ k, f k) = f physicalSourceIndex := by
  rw [physical_source_univ, Finset.sum_singleton]

theorem physical_target_sum
    (f : ↥physicalTargets → ℝ) :
    (∑ j, f j) = f physicalTargetIndex := by
  rw [physical_target_univ, Finset.sum_singleton]

theorem physical_support_card :
    physicalSupport.card = 1 := by
  decide

theorem physical_exact_support :
    outgoingSupport (cycleRates 1 1 1) 0 =
      physicalSupport := by
  ext k
  fin_cases k <;>
    norm_num [outgoingSupport, physicalSupport,
      cycleRates]
  all_goals simp (disch := decide)

noncomputable def physicalTrueRates :
    ↥physicalSupport → ℝ :=
  fun k => cycleRates 1 1 1 0 k.val

noncomputable def physicalEstimate
    (η : ℝ) : ↥physicalSupport → ℝ :=
  fun k => cycleRates (1+2*η) (1-η) 1 0 k.val

noncomputable def physicalC (η : ℝ) : ℝ :=
  1/(1+2*η)

noncomputable def physicalInverse
    (η : ℝ) :
    Matrix ↥physicalSupport ↥physicalTargets ℝ :=
  Matrix.of (fun _ _ => -physicalC η)

noncomputable def physicalMatrix
    (η : ℝ) :
    Matrix ↥physicalTargets ↥physicalSupport ℝ :=
  Matrix.of (fun j k =>
    physicalMeasuredPassage η j.val k.val -
      physicalMeasuredPassage η j.val 0)

theorem physical_true_rate_constant
    (k : ↥physicalSupport) :
    physicalTrueRates k = 1 := by
  unfold physicalTrueRates
  rw [physical_source_value k]
  norm_num [cycleRates]

theorem physical_estimate_constant
    (η : ℝ) (k : ↥physicalSupport) :
    physicalEstimate η k = physicalC η := by
  unfold physicalEstimate
  rw [physical_source_value k]
  norm_num [cycleRates, physicalC]

theorem physical_constant_norm
    (a : ℝ) :
    ‖(fun _ : ↥physicalSupport => a)‖ = |a| := by
  apply le_antisymm
  · apply (pi_norm_le_iff_of_nonneg
      (abs_nonneg a)).2
    intro k
    exact le_of_eq (Real.norm_eq_abs a)
  · rw [← Real.norm_eq_abs]
    exact norm_le_pi_norm
      (fun _ : ↥physicalSupport => a)
      physicalSourceIndex

theorem physical_C_positive
    (η : ℝ) (hη : 0 ≤ η) :
    0 < physicalC η := by
  unfold physicalC
  positivity

theorem physical_estimate_norm
    (η : ℝ) (hη : 0 ≤ η) :
    ‖physicalEstimate η‖ = physicalC η := by
  have he :
      physicalEstimate η =
        (fun _ => physicalC η) := by
    funext k
    exact physical_estimate_constant η k
  rw [he, physical_constant_norm,
    abs_of_pos (physical_C_positive η hη)]

theorem physical_error_norm
    (η : ℝ) :
    ‖physicalTrueRates - physicalEstimate η‖ =
      |1-physicalC η| := by
  have he :
      physicalTrueRates - physicalEstimate η =
        (fun _ : ↥physicalSupport =>
          1-physicalC η) := by
    funext k
    change physicalTrueRates k -
      physicalEstimate η k = _
    rw [physical_true_rate_constant,
      physical_estimate_constant]
  rw [he, physical_constant_norm]

theorem physical_matrix_entry
    (η : ℝ)
    (j : ↥physicalTargets)
    (k : ↥physicalSupport) :
    physicalMatrix η j k = -1-2*η := by
  change physicalMeasuredPassage η j.val k.val -
    physicalMeasuredPassage η j.val 0 = _
  rw [physical_target_value j,
    physical_source_value k]
  exact (physical_observation_entries η).2

theorem physical_true_observations :
    rateObservationOperator
      physicalTargets physicalSupport 0
      physicalTruePassage physicalTrueRates =
        (fun _ => -1) := by
  funext j
  change
    (∑ k : ↥physicalSupport,
      physicalTrueRates k *
        (physicalTruePassage j.val k.val -
         physicalTruePassage j.val 0)) = -1
  rw [physical_source_sum,
    physical_true_rate_constant,
    physical_source_value,
    physical_target_value]
  rw [(physical_observation_entries 0).1]
  ring

theorem physical_measured_observations
    (η : ℝ) (hη : 0 ≤ η) :
    rateObservationOperator
      physicalTargets physicalSupport 0
      (physicalMeasuredPassage η)
      (physicalEstimate η) =
        (fun _ => -1) := by
  funext j
  change
    (∑ k : ↥physicalSupport,
      physicalEstimate η k *
        (physicalMeasuredPassage η j.val k.val -
         physicalMeasuredPassage η j.val 0)) = -1
  rw [physical_source_sum,
    physical_estimate_constant]
  change physicalC η *
    physicalMatrix η j physicalSourceIndex = -1
  rw [physical_matrix_entry]
  unfold physicalC
  have hd : 0 < 1+2*η := by linarith
  field_simp [ne_of_gt hd] <;> ring

theorem physical_zero_residual
    (η : ℝ) (hη : 0 ≤ η) :
    ‖rateObservationOperator
      physicalTargets physicalSupport 0
      (physicalMeasuredPassage η)
      (physicalEstimate η) -
      (fun _ => -1)‖ = 0 := by
  rw [physical_measured_observations η hη]
  simp

theorem physical_inverse_exact
    (η : ℝ) (hη : 0 ≤ η) :
    physicalInverse η * physicalMatrix η =
      (1 : Matrix ↥physicalSupport
        ↥physicalSupport ℝ) := by
  classical
  ext k l
  rw [Matrix.mul_apply, physical_target_sum,
    physical_matrix_entry, Matrix.one_apply]
  have he : k = l := by
    apply Subtype.ext
    rw [physical_source_value k,
      physical_source_value l]
  rw [if_pos he]
  change -physicalC η * (-1-2*η) = 1
  unfold physicalC
  have hd : 0 < 1+2*η := by linarith
  field_simp [ne_of_gt hd] <;> ring

theorem physical_inverse_row_sum
    (η : ℝ) (hη : 0 ≤ η)
    (k : ↥physicalSupport) :
    (∑ j, ‖physicalInverse η k j‖) =
      physicalC η := by
  rw [physical_target_sum]
  change ‖-physicalC η‖ = physicalC η
  rw [norm_neg, Real.norm_eq_abs,
    abs_of_pos (physical_C_positive η hη)]

theorem physical_inverse_defect_zero
    (η : ℝ) (hη : 0 ≤ η)
    (k : ↥physicalSupport) :
    (∑ l,
      ‖(physicalInverse η * physicalMatrix η -
        1 : Matrix ↥physicalSupport
          ↥physicalSupport ℝ) k l‖) = 0 := by
  rw [physical_inverse_exact η hη]
  simp

theorem physical_reciprocal
    (η : ℝ) (hη : 0 ≤ η) :
    1 / physicalC η = 1+2*η := by
  unfold physicalC
  have hd : 0 < 1+2*η := by linarith
  field_simp [ne_of_gt hd] <;> ring

theorem physical_certificate_gap
    (η : ℝ) (hη : 0 ≤ η) :
    2 * (physicalSupport.card : ℝ) * η <
      (1-0)/physicalC η := by
  rw [physical_support_card]
  norm_num
  rw [show (physicalC η)⁻¹ = 1+2*η by
    simpa only [one_div] using physical_reciprocal η hη]
  linarith

theorem physical_production_certificate
    (η : ℝ) (hη : 0 ≤ η) :
    ‖physicalTrueRates - physicalEstimate η‖ ≤
      (‖rateObservationOperator
        physicalTargets physicalSupport 0
        (physicalMeasuredPassage η)
        (physicalEstimate η) -
        (fun _ => -1)‖ +
        (2 * (physicalSupport.card : ℝ) * η) *
          ‖physicalEstimate η‖) /
      ((1-0)/physicalC η -
        2 * (physicalSupport.card : ℝ) * η) := by
  apply matrix_reconstruction_certificate
    physicalTargets physicalSupport 0
    physicalTruePassage
    (physicalMeasuredPassage η)
    physicalTrueRates (physicalEstimate η)
    (fun _ => -1) (physicalInverse η)
    η (physicalC η) 0
  · exact hη
  · exact physical_C_positive η hη
  · norm_num
  · intro j hj k hk
    have he : j = 2 := by
      simpa only [physicalTargets,
        Finset.mem_singleton] using hj
    subst j
    exact physical_observed_row_error η hη k
  · intro j hj
    have he : j = 2 := by
      simpa only [physicalTargets,
        Finset.mem_singleton] using hj
    subst j
    exact physical_observed_row_error η hη 0
  · intro k
    exact le_of_eq
      (physical_inverse_row_sum η hη k)
  · intro k
    change
      (∑ l,
        ‖(physicalInverse η * physicalMatrix η -
          1 : Matrix ↥physicalSupport
            ↥physicalSupport ℝ) k l‖) ≤ 0
    exact le_of_eq
      (physical_inverse_defect_zero η hη k)
  · exact physical_certificate_gap η hη
  · exact physical_true_observations

theorem physical_certificate_saturation
    (η : ℝ) (hη : 0 < η) :
    ‖physicalTrueRates - physicalEstimate η‖ =
      (‖rateObservationOperator
        physicalTargets physicalSupport 0
        (physicalMeasuredPassage η)
        (physicalEstimate η) -
        (fun _ => -1)‖ +
        (2 * (physicalSupport.card : ℝ) * η) *
          ‖physicalEstimate η‖) /
      ((1-0)/physicalC η -
        2 * (physicalSupport.card : ℝ) * η) := by
  have hn := le_of_lt hη
  rw [physical_error_norm,
    physical_zero_residual η hn,
    physical_estimate_norm η hn,
    physical_support_card]
  norm_num
  rw [show (physicalC η)⁻¹ = 1+2*η by
    simpa only [one_div] using physical_reciprocal η hn]
  have he : 1+2*η-2*η = 1 := by ring
  rw [he, div_one]
  have hd : 0 < 1+2*η := by linarith
  have hs :
      1-physicalC η = 2*η*physicalC η := by
    unfold physicalC
    field_simp [ne_of_gt hd] <;> ring
  have hp : 0 ≤ 1-physicalC η := by
    rw [hs]
    exact mul_nonneg
      (by positivity)
      (le_of_lt (physical_C_positive η hn))
  rw [abs_of_nonneg hp, hs]

end SpiderwebPhysicalSharpness
#print axioms SpiderwebPhysicalSharpness.physical_source_value
#print axioms SpiderwebPhysicalSharpness.physical_target_value
#print axioms SpiderwebPhysicalSharpness.physical_source_univ
#print axioms SpiderwebPhysicalSharpness.physical_target_univ
#print axioms SpiderwebPhysicalSharpness.physical_source_sum
#print axioms SpiderwebPhysicalSharpness.physical_target_sum
#print axioms SpiderwebPhysicalSharpness.physical_support_card
#print axioms SpiderwebPhysicalSharpness.physical_exact_support
#print axioms SpiderwebPhysicalSharpness.physical_true_rate_constant
#print axioms SpiderwebPhysicalSharpness.physical_estimate_constant
#print axioms SpiderwebPhysicalSharpness.physical_constant_norm
#print axioms SpiderwebPhysicalSharpness.physical_C_positive
#print axioms SpiderwebPhysicalSharpness.physical_estimate_norm
#print axioms SpiderwebPhysicalSharpness.physical_error_norm
#print axioms SpiderwebPhysicalSharpness.physical_matrix_entry
#print axioms SpiderwebPhysicalSharpness.physical_true_observations
#print axioms SpiderwebPhysicalSharpness.physical_measured_observations
#print axioms SpiderwebPhysicalSharpness.physical_zero_residual
#print axioms SpiderwebPhysicalSharpness.physical_inverse_exact
#print axioms SpiderwebPhysicalSharpness.physical_inverse_row_sum
#print axioms SpiderwebPhysicalSharpness.physical_inverse_defect_zero
#print axioms SpiderwebPhysicalSharpness.physical_reciprocal
#print axioms SpiderwebPhysicalSharpness.physical_certificate_gap
#print axioms SpiderwebPhysicalSharpness.physical_production_certificate
#print axioms SpiderwebPhysicalSharpness.physical_certificate_saturation
