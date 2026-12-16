# Homological graph completion with a tree decomposition

Given a finite simple graph $G$, a nonnegative budget $k$, a width-$w$ tree decomposition of $G$, and a fixed prime $p$, decide whether at most $k$ missing edges can be inserted so that the augmented clique complex has $H_1(-;\mathbf F_p)=0$. Only its vertices, edges, and triangles enter the calculation. Use a nice rooted decomposition with empty original root and leaf bags, and orient each edge by a fixed ordering of its represented endpoints.

## Endpoint selection

Enumerate a set $Q$ of $s\le\min(2k,|V(G)|)$ endpoint labels, a simple graph $F$ on $Q$ with at most $k$ edges and no isolated labels, and a graph $J$ on $Q$ disjoint from $F$. The empty pattern is allowed. Here $F$ specifies the additions and $J$ specifies original adjacency between the selected vertices. Enumerating the edge sets of $F$ and $J$ incurs a cost depending only on $k$.

At each original bag, assign each vertex either to itself as an ordinary vertex or to a label in $Q$. The active labels are distinct. Assignments agree on the shared original vertices of neighboring bags. For each ordinary active vertex, also guess its original adjacency bits to $Q$ and require those guesses to agree across shared occurrences. Form the represented bag from the ordinary active vertices and **all** of $Q$. Its graph uses the actual original edges between ordinary vertices, their guessed adjacencies to $Q$, and $J\cup F$ on $Q$. The subtree complex is the union of the represented bag flag complexes through dimension two.

Track which labels have already been assigned to vertices that have left the original bag. The used labels must be disjoint from the active labels in every state. When forgetting a labeled vertex, move its label from active to used. At a join, the two used sets must be disjoint and their union becomes the parent's used set. At the empty original root every label must have been used. A vertex's original bags form a connected subtree, so assignments glue to one value per vertex and forgotten vertices in different branches are distinct. These checks make the final label realization injective and total.

Whenever an original bag contains an original edge between an ordinary vertex and a labeled vertex, require its guessed bit to be positive and record its witness. Do the same for two labeled vertices against $J$. Join by taking unions of witnesses. Before forgetting an ordinary vertex, require a witness for each of its positive bits. At the root require witnesses for all of $J$. Every original edge occurs in some original bag, so the checks exclude false negatives. Every recorded witness is an original edge and label realization is unique, so they exclude false positives. The disjointness of $F$ and $J$ then guarantees that every insertion is a missing edge.

With these checks satisfied, the root complex is precisely the augmented flag complex through dimension two. For a clique of size at most three, its ordinary vertices form an original clique because insertions have only labeled endpoints. The subtrees containing those ordinary vertices meet pairwise and therefore share a bag by the Helly property for subtrees of a tree. The labels of the remaining clique vertices occur in every represented bag. Thus every required simplex occurs. Conversely all represented simplices occur in the realized augmented graph. Every augmentation with at most $k$ edges induces one enumerated pattern and a consistent assignment with all witnesses, so no feasible augmentation is omitted.

## Separator state and transitions

For an accumulated complex $X$ with boundary graph $B$, let $S=C_1(B;\mathbf F_p)$ be the space of boundary edge chains, $V_B=C_0(B;\mathbf F_p)$, and $T_X=\operatorname{im}\partial_2^X$. The state stores

- $R_X=T_X\cap S$, as a canonically reduced subspace of $S$.
- $P_X$, the connectivity partition of boundary vertices in $X$.
- $h_X=\dim H_1(X;\mathbf F_p)$.

Write $D_X$ for the subspace of $V_B$ spanned by differences of vertices in the same $P_X$-block. It is exactly the boundary charges of chains whose boundary is supported on $B$. Paths supply the differences, and incidence charges sum to zero on each component. Boundary vertices in the same component therefore contribute their zero-sum subspace, and components disjoint from the boundary contribute zero.

**Join.** The interiors of the two child complexes are disjoint, and their intersection through dimension one is the shared boundary graph. If $X\cup Y$ denotes the joined complex, its connectivity partition is the closure of the two partitions, and $R_{X\cup Y}=R_X+R_Y$. For the latter equality, a boundary supported on shared edges splits into triangle boundaries in the two children. Their coefficients on interior edges must vanish separately, since those edges are disjoint.

To compute $h$, consider $W_X=\{c\in C_1(X):\partial c\in V_B\}/T_X$. Its dimension is $h_X+\dim D_X$. A relative chain of the union splits into relative chains on the two sides because all vertices outside the separator occur in just one side. The quotient that glues $W_X\oplus W_Y$ identifies their copies of each shared edge, by taking the quotient by the image of $s\mapsto([s],[-s])$. Indeed, if a sum is a triangle boundary, subtract triangle boundaries separately in the children. The remaining two chains cancel and are supported on shared edges. This image has rank $\dim S-\dim(R_X\cap R_Y)$. The charge image of the union is $D_X+D_Y$, giving

$$
h_{X\cup Y}=h_X+h_Y-\dim S+\dim(R_X\cap R_Y)+\dim(D_X\cap D_Y).
$$

**Forget.** The complex does not change. Restrict $P_X$ to the new boundary vertices. Intersect $R_X$ with the subspace with zero coefficients on all removed boundary edges, then express the result in the surviving coordinates. This preserves exactly those relations supported on the new boundary.

**Introduce.** For an ordinary vertex, append its edges to existing boundary vertices and merge the touched connectivity blocks. If the old and new boundary partitions have $c$ and $c'$ blocks, the incidence rank increases by $1+c-c'$. Thus $h$ first increases by the number of inserted edges minus $1+c-c'$. Extend the old relation space with zero coefficients on the inserted edges, then insert each new bag triangle containing the vertex. An old triangle on the smaller bag was already present. No newly inserted triangle contains an interior edge, so any full triangle boundary supported on the enlarged bag can be expressed as an embedded old relation plus new triangle boundaries. Introducing an original vertex as a label only changes the endpoint and witness state.

**Triangle insertion.** Equivalently, inserting a triangle with boundary column $z\in S$ increases $R_X$ to $R_X+\langle z\rangle$, and decreases $h_X$ by one exactly when $z\notin R_X$. It does not affect connectivity. An already inserted triangle causes no change.

Leaves start with the flag complex of the graph $J\cup F$ on $Q$. Its first Betti number is the edge count minus the vertex count plus the component count, minus the rank of the triangle boundaries. The root retains $Q$ as boundary and accepts when the endpoint and witness checks pass and $h=0$. For any fixed assignment, the transition identities compute the exact separator state and first Betti number by induction. For each discrete state, retaining only the minimum $h$ is sufficient. All later admissibility tests depend on the discrete state. Each homological transition adds a correction determined by that state and any chosen sibling, so replacing a state by its minimum never increases the eventual Betti number. As all the surviving states describe actual partial realizations, an extension that could reach zero still reaches zero under this replacement.

## Parameter bound

Every represented bag has at most $b=w+1+2k$ vertices and at most $\binom b2$ edges. There are at most $p^{O(b^4)}$ canonical relation spaces and $b^{O(b)}$ connectivity partitions. Endpoint assignments contribute at most $(2k+1)^{w+1}$ choices per bag, with at most $2^{O(bk+k^2)}$ possibilities for adjacency guesses, witnesses and used labels. The pattern enumeration also depends only on $k$. Each transition uses arithmetic on separator-sized matrices, and checking all pairs of child states at a join squares only a function of the parameters. The implementation is FPT in $w+k$ for a fixed field with a supplied nice tree decomposition. For the graph-input theorem, try successive width bounds until a treewidth approximation returns a decomposition of width $O(\operatorname{tw}(G)+1)$. Root it, replace multiple children by binary joins, interpolate bag differences one vertex at a time and attach empty bags at the root and leaves. This preserves the width and takes polynomial time. The decomposition algorithm is external to this implementation. [Bodlaender et al., *A $c^k n$ 5-Approximation Algorithm for Treewidth*](https://doi.org/10.1137/130947374)

## Replay

Run from the directory containing this note with Python 3.10 or newer.

```sh
python3 -B run_homological_audit.py python3 -B verify_homological_completion.py
```

The guard records wall time, CPU time and peak RSS. Darwin uses 50 ms live RSS samples and the final OS-reported peak. Linux additionally applies a hard address-space cap. A resource breach exits with status 2 and reports `INCOMPLETE`.
