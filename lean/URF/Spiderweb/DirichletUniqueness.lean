import URF.Spiderweb.DirichletMaximum

namespace Spiderweb

theorem harmonic_nonpositive
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f : V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hb : ∀ x ∈ B, f x = 0)
    (hh : ∀ x ∉ B,
      ∑ z, q x z * (f z - f x) = 0)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    ∀ x, f x ≤ 0 := by
  classical
  intro x
  have hne : (Finset.univ : Finset V).Nonempty :=
    ⟨x, Finset.mem_univ x⟩
  obtain ⟨a, _, ha⟩ :=
    Finset.exists_max_image Finset.univ f hne
  have hm : ∀ z, f z ≤ f a :=
    fun z => ha z (Finset.mem_univ z)
  exact le_trans (hm x)
    (maximum_boundary_contradiction
      q f B hq hb hh hr a hm)

theorem harmonic_zero
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f : V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hb : ∀ x ∈ B, f x = 0)
    (hh : ∀ x ∉ B,
      ∑ z, q x z * (f z - f x) = 0)
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    f = 0 := by
  have hp := harmonic_nonpositive
    q f B hq hb hh hr
  have hnb : ∀ x ∈ B, (-f x) = 0 := by
    intro x hx
    rw [hb x hx, neg_zero]
  have hnh : ∀ x ∉ B,
      ∑ z, q x z * (-f z - (-f x)) = 0 := by
    intro x hx
    calc
      (∑ z, q x z * (-f z - (-f x))) =
          ∑ z, -(q x z * (f z - f x)) := by
        apply Finset.sum_congr rfl
        intro z _
        ring
      _ = -(∑ z, q x z * (f z - f x)) :=
        Finset.sum_neg_distrib
          (fun z : V => q x z * (f z - f x))
      _ = 0 := by rw [hh x hx, neg_zero]
  have hn := harmonic_nonpositive
    q (fun x => -f x) B hq hnb hnh hr
  funext x
  change f x = 0
  have h1 := hp x
  have h2 := hn x
  dsimp at h2
  linarith

theorem dirichlet_unique
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f g : V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hb : ∀ x ∈ B, f x = g x)
    (hh : ∀ x ∉ B,
      (∑ z, q x z * (f z - f x)) =
      (∑ z, q x z * (g z - g x)))
    (hr : ∀ x, ∃ b ∈ B, PositiveWalk q x b) :
    f = g := by
  have hz := harmonic_zero q
    (fun x => f x - g x) B hq
    (fun x hx => sub_eq_zero.mpr (hb x hx))
    (by
      intro x hx
      calc
        (∑ z, q x z *
          ((f z - g z) - (f x - g x))) =
          ∑ z, (q x z * (f z - f x) -
            q x z * (g z - g x)) := by
              apply Finset.sum_congr rfl
              intro z _
              ring
        _ = (∑ z, q x z * (f z - f x)) -
            (∑ z, q x z * (g z - g x)) :=
              Finset.sum_sub_distrib
                (fun z : V => q x z * (f z - f x))
                (fun z : V => q x z * (g z - g x))
        _ = 0 := sub_eq_zero.mpr (hh x hx))
    hr
  funext x
  have h := congrFun hz x
  change f x - g x = 0 at h
  exact sub_eq_zero.mp h

#print axioms harmonic_nonpositive
#print axioms harmonic_zero
#print axioms dirichlet_unique

end Spiderweb
