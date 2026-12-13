# S3 holonomy reconstruction — 2026-12-13

Status: LEAN_VERIFIED_ISOLATED (author-reported Mac replay); repository integration CI pending at submission.

The declaration `URF.Holonomy.Reconstruction.s3_word_length_three_complete` proves that, for any index type I and x,y : I → S3, equality of the explicit order-based tags on all positive ordered words of lengths 1, 2 and 3 implies that a single conjugator maps x to y at every index. Repeated indices and infinite index types are allowed. The tag is 0 for identity, 1 for a nonidentity involution, and 2 otherwise. The usual S3 conjugacy-class interpretation follows from the elementary classification of permutations; a separate Lean equivalence theorem is not included here.

The proof combines an exhaustive kernel-checked triple comparison with an arbitrary-index transporter intersection argument. A transposition anchor leaves at most two conjugators; if both fail globally, two witness indices contradict triple consistency. In the absence of transpositions, a 3-cycle anchor determines conjugation of every 3-cycle. Identity-only families are immediate.

## Verification provenance

- Parent main: 6f8f5536294a330fdffc5f8d2ea7d40cce653c37
- Parent Lean blob: 00fdf780e4384d87ee46a21fd1417a319a17384c
- Appended candidate blob: 9c4d0b8aad0cabab23f9404859e2ffba12b4b6aa
- Author-reported Mac local HEAD: b0e35f266b8051d1b0d0854094e37a4266caf6cb
- Lean 4.27.0; mathlib a3a10db0e9d66acbebf76c5e6a135066525ac900.
- Author-reported isolated compile and axiom audit: 13/13 PASS, nine new declarations and four pre-existing ones. Only propext, Classical.choice, Quot.sound. All nine dependency revision checks passed; working tree unchanged.
- Author-reported exact Python replay: 55,987 tuples at lengths 0 through 6 and 46,656 triple comparisons. This is supplementary finite evidence, not the arbitrary-index proof.
- The dedicated workflow compiles the combined source and checks all 13 declarations. No project-wide build or fresh dependency rebuild is claimed from the Mac receipt.

## Non-claims

The separate exact class-signature fiber formula and adaptive one-triple optimality are paper-level results, not part of this Lean theorem. Realization of ordered product observations as geometric local observations, unrestricted spacetime reconstruction, independent scholarly review and novelty remain open. No Poincare or P vs NP closure is asserted.
