import URF.Spiderweb.RateUniqueness

namespace Spiderweb

theorem positive_walk_transport
    {V : Type*}
    (q p : V → V → ℝ)
    (hs : ∀ x y, 0 < q x y → 0 < p x y)
    {x y : V}
    (hw : PositiveWalk q x y) :
    PositiveWalk p x y := by
  induction hw with
  | refl x =>
      exact PositiveWalk.refl x
  | step he _ ih =>
      exact PositiveWalk.step (hs _ _ he) ih

theorem boundary_reachability_transport
    {V : Type*}
    (q p : V → V → ℝ)
    (B : Set V)
    (hs : ∀ x y, 0 < q x y → 0 < p x y)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∀ x, ∃ b ∈ B, PositiveWalk p x b := by
  intro x
  obtain ⟨b, hb, hw⟩ := hr x
  exact ⟨b, hb, positive_walk_transport q p hs hw⟩

theorem passage_solution_unique
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (j : V)
    (m n : V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, PositiveWalk q x j)
    (hm0 : m j = 0)
    (hn0 : n j = 0)
    (hm : ∀ x ≠ j,
      networkGenerator q m x = -1)
    (hn : ∀ x ≠ j,
      networkGenerator q n x = -1) :
    m = n := by
  apply dirichlet_unique q m n ({j} : Set V) hq
  · intro x hx
    have he : x = j := by simpa using hx
    subst x
    rw [hm0, hn0]
  · intro x hx
    have he : x ≠ j := by simpa using hx
    change networkGenerator q m x =
      networkGenerator q n x
    rw [hm x he, hn x he]
  · intro x
    exact ⟨j, by simp, hr x⟩

theorem observation_equality_generator
    {V : Type*} [Fintype V] [DecidableEq V]
    (q p : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ)
    (hq : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hp : ∀ k, k ∉ S → k ≠ i → p i k = 0)
    (he :
      rateObservationOperator U S i m
        (fun k => p i k.val) =
      rateObservationOperator U S i m
        (fun k => q i k.val)) :
    ∀ j ∈ U,
      networkGenerator p (m j) i =
      networkGenerator q (m j) i := by
  intro j hj
  have h := congrFun he (⟨j, hj⟩ : ↥U)
  change
    (∑ k : ↥S, p i k.val *
      (m j k.val - m j i)) =
    (∑ k : ↥S, q i k.val *
      (m j k.val - m j i)) at h
  rw [supported_generator_sum p S i (m j) hp,
      supported_generator_sum q S i (m j) hq] at h
  exact h

theorem local_observations_preserve_global_equations
    {V : Type*} [Fintype V] [DecidableEq V]
    (q p : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ)
    (hq : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hp : ∀ k, k ∉ S → k ≠ i → p i k = 0)
    (hrows : ∀ x ≠ i, ∀ y, p x y = q x y)
    (he :
      rateObservationOperator U S i m
        (fun k => p i k.val) =
      rateObservationOperator U S i m
        (fun k => q i k.val))
    (hm : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator p (m j) x = -1 := by
  intro j hj x hx
  by_cases hi : x = i
  · subst x
    rw [observation_equality_generator
      q p U S i m hq hp he j hj]
    exact hm j hj i hx
  · have hgen :
        networkGenerator p (m j) x =
        networkGenerator q (m j) x := by
      unfold networkGenerator
      apply Finset.sum_congr rfl
      intro y _
      rw [hrows x hi y]
    rw [hgen]
    exact hm j hj x hx

theorem global_passage_invariance
    {V : Type*} [Fintype V] [DecidableEq V]
    (q p : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m n : V → V → ℝ)
    (hpnonneg : ∀ x y, 0 ≤ p x y)
    (hsupport : ∀ x y, 0 < q x y → 0 < p x y)
    (hr : ∀ j ∈ U, ∀ x, PositiveWalk q x j)
    (hq : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hp : ∀ k, k ∉ S → k ≠ i → p i k = 0)
    (hrows : ∀ x ≠ i, ∀ y, p x y = q x y)
    (he :
      rateObservationOperator U S i m
        (fun k => p i k.val) =
      rateObservationOperator U S i m
        (fun k => q i k.val))
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hn0 : ∀ j ∈ U, n j j = 0)
    (hm : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (hn : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator p (n j) x = -1) :
    ∀ j ∈ U, m j = n j := by
  intro j hj
  apply passage_solution_unique p j
    (m j) (n j) hpnonneg
  · intro x
    exact positive_walk_transport
      q p hsupport (hr j hj x)
  · exact hm0 j hj
  · exact hn0 j hj
  · exact local_observations_preserve_global_equations
      q p U S i m hq hp hrows he hm j hj
  · exact hn j hj

#print axioms positive_walk_transport
#print axioms boundary_reachability_transport
#print axioms passage_solution_unique
#print axioms observation_equality_generator
#print axioms local_observations_preserve_global_equations
#print axioms global_passage_invariance

end Spiderweb
