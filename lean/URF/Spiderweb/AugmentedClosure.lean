import URF.Spiderweb.GeneratorSeparation

namespace Spiderweb

theorem difference_operator_split
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (t : V → ℝ)
    (a : ↥U → ℝ)
    (c : ℝ) :
    differenceOperator U S i h t (a, c) =
      hittingDifferenceOperator U S i h a +
        c • (fun k : ↥S => t k.val - t i) := by
  funext k
  change
    (∑ u : ↥U,
      (h u.val k.val - h u.val i) * a u) +
      (t k.val - t i) * c =
    ((∑ u : ↥U,
      (h u.val k.val - h u.val i) * a u) +
      (0 - 0) * 0) +
      c * (t k.val - t i)
  ring

theorem augmented_extension_image
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (h : V → V → ℝ)
    (t : V → ℝ) :
    LinearMap.range (differenceOperator U S i h t) =
    LinearMap.range
      (independentColumnMap
        (LinearMap.range
          (hittingDifferenceOperator U S i h))
        (fun k : ↥S => t k.val - t i)) := by
  apply le_antisymm
  · intro z hz
    obtain ⟨p, hp⟩ := hz
    let y :
        LinearMap.range
          (hittingDifferenceOperator U S i h) :=
      ⟨hittingDifferenceOperator U S i h p.1,
        ⟨p.1, rfl⟩⟩
    refine ⟨(y, p.2), ?_⟩
    change
      hittingDifferenceOperator U S i h p.1 +
        p.2 • (fun k : ↥S => t k.val - t i) = z
    rw [← difference_operator_split]
    exact hp
  · intro z hz
    obtain ⟨p, hp⟩ := hz
    obtain ⟨a, ha⟩ := p.1.property
    refine ⟨(a, p.2), ?_⟩
    rw [difference_operator_split, ha]
    exact hp

theorem augmented_network_rank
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
        (differenceOperator U S i h t)) =
    Module.finrank ℝ
      (LinearMap.range
        (hittingDifferenceOperator U S i h)) + 1 := by
  rw [augmented_extension_image]
  exact network_independent_extension_rank
    q U S i h t hs hh ht

theorem observable_rank_increment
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
        (hittingDifferenceOperator U S i h)) + 1 := by
  calc
    _ = Module.finrank ℝ
          (LinearMap.range
            (differenceOperator U S i h t)) :=
      observable_augmented_rank
        q U S i m h t hU hq hr
        hm0 hmpos hmgen htb hth hb hh
    _ = _ :=
      augmented_network_rank q U S i h t hs
        (fun u hu => hh u hu i hi)
        (hth i hi)

#print axioms difference_operator_split
#print axioms augmented_extension_image
#print axioms augmented_network_rank
#print axioms observable_rank_increment

end Spiderweb
