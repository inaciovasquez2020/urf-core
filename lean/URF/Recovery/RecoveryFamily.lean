import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

namespace URFRecovery

section RankDefect

variable {K V : Type*}
variable [Field K] [AddCommGroup V] [Module K V]
variable [FiniteDimensional K V]

theorem rank_defect_identity
    (A B U I : Submodule K V) :
    (Module.finrank K U : Int) +
      (Module.finrank K I : Int) -
      (Module.finrank K A : Int) -
      (Module.finrank K B : Int) =
    ((Module.finrank K U : Int) -
      (Module.finrank K (A ⊔ B : Submodule K V) : Int)) -
    ((Module.finrank K (A ⊓ B : Submodule K V) : Int) -
      (Module.finrank K I : Int)) := by
  have h := Submodule.finrank_sup_add_finrank_inf_eq A B
  omega

#print axioms rank_defect_identity

end RankDefect

section RankSubmodularity

variable {K V : Type*}
variable [Field K] [AddCommGroup V] [Module K V]
variable [FiniteDimensional K V]

theorem rank_submodular_iff
    (A B U I : Submodule K V) :
    (Module.finrank K U : Int) +
      (Module.finrank K I : Int) ≤
    (Module.finrank K A : Int) +
      (Module.finrank K B : Int) ↔
    (Module.finrank K U : Int) -
      (Module.finrank K (A ⊔ B : Submodule K V) : Int) ≤
    (Module.finrank K (A ⊓ B : Submodule K V) : Int) -
      (Module.finrank K I : Int) := by
  have h := rank_defect_identity A B U I
  omega

#print axioms rank_submodular_iff

end RankSubmodularity

section QuotientDimension

variable {K V : Type*}
variable [Field K] [AddCommGroup V] [Module K V]
variable [FiniteDimensional K V]

theorem quotient_dimension_difference
    (S : Submodule K V) :
    Module.finrank K (V ⧸ S) =
      Module.finrank K V - Module.finrank K S := by
  have h := Submodule.finrank_quotient_add_finrank S
  omega

#print axioms quotient_dimension_difference

end QuotientDimension

section NestedQuotient

variable {K V : Type*}
variable [Field K] [AddCommGroup V] [Module K V]
variable [FiniteDimensional K V]

def nestedSubmoduleEquiv
    (S T : Submodule K V) (h : S ≤ T) :
    S ≃ₗ[K] S.comap T.subtype where
  toFun x := ⟨⟨x.val, h x.property⟩, x.property⟩
  invFun x := ⟨x.val.val, x.property⟩
  left_inv x := by rfl
  right_inv x := by rfl
  map_add' x y := by rfl
  map_smul' c x := by rfl

theorem nested_quotient_dimension
    (S T : Submodule K V) (h : S ≤ T) :
    Module.finrank K (T ⧸ S.comap T.subtype) =
      Module.finrank K T - Module.finrank K S := by
  have he := (nestedSubmoduleEquiv S T h).finrank_eq
  rw [quotient_dimension_difference, ← he]

theorem quotient_submodular_iff
    (A B U I : Submodule K V)
    (hU : A ⊔ B ≤ U)
    (hI : I ≤ A ⊓ B) :
    Module.finrank K U + Module.finrank K I ≤
      Module.finrank K A + Module.finrank K B ↔
    Module.finrank K
      (U ⧸ (A ⊔ B : Submodule K V).comap U.subtype) ≤
    Module.finrank K
      ((A ⊓ B : Submodule K V) ⧸
        I.comap (A ⊓ B : Submodule K V).subtype) := by
  rw [nested_quotient_dimension _ _ hU,
      nested_quotient_dimension _ _ hI]
  have hu := Submodule.finrank_mono hU
  have hi := Submodule.finrank_mono hI
  have hd := Submodule.finrank_sup_add_finrank_inf_eq A B
  omega

#print axioms nestedSubmoduleEquiv
#print axioms nested_quotient_dimension
#print axioms quotient_submodular_iff

end NestedQuotient

section RecoveryFamily

variable {K V E : Type*}
variable [Field K] [AddCommGroup V] [Module K V]
variable [FiniteDimensional K V]

noncomputable def recoveryRank
    (R : Set E → Submodule K V) (S : Set E) : Nat :=
  Module.finrank K (R S)

noncomputable def interactionDefect
    (R : Set E → Submodule K V)
    (S T : Set E) : Nat :=
  Module.finrank K
    (R (S ∪ T) ⧸
      (R S ⊔ R T).comap (R (S ∪ T)).subtype)

noncomputable def overlapCorrection
    (R : Set E → Submodule K V)
    (S T : Set E) : Nat :=
  Module.finrank K
    ((R S ⊓ R T : Submodule K V) ⧸
      (R (S ∩ T)).comap
        (R S ⊓ R T : Submodule K V).subtype)

theorem recovery_pair_submodular_iff
    (R : Set E → Submodule K V)
    (hR : Monotone R)
    (S T : Set E) :
    recoveryRank R (S ∪ T) +
      recoveryRank R (S ∩ T) ≤
      recoveryRank R S + recoveryRank R T ↔
    interactionDefect R S T ≤
      overlapCorrection R S T := by
  have hU : R S ⊔ R T ≤ R (S ∪ T) :=
    sup_le
      (hR Set.subset_union_left)
      (hR Set.subset_union_right)
  have hI : R (S ∩ T) ≤ R S ⊓ R T :=
    le_inf
      (hR Set.inter_subset_left)
      (hR Set.inter_subset_right)
  exact quotient_submodular_iff
    (R S) (R T) (R (S ∪ T)) (R (S ∩ T)) hU hI

theorem recovery_submodular_iff
    (R : Set E → Submodule K V)
    (hR : Monotone R) :
    (∀ S T : Set E,
      recoveryRank R (S ∪ T) +
        recoveryRank R (S ∩ T) ≤
        recoveryRank R S + recoveryRank R T) ↔
    (∀ S T : Set E,
      interactionDefect R S T ≤
        overlapCorrection R S T) := by
  constructor
  · intro h S T
    exact (recovery_pair_submodular_iff R hR S T).mp
      (h S T)
  · intro h S T
    exact (recovery_pair_submodular_iff R hR S T).mpr
      (h S T)

theorem union_preserving_recovery_submodular
    (R : Set E → Submodule K V)
    (hR : Monotone R)
    (hUnion : ∀ S T : Set E,
      R (S ∪ T) = R S ⊔ R T)
    (S T : Set E) :
    recoveryRank R (S ∪ T) +
      recoveryRank R (S ∩ T) ≤
      recoveryRank R S + recoveryRank R T := by
  have hI : R (S ∩ T) ≤ R S ⊓ R T :=
    le_inf
      (hR Set.inter_subset_left)
      (hR Set.inter_subset_right)
  have hi := Submodule.finrank_mono hI
  have hd :=
    Submodule.finrank_sup_add_finrank_inf_eq (R S) (R T)
  unfold recoveryRank
  rw [hUnion S T]
  omega

#print axioms recoveryRank
#print axioms interactionDefect
#print axioms overlapCorrection
#print axioms recovery_pair_submodular_iff
#print axioms recovery_submodular_iff
#print axioms union_preserving_recovery_submodular

end RecoveryFamily

end URFRecovery
