import URF.Spiderweb.AlternativeNetwork

namespace Spiderweb

noncomputable def outgoingSupport
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (i : V) : Finset V :=
  Finset.univ.filter (fun k => 0 < q i k)

theorem outgoing_support_positive
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (i : V)
    (k : ↥(outgoingSupport q i)) :
    0 < q i k.val := by
  have hk := k.property
  exact (Finset.mem_filter.mp hk).2

theorem outgoing_support_zero
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (i k : V)
    (hk : k ∉ outgoingSupport q i) :
    q i k = 0 := by
  apply le_antisymm
  · apply le_of_not_gt
    intro hp
    apply hk
    exact Finset.mem_filter.mpr
      ⟨Finset.mem_univ k, hp⟩
  · exact hq i k

theorem exact_support_zero_transfer
    {V : Type*}
    (q p : V → V → ℝ)
    (hp : ∀ x y, 0 ≤ p x y)
    (hs : ∀ x y, 0 < p x y ↔ 0 < q x y)
    (i k : V)
    (hz : q i k = 0) :
    p i k = 0 := by
  apply le_antisymm
  · apply le_of_not_gt
    intro hpos
    have h := (hs i k).mp hpos
    rw [hz] at h
    exact (lt_irrefl 0) h
  · exact hp i k

theorem zero_diagonal_support_exclusion
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (hd : ∀ x, q x x = 0)
    (i : V) :
    i ∉ outgoingSupport q i := by
  intro hi
  have hp := (Finset.mem_filter.mp hi).2
  rw [hd i] at hp
  exact (lt_irrefl 0) hp

theorem all_rows_injective_implies_unique
    {V : Type*} [Fintype V] [DecidableEq V]
    (q p : V → V → ℝ)
    (T : Finset V)
    (m : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hp : ∀ x y, 0 ≤ p x y)
    (hs : ∀ x y, 0 < p x y ↔ 0 < q x y)
    (hmq : ∀ j ∈ T, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (hmp : ∀ j ∈ T, ∀ x ≠ j,
      networkGenerator p (m j) x = -1)
    (hinj : ∀ i,
      Function.Injective
        (rateObservationOperator
          (T.erase i) (outgoingSupport q i) i m)) :
    p = q := by
  funext i k
  by_cases hk : k ∈ outgoingSupport q i
  · have hqobs :=
      actual_rates_satisfy_observations
        q (T.erase i) (outgoingSupport q i) i m
        (by simp)
        (fun y hy _ =>
          outgoing_support_zero q hq i y hy)
        (by
          intro j hj x hx
          exact hmq j
            (Finset.mem_erase.mp hj).2 x hx)
    have hpobs :=
      actual_rates_satisfy_observations
        p (T.erase i) (outgoingSupport q i) i m
        (by simp)
        (fun y hy _ =>
          exact_support_zero_transfer q p hp hs i y
            (outgoing_support_zero q hq i y hy))
        (by
          intro j hj x hx
          exact hmp j
            (Finset.mem_erase.mp hj).2 x hx)
    have he := hinj i (hpobs.trans hqobs.symm)
    exact congrFun he
      (⟨k, hk⟩ : ↥(outgoingSupport q i))
  · have hz := outgoing_support_zero q hq i k hk
    exact
      (exact_support_zero_transfer q p hp hs i k hz).trans
        hz.symm

theorem deficient_row_implies_global_nonuniqueness
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (T : Finset V)
    (m : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hd : ∀ x, q x x = 0)
    (hm : ∀ j ∈ T, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (i : V)
    (hni : ¬ Function.Injective
      (rateObservationOperator
        (T.erase i) (outgoingSupport q i) i m)) :
    ∃ p : V → V → ℝ,
      p ≠ q ∧
      (∀ x y, 0 ≤ p x y) ∧
      (∀ x, p x x = 0) ∧
      (∀ x y, 0 < p x y ↔ 0 < q x y) ∧
      (∀ j ∈ T, ∀ x ≠ j,
        networkGenerator p (m j) x = -1) := by
  obtain ⟨p, hpq, hp, hs, hrows, hobs⟩ :=
    alternative_network_exists
      q (T.erase i) (outgoingSupport q i) i m
      hq
      (outgoing_support_positive q i)
      (fun k hk _ =>
        outgoing_support_zero q hq i k hk)
      hni
      (by
        intro j hj x hx
        exact hm j
          (Finset.mem_erase.mp hj).2 x hx)
  refine ⟨p, hpq, hp, ?_, hs, ?_⟩
  · intro x
    exact exact_support_zero_transfer
      q p hp hs x x (hd x)
  · intro j hj x hx
    by_cases hji : j = i
    · subst j
      have he :
          networkGenerator p (m i) x =
          networkGenerator q (m i) x := by
        unfold networkGenerator
        apply Finset.sum_congr rfl
        intro y _
        rw [hrows x hx y]
      rw [he]
      exact hm i hj x hx
    · exact hobs j
        (Finset.mem_erase.mpr ⟨hji, hj⟩) x hx

theorem global_reconstruction_iff
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (T : Finset V)
    (m : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hd : ∀ x, q x x = 0)
    (hm : ∀ j ∈ T, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    (∀ p : V → V → ℝ,
      (∀ x y, 0 ≤ p x y) →
      (∀ x, p x x = 0) →
      (∀ x y, 0 < p x y ↔ 0 < q x y) →
      (∀ j ∈ T, ∀ x ≠ j,
        networkGenerator p (m j) x = -1) →
      p = q) ↔
    (∀ i, Function.Injective
      (rateObservationOperator
        (T.erase i) (outgoingSupport q i) i m)) := by
  classical
  constructor
  · intro hu i
    by_contra hni
    obtain ⟨p, hpq, hp, hpd, hs, hobs⟩ :=
      deficient_row_implies_global_nonuniqueness
        q T m hq hd hm i hni
    exact hpq (hu p hp hpd hs hobs)
  · intro hi p hp _ hs hobs
    exact all_rows_injective_implies_unique
      q p T m hq hp hs hm hobs hi

#print axioms outgoing_support_positive
#print axioms outgoing_support_zero
#print axioms exact_support_zero_transfer
#print axioms zero_diagonal_support_exclusion
#print axioms all_rows_injective_implies_unique
#print axioms deficient_row_implies_global_nonuniqueness
#print axioms global_reconstruction_iff

end Spiderweb
