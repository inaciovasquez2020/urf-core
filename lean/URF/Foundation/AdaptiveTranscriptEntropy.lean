import URF.Foundation.SharpCliqueEntropy

namespace URF.EntropyBridge
section Adaptive
variable {K V : Type*} [Field K] [AddCommGroup V] [Module K V]

/-- Newest observation first: the deterministic query sees exactly the prior history. -/
def adaptiveTranscript (query : List K → V) (x : Module.Dual K V) :
    ℕ → List K
  | 0 => []
  | n+1 => x (query (adaptiveTranscript query x n)) ::
      adaptiveTranscript query x n

theorem adaptive_transcript_eq_iff (query : List K → V)
    (x y : Module.Dual K V) (n : ℕ) :
    adaptiveTranscript query y n = adaptiveTranscript query x n ↔
      ∀ i < n, y (query (adaptiveTranscript query x i)) =
        x (query (adaptiveTranscript query x i)) := by
  induction n with
  | zero => simp [adaptiveTranscript]
  | succ n ih =>
    constructor
    · intro h i hi
      simp only [adaptiveTranscript, List.cons.injEq] at h
      have htail := h.2
      by_cases hlast : i = n
      · subst i
        simpa only [htail] using h.1
      · exact ih.mp htail i (by omega)
    · intro h
      have htail := ih.mpr (fun i hi => h i (by omega))
      simp only [adaptiveTranscript, List.cons.injEq]
      exact ⟨by rw [htail]; exact h n (Nat.lt_succ_self n), htail⟩

/-- Freeze the query vectors along an attainable reference transcript. -/
def adaptivePathObservation (query : List K → V)
    (x : Module.Dual K V) (n : ℕ) : Module.Dual K V →ₗ[K] (Fin n → K) where
  toFun := fun y i => y (query (adaptiveTranscript query x i.val))
  map_add' := by intros; rfl
  map_smul' := by intros; rfl

theorem adaptive_transcript_fiber_eq (query : List K → V)
    (x y : Module.Dual K V) (n : ℕ) :
    adaptiveTranscript query y n = adaptiveTranscript query x n ↔
      adaptivePathObservation query x n y = adaptivePathObservation query x n x := by
  rw [adaptive_transcript_eq_iff]
  constructor
  · intro h
    funext i
    exact h i.val i.isLt
  · intro h i hi
    exact congrFun h ⟨i,hi⟩

theorem adaptive_uniform_fiber_entropy
    [Fintype (Module.Dual K V)]
    (query : List K → V) (x : Module.Dual K V) (n : ℕ)
    [Fintype (LinearMap.ker (adaptivePathObservation query x n))]
    (hpos : 0 < observedMass (uniformFiniteProbability (Module.Dual K V)).mass
      (fun y => adaptiveTranscript query y n) (adaptiveTranscript query x n)) :
    finiteEntropy (conditionalMass (uniformFiniteProbability (Module.Dual K V)).mass
      (fun y => adaptiveTranscript query y n) (adaptiveTranscript query x n)) =
      Real.log (Fintype.card (LinearMap.ker (adaptivePathObservation query x n))) := by
  classical
  let f := adaptivePathObservation query x n
  let p := uniformFiniteProbability (Module.Dual K V)
  let hist := fun y : Module.Dual K V => adaptiveTranscript query y n
  have hf (y : Module.Dual K V) : hist y = hist x ↔ f y = f x :=
    adaptive_transcript_fiber_eq query x y n
  have hm : observedMass p.mass hist (hist x) = observedMass p.mass f (f x) := by
    unfold observedMass
    apply Finset.sum_congr rfl
    intro y _
    rw [hf y]
  have hd : conditionalMass p.mass hist (hist x) =
      conditionalMass p.mass f (f x) := by
    funext y
    simp only [conditionalMass, hf y, hm]
    by_cases heq : f y = f x <;> simp [heq]
  change finiteEntropy (conditionalMass p.mass hist (hist x)) = _
  rw [hd]
  exact uniform_fiber_entropy_exact_candidate f (f x) x rfl (hm ▸ hpos)

theorem adaptive_uniform_fiber_entropy_finrank
    [Fintype K] [Fintype (Module.Dual K V)]
    (query : List K → V) (x : Module.Dual K V) (n : ℕ)
    [Fintype (LinearMap.ker (adaptivePathObservation query x n))]
    (hpos : 0 < observedMass (uniformFiniteProbability (Module.Dual K V)).mass
      (fun y => adaptiveTranscript query y n) (adaptiveTranscript query x n)) :
    finiteEntropy (conditionalMass (uniformFiniteProbability (Module.Dual K V)).mass
      (fun y => adaptiveTranscript query y n) (adaptiveTranscript query x n)) =
      (Module.finrank K (LinearMap.ker (adaptivePathObservation query x n)) : ℝ) *
        Real.log (Fintype.card K) := by
  rw [adaptive_uniform_fiber_entropy query x n hpos,
    Module.card_eq_pow_finrank (K := K)
      (V := ↥(LinearMap.ker (adaptivePathObservation query x n))),
    Nat.cast_pow, Real.log_pow]

end Adaptive
end URF.EntropyBridge
