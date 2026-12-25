import URF.Spiderweb.RankIncrement

namespace Spiderweb

noncomputable def rateFunctional
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V) :
    (↥S → ℝ) →ₗ[ℝ] ℝ where
  toFun f := ∑ k : ↥S, q i k.val * f k
  map_add' := by
    intro f g
    change
      (∑ k : ↥S, q i k.val * (f k + g k)) =
      (∑ k : ↥S, q i k.val * f k) +
      (∑ k : ↥S, q i k.val * g k)
    simp_rw [mul_add, Finset.sum_add_distrib]
  map_smul' := by
    intro c f
    change
      (∑ k : ↥S, q i k.val * (c * f k)) =
      c * (∑ k : ↥S, q i k.val * f k)
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k _
    ring

noncomputable def hittingDifferenceOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ) :
    (↥U → ℝ) →ₗ[ℝ] (↥S → ℝ) :=
  (differenceOperator U S i h
    (fun _ => 0)).comp
      (LinearMap.inl ℝ (↥U → ℝ) ℝ)

theorem supported_generator_sum
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (f : V → ℝ)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0) :
    (∑ k : ↥S,
      q i k.val * (f k.val - f i)) =
    networkGenerator q f i := by
  classical
  rw [Finset.sum_coe_sort S
    (fun k : V => q i k * (f k - f i))]
  unfold networkGenerator
  apply Finset.sum_subset (Finset.subset_univ S)
  intro k _ hk
  by_cases he : k = i
  · subst k
    simp
  · rw [hs k hk he, zero_mul]

theorem rate_functional_passage_difference
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (t : V → ℝ)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (ht : networkGenerator q t i = -1) :
    rateFunctional q S i
      (fun k => t k.val - t i) = -1 := by
  change
    (∑ k : ↥S,
      q i k.val * (t k.val - t i)) = -1
  rw [supported_generator_sum q S i t hs]
  exact ht

theorem rate_functional_hitting_difference
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hh : ∀ u ∈ U,
      networkGenerator q (h u) i = 0)
    (a : ↥U → ℝ) :
    rateFunctional q S i
      (hittingDifferenceOperator U S i h a) = 0 := by
  change
    (∑ k : ↥S, q i k.val *
      ((∑ u : ↥U,
        (h u.val k.val - h u.val i) * a u) +
        (0 - 0) * 0)) = 0
  simp only [sub_self, zero_mul, add_zero]
  calc
    _ = ∑ k : ↥S, ∑ u : ↥U,
          q i k.val *
            ((h u.val k.val - h u.val i) * a u) := by
      simp_rw [Finset.mul_sum]
    _ = ∑ u : ↥U, ∑ k : ↥S,
          q i k.val *
            ((h u.val k.val - h u.val i) * a u) := by
      rw [Finset.sum_comm]
    _ = ∑ u : ↥U,
          (∑ k : ↥S,
            q i k.val *
              (h u.val k.val - h u.val i)) * a u := by
      apply Finset.sum_congr rfl
      intro u _
      rw [Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro k _
      ring
    _ = 0 := by
      apply Finset.sum_eq_zero
      intro u _
      rw [supported_generator_sum q S i (h u.val) hs,
        hh u.val u.property, zero_mul]

theorem network_independent_extension_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (t : V → ℝ)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hh : ∀ u ∈ U,
      networkGenerator q (h u) i = 0)
    (ht : networkGenerator q t i = -1) :
    Module.finrank ℝ
      (LinearMap.range
        (independentColumnMap
          (LinearMap.range
            (hittingDifferenceOperator U S i h))
          (fun k : ↥S => t k.val - t i))) =
    Module.finrank ℝ
      (LinearMap.range
        (hittingDifferenceOperator U S i h)) + 1 := by
  apply independent_column_rank
    _ _ (rateFunctional q S i)
  · intro y hy
    obtain ⟨a, ha⟩ := hy
    rw [← ha]
    exact rate_functional_hitting_difference
      q U S i h hs hh a
  · rw [rate_functional_passage_difference
      q S i t hs ht]
    norm_num

#print axioms supported_generator_sum
#print axioms rate_functional_passage_difference
#print axioms rate_functional_hitting_difference
#print axioms network_independent_extension_rank

end Spiderweb
