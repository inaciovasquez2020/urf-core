import URF.Spiderweb.IndependentColumn

namespace Spiderweb

theorem independent_column_rank
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    [FiniteDimensional ℝ Y]
    (W : Submodule ℝ Y)
    (v : Y)
    (ell : Y →ₗ[ℝ] ℝ)
    (hW : ∀ y ∈ W, ell y = 0)
    (hv : ell v ≠ 0) :
    Module.finrank ℝ
      (LinearMap.range (independentColumnMap W v)) =
    Module.finrank ℝ W + 1 := by
  let e :=
    LinearEquiv.ofInjective
      (independentColumnMap W v)
      (independent_column_injective W v ell hW hv)
  calc
    Module.finrank ℝ
        (LinearMap.range (independentColumnMap W v)) =
        Module.finrank ℝ (W × ℝ) :=
      e.finrank_eq.symm
    _ = Module.finrank ℝ W +
        Module.finrank ℝ ℝ :=
      Module.finrank_prod
    _ = Module.finrank ℝ W + 1 := by
      rw [Module.finrank_self]

theorem independent_column_range_iff
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    (W : Submodule ℝ Y)
    (v z : Y) :
    z ∈ LinearMap.range (independentColumnMap W v) ↔
      ∃ y : W, ∃ c : ℝ, y.val + c • v = z := by
  constructor
  · intro hz
    obtain ⟨p, hp⟩ := hz
    exact ⟨p.1, p.2, hp⟩
  · intro hz
    obtain ⟨y, c, hc⟩ := hz
    exact ⟨(y, c), hc⟩

theorem equal_rank_independent_extensions
    {Y Z : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    [FiniteDimensional ℝ Y]
    [AddCommGroup Z] [Module ℝ Z]
    [FiniteDimensional ℝ Z]
    (W : Submodule ℝ Y)
    (T : Submodule ℝ Z)
    (v : Y)
    (w : Z)
    (ell : Y →ₗ[ℝ] ℝ)
    (eta : Z →ₗ[ℝ] ℝ)
    (hW : ∀ y ∈ W, ell y = 0)
    (hT : ∀ z ∈ T, eta z = 0)
    (hv : ell v ≠ 0)
    (hw : eta w ≠ 0)
    (hrank : Module.finrank ℝ W =
      Module.finrank ℝ T) :
    Module.finrank ℝ
      (LinearMap.range (independentColumnMap W v)) =
    Module.finrank ℝ
      (LinearMap.range (independentColumnMap T w)) := by
  rw [independent_column_rank W v ell hW hv,
    independent_column_rank T w eta hT hw,
    hrank]

#print axioms independent_column_rank
#print axioms independent_column_range_iff
#print axioms equal_rank_independent_extensions

end Spiderweb
