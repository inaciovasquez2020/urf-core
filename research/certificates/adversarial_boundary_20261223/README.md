# Recovery boundary: vector minimax and monotone ranks

Status: mathematical arguments; finite exact replay pending CI; Lean verification NOT_RUN; novelty NOT_ESTABLISHED.

The README accurately scopes `URF.Transfer.recoverable_iff_pairwise` to scalar worst-case recovery. It is not refuted. For a target in R^2 with Euclidean loss, take one observation fiber containing targets A=(-1,0), B=(1,0), C=(0,3/2). Squared pairwise distances are 4, 13/4, 13/4, all <=4. Any decoder with error <=1 must simultaneously lie in the unit disks centered at A and B, whose unique common point is (0,0). Its error at C is 3/2. Thus the scalar pairwise <=2E condition does not suffice for vector targets.

The exact optimal vector radius here is 13/12, attained at (0,5/12). To prove optimality, reflection symmetry and convexity of the maximum distance allow restricting centers to (0,y). If y >= 5/12, the distance to A is >=13/12; if y < 5/12, the distance to C is >13/12. In general, one needs an intersection-of-balls or minimum-enclosing-ball criterion, not pairwise intersection alone.

A distinct boundary concerns `lean/URF/Recovery/RecoveryFamily.lean`: its theorem recovery_pair_submodular_iff relates rank submodularity exactly to interactionDefect <= overlapCorrection under monotonicity. Monotonicity alone is insufficient. Let E={a,b}, V a one-dimensional vector space, R(S)=V if S=E and 0 otherwise. R is monotone; singleton ranks are zero, union rank is one, intersection rank is zero. Thus the submodular inequality fails (1<=0), precisely because interactionDefect=1 and overlapCorrection=0. This does not refute the actual iff or union-preserving theorem; it verifies why its condition matters. The exact replay covers both rational geometry and this rank witness only.

Next hypothesis: specify admissible target geometry or explicit interaction control before extrapolating a scalar result or monotone reconstruction family.

Audited main revision: `3bbf79bf03a0671edb3be349592db2f4242d6223`.
