import URF.Spiderweb.GlobalEquivalence
import URF.Spiderweb.RawRank
import Mathlib.LinearAlgebra.Matrix.Rank

namespace Spiderweb

noncomputable def observationMatrix
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ) :
    Matrix ↥S ↥U ℝ :=
  fun k j => m j.val k.val - m j.val i

theorem observable_matrix_representation
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ) :
    observableOperator U S i m =
      (observationMatrix U S i m).mulVecLin := by
  apply LinearMap.ext
  intro a
  funext k
  change
    (∑ j : ↥U, a j * (m j.val k.val - m j.val i)) =
    ∑ j : ↥U, (m j.val k.val - m j.val i) * a j
  apply Finset.sum_congr rfl
  intro j _
  exact mul_comm _ _

theorem rate_matrix_representation
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ) :
    rateObservationOperator U S i m =
      (Matrix.transpose
        (observationMatrix U S i m)).mulVecLin := by
  apply LinearMap.ext
  intro a
  funext j
  change
    (∑ k : ↥S, a k * (m j.val k.val - m j.val i)) =
    ∑ k : ↥S, (m j.val k.val - m j.val i) * a k
  apply Finset.sum_congr rfl
  intro k _
  exact mul_comm _ _

theorem observation_transpose_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ) :
    Module.finrank ℝ
      (LinearMap.range
        (rateObservationOperator U S i m)) =
    Module.finrank ℝ
      (LinearMap.range
        (observableOperator U S i m)) := by
  rw [rate_matrix_representation,
      observable_matrix_representation]
  exact Matrix.rank_transpose
    (observationMatrix U S i m)

theorem injective_iff_full_range_rank
    {X Y : Type*}
    [AddCommGroup X] [Module ℝ X]
    [AddCommGroup Y] [Module ℝ Y]
    [FiniteDimensional ℝ X]
    (A : X →ₗ[ℝ] Y) :
    Function.Injective A ↔
      Module.finrank ℝ (LinearMap.range A) =
        Module.finrank ℝ X := by
  have h := LinearMap.finrank_range_add_finrank_ker A
  constructor
  · intro hi
    have hk : LinearMap.ker A = ⊥ :=
      LinearMap.ker_eq_bot.mpr hi
    rw [hk, _root_.finrank_bot, add_zero] at h
    exact h
  · intro hr
    have hz :
        Module.finrank ℝ (LinearMap.ker A) = 0 := by
      omega
    exact LinearMap.ker_eq_bot.mp
      (Submodule.finrank_eq_zero.mp hz)

theorem rate_injective_iff_observable_full_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ) :
    Function.Injective
      (rateObservationOperator U S i m) ↔
    Module.finrank ℝ
      (LinearMap.range
        (observableOperator U S i m)) = S.card := by
  rw [injective_iff_full_range_rank,
      observation_transpose_rank]
  simp

theorem rate_injective_iff_hitting_full_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m h : V → V → ℝ)
    (t : V → ℝ)
    (hU : U.Nonempty)
    (hi : i ∉ U)
    (hq : ∀ x y, 0 ≤ q x y)
    (hr : ∀ x, ∃ b ∈ (U : Set V),
      PositiveWalk q x b)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hm0 : ∀ j ∈ U, m j j = 0)
    (hmpos : ∀ j ∈ U, ∀ x, 0 ≤ m j x)
    (hmgen : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1)
    (htb : ∀ x ∈ U, t x = 0)
    (hth : ∀ x ∉ U,
      ∑ z, q x z * (t z - t x) = -1)
    (hb : ∀ u ∈ U, ∀ x ∈ U,
      h u x = if x = u then 1 else 0)
    (hh : ∀ u ∈ U, ∀ x ∉ U,
      ∑ z, q x z * (h u z - h u x) = 0) :
    Function.Injective
      (rateObservationOperator U S i m) ↔
    Module.finrank ℝ
      (LinearMap.range
        (rawCoordinateOperator U S i h)) = S.card := by
  rw [rate_injective_iff_observable_full_rank]
  rw [raw_reconstruction_rank
    q U S i m h t hU hi hq hr hs
    hm0 hmpos hmgen htb hth hb hh]

theorem global_reconstruction_iff_full_rank
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (T : Finset V)
    (m : V → V → ℝ)
    (hq : ∀ x y, 0 ≤ q x y)
    (hd : ∀ x, q x x = 0)
    (hm : ∀ j ∈ T, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    (∀ p : V → V → ℝ,
      (∀ x y, 0 ≤ p x y) →
      (∀ x, p x x = 0) →
      (∀ x y, 0 < p x y ↔ 0 < q x y) →
      (∀ j ∈ T, ∀ x ≠ j,
        networkGenerator p (m j) x = -1) →
      p = q) ↔
    (∀ i,
      Module.finrank ℝ
        (LinearMap.range
          (observableOperator
            (T.erase i)
            (outgoingSupport q i) i m)) =
      (outgoingSupport q i).card) := by
  rw [global_reconstruction_iff q T m hq hd hm]
  constructor
  · intro hi i
    exact
      (rate_injective_iff_observable_full_rank
        (T.erase i) (outgoingSupport q i) i m).mp
        (hi i)
  · intro hi i
    exact
      (rate_injective_iff_observable_full_rank
        (T.erase i) (outgoingSupport q i) i m).mpr
        (hi i)

#print axioms observable_matrix_representation
#print axioms rate_matrix_representation
#print axioms observation_transpose_rank
#print axioms injective_iff_full_range_rank
#print axioms rate_injective_iff_observable_full_rank
#print axioms rate_injective_iff_hitting_full_rank
#print axioms global_reconstruction_iff_full_rank

end Spiderweb
