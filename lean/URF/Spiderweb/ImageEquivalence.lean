import URF.Spiderweb.BorderedInvertibility

namespace Spiderweb

theorem annihilated_complement_image
    {X Y Z : Type*}
    [AddCommGroup X] [Module ℝ X]
    [AddCommGroup Y] [Module ℝ Y]
    [AddCommGroup Z] [Module ℝ Z]
    (B : X →ₗ[ℝ] Y)
    (P : Y →ₗ[ℝ] Z)
    (b : Y)
    (hspan : ∀ y : Y, ∃ x : X, ∃ c : ℝ,
      B x + c • b = y)
    (hkill : P b = 0) :
    LinearMap.range (P.comp B) =
      LinearMap.range P := by
  apply le_antisymm
  · intro z hz
    obtain ⟨x, hx⟩ := hz
    exact ⟨B x, hx⟩
  · intro z hz
    obtain ⟨y, hy⟩ := hz
    obtain ⟨x, c, hc⟩ := hspan y
    refine ⟨x, ?_⟩
    change P (B x) = z
    have he := congrArg P hc
    rw [map_add, map_smul, hkill,
      smul_zero, add_zero] at he
    exact he.trans hy

theorem annihilated_complement_rank
    {X Y Z : Type*}
    [AddCommGroup X] [Module ℝ X]
    [AddCommGroup Y] [Module ℝ Y]
    [AddCommGroup Z] [Module ℝ Z]
    (B : X →ₗ[ℝ] Y)
    (P : Y →ₗ[ℝ] Z)
    (b : Y)
    (hspan : ∀ y : Y, ∃ x : X, ∃ c : ℝ,
      B x + c • b = y)
    (hkill : P b = 0) :
    Module.finrank ℝ (LinearMap.range (P.comp B)) =
      Module.finrank ℝ (LinearMap.range P) := by
  rw [annihilated_complement_image B P b hspan hkill]

noncomputable def passageEmbedding
    {V : Type*} [Fintype V] [DecidableEq V]
    (U : Finset V)
    (m : V → V → ℝ) :
    (↥U → ℝ) →ₗ[ℝ] ((↥U → ℝ) × ℝ) :=
  (borderedOperator U m).comp
    (LinearMap.inl ℝ (↥U → ℝ) ℝ)

theorem bordered_complement_spans
    {V : Type*} [Fintype V] [DecidableEq V]
    (U : Finset V)
    (m : V → V → ℝ)
    (hs : Function.Surjective (borderedOperator U m)) :
    ∀ y : (↥U → ℝ) × ℝ,
      ∃ a : ↥U → ℝ, ∃ c : ℝ,
        passageEmbedding U m a +
          c • ((fun _ : ↥U => (1 : ℝ)), (0 : ℝ)) = y := by
  intro y
  obtain ⟨p, hp⟩ := hs y
  refine ⟨p.1, p.2, ?_⟩
  rw [← hp]
  apply Prod.ext
  · funext x
    change
      (0 + ∑ j : ↥U, p.1 j * m j.val x.val) +
        p.2 * 1 =
      p.2 + ∑ j : ↥U, p.1 j * m j.val x.val
    ring
  · change
      (∑ j : ↥U, p.1 j) + p.2 * 0 =
        ∑ j : ↥U, p.1 j
    ring

theorem bordered_annihilation_rank
    {V Z : Type*}
    [Fintype V] [DecidableEq V]
    [AddCommGroup Z] [Module ℝ Z]
    (q : V → V → ℝ)
    (U : Finset V)
    (m : V → V → ℝ)
    (P : ((↥U → ℝ) × ℝ) →ₗ[ℝ] Z)
    (hU : U.Nonempty)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (hkill :
      P ((fun _ : ↥U => (1 : ℝ)), (0 : ℝ)) = 0) :
    Module.finrank ℝ
      (LinearMap.range (P.comp (passageEmbedding U m))) =
    Module.finrank ℝ (LinearMap.range P) := by
  exact annihilated_complement_rank
    (passageEmbedding U m) P
    ((fun _ : ↥U => (1 : ℝ)), (0 : ℝ))
    (bordered_complement_spans U m
      (bordered_operator_surjective
        q U m hU hq hr hm0 hmpos hmgen))
    hkill

#print axioms annihilated_complement_image
#print axioms annihilated_complement_rank
#print axioms bordered_complement_spans
#print axioms bordered_annihilation_rank

end Spiderweb
