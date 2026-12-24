import URF.Spiderweb.DirichletExistence

namespace Spiderweb

theorem passage_time_exists_unique
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∃! t : V → ℝ,
      (∀ x ∈ B, t x = 0) ∧
      (∀ x ∉ B,
        ∑ z, q x z * (t z - t x) = -1) := by
  exact dirichlet_exists_unique q B
    (fun _ => 0) (fun _ => -1) hq hr

theorem hitting_function_exists_unique
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (B : Set V)
    (u : V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∃! h : V → ℝ,
      (∀ x ∈ B, h x = if x = u then 1 else 0) ∧
      (∀ x ∉ B,
        ∑ z, q x z * (h z - h x) = 0) := by
  classical
  exact dirichlet_exists_unique q B
    (fun x => if x = u then 1 else 0)
    (fun _ => 0) hq hr

theorem first_passage_factorization
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (j : V)
    (m t : V → ℝ)
    (h : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hj : j ∈ U)
    (hm : ∀ x ≠ j,
      ∑ z, q x z * (m z - m x) = -1)
    (htb : ∀ x ∈ U, t x = 0)
    (hth : ∀ x ∉ U,
      ∑ z, q x z * (t z - t x) = -1)
    (hhb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hhh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    ∀ x, m x =
      t x + ∑ u ∈ U, h u x * m u := by
  classical
  let g : V → ℝ :=
    fun x => t x + ∑ u ∈ U, h u x * m u
  have hb : ∀ x ∈ (U : Set V), m x = g x := by
    intro x hx
    change x ∈ U at hx
    have hs : (∑ u ∈ U, h u x * m u) = m x := by
      calc
        (∑ u ∈ U, h u x * m u) =
            h x x * m x := by
          apply Finset.sum_eq_single x
          · intro u hu hux
            rw [hhb u hu x hx,
              if_neg (Ne.symm hux), zero_mul]
          · intro hnot
            exact (hnot hx).elim
        _ = m x := by
          rw [hhb x hx x hx, if_pos rfl, one_mul]
    change m x = t x + ∑ u ∈ U, h u x * m u
    rw [htb x hx, zero_add, hs]
  have hg : ∀ x ∉ (U : Set V),
      ∑ z, q x z * (g z - g x) = -1 := by
    intro x hx
    change x ∉ U at hx
    have hterm : ∀ z : V,
        q x z * (g z - g x) =
          q x z * (t z - t x) +
          ∑ u ∈ U,
            (q x z * (h u z - h u x)) * m u := by
      intro z
      dsimp [g]
      calc
        q x z *
            (t z + (∑ u ∈ U, h u z * m u) -
              (t x + ∑ u ∈ U, h u x * m u)) =
            q x z * (t z - t x) +
              q x z *
                ((∑ u ∈ U, h u z * m u) -
                  ∑ u ∈ U, h u x * m u) := by ring
        _ = q x z * (t z - t x) +
              q x z *
                (∑ u ∈ U,
                  (h u z * m u - h u x * m u)) := by
              rw [Finset.sum_sub_distrib]
        _ = q x z * (t z - t x) +
              ∑ u ∈ U,
                q x z *
                  (h u z * m u - h u x * m u) := by
              rw [Finset.mul_sum]
        _ = q x z * (t z - t x) +
              ∑ u ∈ U,
                (q x z * (h u z - h u x)) * m u := by
              congr 1
              apply Finset.sum_congr rfl
              intro u _
              ring
    calc
      (∑ z, q x z * (g z - g x)) =
          ∑ z, (q x z * (t z - t x) +
            ∑ u ∈ U,
              (q x z * (h u z - h u x)) * m u) := by
        apply Finset.sum_congr rfl
        intro z _
        exact hterm z
      _ = (∑ z, q x z * (t z - t x)) +
          ∑ z, ∑ u ∈ U,
            (q x z * (h u z - h u x)) * m u := by
        rw [Finset.sum_add_distrib]
      _ = -1 := by
        rw [hth x hx, Finset.sum_comm]
        have hz :
            (∑ u ∈ U, ∑ z,
              (q x z * (h u z - h u x)) * m u) = 0 := by
          apply Finset.sum_eq_zero
          intro u hu
          rw [← Finset.sum_mul, hhh u hu x hx, zero_mul]
        rw [hz, add_zero]
  have he : m = g :=
    dirichlet_unique q m g (U : Set V) hq hb
      (by
        intro x hx
        have hxj : x ≠ j := by
          intro heq
          subst x
          exact hx hj
        exact (hm x hxj).trans (hg x hx).symm)
      hr
  intro x
  exact congrFun he x

#print axioms passage_time_exists_unique
#print axioms hitting_function_exists_unique
#print axioms first_passage_factorization

end Spiderweb
