import URF.Spiderweb.Stability.LeftInverseStability

namespace SpiderwebStability

theorem passage_difference_sum_bound
    {K : Type*} [Fintype K]
    (m mh v : K → ℝ)
    (a ah η M : ℝ)
    (hη : 0 ≤ η)
    (hM : 0 ≤ M)
    (hm : ∀ k, ‖mh k - m k‖ ≤ η)
    (ha : ‖ah - a‖ ≤ η)
    (hv : ∀ k, ‖v k‖ ≤ M) :
    ‖∑ k : K,
      ((mh k - ah) - (m k - a)) * v k‖
      ≤ 2 * (Fintype.card K : ℝ) * η * M := by
  classical
  have hentry (k : K) :
      ‖(mh k - ah) - (m k - a)‖ ≤ 2 * η := by
    have he :
        (mh k - ah) - (m k - a) =
          (mh k - m k) - (ah - a) := by ring
    rw [he]
    calc
      ‖(mh k - m k) - (ah - a)‖
          ≤ ‖mh k - m k‖ + ‖ah - a‖ :=
        norm_sub_le _ _
      _ ≤ η + η := add_le_add (hm k) ha
      _ = 2 * η := by ring
  have hterm (k : K) :
      ‖((mh k - ah) - (m k - a)) * v k‖
        ≤ (2 * η) * M := by
    rw [norm_mul]
    exact mul_le_mul
      (hentry k) (hv k)
      (norm_nonneg _)
      (by positivity)
  calc
    ‖∑ k : K,
        ((mh k - ah) - (m k - a)) * v k‖
        ≤ ∑ k : K,
          ‖((mh k - ah) - (m k - a)) * v k‖ :=
      norm_sum_le _ _
    _ ≤ ∑ _k : K, (2 * η) * M := by
      exact Finset.sum_le_sum (fun k _ => hterm k)
    _ = 2 * (Fintype.card K : ℝ) * η * M := by
      simp
      <;> ring

#print axioms passage_difference_sum_bound

end SpiderwebStability
