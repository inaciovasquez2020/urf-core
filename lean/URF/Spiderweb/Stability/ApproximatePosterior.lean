import URF.Spiderweb.Stability.ApproximateInverse

namespace SpiderwebStability

open Spiderweb

theorem measured_approximate_inverse_reconstruction_bound
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m mh : V → V → ℝ)
    (r s : ↥S → ℝ)
    (b : ↥U → ℝ)
    (B : (↥U → ℝ) →ₗ[ℝ] (↥S → ℝ))
    (η C κ : ℝ)
    (hη : 0 ≤ η)
    (hC : 0 < C)
    (hm : ∀ j ∈ U, ∀ k ∈ S,
      ‖mh j k - m j k‖ ≤ η)
    (hi : ∀ j ∈ U,
      ‖mh j i - m j i‖ ≤ η)
    (hdefect : ∀ v : ↥S → ℝ,
      ‖B (rateObservationOperator U S i mh v) - v‖
        ≤ κ * ‖v‖)
    (hB : ∀ y : ↥U → ℝ, ‖B y‖ ≤ C * ‖y‖)
    (hgap : 2 * (S.card : ℝ) * η < (1 - κ) / C)
    (hr : rateObservationOperator U S i m r = b) :
    ‖r - s‖ ≤
      (‖rateObservationOperator U S i mh s - b‖ +
        (2 * (S.card : ℝ) * η) * ‖s‖) /
      ((1 - κ) / C - 2 * (S.card : ℝ) * η) := by
  classical
  let A := rateObservationOperator U S i mh
  let E := rateObservationOperator U S i m - A
  let δ : ℝ := 2 * (S.card : ℝ) * η
  have hδ : 0 ≤ δ := by
    dsimp [δ]
    positivity
  have hA : ∀ v : ↥S → ℝ,
      ((1 - κ) / C) * ‖v‖ ≤ ‖A v‖ :=
    approximate_left_inverse_coercivity
      A B C κ hC hdefect hB
  have hmrev : ∀ j ∈ U, ∀ k ∈ S,
      ‖m j k - mh j k‖ ≤ η := by
    intro j hj k hk
    calc
      ‖m j k - mh j k‖ =
          ‖-(mh j k - m j k)‖ := by rw [neg_sub]
      _ = ‖mh j k - m j k‖ := norm_neg _
      _ ≤ η := hm j hj k hk
  have hirev : ∀ j ∈ U,
      ‖m j i - mh j i‖ ≤ η := by
    intro j hj
    calc
      ‖m j i - mh j i‖ =
          ‖-(mh j i - m j i)‖ := by rw [neg_sub]
      _ = ‖mh j i - m j i‖ := norm_neg _
      _ ≤ η := hi j hj
  have hE : ∀ v : ↥S → ℝ,
      ‖E v‖ ≤ δ * ‖v‖ := by
    intro v
    exact rate_observation_perturbation_bound
      U S i mh m η hη hmrev hirev v
  have hfit :
      A r + E r = A s + (b - A s) := by
    dsimp [E]
    rw [hr]
    abel
  have hb :=
    operator_perturbation_bound
      A E s r (A s) (b - A s)
      ((1 - κ) / C) δ hδ hgap hA hE rfl hfit
  have hn : ‖b - A s‖ = ‖A s - b‖ := by
    calc
      ‖b - A s‖ = ‖-(A s - b)‖ := by rw [neg_sub]
      _ = ‖A s - b‖ := norm_neg _
  rw [hn] at hb
  exact hb

#print axioms measured_approximate_inverse_reconstruction_bound

end SpiderwebStability
