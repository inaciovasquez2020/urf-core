import URF.Spiderweb.ConcreteRank

namespace Spiderweb

noncomputable def observableOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ) :
    (↥U → ℝ) →ₗ[ℝ] (↥S → ℝ) where
  toFun a k :=
    ∑ j : ↥U,
      a j * (m j.val k.val - m j.val i)
  map_add' := by
    intro a b
    funext k
    change
      (∑ j : ↥U,
        (a j + b j) *
          (m j.val k.val - m j.val i)) =
      (∑ j : ↥U,
        a j * (m j.val k.val - m j.val i)) +
      (∑ j : ↥U,
        b j * (m j.val k.val - m j.val i))
    simp_rw [add_mul, Finset.sum_add_distrib]
  map_smul' := by
    intro r a
    funext k
    change
      (∑ j : ↥U,
        (r * a j) *
          (m j.val k.val - m j.val i)) =
      r * (∑ j : ↥U,
        a j * (m j.val k.val - m j.val i))
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j _
    ring

theorem observable_composition
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m h : V → V → ℝ)
    (t : V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (htb : ∀ x ∈ U, t x = 0)
    (hth : ∀ x ∉ U,
      ∑ z, q x z * (t z - t x) = -1)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    (differenceOperator U S i h t).comp
      (passageEmbedding U m) =
    observableOperator U S i m := by
  classical
  apply LinearMap.ext
  intro a
  funext k

  change
    (∑ u : ↥U,
      (h u.val k.val - h u.val i) *
        (0 + ∑ j : ↥U, a j * m j.val u.val)) +
      (t k.val - t i) * (∑ j : ↥U, a j) =
    ∑ j : ↥U,
      a j * (m j.val k.val - m j.val i)

  simp only [zero_add]

  have hf : ∀ j : ↥U,
      m j.val k.val - m j.val i =
      (t k.val - t i) +
        ∑ u : ↥U,
          (h u.val k.val - h u.val i) *
            m j.val u.val := by
    intro j
    have he := passage_difference_factorization
      q U i k.val j.val (m j.val) t h
      hq hr j.property
      (hmgen j.val j.property)
      htb hth hb hh
    rw [Finset.sum_coe_sort U
      (fun u : V =>
        (h u k.val - h u i) * m j.val u)]
    exact he

  calc
    _ =
      (∑ u : ↥U, ∑ j : ↥U,
        (h u.val k.val - h u.val i) *
          (a j * m j.val u.val)) +
      (t k.val - t i) * (∑ j : ↥U, a j) := by
        simp_rw [Finset.mul_sum]
    _ =
      (∑ j : ↥U, ∑ u : ↥U,
        (h u.val k.val - h u.val i) *
          (a j * m j.val u.val)) +
      (t k.val - t i) * (∑ j : ↥U, a j) := by
        rw [Finset.sum_comm]
    _ =
      (∑ j : ↥U,
        a j * (∑ u : ↥U,
          (h u.val k.val - h u.val i) *
            m j.val u.val)) +
      (t k.val - t i) * (∑ j : ↥U, a j) := by
        congr 1
        apply Finset.sum_congr rfl
        intro j _
        rw [Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro u _
        ring
    _ =
      (∑ j : ↥U,
        a j * (∑ u : ↥U,
          (h u.val k.val - h u.val i) *
            m j.val u.val)) +
      (∑ j : ↥U, a j * (t k.val - t i)) := by
        congr 1
        rw [Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro j _
        ring
    _ =
      ∑ j : ↥U,
        (a j * (∑ u : ↥U,
          (h u.val k.val - h u.val i) *
            m j.val u.val) +
          a j * (t k.val - t i)) := by
        rw [Finset.sum_add_distrib]
    _ = _ := by
        apply Finset.sum_congr rfl
        intro j _
        rw [hf j]
        ring

theorem observable_augmented_rank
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
    (htb : ∀ x ∈ U, t x = 0)
    (hth : ∀ x ∉ U,
      ∑ z, q x z * (t z - t x) = -1)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    Module.finrank ℝ
      (LinearMap.range (observableOperator U S i m)) =
    Module.finrank ℝ
      (LinearMap.range
        (differenceOperator U S i h t)) := by
  rw [← observable_composition
    q U S i m h t hq hr hmgen htb hth hb hh]
  exact concrete_augmented_rank
    q U S i m h t hU hq hr hm0 hmpos hmgen hb hh

#print axioms observableOperator
#print axioms observable_composition
#print axioms observable_augmented_rank

end Spiderweb
