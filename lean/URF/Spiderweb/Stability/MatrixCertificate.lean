import URF.Spiderweb.Stability.MatrixDefect

namespace SpiderwebStability

open Spiderweb

theorem matrix_reconstruction_certificate
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m mh : V → V → ℝ)
    (r s : ↥S → ℝ)
    (b : ↥U → ℝ)
    (B : Matrix ↥S ↥U ℝ)
    (η C κ : ℝ)
    (hη : 0 ≤ η)
    (hC : 0 < C)
    (hκ : 0 ≤ κ)
    (hm : ∀ j ∈ U, ∀ k ∈ S,
      ‖mh j k - m j k‖ ≤ η)
    (hi : ∀ j ∈ U,
      ‖mh j i - m j i‖ ≤ η)
    (hB : ∀ k : ↥S,
      (∑ j : ↥U, ‖B k j‖) ≤ C)
    (hdefect : ∀ k : ↥S,
      (∑ l : ↥S,
        ‖(B * Matrix.of (fun (j : ↥U) (a : ↥S) =>
          mh j.val a.val - mh j.val i) -
          1 : Matrix ↥S ↥S ℝ) k l‖) ≤ κ)
    (hgap : 2 * (S.card : ℝ) * η < (1 - κ) / C)
    (hr : rateObservationOperator U S i m r = b) :
    ‖r - s‖ ≤
      (‖rateObservationOperator U S i mh s - b‖ +
        (2 * (S.card : ℝ) * η) * ‖s‖) /
      ((1 - κ) / C - 2 * (S.card : ℝ) * η) := by
  classical
  let A : Matrix ↥U ↥S ℝ :=
    fun j k => mh j.val k.val - mh j.val i
  let BL : (↥U → ℝ) →ₗ[ℝ] (↥S → ℝ) :=
    Matrix.mulVecLin B
  have hrep (v : ↥S → ℝ) :
      rateObservationOperator U S i mh v =
        A.mulVec v := by
    funext j
    change
      (∑ k : ↥S,
        v k * (mh j.val k.val - mh j.val i)) =
      ∑ k : ↥S,
        (mh j.val k.val - mh j.val i) * v k
    apply Finset.sum_congr rfl
    intro k _
    ring
  have hBL : ∀ y : ↥U → ℝ,
      ‖BL y‖ ≤ C * ‖y‖ := by
    intro y
    change ‖B.mulVec y‖ ≤ C * ‖y‖
    exact matrix_row_sum_norm_bound
      B C (le_of_lt hC) hB y
  have hD : ∀ v : ↥S → ℝ,
      ‖BL (rateObservationOperator U S i mh v) - v‖
        ≤ κ * ‖v‖ := by
    intro v
    rw [hrep v]
    change ‖B.mulVec (A.mulVec v) - v‖ ≤ κ * ‖v‖
    exact matrix_defect_norm_bound
      A B κ hκ hdefect v
  exact measured_approximate_inverse_reconstruction_bound
    U S i m mh r s b BL η C κ
    hη hC hm hi hD hBL hgap hr

#print axioms matrix_reconstruction_certificate

end SpiderwebStability
