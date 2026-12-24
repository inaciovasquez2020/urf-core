import URF.Spiderweb.AugmentedClosure

namespace Spiderweb

noncomputable def referenceFunctional
    {V : Type*} [Fintype V] [DecidableEq V]
    (U : Finset V)
    (i : V)
    (h : V → V → ℝ) :
    (↥U → ℝ) →ₗ[ℝ] ℝ where
  toFun a := ∑ u : ↥U, h u.val i * a u
  map_add' := by
    intro a b
    change
      (∑ u : ↥U, h u.val i * (a u + b u)) =
      (∑ u : ↥U, h u.val i * a u) +
      (∑ u : ↥U, h u.val i * b u)
    simp_rw [mul_add, Finset.sum_add_distrib]
  map_smul' := by
    intro c a
    change
      (∑ u : ↥U, h u.val i * (c * a u)) =
      c * (∑ u : ↥U, h u.val i * a u)
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro u _
    ring

noncomputable def normalizedHittingOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ) :
    (↥U → ℝ) →ₗ[ℝ] ((↥S → ℝ) × ℝ) where
  toFun a :=
    (hittingDifferenceOperator U S i h a,
      referenceFunctional U i h a)
  map_add' := by
    intro a b
    apply Prod.ext
    · exact map_add
        (hittingDifferenceOperator U S i h) a b
    · exact map_add
        (referenceFunctional U i h) a b
  map_smul' := by
    intro c a
    apply Prod.ext
    · exact map_smul
        (hittingDifferenceOperator U S i h) c a
    · exact map_smul
        (referenceFunctional U i h) c a

theorem hitting_constant_direction
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (hn : ∀ x, (∑ u ∈ U, h u x) = 1) :
    hittingDifferenceOperator U S i h
      (fun _ => 1) = 0 := by
  funext k
  change
    (∑ u : ↥U,
      (h u.val k.val - h u.val i) * 1) +
      (0 - 0) * 0 = 0
  simp only [mul_one, sub_self, zero_mul, add_zero]
  rw [Finset.sum_coe_sort U
    (fun u : V => h u k.val - h u i)]
  rw [Finset.sum_sub_distrib, hn k.val, hn i, sub_self]

theorem reference_constant_direction
    {V : Type*} [Fintype V] [DecidableEq V]
    (U : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (hn : ∀ x, (∑ u ∈ U, h u x) = 1) :
    referenceFunctional U i h
      (fun _ => 1) = 1 := by
  change (∑ u : ↥U, h u.val i * 1) = 1
  simp only [mul_one]
  rw [Finset.sum_coe_sort U
    (fun u : V => h u i)]
  exact hn i

noncomputable def productImageMap
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    (W : Submodule ℝ Y) :
    (W × ℝ) →ₗ[ℝ] (Y × ℝ) where
  toFun p := (p.1.val, p.2)
  map_add' := by
    intro p r
    rfl
  map_smul' := by
    intro c p
    rfl

theorem product_image_injective
    {Y : Type*}
    [AddCommGroup Y] [Module ℝ Y]
    (W : Submodule ℝ Y) :
    Function.Injective (productImageMap W) := by
  intro p r he
  apply Prod.ext
  · apply Subtype.ext
    exact congrArg Prod.fst he
  · exact congrArg (fun z : Y × ℝ => z.2) he

theorem normalized_hitting_image
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (hn : ∀ x, (∑ u ∈ U, h u x) = 1) :
    LinearMap.range
      (normalizedHittingOperator U S i h) =
    LinearMap.range
      (productImageMap
        (LinearMap.range
          (hittingDifferenceOperator U S i h))) := by
  let D := hittingDifferenceOperator U S i h
  let R := referenceFunctional U i h
  let K := normalizedHittingOperator U S i h
  let e : ↥U → ℝ := fun _ => 1
  have hd : D e = 0 :=
    hitting_constant_direction U S i h hn
  have hr : R e = 1 :=
    reference_constant_direction U i h hn
  apply le_antisymm
  · intro z hz
    obtain ⟨a, ha⟩ := hz
    let y : LinearMap.range D :=
      ⟨D a, ⟨a, rfl⟩⟩
    refine ⟨(y, R a), ?_⟩
    change K a = z
    exact ha
  · intro z hz
    obtain ⟨p, hp⟩ := hz
    obtain ⟨a, ha⟩ := p.1.property
    let c : ℝ := p.2 - R a
    refine ⟨a + c • e, ?_⟩
    change K (a + c • e) = z
    rw [← hp]
    apply Prod.ext
    · change D (a + c • e) = p.1.val
      rw [map_add, map_smul, hd,
        smul_zero, add_zero]
      exact ha
    · change R (a + c • e) = p.2
      rw [map_add, map_smul, hr, smul_eq_mul]
      dsimp [c]
      ring

theorem normalized_hitting_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (hn : ∀ x, (∑ u ∈ U, h u x) = 1) :
    Module.finrank ℝ
      (LinearMap.range
        (normalizedHittingOperator U S i h)) =
    Module.finrank ℝ
      (LinearMap.range
        (hittingDifferenceOperator U S i h)) + 1 := by
  rw [normalized_hitting_image U S i h hn]
  let W :=
    LinearMap.range
      (hittingDifferenceOperator U S i h)
  let e := LinearEquiv.ofInjective
    (productImageMap W)
    (product_image_injective W)
  calc
    Module.finrank ℝ
        (LinearMap.range (productImageMap W)) =
        Module.finrank ℝ (W × ℝ) :=
      e.finrank_eq.symm
    _ = Module.finrank ℝ W +
        Module.finrank ℝ ℝ :=
      Module.finrank_prod
    _ = Module.finrank ℝ W + 1 := by
      rw [Module.finrank_self]

theorem central_reconstruction_rank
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
        (normalizedHittingOperator U S i h)) := by
  have hn :=
    hitting_partition_unity q U h hq hr hb hh
  calc
    _ = Module.finrank ℝ
          (LinearMap.range
            (hittingDifferenceOperator U S i h)) + 1 :=
      observable_rank_increment
        q U S i m h t hU hi hq hr hs
        hm0 hmpos hmgen htb hth hb hh
    _ = _ :=
      (normalized_hitting_rank U S i h hn).symm

#print axioms hitting_constant_direction
#print axioms reference_constant_direction
#print axioms product_image_injective
#print axioms normalized_hitting_image
#print axioms normalized_hitting_rank
#print axioms central_reconstruction_rank

end Spiderweb
