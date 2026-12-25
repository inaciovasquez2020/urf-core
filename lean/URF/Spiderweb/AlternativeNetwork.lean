import URF.Spiderweb.GlobalBridge

namespace Spiderweb

noncomputable def replaceRateRow
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ) :
    V → V → ℝ :=
  fun x y =>
    if x = i then
      if hy : y ∈ S then s ⟨y, hy⟩
      else q x y
    else q x y

theorem replacement_selected_rates
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ) :
    (fun k : ↥S =>
      replaceRateRow q S i s i k.val) = s := by
  funext k
  simp [replaceRateRow, k.property]

theorem replacement_other_rows
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ)
    (x : V)
    (hx : x ≠ i)
    (y : V) :
    replaceRateRow q S i s x y = q x y := by
  simp [replaceRateRow, hx]

theorem replacement_outside_support
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ)
    (y : V)
    (hy : y ∉ S) :
    replaceRateRow q S i s i y = q i y := by
  simp [replaceRateRow, hy]

theorem replacement_nonnegative
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hs : ∀ k, 0 < s k) :
    ∀ x y, 0 ≤ replaceRateRow q S i s x y := by
  intro x y
  by_cases hx : x = i
  · subst x
    by_cases hy : y ∈ S
    · simpa [replaceRateRow, hy] using
        (le_of_lt (hs ⟨y, hy⟩))
    · simpa [replaceRateRow, hy] using hq i y
  · simpa [replaceRateRow, hx] using hq x y

theorem replacement_positive_edges
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ)
    (hs : ∀ k, 0 < s k) :
    ∀ x y, 0 < q x y →
      0 < replaceRateRow q S i s x y := by
  intro x y hxy
  by_cases hx : x = i
  · subst x
    by_cases hy : y ∈ S
    · simpa [replaceRateRow, hy] using
        hs ⟨y, hy⟩
    · simpa [replaceRateRow, hy] using hxy
  · simpa [replaceRateRow, hx] using hxy

theorem replacement_exact_positive_support
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ)
    (hq : ∀ k : ↥S, 0 < q i k.val)
    (hs : ∀ k, 0 < s k) :
    ∀ x y,
      0 < replaceRateRow q S i s x y ↔
      0 < q x y := by
  intro x y
  constructor
  · intro hp
    by_cases hx : x = i
    · subst x
      by_cases hy : y ∈ S
      · exact hq ⟨y, hy⟩
      · simpa [replaceRateRow, hy] using hp
    · simpa [replaceRateRow, hx] using hp
  · exact replacement_positive_edges q S i s hs x y

theorem replacement_distinct
    {V : Type*} [DecidableEq V]
    (q : V → V → ℝ)
    (S : Finset V)
    (i : V)
    (s : ↥S → ℝ)
    (hs : s ≠ (fun k => q i k.val)) :
    replaceRateRow q S i s ≠ q := by
  intro he
  apply hs
  have hh := replacement_selected_rates q S i s
  rw [he] at hh
  exact hh.symm

theorem alternative_network_exists
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ k : ↥S, 0 < q i k.val)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hni : ¬ Function.Injective
      (rateObservationOperator U S i m))
    (hm : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    ∃ p : V → V → ℝ,
      p ≠ q ∧
      (∀ x y, 0 ≤ p x y) ∧
      (∀ x y, 0 < p x y ↔ 0 < q x y) ∧
      (∀ x ≠ i, ∀ y, p x y = q x y) ∧
      (∀ j ∈ U, ∀ x ≠ j,
        networkGenerator p (m j) x = -1) := by
  classical
  let A := rateObservationOperator U S i m
  let r : ↥S → ℝ := fun k => q i k.val
  have hex :
      ∃ s : ↥S → ℝ,
        (∀ k, 0 < s k) ∧
        s ≠ r ∧ A s = A r := by
    by_contra hn
    apply hni
    apply (positive_reconstruction_iff_injective
      A r hr).mp
    intro s hsp he
    by_contra hne
    exact hn ⟨s, hsp, hne, he⟩
  obtain ⟨s, hsp, hne, he⟩ := hex
  let p := replaceRateRow q S i s
  have hp :
      ∀ k, k ∉ S → k ≠ i → p i k = 0 := by
    intro k hk hki
    change replaceRateRow q S i s i k = 0
    rw [replacement_outside_support q S i s k hk]
    exact hs k hk hki
  have hrows :
      ∀ x ≠ i, ∀ y, p x y = q x y := by
    intro x hx y
    exact replacement_other_rows q S i s x hx y
  have hobs :
      rateObservationOperator U S i m
        (fun k => p i k.val) =
      rateObservationOperator U S i m
        (fun k => q i k.val) := by
    change A
      (fun k => replaceRateRow q S i s i k.val) =
      A r
    rw [replacement_selected_rates q S i s]
    exact he
  refine ⟨p, ?_, ?_, ?_, hrows, ?_⟩
  · exact replacement_distinct q S i s hne
  · exact replacement_nonnegative q S i s hq hsp
  · exact replacement_exact_positive_support
      q S i s hr hsp
  · exact local_observations_preserve_global_equations
      q p U S i m hs hp hrows hobs hm

#print axioms replacement_selected_rates
#print axioms replacement_other_rows
#print axioms replacement_outside_support
#print axioms replacement_nonnegative
#print axioms replacement_positive_edges
#print axioms replacement_exact_positive_support
#print axioms replacement_distinct
#print axioms alternative_network_exists

end Spiderweb
