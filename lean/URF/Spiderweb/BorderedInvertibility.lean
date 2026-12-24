import URF.Spiderweb.BorderedKernel

namespace Spiderweb

noncomputable def borderedOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U : Finset V)
    (m : V → V → ℝ) :
    ((↥U → ℝ) × ℝ) →ₗ[ℝ] ((↥U → ℝ) × ℝ) where
  toFun p :=
    (fun x => p.2 + ∑ j : ↥U, p.1 j * m j.val x.val,
      ∑ j : ↥U, p.1 j)
  map_add' := by
    intro p r
    apply Prod.ext
    · funext x
      change
        p.2 + r.2 +
          (∑ j : ↥U,
            (p.1 j + r.1 j) * m j.val x.val) =
        (p.2 + ∑ j : ↥U, p.1 j * m j.val x.val) +
        (r.2 + ∑ j : ↥U, r.1 j * m j.val x.val)
      simp_rw [add_mul, Finset.sum_add_distrib]
      ring
    · change
        (∑ j : ↥U, (p.1 j + r.1 j)) =
          (∑ j : ↥U, p.1 j) +
          (∑ j : ↥U, r.1 j)
      rw [Finset.sum_add_distrib]
  map_smul' := by
    intro r p
    apply Prod.ext
    · funext x
      change
        r * p.2 +
          (∑ j : ↥U,
            (r * p.1 j) * m j.val x.val) =
        r * (p.2 +
          ∑ j : ↥U, p.1 j * m j.val x.val)
      simp_rw [mul_assoc]
      rw [mul_add, Finset.mul_sum]
    · change
        (∑ j : ↥U, r * p.1 j) =
          r * (∑ j : ↥U, p.1 j)
      rw [Finset.mul_sum]

theorem bordered_operator_injective
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (m : V → V → ℝ)
    (hU : U.Nonempty)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    Function.Injective (borderedOperator U m) := by
  classical
  let L := borderedOperator U m

  have hzero : ∀ p : (↥U → ℝ) × ℝ,
      L p = 0 → p = 0 := by
    intro p hp

    let a : V → ℝ :=
      fun j => if hj : j ∈ U then
        p.1 ⟨j, hj⟩ else 0

    have haeval : ∀ j : ↥U, a j.val = p.1 j := by
      intro j
      simp [a, j.property]

    have hsum :
        (∑ j ∈ U, a j) =
          ∑ j : ↥U, p.1 j := by
      calc
        _ = ∑ j : ↥U, a j.val := by
          rw [Finset.sum_coe_sort]
        _ = _ := by
          apply Finset.sum_congr rfl
          intro j _
          exact haeval j

    have hp2 := congrArg Prod.snd hp
    change (∑ j : ↥U, p.1 j) = 0 at hp2

    have ha : (∑ j ∈ U, a j) = 0 :=
      hsum.trans hp2

    have hb : ∀ x ∈ U,
        p.2 + ∑ j ∈ U, a j * m j x = 0 := by
      intro x hx

      have hpx :=
        congrFun (congrArg Prod.fst hp) (⟨x, hx⟩ : ↥U)

      change
        p.2 + ∑ j : ↥U, p.1 j * m j.val x = 0
        at hpx

      have he :
          (∑ j ∈ U, a j * m j x) =
            ∑ j : ↥U, p.1 j * m j.val x := by
        calc
          _ = ∑ j : ↥U, a j.val * m j.val x := by
            exact (Finset.sum_coe_sort U
              (fun j : V => a j * m j x)).symm
          _ = _ := by
            apply Finset.sum_congr rfl
            intro j _
            rw [haeval j]

      rw [he]
      exact hpx

    obtain ⟨hazero, hczero⟩ :=
      bordered_kernel_trivial
        q U a m p.2 hU hq hr
        hm0 hmpos hmgen ha hb

    apply Prod.ext
    · funext j
      change p.1 j = 0
      rw [← haeval j]
      exact hazero j.val j.property
    · exact hczero

  intro p r hpr
  have hz : L (p - r) = 0 := by
    rw [map_sub]
    change borderedOperator U m p =
      borderedOperator U m r at hpr
    exact sub_eq_zero.mpr hpr
  exact sub_eq_zero.mp (hzero (p - r) hz)

theorem bordered_operator_surjective
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (m : V → V → ℝ)
    (hU : U.Nonempty)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    Function.Surjective (borderedOperator U m) := by
  exact LinearMap.injective_iff_surjective.mp
    (bordered_operator_injective
      q U m hU hq hr hm0 hmpos hmgen)

theorem bordered_operator_bijective
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U : Finset V)
    (m : V → V → ℝ)
    (hU : U.Nonempty)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    Function.Bijective (borderedOperator U m) :=
  ⟨bordered_operator_injective
      q U m hU hq hr hm0 hmpos hmgen,
    bordered_operator_surjective
      q U m hU hq hr hm0 hmpos hmgen⟩

#print axioms bordered_operator_injective
#print axioms bordered_operator_surjective
#print axioms bordered_operator_bijective

end Spiderweb
