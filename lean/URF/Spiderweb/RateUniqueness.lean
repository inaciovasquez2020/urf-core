import URF.Spiderweb.RawRank

namespace Spiderweb

noncomputable def rateObservationOperator
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ) :
    (↥S → ℝ) →ₗ[ℝ] (↥U → ℝ) where
  toFun r j :=
    ∑ k : ↥S, r k *
      (m j.val k.val - m j.val i)
  map_add' := by
    intro r s
    funext j
    change
      (∑ k : ↥S, (r k + s k) *
        (m j.val k.val - m j.val i)) =
      (∑ k : ↥S, r k *
        (m j.val k.val - m j.val i)) +
      (∑ k : ↥S, s k *
        (m j.val k.val - m j.val i))
    simp_rw [add_mul, Finset.sum_add_distrib]
  map_smul' := by
    intro c r
    funext j
    change
      (∑ k : ↥S, (c * r k) *
        (m j.val k.val - m j.val i)) =
      c * (∑ k : ↥S, r k *
        (m j.val k.val - m j.val i))
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k _
    ring

theorem actual_rates_satisfy_observations
    {V : Type*} [Fintype V] [DecidableEq V]
    (q : V → V → ℝ)
    (U S : Finset V)
    (i : V)
    (m : V → V → ℝ)
    (hi : i ∉ U)
    (hs : ∀ k, k ∉ S → k ≠ i → q i k = 0)
    (hm : ∀ j ∈ U, ∀ x ≠ j,
      networkGenerator q (m j) x = -1) :
    rateObservationOperator U S i m
      (fun k => q i k.val) =
      (fun _ => -1) := by
  funext j
  change
    (∑ k : ↥S, q i k.val *
      (m j.val k.val - m j.val i)) = -1
  rw [supported_generator_sum q S i (m j.val) hs]
  apply hm j.val j.property i
  intro he
  exact hi (he.symm ▸ j.property)

theorem injective_observation_unique
    {X Y : Type*}
    [AddCommGroup X] [Module ℝ X]
    [AddCommGroup Y] [Module ℝ Y]
    (A : X →ₗ[ℝ] Y)
    (ha : Function.Injective A)
    (r s : X)
    (he : A r = A s) :
    r = s :=
  ha he

theorem kernel_perturbation_preserves_data
    {X Y : Type*}
    [AddCommGroup X] [Module ℝ X]
    [AddCommGroup Y] [Module ℝ Y]
    (A : X →ₗ[ℝ] Y)
    (r v : X)
    (c : ℝ)
    (hv : A v = 0) :
    A (r + c • v) = A r := by
  rw [map_add, map_smul, hv, smul_zero, add_zero]

theorem nonzero_kernel_perturbation_distinct
    {K : Type*}
    (r v : K → ℝ)
    (c : ℝ)
    (hc : c ≠ 0)
    (hv : v ≠ 0) :
    r + c • v ≠ r := by
  intro he
  apply hv
  funext k
  have hk := congrFun he k
  change r k + c * v k = r k at hk
  have hz : c * v k = 0 := by linarith
  exact (mul_eq_zero.mp hz).resolve_left hc

theorem positive_perturbation_exists
    {K : Type*} [Fintype K]
    (r v : K → ℝ)
    (hr : ∀ k, 0 < r k) :
    ∃ c : ℝ, 0 < c ∧
      ∀ k, 0 < r k + c * v k := by
  classical
  let B : ℝ := ∑ k : K, |v k| / r k
  have hB : 0 ≤ B := by
    apply Finset.sum_nonneg
    intro k _
    exact div_nonneg (abs_nonneg _) (le_of_lt (hr k))
  have hd : 0 < 1 + B := by linarith
  refine ⟨1 / (1 + B), div_pos one_pos hd, ?_⟩
  intro k
  have hb : |v k| / r k ≤ B := by
    unfold B
    exact Finset.single_le_sum
      (fun j _ =>
        div_nonneg (abs_nonneg _) (le_of_lt (hr j)))
      (Finset.mem_univ k)
  have hmul : |v k| ≤ B * r k :=
    (div_le_iff₀ (hr k)).mp hb
  have hneg : -v k ≤ |v k| := neg_le_abs _
  have hstrict : -v k < r k * (1 + B) := by
    nlinarith [hr k]
  have hdiv : (-v k) / (1 + B) < r k :=
    (div_lt_iff₀ hd).mpr hstrict
  have hrewrite :
      (-v k) / (1 + B) =
        -(1 / (1 + B) * v k) := by
    rw [div_eq_mul_inv, div_eq_mul_inv]
    ring
  rw [hrewrite] at hdiv
  linarith

theorem positive_kernel_nonuniqueness
    {K Y : Type*} [Fintype K]
    [AddCommGroup Y] [Module ℝ Y]
    (A : (K → ℝ) →ₗ[ℝ] Y)
    (r v : K → ℝ)
    (hr : ∀ k, 0 < r k)
    (hv : v ≠ 0)
    (hk : A v = 0) :
    ∃ s : K → ℝ,
      (∀ k, 0 < s k) ∧
      s ≠ r ∧ A s = A r := by
  obtain ⟨c, hc, hp⟩ :=
    positive_perturbation_exists r v hr
  refine ⟨r + c • v, ?_, ?_, ?_⟩
  · intro k
    exact hp k
  · exact nonzero_kernel_perturbation_distinct
      r v c (ne_of_gt hc) hv
  · exact kernel_perturbation_preserves_data
      A r v c hk

theorem positive_reconstruction_iff_injective
    {K Y : Type*} [Fintype K]
    [AddCommGroup Y] [Module ℝ Y]
    (A : (K → ℝ) →ₗ[ℝ] Y)
    (r : K → ℝ)
    (hr : ∀ k, 0 < r k) :
    (∀ s : K → ℝ,
      (∀ k, 0 < s k) → A s = A r → s = r) ↔
      Function.Injective A := by
  classical
  constructor
  · intro hu
    intro x y he
    by_contra hne
    have hv : x - y ≠ 0 := by
      intro hz
      exact hne (sub_eq_zero.mp hz)
    have hk : A (x - y) = 0 := by
      rw [map_sub, he, sub_self]
    obtain ⟨s, hs, hsr, hdata⟩ :=
      positive_kernel_nonuniqueness
        A r (x - y) hr hv hk
    exact hsr (hu s hs hdata)
  · intro hi s _ he
    exact hi he

#print axioms actual_rates_satisfy_observations
#print axioms injective_observation_unique
#print axioms kernel_perturbation_preserves_data
#print axioms nonzero_kernel_perturbation_distinct
#print axioms positive_perturbation_exists
#print axioms positive_kernel_nonuniqueness
#print axioms positive_reconstruction_iff_injective

end Spiderweb
