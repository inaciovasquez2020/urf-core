import URF.Spiderweb.Stability.ApproximatePosterior

namespace SpiderwebStability

theorem matrix_row_sum_norm_bound
    {I J : Type*} [Fintype I] [Fintype J]
    (M : Matrix I J ℝ)
    (C : ℝ)
    (hC : 0 ≤ C)
    (hrow : ∀ i : I,
      (∑ j : J, ‖M i j‖) ≤ C)
    (v : J → ℝ) :
    ‖M.mulVec v‖ ≤ C * ‖v‖ := by
  classical
  have hnonneg : 0 ≤ C * ‖v‖ :=
    mul_nonneg hC (norm_nonneg v)
  apply (pi_norm_le_iff_of_nonneg hnonneg).2
  intro i
  change ‖∑ j : J, M i j * v j‖ ≤ C * ‖v‖
  calc
    ‖∑ j : J, M i j * v j‖
        ≤ ∑ j : J, ‖M i j * v j‖ :=
      norm_sum_le _ _
    _ ≤ ∑ j : J, ‖M i j‖ * ‖v‖ := by
      apply Finset.sum_le_sum
      intro j _
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_left
        (norm_le_pi_norm v j)
        (norm_nonneg _)
    _ = (∑ j : J, ‖M i j‖) * ‖v‖ := by
      rw [Finset.sum_mul]
    _ ≤ C * ‖v‖ :=
      mul_le_mul_of_nonneg_right
        (hrow i) (norm_nonneg v)

#print axioms matrix_row_sum_norm_bound

end SpiderwebStability
