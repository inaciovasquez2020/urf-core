import URF.Spiderweb.Stability.PerturbedMatrix

namespace SpiderwebSharpness

def supportOne : ↥witnessSupport :=
  ⟨1, by decide⟩

def supportTwo : ↥witnessSupport :=
  ⟨2, by decide⟩

theorem support_indices_distinct :
    supportOne ≠ supportTwo := by
  decide

theorem support_indices_exhaustive
    (k : ↥witnessSupport) :
    k = supportOne ∨ k = supportTwo := by
  have hk := k.property
  have hmem : k.val = 1 ∨ k.val = 2 := by
    simpa only [witnessSupport, Finset.mem_insert,
      Finset.mem_singleton] using hk
  rcases hmem with h | h
  · left
    apply Subtype.ext
    exact h
  · right
    apply Subtype.ext
    exact h

theorem support_univ_pair :
    (Finset.univ : Finset ↥witnessSupport) =
      {supportOne, supportTwo} := by
  ext k
  simp only [Finset.mem_univ, Finset.mem_insert,
    Finset.mem_singleton, true_iff]
  exact support_indices_exhaustive k

theorem support_sum_pair
    (f : ↥witnessSupport → ℝ) :
    (∑ k : ↥witnessSupport, f k) =
      f supportOne + f supportTwo := by
  rw [support_univ_pair]
  rw [Finset.sum_insert]
  · rw [Finset.sum_singleton]
  · simp [support_indices_distinct]

noncomputable def witnessInverse
    (η : ℝ) :
    Matrix ↥witnessSupport ↥witnessSupport ℝ :=
  Matrix.of (fun j k =>
    if j = k then
      -(8+24*η)/(5*(1+8*η))
    else
      -(2-24*η)/(5*(1+8*η)))

theorem witness_inverse_entries
    (η : ℝ)
    (j k : ↥witnessSupport) :
    witnessInverse η j k =
      if j = k then
        -(8+24*η)/(5*(1+8*η))
      else
        -(2-24*η)/(5*(1+8*η)) := by
  rfl

theorem witness_inverse_exact
    (η : ℝ)
    (hη : 0 ≤ η) :
    witnessInverse η * witnessMatrix η =
      (1 : Matrix ↥witnessSupport
        ↥witnessSupport ℝ) := by
  classical
  have hs := perturbed_inverse_entries η hη
  dsimp at hs
  have hn := support_indices_distinct
  have hnr : supportTwo ≠ supportOne :=
    Ne.symm hn
  ext j k
  rw [Matrix.mul_apply, support_sum_pair]
  rcases support_indices_exhaustive j with hj | hj
  all_goals
    rcases support_indices_exhaustive k with hk | hk
  all_goals
    subst j
    subst k
    simp only [witness_inverse_entries,
      witness_matrix_entries, Matrix.one_apply,
      if_pos rfl, if_neg hn, if_neg hnr]
  all_goals
    first
    | exact hs.1
    | exact hs.2
    | calc
        _ = _ := by
          first
          | rw [add_comm]; exact hs.1
          | rw [add_comm]; exact hs.2

theorem witness_inverse_row_sum
    (η : ℝ)
    (hη : 0 ≤ η)
    (hu : η ≤ 1/12)
    (j : ↥witnessSupport) :
    (∑ k : ↥witnessSupport,
      ‖witnessInverse η j k‖) =
        2/(1+8*η) := by
  have hs := inverse_row_sum η hη hu
  dsimp at hs
  have hn := support_indices_distinct
  have hnr : supportTwo ≠ supportOne :=
    Ne.symm hn
  rw [support_sum_pair]
  rcases support_indices_exhaustive j with hj | hj
  · subst j
    simpa only [witness_inverse_entries,
      if_pos rfl, if_neg hn,
      Real.norm_eq_abs] using hs
  · subst j
    rw [witness_inverse_entries,
      witness_inverse_entries,
      if_neg hnr, if_pos rfl,
      Real.norm_eq_abs, Real.norm_eq_abs,
      add_comm]
    exact hs

theorem witness_inverse_defect_zero
    (η : ℝ)
    (hη : 0 ≤ η)
    (j : ↥witnessSupport) :
    (∑ k : ↥witnessSupport,
      ‖(witnessInverse η * witnessMatrix η -
        1 : Matrix ↥witnessSupport
          ↥witnessSupport ℝ) j k‖) = 0 := by
  rw [witness_inverse_exact η hη]
  simp

#print axioms support_indices_distinct
#print axioms support_indices_exhaustive
#print axioms support_univ_pair
#print axioms support_sum_pair
#print axioms witness_inverse_entries
#print axioms witness_inverse_exact
#print axioms witness_inverse_row_sum
#print axioms witness_inverse_defect_zero

end SpiderwebSharpness
