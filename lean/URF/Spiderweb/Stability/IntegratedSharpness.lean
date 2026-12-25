import URF.Spiderweb.Stability.ExplicitInverse
import URF.Spiderweb.Stability.MatrixCertificate

namespace SpiderwebSharpness

open Spiderweb
open SpiderwebStability

noncomputable def witnessEstimate
    (η : ℝ) : ↥witnessSupport → ℝ :=
  fun _ => 2/(1+8*η)

noncomputable def witnessTrueRates :
    ↥witnessSupport → ℝ :=
  fun k => witnessRates 0 k.val

theorem witness_true_rate_constant
    (k : ↥witnessSupport) :
    witnessTrueRates k = 2 := by
  have hn : k.val ≠ 0 := by
    intro he
    have hk := k.property
    rw [he] at hk
    exact witness_support_excludes_zero hk
  simp [witnessTrueRates, witnessRates, Ne.symm hn]

theorem witness_constant_norm
    (a : ℝ) :
    ‖(fun _ : ↥witnessSupport => a)‖ = |a| := by
  apply le_antisymm
  · apply (pi_norm_le_iff_of_nonneg
      (abs_nonneg a)).2
    intro k
    exact le_of_eq (Real.norm_eq_abs a)
  · rw [← Real.norm_eq_abs]
    exact norm_le_pi_norm
      (fun _ : ↥witnessSupport => a) supportOne

theorem witness_estimate_norm
    (η : ℝ) (hη : 0 ≤ η) :
    ‖witnessEstimate η‖ = 2/(1+8*η) := by
  unfold witnessEstimate
  rw [witness_constant_norm, abs_of_nonneg]
  positivity

theorem witness_reconstruction_error
    (η : ℝ) :
    ‖witnessTrueRates - witnessEstimate η‖ =
      |2 - 2/(1+8*η)| := by
  have he :
      witnessTrueRates - witnessEstimate η =
        (fun _ : ↥witnessSupport =>
          2 - 2/(1+8*η)) := by
    funext k
    change witnessTrueRates k -
      2/(1+8*η) = _
    rw [witness_true_rate_constant]
  rw [he, witness_constant_norm]

theorem witness_measured_operator
    (η : ℝ)
    (v : ↥witnessSupport → ℝ) :
    rateObservationOperator
      witnessSupport witnessSupport
      0 (witnessMeasured η) v =
        (witnessMatrix η).mulVec v := by
  funext j
  change
    (∑ k : ↥witnessSupport,
      v k *
        (witnessMeasured η j.val k.val -
         witnessMeasured η j.val 0)) =
    ∑ k : ↥witnessSupport,
      (witnessMeasured η j.val k.val -
       witnessMeasured η j.val 0) * v k
  apply Finset.sum_congr rfl
  intro k _
  ring

theorem witness_estimate_observations
    (η : ℝ) (hη : 0 ≤ η) :
    rateObservationOperator
      witnessSupport witnessSupport
      0 (witnessMeasured η)
      (witnessEstimate η) =
        (fun _ => -1) := by
  rw [witness_measured_operator]
  funext j
  change
    (∑ k : ↥witnessSupport,
      witnessMatrix η j k *
        witnessEstimate η k) = -1
  rw [support_sum_pair]
  have hs := reconstructed_rate_equation η hη
  have hn := support_indices_distinct
  have hnr := Ne.symm hn
  rcases support_indices_exhaustive j with hj | hj
  · subst j
    simpa only [witness_matrix_entries,
      witnessEstimate, if_pos rfl,
      if_neg hn] using hs
  · subst j
    simp only [witness_matrix_entries,
      witnessEstimate, if_neg hnr, if_pos rfl]
    rw [add_comm]
    exact hs

theorem witness_zero_residual
    (η : ℝ) (hη : 0 ≤ η) :
    ‖rateObservationOperator
      witnessSupport witnessSupport
      0 (witnessMeasured η)
      (witnessEstimate η) -
      (fun _ => -1)‖ = 0 := by
  rw [witness_estimate_observations η hη]
  simp

theorem witness_certificate_gap
    (η : ℝ) (hη : 0 ≤ η) :
    2 * (witnessSupport.card : ℝ) * η <
      (1 - 0) / (2/(1+8*η)) := by
  rw [witness_support_card]
  have hd : 0 < 1+8*η := by linarith
  have hC : 0 < (2 : ℝ)/(1+8*η) := by
    positivity
  push_cast
  apply (lt_div_iff₀ hC).2
  have hm := sharpness_positive_margin η hη
  nlinarith

theorem witness_production_certificate
    (η : ℝ)
    (hη : 0 ≤ η)
    (hu : η ≤ 1/12) :
    ‖witnessTrueRates - witnessEstimate η‖ ≤
      (‖rateObservationOperator
        witnessSupport witnessSupport
        0 (witnessMeasured η)
        (witnessEstimate η) -
        (fun _ => -1)‖ +
        (2 * (witnessSupport.card : ℝ) * η) *
          ‖witnessEstimate η‖) /
      ((1 - 0) / (2/(1+8*η)) -
        2 * (witnessSupport.card : ℝ) * η) := by
  have hC : 0 < (2 : ℝ)/(1+8*η) := by
    positivity
  apply matrix_reconstruction_certificate
    witnessSupport witnessSupport
    0 witnessPassage (witnessMeasured η)
    witnessTrueRates (witnessEstimate η)
    (fun _ => -1) (witnessInverse η)
    η (2/(1+8*η)) 0
  · exact hη
  · exact hC
  · norm_num
  · intro j hj k hk
    exact witness_measurement_error η hη j k
  · intro j hj
    exact witness_measurement_error η hη j 0
  · intro k
    exact le_of_eq
      (witness_inverse_row_sum η hη hu k)
  · intro k
    change
      (∑ l : ↥witnessSupport,
        ‖(witnessInverse η * witnessMatrix η -
          1 : Matrix ↥witnessSupport
            ↥witnessSupport ℝ) k l‖) ≤ 0
    exact le_of_eq
      (witness_inverse_defect_zero η hη k)
  · exact witness_certificate_gap η hη
  · exact witness_actual_observations

theorem witness_certificate_saturation
    (η : ℝ) (hη : 0 < η) :
    ‖witnessTrueRates - witnessEstimate η‖ =
      (‖rateObservationOperator
        witnessSupport witnessSupport
        0 (witnessMeasured η)
        (witnessEstimate η) -
        (fun _ => -1)‖ +
        (2 * (witnessSupport.card : ℝ) * η) *
          ‖witnessEstimate η‖) /
      ((1 - 0) / (2/(1+8*η)) -
        2 * (witnessSupport.card : ℝ) * η) := by
  have hn := le_of_lt hη
  rw [witness_reconstruction_error,
    witness_zero_residual η hn,
    witness_estimate_norm η hn,
    witness_support_card]
  have hs := sharpness_equality η hη
  dsimp at hs
  rw [hs]
  have hd : 0 < 1+8*η := by linarith
  have hC : 0 < (2 : ℝ)/(1+8*η) := by
    positivity
  have hm := sharpness_positive_margin η hn
  have hg := witness_certificate_gap η hn
  rw [witness_support_card] at hg
  push_cast at hg ⊢
  have hg' :
      0 < (1 - 0) / (2/(1+8*η)) -
        2 * (2 : ℝ) * η := by linarith
  field_simp [ne_of_gt hd, ne_of_gt hC,
    ne_of_gt hm, ne_of_gt hg'] <;> ring

#print axioms witness_true_rate_constant
#print axioms witness_constant_norm
#print axioms witness_estimate_norm
#print axioms witness_reconstruction_error
#print axioms witness_measured_operator
#print axioms witness_estimate_observations
#print axioms witness_zero_residual
#print axioms witness_certificate_gap
#print axioms witness_production_certificate
#print axioms witness_certificate_saturation

end SpiderwebSharpness
