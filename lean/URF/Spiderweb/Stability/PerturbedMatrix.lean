import URF.Spiderweb.Stability.PassageUniqueness

namespace SpiderwebSharpness

open Spiderweb

noncomputable def witnessMeasured
    (η : ℝ) (j k : Fin 3) : ℝ :=
  if k = 0 then
    witnessPassage j k + η
  else
    witnessPassage j k - η

noncomputable def witnessMatrix
    (η : ℝ) :
    Matrix ↥witnessSupport ↥witnessSupport ℝ :=
  Matrix.of (fun j k =>
    witnessMeasured η j.val k.val -
      witnessMeasured η j.val 0)

theorem witness_support_card :
    witnessSupport.card = 2 := by
  decide

theorem witness_support_excludes_zero :
    (0 : Fin 3) ∉ witnessSupport := by
  decide

theorem witness_measurement_error
    (η : ℝ) (hη : 0 ≤ η)
    (j k : Fin 3) :
    ‖witnessMeasured η j k -
      witnessPassage j k‖ ≤ η := by
  unfold witnessMeasured
  split_ifs
  · have he :
        witnessPassage j k + η -
          witnessPassage j k = η := by ring
    rw [he, Real.norm_eq_abs, abs_of_nonneg hη]
  · have he :
        witnessPassage j k - η -
          witnessPassage j k = -η := by ring
    rw [he, norm_neg, Real.norm_eq_abs,
      abs_of_nonneg hη]

theorem witness_reference_measurement
    (η : ℝ) (j : Fin 3) :
    witnessMeasured η j 0 =
      witnessPassage j 0 + η := by
  simp [witnessMeasured]

theorem witness_support_measurement
    (η : ℝ) (j : Fin 3)
    (k : ↥witnessSupport) :
    witnessMeasured η j k.val =
      witnessPassage j k.val - η := by
  have hn : k.val ≠ 0 := by
    intro he
    have hk := k.property
    rw [he] at hk
    exact witness_support_excludes_zero hk
  simp [witnessMeasured, hn]

theorem witness_reference_passage
    (j : ↥witnessSupport) :
    witnessPassage j.val 0 = 2/3 := by
  have hn : j.val ≠ 0 := by
    intro he
    have hj := j.property
    rw [he] at hj
    exact witness_support_excludes_zero hj
  simp [witnessPassage, hn]

theorem witness_support_passage
    (j k : ↥witnessSupport) :
    witnessPassage j.val k.val =
      if j = k then 0 else 5/6 := by
  have hj : j.val ≠ 0 := by
    intro he
    have hm := j.property
    rw [he] at hm
    exact witness_support_excludes_zero hm
  have hk : k.val ≠ 0 := by
    intro he
    have hm := k.property
    rw [he] at hm
    exact witness_support_excludes_zero hm
  by_cases h : j = k
  · subst k
    simp [witnessPassage]
  · have hv : j.val ≠ k.val := by
      intro he
      exact h (Subtype.ext he)
    simp [witnessPassage, h, hv, hj, hk]

theorem witness_matrix_entries
    (η : ℝ)
    (j k : ↥witnessSupport) :
    witnessMatrix η j k =
      if j = k then
        -(2/3 : ℝ) - 2*η
      else
        1/6 - 2*η := by
  change
    witnessMeasured η j.val k.val -
      witnessMeasured η j.val 0 = _
  rw [witness_support_measurement,
    witness_reference_measurement,
    witness_support_passage,
    witness_reference_passage]
  split_ifs <;> ring

theorem witness_unperturbed_matrix_entries
    (j k : ↥witnessSupport) :
    witnessMatrix 0 j k =
      if j = k then -(2/3 : ℝ) else 1/6 := by
  rw [witness_matrix_entries]
  split_ifs <;> ring

#print axioms witness_support_card
#print axioms witness_support_excludes_zero
#print axioms witness_measurement_error
#print axioms witness_reference_measurement
#print axioms witness_support_measurement
#print axioms witness_reference_passage
#print axioms witness_support_passage
#print axioms witness_matrix_entries
#print axioms witness_unperturbed_matrix_entries

end SpiderwebSharpness
