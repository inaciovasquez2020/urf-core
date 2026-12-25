import URF.Spiderweb.CentralRank

namespace Spiderweb

noncomputable def rawHittingOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (h : V → V → ℝ) :
    (↥U → ℝ) →ₗ[ℝ] (↥S → ℝ) where
  toFun a k := ∑ u : ↥U, h u.val k.val * a u
  map_add' := by
    intro a b
    funext k
    change
      (∑ u : ↥U, h u.val k.val * (a u + b u)) =
      (∑ u : ↥U, h u.val k.val * a u) +
      (∑ u : ↥U, h u.val k.val * b u)
    simp_rw [mul_add, Finset.sum_add_distrib]
  map_smul' := by
    intro c a
    funext k
    change
      (∑ u : ↥U, h u.val k.val * (c * a u)) =
      c * (∑ u : ↥U, h u.val k.val * a u)
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro u _
    ring

noncomputable def rawCoordinateOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ) :
    (↥U → ℝ) →ₗ[ℝ] ((↥S → ℝ) × ℝ) where
  toFun a :=
    (rawHittingOperator U S h a,
      referenceFunctional U i h a)
  map_add' := by
    intro a b
    apply Prod.ext
    · exact map_add (rawHittingOperator U S h) a b
    · exact map_add (referenceFunctional U i h) a b
  map_smul' := by
    intro c a
    apply Prod.ext
    · exact map_smul (rawHittingOperator U S h) c a
    · exact map_smul (referenceFunctional U i h) c a

noncomputable def referenceShear
    (X : Type*) :
    ((X → ℝ) × ℝ) ≃ₗ[ℝ] ((X → ℝ) × ℝ) where
  toFun p := (fun k => p.1 k - p.2, p.2)
  invFun p := (fun k => p.1 k + p.2, p.2)
  left_inv := by
    intro p
    apply Prod.ext
    · funext k
      change p.1 k - p.2 + p.2 = p.1 k
      ring
    · rfl
  right_inv := by
    intro p
    apply Prod.ext
    · funext k
      change p.1 k + p.2 - p.2 = p.1 k
      ring
    · rfl
  map_add' := by
    intro p r
    apply Prod.ext
    · funext k
      change
        p.1 k + r.1 k - (p.2 + r.2) =
        (p.1 k - p.2) + (r.1 k - r.2)
      ring
    · rfl
  map_smul' := by
    intro c p
    apply Prod.ext
    · funext k
      change
        c * p.1 k - c * p.2 =
        c * (p.1 k - p.2)
      ring
    · rfl

theorem raw_normalized_composition
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ) :
    (referenceShear (↥S)).toLinearMap.comp
      (rawCoordinateOperator U S i h) =
    normalizedHittingOperator U S i h := by
  apply LinearMap.ext
  intro a
  apply Prod.ext
  · funext k
    change
      (∑ u : ↥U, h u.val k.val * a u) -
        (∑ u : ↥U, h u.val i * a u) =
      (∑ u : ↥U,
        (h u.val k.val - h u.val i) * a u) +
        (0 - 0) * 0
    simp only [sub_self, zero_mul, add_zero]
    rw [← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro u _
    ring
  · rfl

theorem equivalence_preserves_image_rank
    {X Y Z : Type*}
    [AddCommGroup X] [Module ℝ X]
    [AddCommGroup Y] [Module ℝ Y]
    [AddCommGroup Z] [Module ℝ Z]
    (f : X →ₗ[ℝ] Y)
    (e : Y ≃ₗ[ℝ] Z) :
    Module.finrank ℝ (LinearMap.range f) =
    Module.finrank ℝ
      (LinearMap.range (e.toLinearMap.comp f)) := by
  let L : LinearMap.range f →ₗ[ℝ] Z :=
    e.toLinearMap.comp (LinearMap.range f).subtype
  have hi : Function.Injective L := by
    intro a b he
    apply Subtype.ext
    exact e.injective he
  have hr :
      LinearMap.range L =
      LinearMap.range (e.toLinearMap.comp f) := by
    apply le_antisymm
    · intro z hz
      obtain ⟨a, ha⟩ := hz
      obtain ⟨x, hx⟩ := a.property
      refine ⟨x, ?_⟩
      change e (f x) = z
      rw [hx]
      exact ha
    · intro z hz
      obtain ⟨x, hx⟩ := hz
      refine ⟨⟨f x, ⟨x, rfl⟩⟩, ?_⟩
      exact hx
  rw [← hr]
  exact (LinearEquiv.ofInjective L hi).finrank_eq

theorem raw_normalized_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ) :
    Module.finrank ℝ
      (LinearMap.range
        (rawCoordinateOperator U S i h)) =
    Module.finrank ℝ
      (LinearMap.range
        (normalizedHittingOperator U S i h)) := by
  rw [← raw_normalized_composition U S i h]
  exact equivalence_preserves_image_rank
    (rawCoordinateOperator U S i h)
    (referenceShear (↥S))

theorem raw_reconstruction_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m h : V → V → ℝ)
    (t : V → ℝ)
    (hU : U.Nonempty)
    (hi : i ∉ U)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (htb : ∀ x ∈ U, t x = 0)
    (hth : ∀ x ∉ U,
      ∑ z, q x z * (t z - t x) = -1)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    Module.finrank ℝ
      (LinearMap.range
        (observableOperator U S i m)) =
    Module.finrank ℝ
      (LinearMap.range
        (rawCoordinateOperator U S i h)) := by
  calc
    _ = Module.finrank ℝ
          (LinearMap.range
            (normalizedHittingOperator U S i h)) :=
      central_reconstruction_rank
        q U S i m h t hU hi hq hr hs
        hm0 hmpos hmgen htb hth hb hh
    _ = _ :=
      (raw_normalized_rank U S i h).symm

#print axioms raw_normalized_composition
#print axioms equivalence_preserves_image_rank
#print axioms raw_normalized_rank
#print axioms raw_reconstruction_rank

end Spiderweb
