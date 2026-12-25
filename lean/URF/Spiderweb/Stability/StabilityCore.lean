import Mathlib

namespace SpiderwebStability

theorem operator_perturbation_bound
    {X Y : Type*}
    [NormedAddCommGroup X] [NormedSpace ℝ X]
    [NormedAddCommGroup Y] [NormedSpace ℝ Y]
    (A E : X →ₗ[ℝ] Y)
    (r s : X) (b e : Y)
    (α δ : ℝ)
    (hδ : 0 ≤ δ)
    (hgap : δ < α)
    (hA : ∀ v : X, α * ‖v‖ ≤ ‖A v‖)
    (hE : ∀ v : X, ‖E v‖ ≤ δ * ‖v‖)
    (hr : A r = b)
    (hs : A s + E s = b + e) :
    ‖s - r‖ ≤
      (‖e‖ + δ * ‖r‖) / (α - δ) := by
  have hidentity :
      A (s - r) =
        (e - E r) - E (s - r) := by
    rw [map_sub, map_sub, hr]
    calc
      A s - b =
          (A s + E s) - b - E s := by abel
      _ = (b + e) - b - E s := by rw [hs]
      _ = (e - E r) - (E s - E r) := by abel
  have htriangle :
      ‖A (s - r)‖ ≤
        ‖e - E r‖ + ‖E (s - r)‖ := by
    rw [hidentity]
    exact norm_sub_le _ _
  have hresidual :
      ‖e - E r‖ ≤ ‖e‖ + δ * ‖r‖ :=
    (norm_sub_le _ _).trans
      (add_le_add (le_refl ‖e‖) (hE r))
  have hmain :
      α * ‖s - r‖ ≤
        ‖e‖ + δ * ‖r‖ + δ * ‖s - r‖ :=
    (hA (s - r)).trans
      (htriangle.trans
        (add_le_add hresidual (hE (s - r))))
  apply (le_div_iff₀ (sub_pos.mpr hgap)).2
  nlinarith only [hmain]

#print axioms operator_perturbation_bound

end SpiderwebStability
