import URF.Spiderweb.HittingNormalization

namespace Spiderweb

noncomputable def networkGenerator
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f : V → ℝ)
    (x : V) : ℝ :=
  ∑ z, q x z * (f z - f x)

theorem generator_affine_sum
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (U : Finset V)
    (a : V → ℝ)
    (m : V → V → ℝ)
    (c : ℝ)
    (x : V) :
    networkGenerator q
      (fun y => c + ∑ j ∈ U, a j * m j y) x =
    ∑ j ∈ U, a j * networkGenerator q (m j) x := by
  classical
  unfold networkGenerator
  calc
    _ = ∑ z, ∑ j ∈ U,
          a j * (q x z * (m j z - m j x)) := by
      apply Finset.sum_congr rfl
      intro z _
      calc
        _ = q x z *
            ((∑ j ∈ U, a j * m j z) -
              ∑ j ∈ U, a j * m j x) := by ring
        _ = q x z *
            (∑ j ∈ U,
              (a j * m j z - a j * m j x)) := by
              rw [Finset.sum_sub_distrib]
        _ = ∑ j ∈ U,
              q x z *
                (a j * m j z - a j * m j x) := by
              rw [Finset.mul_sum]
        _ = _ := by
              apply Finset.sum_congr rfl
              intro j _
              ring
    _ = ∑ j ∈ U, ∑ z,
          a j * (q x z * (m j z - m j x)) := by
      rw [Finset.sum_comm]
    _ = _ := by
      apply Finset.sum_congr rfl
      intro j _
      rw [Finset.mul_sum]

theorem passage_diagonal_generator_nonnegative
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (m : V → ℝ)
    (j : V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hm : ∀ x, 0 ≤ m x)
    (hj : m j = 0) :
    0 ≤ networkGenerator q m j := by
  unfold networkGenerator
  apply Finset.sum_nonneg
  intro z _
  rw [hj, sub_zero]
  exact mul_nonneg (hq j z) (hm z)

theorem bordered_kernel_trivial
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (a : V → ℝ)
    (m : V → V → ℝ)
    (c : ℝ)
    (hU : U.Nonempty)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (ha : (∑ j ∈ U, a j) = 0)
    (hb : ∀ x ∈ U,
      c + ∑ j ∈ U, a j * m j x = 0) :
    (∀ j ∈ U, a j = 0) ∧ c = 0 := by
  classical
  let f : V → ℝ :=
    fun x => c + ∑ j ∈ U, a j * m j x

  have hfboundary :
      ∀ x ∈ (U : Set V), f x = 0 := by
    intro x hx
    exact hb x hx

  have hfharm :
      ∀ x ∉ (U : Set V),
        ∑ z, q x z * (f z - f x) = 0 := by
    intro x hx
    change x ∉ U at hx
    change networkGenerator q f x = 0
    change networkGenerator q
      (fun y => c + ∑ j ∈ U, a j * m j y) x = 0
    rw [generator_affine_sum]
    calc
      _ = ∑ j ∈ U, a j * (-1) := by
        apply Finset.sum_congr rfl
        intro j hj
        rw [hmgen j hj]
        intro he
        exact hx (he.symm ▸ hj)
      _ = (∑ j ∈ U, a j) * (-1) := by
        rw [Finset.sum_mul]
      _ = 0 := by rw [ha, zero_mul]

  have hfzero : f = 0 :=
    harmonic_zero q f (U : Set V)
      hq hfboundary hfharm hr

  have hgenzero :
      ∀ x, networkGenerator q f x = 0 := by
    intro x
    rw [hfzero]
    simp [networkGenerator]

  have hazero : ∀ j ∈ U, a j = 0 := by
    intro j hj

    have hdiag :
        0 ≤ networkGenerator q (m j) j :=
      passage_diagonal_generator_nonnegative
        q (m j) j hq (hmpos j hj) (hm0 j hj)

    have hsum :
        (∑ k ∈ U,
          a k * networkGenerator q (m k) j) = 0 := by
      have h := hgenzero j
      change networkGenerator q
        (fun y => c + ∑ k ∈ U, a k * m k y) j = 0 at h
      rw [generator_affine_sum] at h
      exact h

    have hsingle :
        (∑ k ∈ U,
          a k * (networkGenerator q (m k) j + 1)) =
        a j * (networkGenerator q (m j) j + 1) := by
      apply Finset.sum_eq_single j
      · intro k hk hkj
        rw [hmgen k hk j (Ne.symm hkj)]
        ring
      · intro hnot
        exact (hnot hj).elim

    have hsumzero :
        (∑ k ∈ U,
          a k * (networkGenerator q (m k) j + 1)) = 0 := by
      calc
        _ = ∑ k ∈ U,
              (a k * networkGenerator q (m k) j + a k) := by
          apply Finset.sum_congr rfl
          intro k _
          ring
        _ = (∑ k ∈ U,
              a k * networkGenerator q (m k) j) +
              ∑ k ∈ U, a k := by
          rw [Finset.sum_add_distrib]
        _ = 0 := by rw [hsum, ha, add_zero]

    have hp :
        a j * (networkGenerator q (m j) j + 1) = 0 :=
      hsingle.symm.trans hsumzero

    have hn :
        networkGenerator q (m j) j + 1 ≠ 0 := by
      linarith

    exact (mul_eq_zero.mp hp).resolve_right hn

  refine ⟨hazero, ?_⟩
  obtain ⟨j, hj⟩ := hU
  have hz :
      (∑ k ∈ U, a k * m k j) = 0 := by
    apply Finset.sum_eq_zero
    intro k hk
    rw [hazero k hk, zero_mul]
  have hc := hb j hj
  rw [hz, add_zero] at hc
  exact hc

#print axioms generator_affine_sum
#print axioms passage_diagonal_generator_nonnegative
#print axioms bordered_kernel_trivial

end Spiderweb
