import URF.Spiderweb.Stability.StabilityCore

namespace SpiderwebStability

theorem residual_reconstruction_bound
    {X Y : Type*}
    [NormedAddCommGroup X] [NormedSpace ℝ X]
    [NormedAddCommGroup Y] [NormedSpace ℝ Y]
    (A E : X →ₗ[ℝ] Y)
    (r s : X) (b : Y)
    (α δ : ℝ)
    (hδ : 0 ≤ δ)
    (hgap : δ < α)
    (hA : ∀ v : X, α * ‖v‖ ≤ ‖A v‖)
    (hE : ∀ v : X, ‖E v‖ ≤ δ * ‖v‖)
    (hr : A r = b) :
    ‖s - r‖ ≤
      (‖A s + E s - b‖ + δ * ‖r‖) /
        (α - δ) := by
  apply operator_perturbation_bound
    A E r s b (A s + E s - b)
    α δ hδ hgap hA hE hr
  abel

theorem residual_comparison_stability
    {X Y : Type*}
    [NormedAddCommGroup X] [NormedSpace ℝ X]
    [NormedAddCommGroup Y] [NormedSpace ℝ Y]
    (A E : X →ₗ[ℝ] Y)
    (r s : X) (b : Y)
    (α δ : ℝ)
    (hδ : 0 ≤ δ)
    (hgap : δ < α)
    (hA : ∀ v : X, α * ‖v‖ ≤ ‖A v‖)
    (hE : ∀ v : X, ‖E v‖ ≤ δ * ‖v‖)
    (hr : A r = b)
    (hcompare :
      ‖A s + E s - b‖ ≤
        ‖A r + E r - b‖) :
    ‖s - r‖ ≤
      (2 * δ * ‖r‖) / (α - δ) := by
  have he : A r + E r - b = E r := by
    rw [hr]
    abel
  have hc :
      ‖A s + E s - b‖ ≤ δ * ‖r‖ := by
    rw [he] at hcompare
    exact hcompare.trans (hE r)
  have hb :=
    residual_reconstruction_bound
      A E r s b α δ hδ hgap hA hE hr
  apply (le_div_iff₀ (sub_pos.mpr hgap)).2
  have hh :=
    (le_div_iff₀ (sub_pos.mpr hgap)).1 hb
  linarith only [hh, hc]

#print axioms residual_reconstruction_bound
#print axioms residual_comparison_stability

end SpiderwebStability
