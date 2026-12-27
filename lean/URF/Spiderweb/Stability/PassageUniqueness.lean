import URF.Spiderweb.Stability.NetworkWitness

namespace SpiderwebSharpness

open Spiderweb

theorem witness_positive_walk
    (x j : Fin 3) :
    PositiveWalk witnessRates x j := by
  by_cases h : x = j
  · subst x
    exact PositiveWalk.refl j
  · exact PositiveWalk.step
      (witness_positive_off_diagonal x j h)
      (PositiveWalk.refl j)

theorem witness_target_reachable
    (j : Fin 3) :
    ∀ x, ∃ b ∈ ({j} : Set (Fin 3)),
      PositiveWalk witnessRates x b := by
  intro x
  exact ⟨j, by simp, witness_positive_walk x j⟩

theorem witness_passage_exists_unique
    (j : Fin 3) :
    ∃! t : Fin 3 → ℝ,
      (∀ x ∈ ({j} : Set (Fin 3)), t x = 0) ∧
      (∀ x ∉ ({j} : Set (Fin 3)),
        (∑ z : Fin 3,
          witnessRates x z * (t z - t x)) = -1) := by
  exact passage_time_exists_unique
    witnessRates ({j} : Set (Fin 3))
    witness_rates_nonnegative
    (witness_target_reachable j)

theorem witness_passage_solves_dirichlet
    (j : Fin 3) :
    (∀ x ∈ ({j} : Set (Fin 3)),
      witnessPassage j x = 0) ∧
    (∀ x ∉ ({j} : Set (Fin 3)),
      (∑ z : Fin 3,
        witnessRates x z *
          (witnessPassage j z -
           witnessPassage j x)) = -1) := by
  constructor
  · intro x hx
    have he : x = j := by simpa using hx
    subst x
    exact witness_passage_boundary j
  · intro x hx
    have hn : x ≠ j := by simpa using hx
    exact witness_generator_equations j x hn

theorem witness_passage_unique
    (j : Fin 3)
    (t : Fin 3 → ℝ)
    (ht :
      (∀ x ∈ ({j} : Set (Fin 3)), t x = 0) ∧
      (∀ x ∉ ({j} : Set (Fin 3)),
        (∑ z : Fin 3,
          witnessRates x z * (t z - t x)) = -1)) :
    t = witnessPassage j := by
  exact (witness_passage_exists_unique j).unique
    ht (witness_passage_solves_dirichlet j)

#print axioms witness_positive_walk
#print axioms witness_target_reachable
#print axioms witness_passage_exists_unique
#print axioms witness_passage_solves_dirichlet
#print axioms witness_passage_unique

end SpiderwebSharpness
