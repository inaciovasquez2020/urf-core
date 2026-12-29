import URF.Spiderweb.BorderedKernel

namespace Spiderweb

/-- Unit-rate directed cycle 0 → 1 → 2 → 0. -/
private def cycle3Rate (x y : Fin 3) : ℝ :=
  if x = 0 ∧ y = 1 then 1
  else if x = 1 ∧ y = 2 then 1
  else if x = 2 ∧ y = 0 then 1
  else 0

/--
Modify the outgoing rates at state 0:
0 → 1 has rate 1/2 and 0 → 2 has rate 1/4.
All other rates are unchanged.
-/
private noncomputable def modified3Rate (x y : Fin 3) : ℝ :=
  if x = 0 ∧ y = 1 then (1 / 2 : ℝ)
  else if x = 0 ∧ y = 2 then (1 / 4 : ℝ)
  else cycle3Rate x y

/-- Exact first-passage values for the original cycle. -/
private def passage3 (t x : Fin 3) : ℝ :=
  if t = 0 then
    if x = 0 then 0 else if x = 1 then 2 else 1
  else if t = 1 then
    if x = 1 then 0 else if x = 2 then 2 else 1
  else
    if x = 2 then 0 else if x = 0 then 2 else 1

theorem cycle3_rates_nonnegative :
    ∀ x y : Fin 3, 0 ≤ cycle3Rate x y := by
  intro x y
  unfold cycle3Rate
  split_ifs <;> norm_num

theorem modified3_rates_nonnegative :
    ∀ x y : Fin 3, 0 ≤ modified3Rate x y := by
  intro x y
  unfold modified3Rate
  split_ifs <;> try norm_num
  exact cycle3_rates_nonnegative x y

theorem cycle3_networks_distinct :
    cycle3Rate ≠ modified3Rate := by
  intro he
  have h := congrFun (congrFun he (0 : Fin 3)) (2 : Fin 3)
  have h21 : (2 : Fin 3) ≠ 1 := by decide
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  norm_num [cycle3Rate, modified3Rate, h21, h02] at h

theorem cycle3_boundary_values :
    ∀ t : Fin 3, passage3 t t = 0 := by
  intro t
  have hcases : t = 0 ∨ t = 1 ∨ t = 2 := by
    decide +revert
  rcases hcases with h | h | h
  all_goals
    subst t
    unfold passage3
    split_ifs <;> first | rfl | contradiction | decide

/--
Both networks satisfy exactly the same backward equations
for targets 0 and 2. Target 1 is omitted.
-/
theorem cycle3_two_target_equations :
    ∀ t : Fin 3, t ≠ 1 →
    ∀ x : Fin 3, x ≠ t →
      networkGenerator cycle3Rate (passage3 t) x = -1 ∧
      networkGenerator modified3Rate (passage3 t) x = -1 := by
  intro t ht x hx
  have h01 : (0 : Fin 3) ≠ 1 := by decide
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  have h10 : (1 : Fin 3) ≠ 0 := by decide
  have h12 : (1 : Fin 3) ≠ 2 := by decide
  have h20 : (2 : Fin 3) ≠ 0 := by decide
  have h21 : (2 : Fin 3) ≠ 1 := by decide
  have htCases : t = 0 ∨ t = 1 ∨ t = 2 := by
    decide +revert
  have hxCases : x = 0 ∨ x = 1 ∨ x = 2 := by
    decide +revert
  rcases htCases with ht0 | ht1 | ht2 <;>
    rcases hxCases with hx0 | hx1 | hx2 <;>
    subst t <;> subst x <;>
    norm_num [networkGenerator, cycle3Rate,
      modified3Rate, passage3, Fin.sum_univ_succ,
      h01, h02, h10, h12, h20, h21] at *
  all_goals
    norm_num [Fin.ext_iff] at *

/-- The omitted target detects the modification. -/
theorem cycle3_omitted_target_detects :
    networkGenerator modified3Rate
      (passage3 (1 : Fin 3)) (0 : Fin 3) ≠ -1 := by
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  have h21 : (2 : Fin 3) ≠ 1 := by decide
  norm_num
    [networkGenerator, cycle3Rate, modified3Rate,
     passage3, Fin.sum_univ_succ, h02, h21]

#print axioms cycle3_rates_nonnegative
#print axioms modified3_rates_nonnegative
#print axioms cycle3_networks_distinct
#print axioms cycle3_boundary_values
#print axioms cycle3_two_target_equations
#print axioms cycle3_omitted_target_detects


/-- Both rate networks admit positive walks between every
    ordered pair of vertices. -/
theorem cycle3_both_irreducible :
    (∀ x y : Fin 3, PositiveWalk cycle3Rate x y) ∧
    (∀ x y : Fin 3, PositiveWalk modified3Rate x y) := by
  have reach :
      ∀ q : Fin 3 → Fin 3 → ℝ,
      0 < q 0 1 →
      0 < q 1 2 →
      0 < q 2 0 →
      ∀ x y : Fin 3, PositiveWalk q x y := by
    intro q h01 h12 h20 x y
    have cx : x = 0 ∨ x = 1 ∨ x = 2 := by
      decide +revert
    have cy : y = 0 ∨ y = 1 ∨ y = 2 := by
      decide +revert
    rcases cx with hx | hx | hx <;>
      rcases cy with hy | hy | hy <;>
      subst x <;> subst y
    · exact PositiveWalk.refl 0
    · exact PositiveWalk.step h01 (PositiveWalk.refl 1)
    · exact PositiveWalk.step h01
        (PositiveWalk.step h12 (PositiveWalk.refl 2))
    · exact PositiveWalk.step h12
        (PositiveWalk.step h20 (PositiveWalk.refl 0))
    · exact PositiveWalk.refl 1
    · exact PositiveWalk.step h12 (PositiveWalk.refl 2)
    · exact PositiveWalk.step h20 (PositiveWalk.refl 0)
    · exact PositiveWalk.step h20
        (PositiveWalk.step h01 (PositiveWalk.refl 1))
    · exact PositiveWalk.refl 2
  have h01 : (0 : Fin 3) ≠ 1 := by decide
  have h02 : (0 : Fin 3) ≠ 2 := by decide
  have h10 : (1 : Fin 3) ≠ 0 := by decide
  have h12 : (1 : Fin 3) ≠ 2 := by decide
  have h20 : (2 : Fin 3) ≠ 0 := by decide
  have h21 : (2 : Fin 3) ≠ 1 := by decide
  constructor
  · apply reach cycle3Rate <;>
      norm_num [cycle3Rate, h01, h02, h10, h12, h20, h21]
  · apply reach modified3Rate <;>
      norm_num [modified3Rate, cycle3Rate,
        h01, h02, h10, h12, h20, h21]

#print axioms cycle3_both_irreducible


/-- The unique singleton-boundary passage solutions agree
    exactly at the two observed targets. -/
theorem cycle3_passage_separation (t : Fin 3) :
    ∃ f g : Fin 3 → ℝ,
      ((∀ x ∈ ({t} : Set (Fin 3)), f x = 0) ∧
        (∀ x ∉ ({t} : Set (Fin 3)),
          networkGenerator cycle3Rate f x = -1)) ∧
      ((∀ x ∈ ({t} : Set (Fin 3)), g x = 0) ∧
        (∀ x ∉ ({t} : Set (Fin 3)),
          networkGenerator modified3Rate g x = -1)) ∧
      (∀ u : Fin 3 → ℝ,
        ((∀ x ∈ ({t} : Set (Fin 3)), u x = 0) ∧
          (∀ x ∉ ({t} : Set (Fin 3)),
            networkGenerator cycle3Rate u x = -1)) →
        u = f) ∧
      (∀ u : Fin 3 → ℝ,
        ((∀ x ∈ ({t} : Set (Fin 3)), u x = 0) ∧
          (∀ x ∉ ({t} : Set (Fin 3)),
            networkGenerator modified3Rate u x = -1)) →
        u = g) ∧
      (f = g ↔ t ≠ 1) := by
  have hb :
      ∀ x ∈ ({t} : Set (Fin 3)), passage3 t x = 0 := by
    intro x hx
    have he : x = t := by simpa using hx
    subst x
    exact cycle3_boundary_values t

  have hf :
      ∀ x ∉ ({t} : Set (Fin 3)),
        networkGenerator cycle3Rate (passage3 t) x = -1 := by
    intro x hx
    have hxt : x ≠ t := by simpa using hx
    by_cases ht : t = 1
    · subst t
      have h01 : (0 : Fin 3) ≠ 1 := by decide
      have h02 : (0 : Fin 3) ≠ 2 := by decide
      have h10 : (1 : Fin 3) ≠ 0 := by decide
      have h12 : (1 : Fin 3) ≠ 2 := by decide
      have h20 : (2 : Fin 3) ≠ 0 := by decide
      have h21 : (2 : Fin 3) ≠ 1 := by decide
      have cx : x = 0 ∨ x = 1 ∨ x = 2 := by
        decide +revert
      rcases cx with h | h | h <;>
        subst x <;>
        norm_num [networkGenerator, cycle3Rate,
          passage3, Fin.sum_univ_succ,
          h01, h02, h10, h12, h20, h21] at *
    · exact (cycle3_two_target_equations t ht x hxt).1

  have uq := passage_time_exists_unique
    cycle3Rate ({t} : Set (Fin 3))
    cycle3_rates_nonnegative
    (fun x => ⟨t, by simp, cycle3_both_irreducible.1 x t⟩)

  have um := passage_time_exists_unique
    modified3Rate ({t} : Set (Fin 3))
    modified3_rates_nonnegative
    (fun x => ⟨t, by simp, cycle3_both_irreducible.2 x t⟩)

  obtain ⟨g, hg, ug⟩ := um
  refine ⟨passage3 t, g, ⟨hb, hf⟩, hg, ?_, ?_, ?_⟩
  · intro u hu
    exact uq.unique hu ⟨hb, hf⟩
  · intro u hu
    exact ug u hu
  · constructor
    · intro he ht
      subst t
      apply cycle3_omitted_target_detects
      rw [he]
      exact hg.2 0 (by simp)
    · intro ht
      apply ug
      refine ⟨hb, ?_⟩
      intro x hx
      have hxt : x ≠ t := by simpa using hx
      exact (cycle3_two_target_equations t ht x hxt).2

#print axioms cycle3_passage_separation

end Spiderweb
