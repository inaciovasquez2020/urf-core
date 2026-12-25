import URF.Spiderweb.Stability.IntegratedSharpness

namespace SpiderwebPhysicalSharpness

open Spiderweb
open SpiderwebSharpness
open SpiderwebStability

noncomputable def cycleRates
    (a b c : ℝ) (x y : Fin 3) : ℝ :=
  if x = 0 ∧ y = 1 then 1/a
  else if x = 1 ∧ y = 2 then 1/b
  else if x = 2 ∧ y = 0 then 1/c
  else 0

noncomputable def cyclePassage
    (a b c : ℝ) (j x : Fin 3) : ℝ :=
  if j = x then 0
  else if j = 0 then
    if x = 1 then b+c else c
  else if j = 1 then
    if x = 0 then a else c+a
  else
    if x = 0 then a+b else b

theorem cycle_rates_nonnegative
    (a b c : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    ∀ x y, 0 ≤ cycleRates a b c x y := by
  intro x y
  unfold cycleRates
  split_ifs <;> positivity

theorem cycle_passage_nonnegative
    (a b c : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    ∀ j x, 0 ≤ cyclePassage a b c j x := by
  intro j x
  unfold cyclePassage
  split_ifs <;> positivity

theorem cycle_passage_boundary
    (a b c : ℝ) (j : Fin 3) :
    cyclePassage a b c j j = 0 := by
  simp [cyclePassage]

theorem cycle_generator_equations
    (a b c : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    ∀ j x, x ≠ j →
      networkGenerator (cycleRates a b c)
        (cyclePassage a b c j) x = -1 := by
  intro j x h
  change
    (∑ z : Fin 3,
      cycleRates a b c x z *
        (cyclePassage a b c j z -
         cyclePassage a b c j x)) = -1
  fin_cases j <;> fin_cases x <;>
    norm_num [Fin.sum_univ_succ,
      cycleRates, cyclePassage] at *
  all_goals
    simp (disch := decide) at *
  all_goals
    field_simp [ne_of_gt ha, ne_of_gt hb,
      ne_of_gt hc] <;> ring

theorem cycle_positive_walk
    (a b c : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (x j : Fin 3) :
    PositiveWalk (cycleRates a b c) x j := by
  have h01 : 0 < cycleRates a b c 0 1 := by
    norm_num [cycleRates]
    positivity
  have h12 : 0 < cycleRates a b c 1 2 := by
    norm_num [cycleRates]
    positivity
  have h20 : 0 < cycleRates a b c 2 0 := by
    norm_num [cycleRates]
    positivity
  fin_cases x <;> fin_cases j
  all_goals
    first
    | exact PositiveWalk.refl _
    | exact PositiveWalk.step h01
        (PositiveWalk.refl _)
    | exact PositiveWalk.step h12
        (PositiveWalk.refl _)
    | exact PositiveWalk.step h20
        (PositiveWalk.refl _)
    | exact PositiveWalk.step h01
        (PositiveWalk.step h12
          (PositiveWalk.refl _))
    | exact PositiveWalk.step h12
        (PositiveWalk.step h20
          (PositiveWalk.refl _))
    | exact PositiveWalk.step h20
        (PositiveWalk.step h01
          (PositiveWalk.refl _))

theorem cycle_passage_unique
    (a b c : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (j : Fin 3) (t : Fin 3 → ℝ)
    (ht :
      (∀ x ∈ ({j} : Set (Fin 3)), t x = 0) ∧
      (∀ x ∉ ({j} : Set (Fin 3)),
        (∑ z : Fin 3,
          cycleRates a b c x z *
            (t z - t x)) = -1)) :
    t = cyclePassage a b c j := by
  have hr : ∀ x, ∃ y ∈ ({j} : Set (Fin 3)),
      PositiveWalk (cycleRates a b c) x y := by
    intro x
    exact ⟨j, by simp,
      cycle_positive_walk a b c ha hb hc x j⟩
  have hu := passage_time_exists_unique
    (cycleRates a b c) ({j} : Set (Fin 3))
    (cycle_rates_nonnegative a b c ha hb hc) hr
  apply hu.unique ht
  constructor
  · intro x hx
    have he : x = j := by simpa using hx
    subst x
    exact cycle_passage_boundary a b c j
  · intro x hx
    have hn : x ≠ j := by simpa using hx
    exact cycle_generator_equations
      a b c ha hb hc j x hn

noncomputable def physicalTruePassage :
    Fin 3 → Fin 3 → ℝ :=
  cyclePassage 1 1 1

noncomputable def physicalMeasuredPassage
    (η : ℝ) : Fin 3 → Fin 3 → ℝ :=
  cyclePassage (1+2*η) (1-η) 1

theorem physical_observed_row_error
    (η : ℝ) (hη : 0 ≤ η)
    (x : Fin 3) :
    ‖physicalMeasuredPassage η 2 x -
      physicalTruePassage 2 x‖ ≤ η := by
  fin_cases x <;>
    norm_num [physicalMeasuredPassage,
      physicalTruePassage, cyclePassage]
  all_goals
    simp (disch := decide)
  all_goals
    first
    | exact hη
    | apply abs_le.mpr
      constructor <;> linarith

theorem physical_measured_nonnegative
    (η : ℝ) (hη : 0 ≤ η) (hu : η < 1) :
    ∀ j x, 0 ≤ physicalMeasuredPassage η j x := by
  exact cycle_passage_nonnegative
    (1+2*η) (1-η) 1
    (by linarith) (by linarith) (by norm_num)

theorem physical_measured_zero_diagonal
    (η : ℝ) (j : Fin 3) :
    physicalMeasuredPassage η j j = 0 := by
  exact cycle_passage_boundary
    (1+2*η) (1-η) 1 j

theorem physical_observation_entries
    (η : ℝ) :
    physicalTruePassage 2 1 -
      physicalTruePassage 2 0 = -1 ∧
    physicalMeasuredPassage η 2 1 -
      physicalMeasuredPassage η 2 0 =
        -1-2*η := by
  constructor <;>
    norm_num [physicalMeasuredPassage,
      physicalTruePassage, cyclePassage]
  all_goals
    simp (disch := decide)
  all_goals ring

theorem physical_scalar_saturation
    (η : ℝ) (hη : 0 < η) :
    let C : ℝ := 1/(1+2*η)
    let s : ℝ := 1/(1+2*η)
    |1-s| =
      (C*(2*η)*s)/(1-C*(2*η)) := by
  dsimp
  have hd : 0 < 1+2*η := by linarith
  have hs :
      1-1/(1+2*η) = 2*η/(1+2*η) := by
    field_simp [ne_of_gt hd] <;> ring
  have hm :
      1-1/(1+2*η)*(2*η) =
        1/(1+2*η) := by
    field_simp [ne_of_gt hd] <;> ring
  have hn : 0 ≤ 1-1/(1+2*η) := by
    rw [hs]
    positivity
  rw [abs_of_nonneg hn, hs, hm]
  field_simp [ne_of_gt hd] <;> ring

#print axioms cycle_rates_nonnegative
#print axioms cycle_passage_nonnegative
#print axioms cycle_passage_boundary
#print axioms cycle_generator_equations
#print axioms cycle_positive_walk
#print axioms cycle_passage_unique
#print axioms physical_observed_row_error
#print axioms physical_measured_nonnegative
#print axioms physical_measured_zero_diagonal
#print axioms physical_observation_entries
#print axioms physical_scalar_saturation

end SpiderwebPhysicalSharpness
