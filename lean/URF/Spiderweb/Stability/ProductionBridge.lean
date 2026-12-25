import URF.Spiderweb.Stability.MeasurementBound
import URF.Spiderweb.RateUniqueness

namespace SpiderwebStability

open Spiderweb

theorem rate_observation_perturbation_bound
    {V : Type*} [Fintype V] [DecidableEq V]
    (U S : Finset V)
    (i : V)
    (m mh : V → V → ℝ)
    (η : ℝ)
    (hη : 0 ≤ η)
    (hm : ∀ j ∈ U, ∀ k ∈ S,
      ‖mh j k - m j k‖ ≤ η)
    (hi : ∀ j ∈ U,
      ‖mh j i - m j i‖ ≤ η)
    (v : ↥S → ℝ) :
    ‖(rateObservationOperator U S i mh -
        rateObservationOperator U S i m) v‖
      ≤ 2 * (S.card : ℝ) * η * ‖v‖ := by
  classical
  apply (pi_norm_le_iff_of_nonneg (by positivity)).2
  intro j
  rw [LinearMap.sub_apply]
  change
    ‖(∑ k : ↥S, v k *
          (mh j.val k.val - mh j.val i)) -
      (∑ k : ↥S, v k *
          (m j.val k.val - m j.val i))‖
      ≤ 2 * (S.card : ℝ) * η * ‖v‖
  rw [← Finset.sum_sub_distrib]
  have he :
      (∑ k : ↥S,
        (v k * (mh j.val k.val - mh j.val i) -
         v k * (m j.val k.val - m j.val i))) =
      (∑ k : ↥S,
        ((mh j.val k.val - mh j.val i) -
         (m j.val k.val - m j.val i)) * v k) := by
    apply Finset.sum_congr rfl
    intro k _
    ring
  rw [he]
  have hb :=
    passage_difference_sum_bound
      (fun k : ↥S => m j.val k.val)
      (fun k : ↥S => mh j.val k.val)
      v
      (m j.val i)
      (mh j.val i)
      η ‖v‖ hη (norm_nonneg v)
      (fun k => hm j.val j.property k.val k.property)
      (hi j.val j.property)
      (fun k => norm_le_pi_norm v k)
  simpa only [Fintype.card_coe] using hb

#print axioms rate_observation_perturbation_bound

end SpiderwebStability
