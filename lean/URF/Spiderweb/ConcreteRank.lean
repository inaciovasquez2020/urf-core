import URF.Spiderweb.ImageEquivalence

namespace Spiderweb

theorem passage_difference_factorization
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (i k j : V)
    (m t : V → ℝ)
    (h : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hj : j ∈ U)
    (hm : ∀ x ≠ j,
      ∑ z, q x z * (m z - m x) = -1)
    (htb : ∀ x ∈ U, t x = 0)
    (hth : ∀ x ∉ U,
      ∑ z, q x z * (t z - t x) = -1)
    (hhb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hhh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    m k - m i =
      (t k - t i) +
        ∑ u ∈ U, (h u k - h u i) * m u := by
  have hf := first_passage_factorization
    q U j m t h hq hr hj hm htb hth hhb hhh
  calc
    m k - m i =
        (t k + ∑ u ∈ U, h u k * m u) -
        (t i + ∑ u ∈ U, h u i * m u) :=
      congrArg₂ (fun a b : ℝ => a - b)
        (hf k) (hf i)
    _ = (t k - t i) +
          ((∑ u ∈ U, h u k * m u) -
            ∑ u ∈ U, h u i * m u) := by ring
    _ = (t k - t i) +
          ∑ u ∈ U,
            (h u k * m u - h u i * m u) := by
      rw [Finset.sum_sub_distrib]
    _ = _ := by
      congr 1
      apply Finset.sum_congr rfl
      intro u _
      ring

theorem hitting_difference_zero_sum
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (h : V → V → ℝ)
    (i k : V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    (∑ u ∈ U, (h u k - h u i)) = 0 := by
  have hn := hitting_partition_unity
    q U h hq hr hb hh
  rw [Finset.sum_sub_distrib, hn k, hn i, sub_self]

noncomputable def differenceOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U : Finset V)
    (S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (t : V → ℝ) :
    ((↥U → ℝ) × ℝ) →ₗ[ℝ] (↥S → ℝ) where
  toFun p k :=
    (∑ u : ↥U,
      (h u.val k.val - h u.val i) * p.1 u) +
      (t k.val - t i) * p.2
  map_add' := by
    intro p r
    funext k
    change
      (∑ u : ↥U,
        (h u.val k.val - h u.val i) *
          (p.1 u + r.1 u)) +
        (t k.val - t i) * (p.2 + r.2) =
      ((∑ u : ↥U,
        (h u.val k.val - h u.val i) * p.1 u) +
        (t k.val - t i) * p.2) +
      ((∑ u : ↥U,
        (h u.val k.val - h u.val i) * r.1 u) +
        (t k.val - t i) * r.2)
    simp_rw [mul_add, Finset.sum_add_distrib]
    ring
  map_smul' := by
    intro r p
    funext k
    change
      (∑ u : ↥U,
        (h u.val k.val - h u.val i) *
          (r * p.1 u)) +
        (t k.val - t i) * (r * p.2) =
      r * ((∑ u : ↥U,
        (h u.val k.val - h u.val i) * p.1 u) +
        (t k.val - t i) * p.2)
    rw [mul_add, Finset.mul_sum]
    have hs :
        (∑ u : ↥U,
          (h u.val k.val - h u.val i) *
            (r * p.1 u)) =
        ∑ u : ↥U,
          r * ((h u.val k.val - h u.val i) *
            p.1 u) := by
      apply Finset.sum_congr rfl
      intro u _
      ring
    rw [hs]
    ring

theorem difference_operator_annihilates
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (t : V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    differenceOperator U S i h t
      ((fun _ : ↥U => (1 : ℝ)), (0 : ℝ)) = 0 := by
  funext k
  change
    (∑ u : ↥U,
      (h u.val k.val - h u.val i) * 1) +
      (t k.val - t i) * 0 = 0
  simp only [mul_one, mul_zero, add_zero]
  rw [Finset.sum_coe_sort U
    (fun u : V => h u k.val - h u i)]
  exact hitting_difference_zero_sum
    q U h i k.val hq hr hb hh

theorem concrete_augmented_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m h : V → V → ℝ)
    (t : V → ℝ)
    (hU : U.Nonempty)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    Module.finrank ℝ
      (LinearMap.range
        ((differenceOperator U S i h t).comp
          (passageEmbedding U m))) =
    Module.finrank ℝ
      (LinearMap.range
        (differenceOperator U S i h t)) := by
  exact bordered_annihilation_rank
    q U m (differenceOperator U S i h t)
    hU hq hr hm0 hmpos hmgen
    (difference_operator_annihilates
      q U S i h t hq hr hb hh)

#print axioms passage_difference_factorization
#print axioms hitting_difference_zero_sum
#print axioms difference_operator_annihilates
#print axioms concrete_augmented_rank

end Spiderweb
