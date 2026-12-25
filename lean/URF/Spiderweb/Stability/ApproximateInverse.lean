import URF.Spiderweb.Stability.PosteriorCertificate

namespace SpiderwebStability

theorem approximate_left_inverse_coercivity
    {X Y : Type*}
    [NormedAddCommGroup X] [NormedSpace ℝ X]
    [NormedAddCommGroup Y] [NormedSpace ℝ Y]
    (A : X →ₗ[ℝ] Y)
    (B : Y →ₗ[ℝ] X)
    (C κ : ℝ)
    (hC : 0 < C)
    (hdefect : ∀ v : X,
      ‖B (A v) - v‖ ≤ κ * ‖v‖)
    (hB : ∀ y : Y,
      ‖B y‖ ≤ C * ‖y‖) :
    ∀ v : X,
      ((1 - κ) / C) * ‖v‖ ≤ ‖A v‖ := by
  intro v
  have he :
      v = B (A v) - (B (A v) - v) := by
    abel
  have ht :
      ‖v‖ ≤ ‖B (A v)‖ + ‖B (A v) - v‖ := by
    calc
      ‖v‖ = ‖B (A v) - (B (A v) - v)‖ :=
        congrArg (fun x : X => ‖x‖) he
      _ ≤ ‖B (A v)‖ + ‖B (A v) - v‖ :=
        norm_sub_le _ _
  have hb :
      ‖v‖ ≤ C * ‖A v‖ + κ * ‖v‖ :=
    ht.trans (add_le_add (hB (A v)) (hdefect v))
  have hc :
      (1 - κ) * ‖v‖ ≤ ‖A v‖ * C := by
    nlinarith only [hb]
  calc
    ((1 - κ) / C) * ‖v‖ =
        ((1 - κ) * ‖v‖) / C := by ring
    _ ≤ ‖A v‖ := (div_le_iff₀ hC).2 hc

#print axioms approximate_left_inverse_coercivity

end SpiderwebStability
