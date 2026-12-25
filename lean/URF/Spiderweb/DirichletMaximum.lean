import Mathlib

namespace Spiderweb

theorem weighted_maximum_propagation
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f : V → ℝ)
    (x y : V)
    (hq : ∀ z, 0 ≤ q x z)
    (hmax : ∀ z, f z ≤ f x)
    (hharm :
      ∑ z, q x z * (f z - f x) = 0)
    (hedge : 0 < q x y) :
    f y = f x := by
  classical
  have hn : ∀ z : V,
      q x z * (f z - f x) ≤ 0 := by
    intro z
    exact mul_nonpos_of_nonneg_of_nonpos
      (hq z) (sub_nonpos.mpr (hmax z))
  have hs :
      -(q x y * (f y - f x)) ≤
        ∑ z : V, -(q x z * (f z - f x)) :=
    Finset.single_le_sum
      (fun z _ => neg_nonneg.mpr (hn z))
      (Finset.mem_univ y)
  rw [Finset.sum_neg_distrib, hharm, neg_zero] at hs
  have hy :
      0 ≤ q x y * (f y - f x) :=
    neg_nonpos.mp hs
  have hzero :
      q x y * (f y - f x) = 0 :=
    le_antisymm (hn y) hy
  rcases mul_eq_zero.mp hzero with h | h
  · exact (ne_of_gt hedge h).elim
  · exact sub_eq_zero.mp h

inductive PositiveWalk {V : Type*}
    (q : V → V → ℝ) : V → V → Prop
  | refl (x : V) : PositiveWalk q x x
  | step {x y z : V} :
      0 < q x y →
      PositiveWalk q y z →
      PositiveWalk q x z

theorem maximum_boundary_contradiction
    {V : Type*} [Fintype V]
    (q : V → V → ℝ)
    (f : V → ℝ)
    (B : Set V)
    (hq : ∀ x y, 0 ≤ q x y)
    (hboundary : ∀ x ∈ B, f x = 0)
    (hharm : ∀ x ∉ B,
      ∑ z, q x z * (f z - f x) = 0)
    (hreach : ∀ x, ∃ b ∈ B, PositiveWalk q x b)
    (x : V)
    (hmax : ∀ z, f z ≤ f x) :
    f x ≤ 0 := by
  by_contra hn
  have hp : 0 < f x := lt_of_not_ge hn
  have propagate :
      ∀ a b, PositiveWalk q a b →
        f a = f x → f b = f x := by
    intro a b hw
    induction hw with
    | refl a =>
        exact fun h => h
    | @step a c b hedge _ ih =>
        intro ha
        have hab : a ∉ B := by
          intro hm
          have hz := hboundary a hm
          linarith
        have hc : f c = f a :=
          weighted_maximum_propagation q f a c
            (hq a)
            (fun z => by rw [ha]; exact hmax z)
            (hharm a hab)
            hedge
        exact ih (hc.trans ha)
  obtain ⟨b, hb, hw⟩ := hreach x
  have he := propagate x b hw rfl
  have hz := hboundary b hb
  linarith

#print axioms weighted_maximum_propagation
#print axioms maximum_boundary_contradiction

end Spiderweb
