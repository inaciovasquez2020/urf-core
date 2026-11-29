import Mathlib.Algebra.Group.Action.Pi
import Mathlib.GroupTheory.GroupAction.Quotient
import Mathlib.GroupTheory.GroupAction.ConjAct
import Mathlib.GroupTheory.Perm.Fin
import Mathlib.Tactic

open scoped BigOperators

namespace URF.Holonomy

/-- Fixing a tuple in the diagonal action is equivalent to fixing each entry. -/
theorem fixedTuple_card
    {G X : Type*} [Group G] [MulAction G X] (g : G) (k : ℕ)
    [Fintype ↥(MulAction.fixedBy X g)]
    [Fintype ↥(MulAction.fixedBy (Fin k → X) g)] :
    Fintype.card ↥(MulAction.fixedBy (Fin k → X) g) =
      (Fintype.card ↥(MulAction.fixedBy X g)) ^ k := by
  let e : ↥(MulAction.fixedBy (Fin k → X) g) ≃ (Fin k → ↥(MulAction.fixedBy X g)) :=
    { toFun := fun x i => ⟨x.val i, congrFun x.property i⟩
      invFun := fun x => ⟨fun i => (x i).val, funext fun i => (x i).property⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }
  rw [Fintype.card_congr e, Fintype.card_fun, Fintype.card_fin]

abbrev S3 := Equiv.Perm (Fin 3)

def s3Elements : Fin 6 → S3 :=
  ![1, Equiv.swap 0 1, Equiv.swap 0 2, Equiv.swap 1 2,
     Equiv.swap 0 1 * Equiv.swap 1 2, Equiv.swap 1 2 * Equiv.swap 0 1]

theorem s3Elements_bijective : Function.Bijective s3Elements := by
  have hinj : Function.Injective s3Elements := by
    intro i j
    fin_cases i <;> fin_cases j <;> decide
  exact (Fintype.bijective_iff_injective_and_card s3Elements).2
    ⟨hinj, by norm_num [Fintype.card_perm, Nat.factorial]⟩

def s3FixedPoints (g : S3) : Finset S3 :=
  Finset.univ.filter fun x => g * x * g⁻¹ = x

/-- The fixed-point counts are ordered by identity, three transpositions,
    and the two oriented three-cycles. -/
theorem s3FixedPoints_table (i : Fin 6) :
    (s3FixedPoints (s3Elements i)).card = ![6, 2, 2, 2, 3, 3] i := by
  fin_cases i <;> decide

/-- Number of simultaneous conjugacy orbits of length-k actual S3 tuples. -/
theorem s3SimultaneousConjugation_orbit_count (k : ℕ) :
    Nat.card (MulAction.orbitRel.Quotient (ConjAct S3) (Fin k → S3)) =
      (6^k + 3 * 2^k + 2 * 3^k) / 6 := by
  classical
  let Q := MulAction.orbitRel.Quotient (ConjAct S3) (Fin k → S3)
  letI : Fintype Q := Fintype.ofFinite Q
  letI (g : ConjAct S3) : Fintype ↥(MulAction.fixedBy S3 g) := Fintype.ofFinite _
  letI (g : ConjAct S3) : Fintype ↥(MulAction.fixedBy (Fin k → S3) g) :=
    Fintype.ofFinite _
  let enum : Fin 6 ≃ ConjAct S3 :=
    (Equiv.ofBijective s3Elements s3Elements_bijective).trans ConjAct.toConjAct.toEquiv
  have hg (g : ConjAct S3) :
      Fintype.card ↥(MulAction.fixedBy S3 g) =
        (s3FixedPoints (ConjAct.ofConjAct g)).card := by
    let e : ↥(MulAction.fixedBy S3 g) ≃ ↥(s3FixedPoints (ConjAct.ofConjAct g)) :=
      Equiv.subtypeEquivRight fun x => by simp [s3FixedPoints, ConjAct.smul_def]
    rw [Fintype.card_congr e, Fintype.card_coe]
  have he (i : Fin 6) :
      Fintype.card ↥(MulAction.fixedBy (Fin k → S3) (enum i)) =
        (![6, 2, 2, 2, 3, 3] i : ℕ)^k := by
    rw [fixedTuple_card, hg]
    change ((s3FixedPoints (s3Elements i)).card)^k = _
    rw [s3FixedPoints_table]
  have hsum : (∑ g : ConjAct S3, Fintype.card ↥(MulAction.fixedBy (Fin k → S3) g)) =
      6^k + 3 * 2^k + 2 * 3^k := by
    calc
      _ = ∑ i : Fin 6, (![6, 2, 2, 2, 3, 3] i : ℕ)^k :=
        (Fintype.sum_equiv enum _ _ (fun i => (he i).symm)).symm
      _ = _ := by
        simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, Matrix.cons_val_zero,
          Matrix.cons_val_succ, add_zero]
        ring
  have hcard : Fintype.card (ConjAct S3) = 6 := by
    norm_num [Fintype.card_perm, Nat.factorial]
  have hb := MulAction.sum_card_fixedBy_eq_card_orbits_mul_card_group
    (ConjAct S3) (Fin k → S3)
  change _ = Fintype.card Q * Fintype.card (ConjAct S3) at hb
  rw [hsum, hcard] at hb
  change Nat.card Q = _
  rw [Nat.card_eq_fintype_card]
  omega

#print axioms s3SimultaneousConjugation_orbit_count

#print axioms s3Elements_bijective
#print axioms s3FixedPoints_table

#print axioms fixedTuple_card

end URF.Holonomy
