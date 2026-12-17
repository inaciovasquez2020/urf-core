# Adaptive linear observations and clique edge-insertion homology

Research note — 2026-12-17. Status: **PAPER_PROVED under the stated hypotheses**.
Lean compilation, axiom audit, repository integration, computational tests and independent novelty review: NOT_RUN / OPEN. This note does not change the verified library or any repository-wide claim.

## 1. Exact adaptive-query entropy

Let G be a finite undirected simple graph, orient each edge once, and work over a finite field F_q. Write Z = ker(partial_1) for its cycle space and X for a uniformly chosen element of Z*. Identify a gauge class with its linear functional on Z via the annihilator of Z. Let an adaptive deterministic protocol choose each cycle-space vector z_j after seeing the previous transcript, and return X(z_j). The protocol may stop as a deterministic function of its transcript. W(t) is the span of the query vectors actually used along a feasible terminal transcript t. For a randomized protocol the same statement applies conditional on its independent, known random seed; it is not asserted for arbitrary unobserved randomization.

For each feasible t, the set of compatible X consists exactly of the solutions to the linear equations prescribed along that path. Indeed an X satisfying them produces that same path, inductively, because the next query and stopping rule depend only on earlier responses. This nonempty fiber is an affine translate of the annihilator of W(t), hence contains q^(dim Z - dim W(t)) equally likely elements. Natural-log entropy gives

$$H(X\mid T=t)=(\dim Z-\dim W(t))\log q,$$

$$I(X;T)=\mathbb E[\dim W(T)]\log q.$$

Consequently exact recovery on every feasible path requires full query span, and a basis gives an attaining deterministic protocol with dim Z scalar observations. If allowed query vectors lie in a fixed proper subspace, full recovery by this observation model is impossible regardless of adaptive choice. No assertion about unrestricted nonlinear queries follows.

## 2. Relative homology of a single nonedge insertion (all dimensions)

Let K = Cl(G), K' = Cl(G + uv) for a nonedge uv, and L = Cl(G[N(u) intersect N(v)]), the clique complex of the common-neighbor graph. All homology here is over F_q. Use augmented reduced homology, including reduced H_{-1} of the complex containing only the empty simplex equal to F_q, and reduced H_j = 0 for j < -1.

Every simplex in K' not in K contains both u and v, and uniquely has form {u,v} union sigma for a simplex sigma of L (possibly empty). Orient new simplices by u,v followed by vertices of sigma. In the relative simplicial chain complex C_*(K',K), deletion of u or v vanishes; the remaining boundary is precisely the augmented boundary on sigma, with the two-degree shift. Therefore

$$H_i(K',K;\mathbb F_q)\cong \widetilde H_{i-2}(L;\mathbb F_q).$$

This is a chain-level relative identity, not an assertion that absolute homology splits.

For nonempty L the long exact sequence of the pair shows that H_1(K) -> H_1(K') is surjective and

$$\beta_1(K)-\beta_1(K')=\operatorname{rank}(\partial:\widetilde H_0(L)\to H_1(K))\leq \beta_0(L)-1.$$

The connecting map sends the difference of two common-neighbor vertices w,w0 to the class, up to orientation, of the difference of the old two-edge u-to-v paths through w and w0. In particular, if this span has dimension d, the change in beta_1 is -d. If L is nonempty and connected, beta_1 cannot decrease (and cannot increase).

If L has no vertices, exactly one new simplex of positive dimension (the edge uv) is added. If u and v are in distinct components, beta_0 decreases by one and beta_1 is unchanged. If they are in the same component, beta_1 increases by one. These statements include the empty-common-neighbor case and do not conflate graph cycle space with clique H_1.

## Scope and reproducibility boundary

The proof uses only linear algebra, augmented simplicial chains and the long exact sequence of a pair; see Allen Hatcher, [Algebraic Topology, section 2.1](https://pi.math.cornell.edu/~hatcher/AT/at1-tc.html). The adaptive identity is consistent with the repository's finite-field observation surface and does not alter existing restricted-radius minimax results. Multi-edge insertion may change L at each step; the present identity alone is not a complexity bound or proof of an unrestricted optimal completion algorithm. Independent verification and novelty are OPEN.

Base revision inspected: `4ca227d14d2a731c219ea7e9cb75a26b07b57d10` (remote main at preparation; no local checkout inspected).
