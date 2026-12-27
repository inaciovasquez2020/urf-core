import Mathlib

namespace SpiderwebSharpness

-- The six nontrivial first-passage equations.
theorem three_state_passage_equations :
    (2 : ℝ) * 1 - 1 = 1 ∧
    (2 : ℝ) * 1 - 1 = 1 ∧
    (4 : ℝ) * (2/3) - 2 * (5/6) = 1 ∧
    (2 : ℝ) * (5/6) - (2/3) = 1 ∧
    (4 : ℝ) * (2/3) - 2 * (5/6) = 1 ∧
    (2 : ℝ) * (5/6) - (2/3) = 1 := by
  norm_num

-- Exact inverse of the perturbed symmetric observation matrix.
theorem perturbed_inverse_entries
    (η : ℝ)
    (hη : 0 ≤ η) :
    let a : ℝ := -(2/3) - 2*η
    let b : ℝ := 1/6 - 2*η
    let p : ℝ := -(8+24*η)/(5*(1+8*η))
    let q : ℝ := -(2-24*η)/(5*(1+8*η))
    p*a + q*b = 1 ∧
    p*b + q*a = 0 := by
  dsimp
  have hd : 0 < 1 + 8*η := by linarith
  have hden : 5*(1+8*η) ≠ 0 := by positivity
  constructor <;> field_simp [hden] <;> ring

-- The inverse infinity norm is its common absolute row sum.
theorem inverse_row_sum
    (η : ℝ)
    (hη : 0 ≤ η)
    (hu : η ≤ 1/12) :
    let p : ℝ := -(8+24*η)/(5*(1+8*η))
    let q : ℝ := -(2-24*η)/(5*(1+8*η))
    |p| + |q| = 2/(1+8*η) := by
  dsimp
  have hd : 0 < 1+8*η := by linarith
  have hden : 0 < 5*(1+8*η) := by positivity
  have hp : -(8+24*η)/(5*(1+8*η)) ≤ 0 :=
    div_nonpos_of_nonpos_of_nonneg
      (by linarith) (le_of_lt hden)
  have hq : -(2-24*η)/(5*(1+8*η)) ≤ 0 :=
    div_nonpos_of_nonpos_of_nonneg
      (by linarith) (le_of_lt hden)
  rw [abs_of_nonpos hp, abs_of_nonpos hq]
  field_simp [ne_of_gt hd] <;> ring

-- Both reconstructed rates satisfy the noisy observation equations.
theorem reconstructed_rate_equation
    (η : ℝ)
    (hη : 0 ≤ η) :
    (-(2/3)-2*η)*(2/(1+8*η)) +
      (1/6-2*η)*(2/(1+8*η)) = -1 := by
  have hd : 0 < 1+8*η := by linarith
  field_simp [ne_of_gt hd] <;> ring

-- The sufficient certificate margin is strictly positive.
theorem sharpness_positive_margin
    (η : ℝ)
    (hη : 0 ≤ η) :
    0 < 1 - 4*(2/(1+8*η))*η := by
  have hd : 0 < 1+8*η := by linarith
  have he :
      1 - 4*(2/(1+8*η))*η =
        1/(1+8*η) := by
    field_simp [ne_of_gt hd] <;> ring
  rw [he]
  positivity

-- The reconstruction error equals the certificate exactly.
theorem sharpness_equality
    (η : ℝ)
    (hη : 0 < η) :
    let C : ℝ := 2/(1+8*η)
    let s : ℝ := 2/(1+8*η)
    |2-s| = (4*C*η*s)/(1-4*C*η) := by
  dsimp
  have hd : 0 < 1+8*η := by linarith
  have hs :
      2 - 2/(1+8*η) =
        16*η/(1+8*η) := by
    field_simp [ne_of_gt hd] <;> ring
  have hm :
      1 - 4*(2/(1+8*η))*η =
        1/(1+8*η) := by
    field_simp [ne_of_gt hd] <;> ring
  have hn : 0 ≤ 2-2/(1+8*η) := by
    rw [hs]
    positivity
  rw [abs_of_nonneg hn, hs, hm]
  field_simp [ne_of_gt hd] <;> ring

-- No smaller universal multiplicative constant can work
-- for this scalar equality family.
theorem no_smaller_constant
    (η c : ℝ)
    (hη : 0 < η)
    (hc : c < 1) :
    let C : ℝ := 2/(1+8*η)
    let s : ℝ := 2/(1+8*η)
    c*((4*C*η*s)/(1-4*C*η)) < |2-s| := by
  dsimp
  have he := sharpness_equality η hη
  dsimp at he
  have hp :
      0 < (4*(2/(1+8*η))*η*(2/(1+8*η))) /
        (1-4*(2/(1+8*η))*η) := by
    apply div_pos
    · positivity
    · exact sharpness_positive_margin η (le_of_lt hη)
  rw [he]
  calc
    c * _ < 1 * _ :=
      mul_lt_mul_of_pos_right hc hp
    _ = _ := one_mul _

#print axioms three_state_passage_equations
#print axioms perturbed_inverse_entries
#print axioms inverse_row_sum
#print axioms reconstructed_rate_equation
#print axioms sharpness_positive_margin
#print axioms sharpness_equality
#print axioms no_smaller_constant

end SpiderwebSharpness
