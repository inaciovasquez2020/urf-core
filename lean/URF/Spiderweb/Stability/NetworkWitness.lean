import URF.Spiderweb.Stability.Sharpness
import URF.Spiderweb.GlobalEquivalence

namespace SpiderwebSharpness

open Spiderweb

def witnessRates (x y : Fin 3) : ℝ :=
  if x = y then 0
  else if x = 0 then 2 else 1

noncomputable def witnessPassage (j x : Fin 3) : ℝ :=
  if j = x then 0
  else if j = 0 then 1
  else if x = 0 then 2/3 else 5/6

def witnessSupport : Finset (Fin 3) := {1, 2}

theorem witness_rates_nonnegative :
    ∀ x y, 0 ≤ witnessRates x y := by
  intro x y
  unfold witnessRates
  split_ifs <;> norm_num

theorem witness_zero_diagonal :
    ∀ x, witnessRates x x = 0 := by
  intro x
  simp [witnessRates]

theorem witness_positive_off_diagonal :
    ∀ x y, x ≠ y → 0 < witnessRates x y := by
  intro x y h
  unfold witnessRates
  rw [if_neg h]
  split_ifs <;> norm_num

theorem witness_passage_boundary :
    ∀ j, witnessPassage j j = 0 := by
  intro j
  simp [witnessPassage]

theorem witness_generator_equations :
    ∀ j x, x ≠ j →
      networkGenerator witnessRates
        (witnessPassage j) x = -1 := by
  intro j x h
  change
    (∑ z : Fin 3,
      witnessRates x z *
        (witnessPassage j z -
         witnessPassage j x)) = -1
  fin_cases j <;> fin_cases x <;>
    norm_num [Fin.sum_univ_succ,
      witnessRates, witnessPassage] at *
  all_goals
    simp (disch := decide) at *
    <;> norm_num at *

theorem witness_exact_support :
    outgoingSupport witnessRates 0 =
      witnessSupport := by
  classical
  ext k
  fin_cases k <;>
    norm_num [outgoingSupport, witnessSupport,
      witnessRates]
  all_goals decide

theorem witness_actual_observations :
    rateObservationOperator
      witnessSupport witnessSupport
      0 witnessPassage
      (fun k => witnessRates 0 k.val) =
        (fun _ => -1) := by
  apply actual_rates_satisfy_observations
  · norm_num [witnessSupport] <;> decide
  · intro k hk hne
    fin_cases k <;>
      norm_num [witnessSupport, witnessRates] at *
    all_goals
      exact hk (by decide)
  · intro j hj x hx
    exact witness_generator_equations j x hx

#print axioms witness_rates_nonnegative
#print axioms witness_zero_diagonal
#print axioms witness_positive_off_diagonal
#print axioms witness_passage_boundary
#print axioms witness_generator_equations
#print axioms witness_exact_support
#print axioms witness_actual_observations

end SpiderwebSharpness
