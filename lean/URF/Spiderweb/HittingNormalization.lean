import URF.Spiderweb.FirstPassage

namespace Spiderweb

theorem subharmonic_nonpositive
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f : V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hb : ∀ x ∈ B, f x ≤ 0)
    (hh : ∀ x ∉ B,
      0 ≤ ∑ z, q x z * (f z - f x))
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∀ x, f x ≤ 0 := by
  classical
  intro x
  obtain ⟨a, _, ha⟩ :=
    Finset.exists_max_image Finset.univ f
      (show (Finset.univ : Finset V).Nonempty
        from ⟨x, Finset.mem_univ x⟩)
  have hm : ∀ z, f z ≤ f a :=
    fun z => ha z (Finset.mem_univ z)
  suffices hfa : f a ≤ 0 from
    le_trans (hm x) hfa
  by_contra hn
  have hp : 0 < f a := lt_of_not_ge hn
  have propagate :
      ∀ v w, PositiveWalk q v w →
        f v = f a → f w = f a := by
    intro v w hw
    induction hw with
    | refl v =>
        exact fun h => h
    | @step v c w hedge _ ih =>
        intro hv
        have hvb : v ∉ B := by
          intro hmem
          have hle := hb v hmem
          linarith
        have hmax : ∀ z, f z ≤ f v := by
          intro z
          rw [hv]
          exact hm z
        have hsum :
            ∑ z, q v z * (f z - f v) = 0 := by
          apply le_antisymm
          · apply Finset.sum_nonpos
            intro z _
            exact mul_nonpos_of_nonneg_of_nonpos
              (hq v z)
              (sub_nonpos.mpr (hmax z))
          · exact hh v hvb
        have hc :=
          weighted_maximum_propagation
            q f v c (hq v) hmax hsum hedge
        exact ih (hc.trans hv)
  obtain ⟨b, hbmem, hw⟩ := hr a
  have he := propagate a b hw rfl
  have hle := hb b hbmem
  linarith

theorem passage_time_nonnegative
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (t : V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hb : ∀ x ∈ B, t x = 0)
    (hh : ∀ x ∉ B,
      ∑ z, q x z * (t z - t x) = -1)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∀ x, 0 ≤ t x := by
  have hn := subharmonic_nonpositive q
    (fun x => -t x) B hq
    (by
      intro x hx
      change -t x ≤ 0
      exact neg_nonpos.mpr (le_of_eq (hb x hx).symm))
    (by
      intro x hx
      change 0 ≤ ∑ z,
        q x z * (-t z - (-t x))
      have he :
          (∑ z, q x z * (-t z - (-t x))) =
            -(∑ z, q x z * (t z - t x)) := by
        calc
          _ = ∑ z, -(q x z * (t z - t x)) := by
            apply Finset.sum_congr rfl
            intro z _
            ring
          _ = _ := Finset.sum_neg_distrib
            (fun z : V => q x z * (t z - t x))
      rw [he, hh x hx]
      norm_num)
    hr
  intro x
  exact neg_nonpos.mp (hn x)

theorem harmonic_unit_interval
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f : V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hb : ∀ x ∈ B, 0 ≤ f x ∧ f x ≤ 1)
    (hh : ∀ x ∉ B,
      ∑ z, q x z * (f z - f x) = 0)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∀ x, 0 ≤ f x ∧ f x ≤ 1 := by
  have hlo := subharmonic_nonpositive q
    (fun x => -f x) B hq
    (fun x hx => neg_nonpos.mpr (hb x hx).1)
    (by
      intro x hx
      change 0 ≤ ∑ z,
        q x z * (-f z - (-f x))
      have he :
          (∑ z, q x z * (-f z - (-f x))) =
            -(∑ z, q x z * (f z - f x)) := by
        calc
          _ = ∑ z, -(q x z * (f z - f x)) := by
            apply Finset.sum_congr rfl
            intro z _
            ring
          _ = _ := Finset.sum_neg_distrib
            (fun z : V => q x z * (f z - f x))
      rw [he, hh x hx, neg_zero])
    hr
  have hhi := subharmonic_nonpositive q
    (fun x => f x - 1) B hq
    (fun x hx => sub_nonpos.mpr (hb x hx).2)
    (by
      intro x hx
      change 0 ≤ ∑ z,
        q x z * ((f z - 1) - (f x - 1))
      have he :
          (∑ z, q x z * ((f z - 1) - (f x - 1))) =
            ∑ z, q x z * (f z - f x) := by
        apply Finset.sum_congr rfl
        intro z _
        ring
      rw [he, hh x hx])
    hr
  intro x
  exact ⟨neg_nonpos.mp (hlo x),
    sub_nonpos.mp (hhi x)⟩

theorem hitting_function_unit_interval
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (h : V → ℝ)
    (B : Set V)
    (u : V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hb : ∀ x ∈ B,
      h x = if x = u then 1 else 0)
    (hh : ∀ x ∉ B,
      ∑ z, q x z * (h z - h x) = 0)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∀ x, 0 ≤ h x ∧ h x ≤ 1 := by
  apply harmonic_unit_interval q h B hq
  · intro x hx
    rw [hb x hx]
    split_ifs <;> norm_num
  · exact hh
  · exact hr

theorem hitting_partition_unity
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (h : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    ∀ x, (∑ u ∈ U, h u x) = 1 := by
  classical
  let f : V → ℝ := fun x => ∑ u ∈ U, h u x
  have hboundary :
      ∀ x ∈ (U : Set V), f x = 1 := by
    intro x hx
    change x ∈ U at hx
    change (∑ u ∈ U, h u x) = 1
    calc
      _ = h x x := by
        apply Finset.sum_eq_single x
        · intro u hu hux
          rw [hb u hu x hx, if_neg (Ne.symm hux)]
        · intro hnot
          exact (hnot hx).elim
      _ = 1 := by rw [hb x hx x hx, if_pos rfl]
  have hharm :
      ∀ x ∉ (U : Set V),
        ∑ z, q x z * (f z - f x) = 0 := by
    intro x hx
    change x ∉ U at hx
    calc
      (∑ z, q x z * (f z - f x)) =
          ∑ z, ∑ u ∈ U,
            q x z * (h u z - h u x) := by
        apply Finset.sum_congr rfl
        intro z _
        dsimp [f]
        rw [← Finset.sum_sub_distrib,
          Finset.mul_sum]
      _ = ∑ u ∈ U, ∑ z,
            q x z * (h u z - h u x) := by
        rw [Finset.sum_comm]
      _ = 0 := by
        apply Finset.sum_eq_zero
        intro u hu
        exact hh u hu x hx
  have he : f = fun _ => (1 : ℝ) :=
    dirichlet_unique q f (fun _ => 1)
      (U : Set V) hq hboundary
      (by
        intro x hx
        rw [hharm x hx]
        simp)
      hr
  intro x
  exact congrFun he x

#print axioms subharmonic_nonpositive
#print axioms passage_time_nonnegative
#print axioms harmonic_unit_interval
#print axioms hitting_function_unit_interval
#print axioms hitting_partition_unity

end Spiderweb
