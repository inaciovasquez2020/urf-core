import URF.Spiderweb.ObservableRank

namespace Spiderweb

theorem separating_functional_coefficient
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    (W : Submodule ℝ Y)
    (v : Y)
    (ell : Y →ₗ[ℝ] ℝ)
    (hW : ∀ y ∈ W, ell y = 0)
    (hv : ell v ≠ 0)
    (y : Y)
    (hy : y ∈ W)
    (c : ℝ)
    (he : y + c • v = 0) :
    c = 0 := by
  have h := congrArg ell he
  rw [map_add, map_smul, map_zero,
    hW y hy, zero_add, smul_eq_mul] at h
  exact (mul_eq_zero.mp h).resolve_right hv

noncomputable def independentColumnMap
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    (W : Submodule ℝ Y)
    (v : Y) :
    (W × ℝ) →ₗ[ℝ] Y where
  toFun p := p.1.val + p.2 • v
  map_add' := by
    intro p r
    change
      (p.1.val + r.1.val) +
        (p.2 + r.2) • v =
      (p.1.val + p.2 • v) +
        (r.1.val + r.2 • v)
    rw [add_smul]
    abel
  map_smul' := by
    intro c p
    change
      c • p.1.val + (c * p.2) • v =
      c • (p.1.val + p.2 • v)
    rw [smul_add, mul_smul]

theorem independent_column_injective
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    (W : Submodule ℝ Y)
    (v : Y)
    (ell : Y →ₗ[ℝ] ℝ)
    (hW : ∀ y ∈ W, ell y = 0)
    (hv : ell v ≠ 0) :
    Function.Injective
      (independentColumnMap W v) := by
  let L := independentColumnMap W v
  have hzero : ∀ p : W × ℝ,
      L p = 0 → p = 0 := by
    intro p hp
    change p.1.val + p.2 • v = 0 at hp
    have hc : p.2 = 0 :=
      separating_functional_coefficient
        W v ell hW hv p.1.val
        p.1.property p.2 hp
    rw [hc, zero_smul, add_zero] at hp
    apply Prod.ext
    · apply Subtype.ext
      exact hp
    · exact hc
  intro p r he
  have hz : L (p - r) = 0 := by
    rw [map_sub]
    exact sub_eq_zero.mpr he
  exact sub_eq_zero.mp (hzero (p - r) hz)

theorem independent_column_unique
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    (W : Submodule ℝ Y)
    (v : Y)
    (ell : Y →ₗ[ℝ] ℝ)
    (hW : ∀ y ∈ W, ell y = 0)
    (hv : ell v ≠ 0)
    (p r : W × ℝ)
    (he : p.1.val + p.2 • v =
      r.1.val + r.2 • v) :
    p = r :=
  independent_column_injective
    W v ell hW hv he

#print axioms separating_functional_coefficient
#print axioms independent_column_injective
#print axioms independent_column_unique

end Spiderweb
