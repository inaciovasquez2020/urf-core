import URF.Spiderweb.Stability.ResidualStability

namespace SpiderwebStability

theorem left_inverse_coercivity
    {X Y : Type*}
    [NormedAddCommGroup X] [NormedSpace ℝ X]
    [NormedAddCommGroup Y] [NormedSpace ℝ Y]
    (A : X →ₗ[ℝ] Y)
    (B : Y →ₗ[ℝ] X)
    (C : ℝ)
    (hC : 0 < C)
    (hleft : ∀ v : X, B (A v) = v)
    (hB : ∀ y : Y, ‖B y‖ ≤ C * ‖y‖) :
    ∀ v : X, (1 / C) * ‖v‖ ≤ ‖A v‖ := by
  intro v
  have h := hB (A v)
  rw [hleft v] at h
  calc
    (1 / C) * ‖v‖ = ‖v‖ / C := by ring
    _ ≤ ‖A v‖ :=
      (div_le_iff₀ hC).2 (by
        simpa [mul_comm] using h)

#print axioms left_inverse_coercivity

end SpiderwebStability
