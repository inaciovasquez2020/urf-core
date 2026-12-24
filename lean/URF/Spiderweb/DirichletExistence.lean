import URF.Spiderweb.DirichletUniqueness

namespace Spiderweb

noncomputable def dirichletOperator
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (B : Set V) :
    (V → ℝ) →ₗ[ℝ] (V → ℝ) := by
  classical
  exact {
    toFun := fun f x =>
      if x ∈ B then f x
      else ∑ z, q x z * (f z - f x)
    map_add' := by
      intro f g
      funext x
      change
        (if x ∈ B then f x + g x
          else ∑ z, q x z *
            ((f z + g z) - (f x + g x))) =
        (if x ∈ B then f x
          else ∑ z, q x z * (f z - f x)) +
        (if x ∈ B then g x
          else ∑ z, q x z * (g z - g x))
      split_ifs
      · rfl
      · rw [← Finset.sum_add_distrib]
        apply Finset.sum_congr rfl
        intro z _
        ring
    map_smul' := by
      intro c f
      funext x
      change
        (if x ∈ B then c * f x
          else ∑ z, q x z *
            (c * f z - c * f x)) =
        c * (if x ∈ B then f x
          else ∑ z, q x z * (f z - f x))
      split_ifs
      · rfl
      · rw [Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro z _
        ring
  }

theorem dirichlet_operator_injective
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    Function.Injective (dirichletOperator q B) := by
  classical
  intro f g h
  apply dirichlet_unique q f g B hq
  · intro x hx
    have hx' := congrFun h x
    simpa [dirichletOperator, hx] using hx'
  · intro x hx
    have hx' := congrFun h x
    simpa [dirichletOperator, hx] using hx'
  · exact hr

theorem dirichlet_operator_surjective
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    Function.Surjective (dirichletOperator q B) := by
  classical
  exact
    LinearMap.injective_iff_surjective.mp
      (dirichlet_operator_injective q B hq hr)

theorem dirichlet_exists_unique
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (B : Set V)
    (boundary forcing : V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∃! f : V → ℝ,
      (∀ x ∈ B, f x = boundary x) ∧
      (∀ x ∉ B,
        ∑ z, q x z * (f z - f x) = forcing x) := by
  classical
  let rhs : V → ℝ :=
    fun x => if x ∈ B then boundary x else forcing x
  obtain ⟨f, hf⟩ :=
    dirichlet_operator_surjective q B hq hr rhs
  have hb : ∀ x ∈ B, f x = boundary x := by
    intro x hx
    have hx' := congrFun hf x
    simpa [dirichletOperator, rhs, hx] using hx'
  have hh : ∀ x ∉ B,
      ∑ z, q x z * (f z - f x) = forcing x := by
    intro x hx
    have hx' := congrFun hf x
    simpa [dirichletOperator, rhs, hx] using hx'
  refine ⟨f, ⟨hb, hh⟩, ?_⟩
  intro g hg
  exact dirichlet_unique q g f B hq
    (fun x hx => (hg.1 x hx).trans (hb x hx).symm)
    (fun x hx => (hg.2 x hx).trans (hh x hx).symm)
    hr

#print axioms dirichlet_operator_injective
#print axioms dirichlet_operator_surjective
#print axioms dirichlet_exists_unique

end Spiderweb
