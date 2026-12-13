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
-- Append to the pinned HolonomyOrbitCount.lean in isolated storage.
namespace URF.Holonomy.Reconstruction

open URF.Holonomy

def tag (x : S3) : Nat :=
  if x = 1 then 0 else if x * x = 1 then 1 else 2

def cj (g x : S3) : S3 := g * x * g⁻¹

-- Bounded finite premises, discharged using kernel reduction when compiled.
set_option maxHeartbeats 4000000 in
 theorem trans_index (a b : Fin 6) :
    tag (s3Elements a) = 1 →
    ∃ p q : Fin 6, ∀ g : Fin 6,
      cj (s3Elements g) (s3Elements a) = s3Elements b → g = p ∨ g = q := by
  fin_cases a <;> fin_cases b <;> decide

theorem trans_transporters (a b : S3) (ha : tag a = 1) :
    ∃ p q : S3, ∀ g : S3, cj g a = b → g = p ∨ g = q := by
  obtain ⟨i, rfl⟩ := s3Elements_bijective.surjective a
  obtain ⟨j, rfl⟩ := s3Elements_bijective.surjective b
  obtain ⟨p, q, hpq⟩ := trans_index i j ha
  refine ⟨s3Elements p, s3Elements q, ?_⟩
  intro g hg
  obtain ⟨k, rfl⟩ := s3Elements_bijective.surjective g
  rcases hpq k hg with hk | hk
  · exact Or.inl (congrArg s3Elements hk)
  · exact Or.inr (congrArg s3Elements hk)

set_option maxHeartbeats 4000000 in
 theorem cycle_index (a c : Fin 6) :
    ∀ g h : Fin 6,
      tag (s3Elements a) = 2 → tag (s3Elements c) ≠ 1 →
      cj (s3Elements g) (s3Elements a) = cj (s3Elements h) (s3Elements a) →
      cj (s3Elements g) (s3Elements c) = cj (s3Elements h) (s3Elements c) := by
  fin_cases a <;> fin_cases c <;> decide

theorem cycle_anchor (a c g h : S3) (ha : tag a = 2) (hc : tag c ≠ 1)
    (he : cj g a = cj h a) : cj g c = cj h c := by
  obtain ⟨i, rfl⟩ := s3Elements_bijective.surjective a
  obtain ⟨j, rfl⟩ := s3Elements_bijective.surjective c
  obtain ⟨p, rfl⟩ := s3Elements_bijective.surjective g
  obtain ⟨q, rfl⟩ := s3Elements_bijective.surjective h
  exact cycle_index i j p q ha hc he

theorem only_identity (x : S3) (h1 : tag x ≠ 1) (h2 : tag x ≠ 2) : x = 1 := by
  obtain ⟨i, rfl⟩ := s3Elements_bijective.surjective x
  have h : ∀ i : Fin 6, tag (s3Elements i) ≠ 1 →
      tag (s3Elements i) ≠ 2 → s3Elements i = 1 := by
    intro i
    fin_cases i <;> decide
  exact h i h1 h2

/-- Arbitrary-index transporter Helly theorem. Repeated indices are allowed. -/
theorem three_local_to_global {I : Type*} (x y : I → S3)
    (h : ∀ i j k : I, ∃ g : S3,
      cj g (x i) = y i ∧ cj g (x j) = y j ∧ cj g (x k) = y k) :
    ∃ g : S3, ∀ i : I, cj g (x i) = y i := by
  classical
  by_cases ht : ∃ i : I, tag (x i) = 1
  · obtain ⟨i, hi⟩ := ht
    obtain ⟨p, q, hpq⟩ := trans_transporters (x i) (y i) hi
    by_cases hp : ∀ j : I, cj p (x j) = y j
    · exact ⟨p, hp⟩
    · push_neg at hp
      obtain ⟨j, hj⟩ := hp
      by_cases hq : ∀ k : I, cj q (x k) = y k
      · exact ⟨q, hq⟩
      · push_neg at hq
        obtain ⟨k, hk⟩ := hq
        obtain ⟨g, hgi, hgj, hgk⟩ := h i j k
        rcases hpq g hgi with he | he
        · exact (hj (by simpa only [he] using hgj)).elim
        · exact (hk (by simpa only [he] using hgk)).elim
  · by_cases hc : ∃ i : I, tag (x i) = 2
    · obtain ⟨i, hi⟩ := hc
      obtain ⟨g, hgi, _, _⟩ := h i i i
      refine ⟨g, ?_⟩
      intro j
      obtain ⟨u, hui, huj, _⟩ := h i j j
      have hj : tag (x j) ≠ 1 := fun he => ht ⟨j, he⟩
      exact (cycle_anchor (x i) (x j) g u hi hj (hgi.trans hui.symm)).trans huj
    · refine ⟨1, ?_⟩
      intro j
      have hx : x j = 1 := only_identity (x j)
        (fun he => ht ⟨j, he⟩) (fun he => hc ⟨j, he⟩)
      obtain ⟨g, hgj, _, _⟩ := h j j j
      simpa [cj, hx] using hgj

-- The finite comparison is split by the three fixed source indices.
-- This declaration is the highest-cost compiler obligation in this candidate.
set_option maxHeartbeats 12000000 in
set_option maxRecDepth 10000 in
 theorem triple_index (a b c : Fin 6) :
    ∀ d e f : Fin 6,
      tag (s3Elements a) = tag (s3Elements d) →
      tag (s3Elements b) = tag (s3Elements e) →
      tag (s3Elements c) = tag (s3Elements f) →
      tag (s3Elements a * s3Elements b) = tag (s3Elements d * s3Elements e) →
      tag (s3Elements a * s3Elements c) = tag (s3Elements d * s3Elements f) →
      tag (s3Elements b * s3Elements c) = tag (s3Elements e * s3Elements f) →
      tag (s3Elements a * s3Elements b * s3Elements c) =
        tag (s3Elements d * s3Elements e * s3Elements f) →
      ∃ g : Fin 6, cj (s3Elements g) (s3Elements a) = s3Elements d ∧
        cj (s3Elements g) (s3Elements b) = s3Elements e ∧
        cj (s3Elements g) (s3Elements c) = s3Elements f := by
  fin_cases a <;> fin_cases b <;> fin_cases c <;> decide

theorem triple_complete (a b c d e f : S3)
    (ha : tag a = tag d) (hb : tag b = tag e) (hc : tag c = tag f)
    (hab : tag (a*b) = tag (d*e)) (hac : tag (a*c) = tag (d*f))
    (hbc : tag (b*c) = tag (e*f)) (habc : tag (a*b*c) = tag (d*e*f)) :
    ∃ g : S3, cj g a = d ∧ cj g b = e ∧ cj g c = f := by
  obtain ⟨i, rfl⟩ := s3Elements_bijective.surjective a
  obtain ⟨j, rfl⟩ := s3Elements_bijective.surjective b
  obtain ⟨k, rfl⟩ := s3Elements_bijective.surjective c
  obtain ⟨l, rfl⟩ := s3Elements_bijective.surjective d
  obtain ⟨m, rfl⟩ := s3Elements_bijective.surjective e
  obtain ⟨n, rfl⟩ := s3Elements_bijective.surjective f
  obtain ⟨g, hg⟩ := triple_index i j k l m n ha hb hc hab hac hbc habc
  exact ⟨s3Elements g, hg⟩

/-- Complete reconstruction from class tags of positive words of length ≤ 3. -/
theorem s3_word_length_three_complete {I : Type*} (x y : I → S3)
    (h1 : ∀ i, tag (x i) = tag (y i))
    (h2 : ∀ i j, tag (x i * x j) = tag (y i * y j))
    (h3 : ∀ i j k, tag (x i * x j * x k) = tag (y i * y j * y k)) :
    ∃ g : S3, ∀ i, cj g (x i) = y i := by
  apply three_local_to_global x y
  intro i j k
  exact triple_complete (x i) (x j) (x k) (y i) (y j) (y k)
    (h1 i) (h1 j) (h1 k) (h2 i j) (h2 i k) (h2 j k) (h3 i j k)

#print axioms trans_index
#print axioms trans_transporters
#print axioms cycle_index
#print axioms cycle_anchor
#print axioms only_identity
#print axioms three_local_to_global
#print axioms triple_index
#print axioms triple_complete
#print axioms s3_word_length_three_complete

end URF.Holonomy.Reconstruction
