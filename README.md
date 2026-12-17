# URF Core — Formal Mathematics and Verification Infrastructure

## Scoped Lean verification — 17 December 2026

**LEAN_VERIFIED (4 new theorem declarations, scoped certificate).** A reachable deterministic adaptive linear-measurement transcript has exactly the fiber of the fixed linear observation determined by its query history. For uniform finite input and positive observed mass, residual conditional entropy equals log(cardinality of the observation kernel), or its finite-field dimension times log(field cardinality).

- [Exact audited Lean source](https://github.com/inaciovasquez2020/urf-core/blob/03990e6db9d0a5a37f7fa3703e4d99c96905ea63/lean/URF/Foundation/AdaptiveTranscriptEntropy.lean) · [GitHub Actions compiler and axiom receipt](https://github.com/inaciovasquez2020/urf-core/actions/runs/50026554624) · [Merged PR #627](https://github.com/inaciovasquez2020/urf-core/pull/627).
- Verified proof revision: `03990e6db9d0a5a37f7fa3703e4d99c96905ea63`; merge commit: `5b5e2861a916ec05d94a093b349a5ec38578aa9b`. The merged tree matches the audited proof tree.
- 4/4 new declarations audited. Permitted axioms only: `propext`, `Classical.choice`, `Quot.sound`; no `sorryAx`. Verification ran in GitHub CI, not a fresh Mac replay.
- Audited declarations (namespace `URF.EntropyBridge`): `adaptive_transcript_eq_iff`, `adaptive_transcript_fiber_eq`, `adaptive_uniform_fiber_entropy`, `adaptive_uniform_fiber_entropy_finrank`.

**Boundary:** Only the stated deterministic linear-query and uniform-input model is covered. No unrestricted adaptivity advantage/disadvantage theorem, arbitrary clique insertion or global graph homology closure is asserted. Independent novelty and peer review are not established. This scoped result does not promote the repository-wide claim status.

## Featured Lean theorem: exact local entropy recovery

For disjoint unions of simple cycles with N vertices, minimum cycle length L,
and observation radius r, assume N >= L >= max(3, 2r+2). Over a finite field
of cardinality q, the exact deterministic worst-case absolute error in recovering
uniform cycle-space entropy from the rooted induced radius-r neighborhood multiset is

    E* = (floor(N/L) - 1) * log(q) / 2.

Every such deck is identical; the attaining estimator is
`(floor(N/L) + 1) * log(q) / 2`, with natural logarithms.

- **LEAN_VERIFIED (restricted cycle family):**
  [`URF.EntropyBridge.cyclePartition_radius_minimax_value`](lean/URF/Foundation/CyclePartitionRadiusMinimax.lean)
- [Mathematical statement and proof](research/certificates/radius_local_cycle_minimax_20261125.md)
  · [37-declaration axiom audit and build receipt](research/certificates/radius_local_cycle_minimax/)
  · [Merged PR #603](https://github.com/inaciovasquez2020/urf-core/pull/603)
- The recorded theorem audit permits only `propext`, `Classical.choice`, and
  `Quot.sound`. No repository-wide axiom-clean claim is made.
- **LEAN_VERIFIED (isolated mixed-cycle global minimax certificate):**
  [`URF.EntropyBridge.cyclePartition_mixed_radius_minimax_value`](research/certificates/mixed_cycle_short_ball_20261127/README.md)
  · [Merged PR #619](https://github.com/inaciovasquez2020/urf-core/pull/619).
  For N >= L >= 3, the error is `max(0, floor(N/max(L,2r+2))-1)*log(q)/2`.
  The recorded compilation and 9-declaration axiom audit passed at proof revision
  `30ec5c81deea4951741a48bfa11e291ed6cd810d`. Main-library integration,
  pointwise deck-optimal formalization, transfer to arbitrary finite simple
  2-regular graphs, novelty and independent full formal-proof review remain OPEN.

## Finite holonomy — simultaneous conjugacy

For each natural k, the number of orbits of k-tuples of S3 under one simultaneous conjugation is (6^k + 3·2^k + 2·3^k)/6. The Lean certificate applies Burnside's lemma to the tuple action on permutations of Fin 3 and checks the six conjugator fixed-point counts. Signature-specific fiber entropy and any geometric interpretation require separate results. [Lean source](lean/URF/Foundation/HolonomyOrbitCount.lean)

## General radius-support equivalence — 2026-11-29 UTC

**LEAN_VERIFIED — merged [PR #621](https://github.com/inaciovasquez2020/urf-core/pull/621).** For finite simple graphs on a finite linearly ordered vertex type, over an arbitrary coefficient field and for any natural radius r, the span of circulations supported in induced closed radius-r balls equals the span of circulations supported on at most 2r+1 edges: `R_r = S_(2r+1)`. This is equality of generated subspaces, not a claim that every individual circulation in the span has at most 2r+1 support edges.

- [Theorem source](https://github.com/inaciovasquez2020/urf-core/blob/2df13a2432c034be02770c88b7a856a9b66b0809/lean/URF/Foundation/GeneralRadiusEquivalence.lean): `URF.EntropyBridge.Multiscale.radiusCycles_eq_boundedSupportCycleSpace`.
- [Historical Mac receipt and scope](research/certificates/general_radius_support/VERIFICATION.md) records 54 axiom audits and 451 regression tests; permitted target axioms are `propext`, `Classical.choice`, `Quot.sound`.
- [Dedicated integration CI](https://github.com/inaciovasquez2020/urf-core/actions/runs/46200656226/job/141151868759) passed at candidate `75c737581f5e7c119a78ecb7b1aa4d133d223423`; all 19 exact-head checks passed. Merge commit `2df13a2432c034be02770c88b7a856a9b66b0809`.

The complexity results in the multiscale research manuscript remain paper-level arguments, with bounded computation distinguished from proof. Independent scholarly review, novelty and unrestricted URF closure remain OPEN. This is not a P vs NP result.

## What is the Unified Rigidity Framework (URF)?

The **Unified Rigidity Framework (URF)** is a verification-oriented mathematical
research program studying when local observations, finite information capacity,
and admissible transformations constrain global structure or prevent its exact
reconstruction. Its applications are investigated in discrete mathematics,
formal logic, computation, topology, and mathematical physics. Connections
between these subjects are research targets, not assumed equivalences.

### Reconstruction model (a specification schema, not a universal theorem)

A particular reconstruction problem specifies:

- `X`: a class of admissible configurations;
- `O : X → Y`: all information accessible to the stated observer or process;
- `I : X → Z`: the global invariant or property being reconstructed;
- `B`: locality, depth, time, communication, or other resource bounds that
  determine the actual observation map `O`;
- `C`: proofs, counterexamples, or reproducible verification certificates.

The basic **indistinguishability obstruction** is the elementary implication

```text
O(x) = O(y) and I(x) != I(y)
    => no exact decoder D : Y -> Z satisfies I = D o O on all of X.
```

For finite images, `|I(X)| > |O(X)|` is another sufficient condition: a
single observation value must then represent configurations with different
invariant values. A bound on information *per step* does not, by itself,
bound total accessible information over arbitrarily many steps. The
indistinguishability obstruction above needs no finite-capacity premise:
for example, `O(n, b) = n` and `I(n, b) = b` cannot be exactly decoded
from `O`. Capacity assumptions are required only for arguments using
capacity bounds. Every rigidity or impossibility claim still requires
a specified observation model and a proved obstruction; locality alone
is insufficient.

### Research domains and proof boundaries

- **Finite structures and logic:** bounded-radius neighborhoods, logical
  types, cycle-overlap invariants, and distinguishability limits.
- **Topology:** local combinatorial moves and their possible global
  consequences; the independent Poincaré derivation remains open.
- **Transport and holonomy:** finite gauge examples of locally restricted
  observations with globally distinguishable invariants; draft computations
  are not Lean theorems or evidence of a necessary extra physical dimension.
- **Computation and verification:** explicit witnesses, deterministic tests,
  Lean theorem statements, and audited dependencies.
- **Physics:** candidate applications of geometric and information
  constraints; no unified physical theory or fifth-dimensional necessity
  is established.

An **unconditional URF theorem** must specify its domain and assumptions,
prove its conclusion without unresolved project axioms or proof holes, and
pass the relevant dependency/axiom audit. Finite experiments are evidence
only for their tested domain. Consult the status sections below before
citing any claimed closure.

## Scope and Status

URF Core is a Lean formalization and certificate-boundary repository.

The repository currently contains verified bounded witnesses, reusable certificate layers, theorem surfaces, and explicit frontier records. Many underlying mathematical components are elementary or previously known; the repository contribution is the formalization architecture, reproducible verification trail, and boundary discipline.

Current boundary:

- No unrestricted graph-class theorem is claimed.
- No unrestricted intended-configuration theorem is claimed.
- No P vs NP, Clay-problem, or major open-problem closure is claimed.
- Repository-native Path5 R1/R2/R3 closure is a finite non-toy witness only.

Recent closed bounded objects:

- `URF.R1R2R3Path5.rich_closed_nonToy_exists`
- `URF.R1R2R3Path5.path5_rich_R1_R2_R3_certificate`
- `URF.R1R2R3RepositoryNative.path5_repositoryNativeIntendedConfigurationInstance`
- `URF.R1R2R3RepositoryNative.path5_repositoryNativeIntendedConfiguration_certificate`
- `URF.R1R2R3RepositoryNative.repositoryNativeIntendedConfiguration_path5_closed`

## Verified Frontier Tracking Definitions Layer

This repository is the definitions layer for **Verified Frontier Tracking**.

It holds the stable objects that other public layers refer to:

| Object type | Role |
| --- | --- |
| Definitions | Names the structural objects used across URF artifacts |
| Schemas | Fixes the shape of status, certificate, and verification data |
| Verification artifacts | Supports reproducible checks of declared surfaces |
| Claim boundaries | Prevents interfaces, conditions, and open frontiers from being promoted into solved theorems |

Boundary: this repository provides trusted definitions and verification infrastructure. It does not claim theorem-level closure unless a theorem is explicitly formalized and its assumptions are discharged.

## Current Reference Layer

This repository provides:

- Current reference prefab layer for the Unified Rigidity Framework (URF)
- Frozen axiom prefab (URF Core Axioms 0.0–0.4)
- Executable JSON schemas
- Deterministic verifier
- Reproducible CI-ready structure

Status:

- Current reference
- Frozen v1.0.0
- Dependency-locked to URF Core

Scope:

- Structural admissibility
- Capacity-locality certification
- No experimental or draft material

References:

- URF Core: https://github.com/inaciovasquez2020/urf-core
- Website: https://www.vasquezresearch.com

## Technical Notes

- Integration: this library is designed to be imported by other repositories within the `inaciovasquez2020` organization.
- Reproducibility: for stable research results, use the specific version referenced in the Vasquez Index dashboard.
- Dependencies and setup: [Quickstart](QUICKSTART.md) and [dependency notes](DEPENDENCIES.md).

## Citation

If you utilize this core logic in your research, please cite it using the following entry:

```bibtex
@manual{Vasquez_URF_Core_2026,
  author = {Vasquez, Inacio F.},
  title  = {urf-core: Foundational Logic for the Unified Rigidity Framework},
  year   = {2026},
  url    = {https://github.com/inaciovasquez2020/urf-core}
}
```

## Repository Role

The [finite observation-fiber audit](https://github.com/inaciovasquez2020/urf-core/pull/594) supplies optional algebraic support for the Chronos–Cosmology research path. It quantifies information loss in a specified finite \(S_3\) observation model. The physical transfer remains **OPEN**.

This repository is the current reference upstream for URF definitions, theorem statements, dependency ledgers, and closure claims.

Community-additive examples, tests, implementations, and non-current reference extensions belong in `urf-core-community`.

Exposition and release-facing documentation belong in `urf-textbook`.

Current reference whole-URF residual frontier: `docs/status/URF_REMAINING_FRONTIER_CANONICAL.md`

Historical status-labeling theorem: `docs/status/URF_CORE_NO_STATUS_PROMOTION_THEOREM_CLOSURE_2026_05_15.md`.
For a substantive mathematical theorem, see the featured entropy minimax result above.

## Consolidated Modules

- `legacy/urf-roadmap`
- `legacy/urf-portfolio`
- `legacy/urf-prefab-system`

## Formal Status

Status: Mixed portfolio of audited mathematical theorems, conditional
research modules, infrastructure, and legacy axiomatic prototypes.

A successful build means the checked target compiles; it does not establish
that every declaration is free from unresolved assumptions or proof holes.
The April 27 historical inventory lists five project-defined axioms in
`legacy/urf-prefab-system/lean/URF_Prefab.lean` and zero admits and sorries
at that dated audit. A current repository-wide source and dependency audit
remains OPEN; the historical inventory does not establish today's counts.

Theorem status:

- LEAN_VERIFIED applies only to a stated theorem and audited dependencies.
- A project-defined `axiom` is an assumption, not a proof. Results relying on
  such axioms are conditional on those assumptions.
- `admit`, `sorry`, or `sorryAx` dependencies are unresolved proof holes,
  not evidence of a Lean-verified proof.
- `URF.no_status_promotion_closed` is a historical status-discipline theorem,
  not a ranking of the repository's mathematical results.
- Historical inventory: `docs/status/OPEN_OBLIGATION_INVENTORY_2026_04_27.md`.

## External Status

This repository is governed by [`docs/status/EXTERNAL_STATUS_LOCK.md`](docs/status/EXTERNAL_STATUS_LOCK.md). Build success, CI success, dashboards, ledgers, axioms, admits, `sorry`, or placeholder witnesses do not constitute theorem-level closure.

## Lean Proof Portfolio Classification

This repository is governed by [`docs/status/LEAN_PROOF_PORTFOLIO_CLASSIFICATION.md`](docs/status/LEAN_PROOF_PORTFOLIO_CLASSIFICATION.md). Its role in the portfolio is explicitly classified as proof-facing, conditional frontier, infrastructure/documentation, or legacy/scaffold.

## Public Frontier Status

- [URF Core Public Frontier Status — 2026-05-10](docs/status/URF_CORE_PUBLIC_FRONTIER_STATUS_2026_05_10.md)

Boundary: selected-domain Chronos/H4.1-FGL status only; no unrestricted H4.1/FGL closure; no UniversalFiberEntropyGap, Chronos-RR, P vs NP, or Clay-problem closure.

## Container: `urf-sg-verifier`

The `urf-sg-verifier` container provides a reproducible command-line wrapper around `verification/verify.py`.

```bash
docker pull ghcr.io/inaciovasquez2020/urf-sg-verifier:latest
docker run --rm -v "$PWD:/work" ghcr.io/inaciovasquez2020/urf-sg-verifier:latest /work/path/to/certificate.json
```

Immutable pulls should use a `sha-*` tag or digest instead of `latest`.

Boundary: this container verifies URF spectral-gap certificate artifacts accepted by the verifier. It does not assert theorem-level closure unless the referenced theorem is formalized and all assumptions are discharged.

<!-- URF_ACTIVE_OBLIGATION_STATUS_START -->
## Active obligation status

As of PR #494 / commit `e6f3c96`, the active-obligation ledger has reached the zero-obligation terminal state:

```text
ACTIVE_OBLIGATION_GROUPS_OK
{
  "groups": {},
  "total_active_obligations": 0
}
```

This is a repository-hygiene and verifier-status milestone. It means the tracked active obligation marker ledger is empty, the verifier accepts that terminal state, the active-obligation tests pass, and the Lean build succeeds.

Boundary: this status does not claim theorem closure, solve an external mathematical problem, or assert completion of any future research target. It records only the current verified state of the active-obligation ledger.
<!-- URF_ACTIVE_OBLIGATION_STATUS_END -->

## Cross-domain information recovery — 2026-11-27 UTC

Three scoped mathematical connections: 52 distinct audited Lean theorem declarations across two standalone certificates (41 + 11; the original 33 are counted once).

- [Chronos–Biological Friction, BFF #116](https://github.com/inaciovasquez2020/biological-friction-framework/blob/799b41b4692c71589587cba037f26f0ad4bff7fb/proofs/hidden-dissipation/receipt/HiddenDissipation.lean): merged; 33/33 audited declarations, fresh Linux build PASS. In finite cyclic Markov models with the stated stationary and path-gauge observations, different entropy production can be indistinguishable; sharp absolute-error minimax equals half maximal dissipation in the bounded current family. `BFF.HiddenDissipation.ring_observation_minimax`.
- [Biology–Cosmology, BFF #117](https://github.com/inaciovasquez2020/biological-friction-framework/blob/c5c8b2f24a0d4de57c764c161ab29c3689bec62f/proofs/hidden-dissipation/receipt/HiddenDissipation.lean): merged; eight additional declarations, cumulative 41/41 audit and fresh Linux build PASS. One diagonal generator-square observable with the specified stationary observations identifies squared current and entropy production; the restricted cosmological mode coefficient is invertible for known positive radius and nonzero mode. `BFF.HiddenDissipation.entropy_identified_by_curvature`, `BFF.HiddenDissipation.mode_identifiable`.
- [Cosmology–Chronos, #1392 pinned PR revision](https://github.com/inaciovasquez2020/chronos-urf-rr/blob/2ed7df1497824343fce34924501d42a220c3006f/research/certificates/cosmology_causal_projection/receipt/CausalProjection.lean): Mac 11/11 and dedicated Linux Lean CI PASS; wider integration CI pending at this dated checkpoint. Identical projected coordinates can conceal different causal comparability; strip-area algebra and optimal pointwise decision loss are verified. `Chronos.CosmologyBridge.no_perfect_visible_decoder`, `Chronos.CosmologyBridge.strip_optimal_decoder`.

Only permitted standard Lean axioms were audited. These are mathematical comparisons, not physical equivalence or software dependencies. Full semigroup derivative, covariant action/Fourier derivation, continuum measure formalization, empirical validation, physical 5D detection and independent novelty remain OPEN. No repository-wide status promotion.

## Universal scalar recovery and sharp noisy dissipation — subsequent 2026-11-27 UTC checkpoint

The [universal recovery source](https://github.com/inaciovasquez2020/biological-friction-framework/blob/76317e758f932638945934bcac2ce9ffa7fa3d31/proofs/hidden-dissipation/recovery/UniversalRecovery.lean) and [analytic entropy convexity source](https://github.com/inaciovasquez2020/biological-friction-framework/blob/76317e758f932638945934bcac2ce9ffa7fa3d31/proofs/hidden-dissipation/recovery/EntropyConvexity.lean) at BFF PR #119 are Mac LEAN_VERIFIED, with 57/57 permitted-axiom audits (16 additional declarations beyond the earlier 41). Fresh Linux reproduction is pending at this pinned PR revision. Combined with the separate 11-declaration Chronos causal-projection certificate, the dated cross-domain count is **68 distinct audited declarations**, not 52 + 57. The preceding checkpoint remains historical.

The compatibility-relation theorem `URF.Transfer.recoverable_iff_pairwise` characterizes achievable scalar worst-case error by the bound 2E on every compatible target pair. `URF.Transfer.affine_transfer` transfers this bound under specified system and observation equivalences and affine target changes. These are classical optimal-recovery foundations in a formalized general setting, not a priority claim. `BFF.HiddenDissipation.noisy_ring_curvature_minimax_unconditional` proves the sharp bounded-error entropy recovery formula (with entropy convexity discharged) for the specified ring family: delta = min(M^2, 2 epsilon/c_i), E* = (S(M^2) - S(M^2-delta))/2. `BFF.HiddenDissipation.noisy_mode_minimax` proves the corresponding restricted coupling recovery bound. Empirical validation, full physical derivations, a fundamental physical law and independent mathematical novelty remain OPEN.

This is a pinned external source reference, not a Lean 4.27.0 integration or compilation claim; the certificate uses Lean 4.29.0.
