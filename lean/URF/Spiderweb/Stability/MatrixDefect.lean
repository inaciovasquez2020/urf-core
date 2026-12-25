import URF.Spiderweb.Stability.MatrixRowBound

namespace SpiderwebStability

theorem matrix_defect_norm_bound
    {I J : Type*}
    [Fintype I] [Fintype J] [DecidableEq J]
    (A : Matrix I J ℝ)
    (B : Matrix J I ℝ)
    (κ : ℝ)
    (hκ : 0 ≤ κ)
    (hrow : ∀ j : J,
      (∑ k : J, ‖(B * A - 1 : Matrix J J ℝ) j k‖) ≤ κ)
    (v : J → ℝ) :
    ‖B.mulVec (A.mulVec v) - v‖ ≤ κ * ‖v‖ := by
  classical
  have h :=
    matrix_row_sum_norm_bound
      (B * A - 1) κ hκ hrow v
  rw [Matrix.sub_mulVec, Matrix.one_mulVec,
    ← Matrix.mulVec_mulVec] at h
  exact h

#print axioms matrix_defect_norm_bound

end SpiderwebStability
